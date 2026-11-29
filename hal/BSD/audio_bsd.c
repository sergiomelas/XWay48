/*
 *  XWay48 — Native Wayland HP 48SX/48GX Saturn Calculator Emulator
 *  Copyright (C) 2026 Sergio Melas <sergiomelas@gmail.com>
 *
 *  Zone 3: Native FreeBSD OSS Beeper Audio Driver (<sys/soundcard.h> /dev/dsp)
 *  Zero PulseAudio or Linux-specific dependencies.
 *
 *  This program is free software; you can redistribute it and/or modify
 *  it under the terms of the GNU General Public License as published by
 *  the Free Software Foundation; either version 2 of the License, or
 *  (at your option) any later version.
 */

#include "x48_frontend.h"

#include <fcntl.h>
#include <pthread.h>
#include <stdatomic.h>
#include <stdbool.h>
#include <stdint.h>
#include <string.h>
#include <sys/ioctl.h>
#include <sys/soundcard.h>
#include <time.h>
#include <unistd.h>

#define AUDIO_SAMPLE_RATE  44100
#define AUDIO_CHUNK_FRAMES 256
#define RING_CAP           4096

typedef struct {
    int64_t saturn_ns;
    int64_t host_ns;
    int     level;
} beep_edge_t;

static beep_edge_t ring_buf[RING_CAP];
static atomic_uint ring_head = 0;
static atomic_uint ring_tail = 0;
static atomic_bool audio_muted = false;
static atomic_bool audio_running = false;
static atomic_bool audio_active = false;
static atomic_bool has_active_edges = false;
static atomic_bool note_ended = false;
static pthread_t   audio_thread;
static int         dsp_fd = -1;
static int         dsp_channels = 1;
static int         dsp_rate = AUDIO_SAMPLE_RATE;

static int64_t
now_monotonic_ns(void)
{
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return (int64_t)ts.tv_sec * 1000000000LL + (int64_t)ts.tv_nsec;
}

static void
write_oss_tone(double freq, int total_frames, double *phase,
               bool fade_in, bool fade_out)
{
    int16_t pcm[AUDIO_CHUNK_FRAMES * 2];
    int ch = (dsp_channels == 2) ? 2 : 1;
    double step = freq / (double)dsp_rate;
    const int ramp_frames = (dsp_rate * 2) / 1000; /* ~2 ms soft click-free envelope */
    int written = 0;

    while (written < total_frames && atomic_load(&audio_running)) {
        int n = total_frames - written;
        if (n > AUDIO_CHUNK_FRAMES)
            n = AUDIO_CHUNK_FRAMES;
        for (int i = 0; i < n; i++) {
            int idx = written + i;
            double env = 1.0;
            if (fade_in && ramp_frames > 0 && idx < ramp_frames)
                env = (double)idx / (double)ramp_frames;
            if (fade_out && ramp_frames > 0 && (total_frames - 1 - idx) < ramp_frames) {
                double e2 = (double)(total_frames - 1 - idx) / (double)ramp_frames;
                if (e2 < env)
                    env = e2;
            }
            int16_t amp = (int16_t)(3200.0 * env);
            int16_t sample = (*phase < 0.5) ? amp : (int16_t)(-amp);
            if (ch == 2) {
                pcm[2 * i] = sample;
                pcm[2 * i + 1] = sample;
            } else {
                pcm[i] = sample;
            }
            *phase += step;
            if (*phase >= 1.0)
                *phase -= 1.0;
        }
        if (write(dsp_fd, pcm, (size_t)(n * ch) * sizeof(int16_t)) < 0)
            break;
        written += n;
    }
}

static void
write_oss_silence(void)
{
    int16_t zeros[AUDIO_CHUNK_FRAMES * 2];
    int ch = (dsp_channels == 2) ? 2 : 1;
    size_t bytes = (size_t)(AUDIO_CHUNK_FRAMES * ch) * sizeof(int16_t);
    memset(zeros, 0, bytes);
    (void)write(dsp_fd, zeros, bytes);
    (void)write(dsp_fd, zeros, bytes);
}

