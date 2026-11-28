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
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "hp48.h"
#include "device.h"
#include "hp48_emu.h"
#include "resources.h"
#include "romio.h"
#include "rpl.h"
#include "x48_frontend.h"

extern short rom_is_new;
extern long  port1_size;
extern long  port1_mask;
extern short port1_is_ram;
extern long  port2_size;
extern long  port2_mask;
extern short port2_is_ram;
extern void  init_saturn(void);
extern void  init_annunc(void);
extern void  init_display(void);
extern void  x48_pll_reset(void);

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

void
x48_core_save_state(void)
{
    write_files();
}

void
x48_core_warm_reset(void)
{
    saturn.PC = 0x00000;
    do_reset_interrupt_system();
    redraw_display();
}

void
x48_core_cold_reset(void)
{
    int ram_sz = opt_gx ? RAM_SIZE_GX : RAM_SIZE_SX;
    if (saturn.ram)
        memset(saturn.ram, 0, (size_t)ram_sz);
    init_saturn();
    init_annunc();
    init_display();
    redraw_display();
}

bool
x48_core_load_rom(const char *rom_path, x48_model_t *out_model)
{
    if (!rom_path || !rom_path[0])
        return false;

    unsigned char *new_rom = NULL;
    int new_rom_size = 0;
    int saved_gx = opt_gx;

    if (!read_rom_file((char *)rom_path, &new_rom, &new_rom_size) || !new_rom) {
        opt_gx = saved_gx;
        return false;
    }

    int ram_sz = opt_gx ? RAM_SIZE_GX : RAM_SIZE_SX;
    unsigned char *new_ram = (unsigned char *)calloc(1, (size_t)ram_sz);
    if (!new_ram) {
        free(new_rom);
        opt_gx = saved_gx;
        return false;
    }

    free(saturn.rom);
    free(saturn.ram);
    free(saturn.port1);
    free(saturn.port2);

    saturn.rom = new_rom;
    saturn.ram = new_ram;
    saturn.port1 = NULL;
    saturn.port2 = NULL;
    rom_size = (unsigned int)new_rom_size;
    rom_is_new = 1;
    port1_size = 0;
    port1_mask = 0;
    port1_is_ram = 0;
    port2_size = 0;
    port2_mask = 0;
    port2_is_ram = 0;

    init_saturn();
    saturn.card_status = 0;
    x48_core_release_all_keys();
    x48_pll_reset();
    init_annunc();
    init_display();
    redraw_display();
    write_files();

    if (out_model)
        *out_model = opt_gx ? X48_MODEL_GX : X48_MODEL_SX;
    return true;
}

bool
x48_core_get_throttle(void)
{
    return throttle != 0;
}

void
x48_core_set_throttle(bool enabled)
{
    throttle = enabled ? 1 : 0;
}

void
x48_core_get_version(char *out_buf, size_t out_size)
{
    if (!out_buf || out_size == 0)
        return;
    snprintf(out_buf, out_size, "%d.%d.%d",
             VERSION_MAJOR, VERSION_MINOR, PATCHLEVEL);
}

bool
x48_core_get_stack_top(char *out_buf, size_t out_size)
{
    if (!out_buf || out_size == 0)
        return false;

    out_buf[0] = '\0';
    word_20 dsktop = opt_gx ? 0x806f8 : 0x70579;
    word_20 dskbot = opt_gx ? 0x806fd : 0x7057e;

    word_20 sp = 0, end = 0;
    load_addr(&sp, dsktop, 5);
    load_addr(&end, dskbot, 5);

    int n = (int)((end - sp) / 5) - 1;
    if (n <= 0)
        return false;

    word_20 ent = 0;
    load_addr(&ent, sp, 5);

    char typ[128] = { 0 };
    char dat[512] = { 0 };
    decode_rpl_obj_2(ent, typ, dat);
    if (!dat[0])
        return false;

    snprintf(out_buf, out_size, "%s", dat);
    return true;
}
