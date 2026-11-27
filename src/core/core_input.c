/*
 *  XWay48 — Native Wayland HP 48SX/48GX Saturn Calculator Emulator
 *  Copyright (C) 1994  Eddie C. Dost  (ecd@dressler.de)
 *  Copyright (C) 2026  Sergio Melas   (sergiomelas@gmail.com)
 *
 *  Zone 1: HP 48 49-Key Saturn Hardware Matrix Driver & Lifecycle Flag
 *
 *  This program is free software; you can redistribute it and/or modify
 *  it under the terms of the GNU General Public License as published by
 *  the Free Software Foundation; either version 2 of the License, or
 *  (at your option) any later version.
 */

#include "global.h"

#include <signal.h>
#include <string.h>

#include "hp48.h"
#include "hp48_emu.h"
#include "x48_frontend.h"

/*
 * Canonical HP 48 key matrix codes (button_id 0..48 -> row<<4 | bit).
 * Matches upstream x48 button table order (A..F, MTH..ON).
 */
static const int hp48_button_codes[49] = {
    0x14, 0x84, 0x83, 0x82, 0x81, 0x80, /* A, B, C, D, E, F */
    0x24, 0x74, 0x73, 0x72, 0x71, 0x70, /* MTH, PRG, CST, VAR, UP, NXT */
    0x04, 0x64, 0x63, 0x62, 0x61, 0x60, /* ', STO, EVAL, LEFT, DOWN, RIGHT */
    0x34, 0x54, 0x53, 0x52, 0x51, 0x50, /* SIN, COS, TAN, SQRT, Y^X, 1/X */
    0x44, 0x43, 0x42, 0x41, 0x40,       /* ENTER, +/-, EEX, DEL, <- */
    0x35, 0x33, 0x32, 0x31, 0x30,       /* ALPHA, 7, 8, 9, / */
    0x25, 0x23, 0x22, 0x21, 0x20,       /* LSHIFT, 4, 5, 6, * */
    0x15, 0x13, 0x12, 0x11, 0x10,       /* RSHIFT, 1, 2, 3, - */
    0x8000, 0x03, 0x02, 0x01, 0x00      /* ON, 0, ., SPC, + */
};

static volatile sig_atomic_t core_quit_flag = 0;

void
x48_core_key_event(int button_id, bool pressed)
{
    if (button_id < 0 || button_id >= 49)
        return;

    int code = hp48_button_codes[button_id];
    if (code == 0x8000) {
        for (int i = 0; i < 9; i++) {
            if (pressed)
                saturn.keybuf.rows[i] |= 0x8000;
            else
                saturn.keybuf.rows[i] &= ~0x8000;
        }
        if (pressed)
            do_kbd_int();
    } else {
        int r = code >> 4;
        int c = 1 << (code & 0x0f);
        if (pressed) {
            if ((saturn.keybuf.rows[r] & c) == 0) {
                if (saturn.kbd_ien)
                    do_kbd_int();
                saturn.keybuf.rows[r] |= c;
            }
        } else {
            saturn.keybuf.rows[r] &= ~c;
        }
    }
}

void
x48_core_release_all_keys(void)
{
    memset(saturn.keybuf.rows, 0, sizeof(saturn.keybuf.rows));
}

void
x48_core_request_quit(void)
{
    core_quit_flag = 1;
}

bool
x48_fe_quit_requested(void)
{
    return core_quit_flag != 0;
}