static void *
audio_worker(void *arg)
{
    (void)arg;
    double  phase = 0.0;
    bool    in_note = false;
    int     burst_transitions = 0;
    int64_t burst_first_saturn_ns = 0;
    int64_t burst_last_saturn_ns = 0;
    int64_t burst_last_host_ns = 0;

    while (atomic_load(&audio_running)) {
        unsigned int tail = atomic_load(&ring_tail);
        unsigned int head = atomic_load(&ring_head);
        bool gap_split = false;

        while (tail != head) {
            beep_edge_t e = ring_buf[tail & (RING_CAP - 1)];
            if (burst_transitions > 0 &&
                (e.saturn_ns - burst_last_saturn_ns) > 15000000LL) {
                gap_split = true;
                break;
            }
            if (burst_transitions == 0)
                burst_first_saturn_ns = e.saturn_ns;
            burst_last_saturn_ns = e.saturn_ns;
            burst_last_host_ns = e.host_ns;
            burst_transitions++;
            tail++;
        }
        atomic_store(&ring_tail, tail);

        int64_t now_host = now_monotonic_ns();
        bool saturn_end = false;
        if (!gap_split && atomic_load(&ring_head) == tail) {
            saturn_end = atomic_exchange(&note_ended, false);
        }

        bool idle_gap = (burst_transitions > 0 &&
                         (now_host - burst_last_host_ns) >= 25000000LL);
        bool note_done = gap_split || saturn_end || idle_gap;
        double span_sec = (burst_transitions >= 2 &&
                           burst_last_saturn_ns > burst_first_saturn_ns)
                          ? (double)(burst_last_saturn_ns - burst_first_saturn_ns) / 1e9
                          : 0.0;

        if (burst_transitions > 0 && (note_done || span_sec >= 0.250)) {
            if (!atomic_load(&audio_muted) && dsp_fd >= 0 && burst_transitions >= 2) {
                double freq;
                if (span_sec >= 0.002) {
                    double half_cycles = (double)(burst_transitions - 1);
                    freq = half_cycles / (2.0 * span_sec);
                } else {
                    freq = 880.0;
                }
                if (freq < 60.0) freq = 60.0;
                if (freq > 8000.0) freq = 8000.0;

                double play_sec = span_sec;
                if (play_sec < 0.035 && note_done && !in_note)
                    play_sec = 0.035;
                if (play_sec > 0.30)
                    play_sec = 0.30;

                int total_frames = (int)(play_sec * (double)dsp_rate);
                if (total_frames < 176)
                    total_frames = 176;

                write_oss_tone(freq, total_frames, &phase, !in_note, note_done);
                if (note_done) {
                    write_oss_silence();
                    in_note = false;
                    phase = 0.0;
                } else {
                    in_note = true;
                }
            } else if (note_done) {
                if (in_note && dsp_fd >= 0 && !atomic_load(&audio_muted))
                    write_oss_silence();
                in_note = false;
                phase = 0.0;
            }
            burst_transitions = 0;
            burst_first_saturn_ns = 0;
            burst_last_saturn_ns = 0;
            burst_last_host_ns = 0;
            if (gap_split)
                continue;
        } else if (burst_transitions == 0 && note_done && in_note) {
            if (dsp_fd >= 0 && !atomic_load(&audio_muted))
                write_oss_silence();
            in_note = false;
            phase = 0.0;
        }

        if (atomic_load(&ring_head) == atomic_load(&ring_tail)) {
            struct timespec ts = { 0, 4000000L };
            nanosleep(&ts, NULL);
        }
    }
    return NULL;
}

void
x48_hal_audio_init(void)
{
    if (atomic_load(&audio_active))
        return;

    dsp_fd = open("/dev/dsp", O_WRONLY);
    if (dsp_fd < 0)
        return;

    int fmt = AFMT_S16_LE;
    int ch = 1;
    int rate = AUDIO_SAMPLE_RATE;
    (void)ioctl(dsp_fd, SNDCTL_DSP_SETFMT, &fmt);
    if (ioctl(dsp_fd, SNDCTL_DSP_CHANNELS, &ch) < 0 || (ch != 1 && ch != 2))
        ch = 1;
    if (ioctl(dsp_fd, SNDCTL_DSP_SPEED, &rate) < 0 || rate < 8000 || rate > 192000)
        rate = AUDIO_SAMPLE_RATE;
    dsp_channels = ch;
    dsp_rate = rate;

    atomic_store(&has_active_edges, false);
    atomic_store(&note_ended, false);
    atomic_store(&audio_running, true);
    if (pthread_create(&audio_thread, NULL, audio_worker, NULL) == 0) {
        atomic_store(&audio_active, true);
    } else {
        atomic_store(&audio_running, false);
        close(dsp_fd);
        dsp_fd = -1;
    }
}

void
x48_hal_audio_shutdown(void)
{
    if (!atomic_load(&audio_active))
        return;
    atomic_store(&audio_running, false);
    pthread_join(audio_thread, NULL);
    atomic_store(&audio_active, false);
    if (dsp_fd >= 0) {
        close(dsp_fd);
        dsp_fd = -1;
    }
}

void
x48_hal_audio_set_level(int level, int64_t saturn_ns)
{
    if (!atomic_load(&audio_active) || atomic_load(&audio_muted))
        return;
    unsigned int head = atomic_load(&ring_head);
    unsigned int tail = atomic_load(&ring_tail);
    if ((head - tail) >= (RING_CAP - 1))
        return;
    ring_buf[head & (RING_CAP - 1)] = (beep_edge_t){
        .saturn_ns = saturn_ns,
        .host_ns   = now_monotonic_ns(),
        .level     = level ? 1 : 0
    };
    atomic_store(&has_active_edges, true);
    atomic_store(&note_ended, false);
    atomic_store(&ring_head, head + 1);
}

void
x48_hal_audio_end_note(void)
{
    if (!atomic_load(&audio_active))
        return;
    if (atomic_exchange(&has_active_edges, false))
        atomic_store(&note_ended, true);
}

void
x48_hal_audio_set_muted(bool muted)
{
    atomic_store(&audio_muted, muted);
}

bool
x48_hal_audio_is_muted(void)
{
    return atomic_load(&audio_muted);
}
