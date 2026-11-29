/*
 *  XWay48 — Native Windows HP 48SX/48GX Saturn Calculator Emulator
 *  Copyright (C) 2026 Sergio Melas <sergiomelas@gmail.com>
 *
 *  Zone 3D: Native Windows WinMM waveOut 44.1 kHz PCM Beeper Driver (Zero DLLs)
 *  Drives a persistent evergreen WINMM.DLL waveOut PCM stream directly from
 *  Saturn OUT[2] bit 3 transitions (identical synthesis to Linux & FreeBSD,
 *  eliminating Win10/11 Beep() cold-start latency on short tones).
 *
 *  This program is free software; you can redistribute it and/or modify
 *  it under the terms of the GNU General Public License as published by
 *  the Free Software Foundation; either version 3 of the License, or
 *  (at your option) any later version.
 */

#include "x48_frontend.h"

#include <windows.h>
#include <mmsystem.h>
#include <stdatomic.h>
#include <stdbool.h>
#include <stdint.h>
#include <string.h>

#define AUDIO_SAMPLE_RATE 44100
#define AUDIO_MAX_FRAMES  14400 /* ~326 ms max per buffer (tone + tail) */
#define AUDIO_TAIL_FRAMES 352   /* ~8 ms trailing silence */
#define RING_CAP          4096

typedef struct {
    int64_t saturn_ns;
    int64_t host_us;
    int     level;
} beep_edge_t;

static beep_edge_t   ring_buf[RING_CAP];
static atomic_uint   ring_head = 0;
static atomic_uint   ring_tail = 0;
static atomic_bool   audio_muted = false;
static atomic_bool   audio_running = false;
static atomic_bool   has_active_edges = false;
static atomic_bool   note_ended = false;
static HANDLE        audio_thread = NULL;
static HWAVEOUT      h_waveout = NULL;
static LARGE_INTEGER qpc_freq;

static int16_t       pcm_buf[2][AUDIO_MAX_FRAMES];
static WAVEHDR       pcm_hdr[2];
static bool          pcm_in_use[2] = { false, false };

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

static void
wait_and_unprepare_slot(int slot)
{
    if (!h_waveout || !pcm_in_use[slot])
        return;
    while (!(pcm_hdr[slot].dwFlags & WHDR_DONE) && atomic_load(&audio_running)) {
        Sleep(2);
    }
    if (pcm_hdr[slot].dwFlags & WHDR_PREPARED) {
        waveOutUnprepareHeader(h_waveout, &pcm_hdr[slot], sizeof(WAVEHDR));
    }
    pcm_in_use[slot] = false;
}

static void
submit_pcm_tone(int *slot_io, double freq, int tone_frames, double *phase,
                bool fade_in, bool fade_out)
{
    if (!h_waveout || !atomic_load(&audio_running))
        return;

    int tail_frames = fade_out ? AUDIO_TAIL_FRAMES : 0;
    if (tone_frames > AUDIO_MAX_FRAMES - tail_frames)
        tone_frames = AUDIO_MAX_FRAMES - tail_frames;
    int total_frames = tone_frames + tail_frames;

    int slot = *slot_io;
    wait_and_unprepare_slot(slot);
    if (!atomic_load(&audio_running))
        return;

    double step = freq / (double)AUDIO_SAMPLE_RATE;
    const int ramp_frames = 88; /* ~2 ms soft click-free envelope */

    for (int i = 0; i < tone_frames; i++) {
        double env = 1.0;
        if (fade_in && i < ramp_frames)
            env = (double)i / (double)ramp_frames;
        if (fade_out && (tone_frames - 1 - i) < ramp_frames) {
            double e2 = (double)(tone_frames - 1 - i) / (double)ramp_frames;
            if (e2 < env)
                env = e2;
        }
        int16_t amp = (int16_t)(3200.0 * env);
        pcm_buf[slot][i] = (*phase < 0.5) ? amp : (int16_t)(-amp);
        *phase += step;
        if (*phase >= 1.0)
            *phase -= 1.0;
    }
    if (tail_frames > 0) {
        memset(&pcm_buf[slot][tone_frames], 0, (size_t)tail_frames * sizeof(int16_t));
    }

    memset(&pcm_hdr[slot], 0, sizeof(WAVEHDR));
    pcm_hdr[slot].lpData = (LPSTR)pcm_buf[slot];
    pcm_hdr[slot].dwBufferLength = (DWORD)((size_t)total_frames * sizeof(int16_t));

    if (waveOutPrepareHeader(h_waveout, &pcm_hdr[slot], sizeof(WAVEHDR)) == MMSYSERR_NOERROR) {
        if (waveOutWrite(h_waveout, &pcm_hdr[slot], sizeof(WAVEHDR)) == MMSYSERR_NOERROR) {
            pcm_in_use[slot] = true;
            *slot_io = slot ^ 1;
        } else {
            waveOutUnprepareHeader(h_waveout, &pcm_hdr[slot], sizeof(WAVEHDR));
        }
    }
}

