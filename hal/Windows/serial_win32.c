/*
 *  XWay48 — Native Windows HP 48SX/48GX Saturn Calculator Emulator
 *  Copyright (C) 2026 Sergio Melas <sergiomelas@gmail.com>
 *
 *  Zone 3D: Windows Serial HAL Driver (implements x48_serial_hal.h)
 *
 *  This program is free software; you can redistribute it and/or modify
 *  it under the terms of the GNU General Public License as published by
 *  the Free Software Foundation; either version 3 of the License, or
 *  (at your option) any later version.
 */

#include "global.h"
#include "hp48.h"
#include "x48_frontend.h"

int
x48_hal_serial_init(void)
{
    x48_fe_set_connections(NULL, NULL);
    return 0;
}

void
x48_hal_serial_baud(int baud)
{
    (void)baud;
}

void
x48_hal_serial_transmit(void)
{
    saturn.tcs &= 0x0e;
    if (saturn.io_ctrl & 0x04) {
        do_interupt();
    }
}

void
x48_hal_serial_receive(void)
{
}
