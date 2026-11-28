/*
 *  XWay48 — Native Windows HP 48SX/48GX Saturn Calculator Emulator
 *  Copyright (C) 2026 Sergio Melas <sergiomelas@gmail.com>
 *
 *  Zone 3: Native Windows WinMM Beeper Audio Driver (Zero external DLLs)
 *
 *  This program is free software; you can redistribute it and/or modify
 *  it under the terms of the GNU General Public License as published by
 *  the Free Software Foundation; either version 2 of the License, or
 *  (at your option) any later version.
 */

#include "x48_frontend.h"

#include <windows.h>
#include <mmsystem.h>
#include <stdatomic.h>
#include <stdbool.h>
#include <stdint.h>

#define AUDIO_SAMPLE_RATE 44100
#define RING_CAP          4096

typedef struct {
    int64_t ts_us;
    int     level;
} beep_edge_t;

static beep_edge_t ring_buf[RING_CAP];
static atomic_uint ring_head = 0;
static atomic_uint ring_tail = 0;
static atomic_bool audio_muted = false;
static atomic_bool audio_running = false;
static HANDLE      audio_thread = NULL;
static LARGE_INTEGER qpc_freq;

static int64_t
now_us(void)
{
    LARGE_INTEGER now;
    QueryPerformanceCounter(&now);
    int64_t freq = qpc_freq.QuadPart ? qpc_freq.QuadPart : 1;
    int64_t sec = now.QuadPart / freq;
    int64_t rem = now.QuadPart % freq;
    return sec * 1000000LL + (rem * 1000000LL) / freq;
}

static DWORD WINAPI
audio_worker(LPVOID arg)
{
    (void)arg;
    while (atomic_load(&audio_running)) {
        unsigned int tail = atomic_load(&ring_tail);
        unsigned int head = atomic_load(&ring_head);
        if (tail == head) {
            Sleep(5);
            continue;
        }
        int transitions = 0;
        int64_t first_ts = ring_buf[tail & (RING_CAP - 1)].ts_us;
        int64_t last_ts = first_ts;
        while (tail != head) {
            last_ts = ring_buf[tail & (RING_CAP - 1)].ts_us;
            tail++;
            transitions++;
        }
        atomic_store(&ring_tail, tail);

        if (atomic_load(&audio_muted) || transitions < 2)
            continue;

        double span_sec = (double)(last_ts - first_ts) / 1e6;
        if (span_sec < 0.005) span_sec = 0.015;
        DWORD freq = (DWORD)((double)transitions / (2.0 * span_sec));
        DWORD dur_ms = (DWORD)(span_sec * 1000.0);
        if (freq < 60) freq = 60;
        if (freq > 8000) freq = 8000;
        if (dur_ms < 15) dur_ms = 15;
        if (dur_ms > 250) dur_ms = 250;
        Beep(freq, dur_ms);
    }
    return 0;
}

void
x48_hal_audio_init(void)
{
    if (audio_thread)
        return;
    QueryPerformanceFrequency(&qpc_freq);
    atomic_store(&audio_running, true);
    audio_thread = CreateThread(NULL, 0, audio_worker, NULL, 0, NULL);
}

void
x48_hal_audio_shutdown(void)
{
    if (!audio_thread)
        return;
    atomic_store(&audio_running, false);
    WaitForSingleObject(audio_thread, 500);
    CloseHandle(audio_thread);
    audio_thread = NULL;
}

void
x48_hal_audio_set_level(int level)
{
    if (!audio_thread || atomic_load(&audio_muted))
        return;
    unsigned int head = atomic_load(&ring_head);
    unsigned int tail = atomic_load(&ring_tail);
    if ((head - tail) >= (RING_CAP - 1))
        return;
    ring_buf[head & (RING_CAP - 1)] = (beep_edge_t){
        .ts_us = now_us(),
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
