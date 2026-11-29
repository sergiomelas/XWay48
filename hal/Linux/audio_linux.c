/*
 *  XWay48 — Native Wayland HP 48SX/48GX Saturn Calculator Emulator
 *  Copyright (C) 2026 Sergio Melas <sergiomelas@gmail.com>
 *
 *  Zone 3: Linux HP 48 Beeper Audio Driver (PulseAudio / PipeWire-Pulse)
 *  Converts Saturn OUT[2] bit 3 transitions into clean 44.1 kHz PCM audio
 *  on a dedicated background thread (zero blocking on the Saturn CPU loop).
 *
 *  This program is free software; you can redistribute it and/or modify
 *  it under the terms of the GNU General Public License as published by
 *  the Free Software Foundation; either version 2 of the License, or
 *  (at your option) any later version.
 */

#include "x48_frontend.h"

#include <stdatomic.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <time.h>

#ifdef HAVE_PULSE_SIMPLE
#include <pthread.h>
#include <pulse/error.h>
#include <pulse/simple.h>

#define AUDIO_SAMPLE_RATE 44100
#define AUDIO_CHUNK_FRAMES 256
#define RING_CAP 4096

typedef struct {
    int64_t saturn_ns;
    int64_t host_ns;
    int     level;
} beep_edge_t;

static beep_edge_t   ring_buf[RING_CAP];
static atomic_uint   ring_head = 0;
static atomic_uint   ring_tail = 0;
static atomic_bool   audio_muted = false;
static atomic_bool   audio_running = false;
static atomic_bool   audio_active = false;
static atomic_bool   has_active_edges = false;
static atomic_bool   note_ended = false;
static pthread_t     audio_thread;
static pa_simple    *pa_conn = NULL;

static int64_t
now_monotonic_ns(void)
{
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return (int64_t)ts.tv_sec * 1000000000LL + (int64_t)ts.tv_nsec;
}

static void
write_pcm_tone(double freq, int total_frames, double *phase,
               bool fade_in, bool fade_out)
{
    int16_t pcm[AUDIO_CHUNK_FRAMES];
    double step = freq / (double)AUDIO_SAMPLE_RATE;
    const int ramp_frames = 88; /* ~2 ms soft click-free envelope */
    int written = 0;

    while (written < total_frames && atomic_load(&audio_running)) {
        int n = total_frames - written;
        if (n > AUDIO_CHUNK_FRAMES)
            n = AUDIO_CHUNK_FRAMES;
        for (int i = 0; i < n; i++) {
            int idx = written + i;
            double env = 1.0;
            if (fade_in && idx < ramp_frames)
                env = (double)idx / (double)ramp_frames;
            if (fade_out && (total_frames - 1 - idx) < ramp_frames) {
                double e2 = (double)(total_frames - 1 - idx) / (double)ramp_frames;
                if (e2 < env)
                    env = e2;
            }
            int16_t amp = (int16_t)(3200.0 * env);
            pcm[i] = (*phase < 0.5) ? amp : (int16_t)(-amp);
            *phase += step;
            if (*phase >= 1.0)
                *phase -= 1.0;
        }
        int err = 0;
        pa_simple_write(pa_conn, pcm, (size_t)n * sizeof(int16_t), &err);
        written += n;
    }
}

static void
write_pcm_silence_and_drain(void)
{
    int16_t zeros[AUDIO_CHUNK_FRAMES];
    memset(zeros, 0, sizeof(zeros));
    int err = 0;
    /* ~12 ms trailing silence so PipeWire/PulseAudio DAC finishes cleanly */
    pa_simple_write(pa_conn, zeros, sizeof(zeros), &err);
    pa_simple_write(pa_conn, zeros, sizeof(zeros), &err);
    if (atomic_load(&audio_running))
        pa_simple_drain(pa_conn, &err);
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

        /* Accumulate contiguous edges stamped with synchronized Saturn clock */
        while (tail != head) {
            beep_edge_t e = ring_buf[tail & (RING_CAP - 1)];
            if (burst_transitions > 0 &&
                (e.saturn_ns - burst_last_saturn_ns) > 15000000LL) {
                /* Silence gap > 15 ms in Saturn time -> close previous note */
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

        /*
         * Whole-note accumulation (up to 250 ms in synchronized Saturn time):
         * Frequency and duration derive 100% from Saturn's PI-DPLL synchronized
         * clock (zero host sleep jitter, identical pitch on Linux/FreeBSD/Windows).
         */
        if (burst_transitions > 0 && (note_done || span_sec >= 0.250)) {
            if (!atomic_load(&audio_muted) && pa_conn && burst_transitions >= 2) {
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

                int total_frames = (int)(play_sec * AUDIO_SAMPLE_RATE);
                if (total_frames < 176)
                    total_frames = 176;

                write_pcm_tone(freq, total_frames, &phase, !in_note, note_done);
                if (note_done) {
                    write_pcm_silence_and_drain();
                    in_note = false;
                    phase = 0.0;
                } else {
                    in_note = true;
                }
            } else if (note_done) {
                if (in_note && pa_conn && !atomic_load(&audio_muted))
                    write_pcm_silence_and_drain();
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
            if (pa_conn && !atomic_load(&audio_muted))
                write_pcm_silence_and_drain();
            in_note = false;
            phase = 0.0;
        }

        if (atomic_load(&ring_head) == atomic_load(&ring_tail)) {
            struct timespec ts = { 0, 4000000L }; /* 4 ms idle sleep */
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

    static const pa_sample_spec ss = {
        .format = PA_SAMPLE_S16LE,
        .rate = AUDIO_SAMPLE_RATE,
        .channels = 1
    };
    static const pa_buffer_attr ba = {
        .maxlength = (uint32_t)-1,
        .tlength   = 16384, /* ~185 ms buffer: whole notes write without underrun */
        .prebuf    = 512,   /* ~5.8 ms prebuf: short beeps start immediately */
        .minreq    = (uint32_t)-1,
        .fragsize  = (uint32_t)-1
    };

    int err = 0;
    pa_conn = pa_simple_new(NULL, "XWay48", PA_STREAM_PLAYBACK, NULL,
                            "HP 48 Beeper", &ss, NULL, &ba, &err);
    if (!pa_conn)
        return;

    atomic_store(&has_active_edges, false);
    atomic_store(&note_ended, false);
    atomic_store(&audio_running, true);
    if (pthread_create(&audio_thread, NULL, audio_worker, NULL) == 0) {
        atomic_store(&audio_active, true);
    } else {
        atomic_store(&audio_running, false);
        pa_simple_free(pa_conn);
        pa_conn = NULL;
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

    if (pa_conn) {
        int err = 0;
        pa_simple_flush(pa_conn, &err);
        pa_simple_free(pa_conn);
        pa_conn = NULL;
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
        return; /* Drop gracefully if saturated */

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

#else

static bool audio_muted_stub = false;

void x48_hal_audio_init(void) {}
void x48_hal_audio_shutdown(void) {}
void x48_hal_audio_set_level(int level, int64_t saturn_ns) { (void)level; (void)saturn_ns; }
void x48_hal_audio_end_note(void) {}
void x48_hal_audio_set_muted(bool muted) { audio_muted_stub = muted; }
bool x48_hal_audio_is_muted(void) { return audio_muted_stub; }

#endif /* HAVE_PULSE_SIMPLE */
