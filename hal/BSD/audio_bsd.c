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
#include <sys/ioctl.h>
#include <sys/soundcard.h>
#include <time.h>
#include <unistd.h>

#define AUDIO_SAMPLE_RATE  44100
#define AUDIO_CHUNK_FRAMES 256
#define RING_CAP           4096

typedef struct {
    int64_t ts_ns;
    int     level;
} beep_edge_t;

static beep_edge_t ring_buf[RING_CAP];
static atomic_uint ring_head = 0;
static atomic_uint ring_tail = 0;
static atomic_bool audio_muted = false;
static atomic_bool audio_running = false;
static atomic_bool audio_active = false;
static pthread_t   audio_thread;
static int         dsp_fd = -1;

static int64_t
now_monotonic_ns(void)
{
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return (int64_t)ts.tv_sec * 1000000000LL + (int64_t)ts.tv_nsec;
}

static void *
audio_worker(void *arg)
{
    (void)arg;
    int16_t pcm[AUDIO_CHUNK_FRAMES];

    while (atomic_load(&audio_running)) {
        unsigned int tail = atomic_load(&ring_tail);
        unsigned int head = atomic_load(&ring_head);

        if (tail == head) {
            struct timespec ts = { 0, 5000000L };
            nanosleep(&ts, NULL);
            continue;
        }

        int transitions = 0;
        int64_t first_ts = ring_buf[tail & (RING_CAP - 1)].ts_ns;
        int64_t last_ts = first_ts;
        while (tail != head) {
            last_ts = ring_buf[tail & (RING_CAP - 1)].ts_ns;
            tail++;
            transitions++;
        }
        atomic_store(&ring_tail, tail);

        if (atomic_load(&audio_muted) || dsp_fd < 0 || transitions < 2)
            continue;

        double span_sec = (double)(last_ts - first_ts) / 1e9;
        if (span_sec < 0.0005) span_sec = 0.005;
        double freq = (double)transitions / (2.0 * span_sec);
        if (freq < 60.0) freq = 60.0;
        if (freq > 8000.0) freq = 8000.0;

        int total_frames = (int)(span_sec * AUDIO_SAMPLE_RATE);
        if (total_frames < 64) total_frames = 64;
        if (total_frames > AUDIO_SAMPLE_RATE / 4) total_frames = AUDIO_SAMPLE_RATE / 4;

        double phase = 0.0;
        double step = freq / (double)AUDIO_SAMPLE_RATE;
        int remaining = total_frames;
        while (remaining > 0 && atomic_load(&audio_running)) {
            int n = remaining < AUDIO_CHUNK_FRAMES ? remaining : AUDIO_CHUNK_FRAMES;
            for (int i = 0; i < n; i++) {
                pcm[i] = (phase < 0.5) ? 2600 : -2600;
                phase += step;
                if (phase >= 1.0) phase -= 1.0;
            }
            if (write(dsp_fd, pcm, (size_t)n * sizeof(int16_t)) < 0)
                break;
            remaining -= n;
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
    ioctl(dsp_fd, SNDCTL_DSP_SETFMT, &fmt);
    ioctl(dsp_fd, SNDCTL_DSP_CHANNELS, &ch);
    ioctl(dsp_fd, SNDCTL_DSP_SPEED, &rate);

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
x48_hal_audio_set_level(int level)
{
    if (!atomic_load(&audio_active) || atomic_load(&audio_muted))
        return;
    unsigned int head = atomic_load(&ring_head);
    unsigned int tail = atomic_load(&ring_tail);
    if ((head - tail) >= (RING_CAP - 1))
        return;
    ring_buf[head & (RING_CAP - 1)] = (beep_edge_t){
        .ts_ns = now_monotonic_ns(),
        .level = level ? 1 : 0
    };
    atomic_store(&ring_head, head + 1);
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
