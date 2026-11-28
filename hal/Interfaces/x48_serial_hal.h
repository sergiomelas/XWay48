/*
 *  XWay48 — Native Wayland & Multi-OS HP 48SX/48GX Saturn Calculator Emulator
 *  Copyright (C) 2026 Sergio Melas <sergiomelas@gmail.com>
 *
 *  Zone 2: Frozen Pure ISO C11 Wire & IR Serial Boundary Translator
 *  Implemented by hal/{Linux,BSD,Windows}/serial_*.c
 *
 *  This program is free software; you can redistribute it and/or modify
 *  it under the terms of the GNU General Public License as published by
 *  the Free Software Foundation; either version 3 of the License, or
 *  (at your option) any later version.
 */

#ifndef X48_SERIAL_HAL_H
#define X48_SERIAL_HAL_H

int  x48_hal_serial_init(void);
void x48_hal_serial_baud(int baud);
void x48_hal_serial_transmit(void);
void x48_hal_serial_receive(void);

#endif /* X48_SERIAL_HAL_H */
