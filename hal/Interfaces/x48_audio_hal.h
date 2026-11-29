/*
 *  XWay48 — Native Wayland & Multi-OS HP 48SX/48GX Saturn Calculator Emulator
 *  Copyright (C) 2026 Sergio Melas <sergiomelas@gmail.com>
 *
 *  Zone 2: Frozen Pure ISO C11 Audio Beeper Boundary Translator
 *  Implemented by hal/{Linux,BSD,Windows}/audio_*.c
 *
 *  This program is free software; you can redistribute it and/or modify
 *  it under the terms of the GNU General Public License as published by
 *  the Free Software Foundation; either version 3 of the License, or
 *  (at your option) any later version.
 */

#ifndef X48_AUDIO_HAL_H
#define X48_AUDIO_HAL_H

#include <stdbool.h>
#include <stdint.h>

void x48_hal_audio_init(void);
void x48_hal_audio_shutdown(void);
void x48_hal_audio_set_level(int level, int64_t saturn_ns);
void x48_hal_audio_end_note(void);
void x48_hal_audio_set_muted(bool muted);
bool x48_hal_audio_is_muted(void);

#endif /* X48_AUDIO_HAL_H */