static DWORD WINAPI
audio_worker(LPVOID arg)
{
    (void)arg;
    double  phase = 0.0;
    bool    in_note = false;
    int     slot = 0;
    int     burst_transitions = 0;
    int64_t burst_first_saturn_ns = 0;
    int64_t burst_last_saturn_ns = 0;
    int64_t burst_last_host_us = 0;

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
            burst_last_host_us = e.host_us;
            burst_transitions++;
            tail++;
        }
        atomic_store(&ring_tail, tail);

        int64_t now_host = now_us();
        bool saturn_end = false;
        if (!gap_split && atomic_load(&ring_head) == tail) {
            saturn_end = atomic_exchange(&note_ended, false);
        }

        bool idle_gap = (burst_transitions > 0 &&
                         (now_host - burst_last_host_us) >= 25000LL);
        bool note_done = gap_split || saturn_end || idle_gap;
        double span_sec = (burst_transitions >= 2 &&
                           burst_last_saturn_ns > burst_first_saturn_ns)
                          ? (double)(burst_last_saturn_ns - burst_first_saturn_ns) / 1e9
                          : 0.0;

        if (burst_transitions > 0 && (note_done || span_sec >= 0.250)) {
            if (!atomic_load(&audio_muted) && h_waveout && burst_transitions >= 2) {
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

                submit_pcm_tone(&slot, freq, total_frames, &phase, !in_note, note_done);
                if (note_done) {
                    in_note = false;
                    phase = 0.0;
                } else {
                    in_note = true;
                }
            } else if (note_done) {
                in_note = false;
                phase = 0.0;
            }
            burst_transitions = 0;
            burst_first_saturn_ns = 0;
            burst_last_saturn_ns = 0;
            burst_last_host_us = 0;
            if (gap_split)
                continue;
        } else if (burst_transitions == 0 && note_done && in_note) {
            in_note = false;
            phase = 0.0;
        }

        if (atomic_load(&ring_head) == atomic_load(&ring_tail)) {
            Sleep(4);
        }
    }
    return 0;
}

void
x48_hal_audio_init(void)
{
    if (audio_thread)
        return;

    QueryPerformanceFrequency(&qpc_freq);

    WAVEFORMATEX wfx;
    memset(&wfx, 0, sizeof(wfx));
    wfx.wFormatTag = WAVE_FORMAT_PCM;
    wfx.nChannels = 1;
    wfx.nSamplesPerSec = AUDIO_SAMPLE_RATE;
    wfx.wBitsPerSample = 16;
    wfx.nBlockAlign = (WORD)(wfx.nChannels * (wfx.wBitsPerSample / 8));
    wfx.nAvgBytesPerSec = wfx.nSamplesPerSec * wfx.nBlockAlign;

    if (waveOutOpen(&h_waveout, WAVE_MAPPER, &wfx, 0, 0, CALLBACK_NULL) != MMSYSERR_NOERROR) {
        h_waveout = NULL;
        return; /* Graceful silent degradation if no audio device */
    }

    pcm_in_use[0] = false;
    pcm_in_use[1] = false;
    atomic_store(&has_active_edges, false);
    atomic_store(&note_ended, false);
    atomic_store(&audio_running, true);
    audio_thread = CreateThread(NULL, 0, audio_worker, NULL, 0, NULL);
    if (!audio_thread) {
        atomic_store(&audio_running, false);
        waveOutClose(h_waveout);
        h_waveout = NULL;
    }
}

void
x48_hal_audio_shutdown(void)
{
    if (!audio_thread)
        return;

    atomic_store(&audio_running, false);
    if (h_waveout)
        waveOutReset(h_waveout);
    WaitForSingleObject(audio_thread, 500);
    CloseHandle(audio_thread);
    audio_thread = NULL;

    if (h_waveout) {
        for (int i = 0; i < 2; i++) {
            if (pcm_hdr[i].dwFlags & WHDR_PREPARED)
                waveOutUnprepareHeader(h_waveout, &pcm_hdr[i], sizeof(WAVEHDR));
            pcm_in_use[i] = false;
        }
        waveOutClose(h_waveout);
        h_waveout = NULL;
    }
}

void
x48_hal_audio_set_level(int level, int64_t saturn_ns)
{
    if (!audio_thread || atomic_load(&audio_muted))
        return;
    unsigned int head = atomic_load(&ring_head);
    unsigned int tail = atomic_load(&ring_tail);
    if ((head - tail) >= (RING_CAP - 1))
        return;
    ring_buf[head & (RING_CAP - 1)] = (beep_edge_t){
        .saturn_ns = saturn_ns,
        .host_us   = now_us(),
        .level     = level ? 1 : 0
    };
    atomic_store(&has_active_edges, true);
    atomic_store(&note_ended, false);
    atomic_store(&ring_head, head + 1);
}

void
x48_hal_audio_end_note(void)
{
    if (!audio_thread)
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
