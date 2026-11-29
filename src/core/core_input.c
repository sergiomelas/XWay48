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
#include "timer.h"
#include "x48_frontend.h"

extern volatile int      x48_core_in_shutdown;
extern volatile uint32_t x48_kbd_scan_count;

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
static volatile sig_atomic_t core_save_on_exit = 1;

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
    core_save_on_exit = 1;
    core_quit_flag = 1;
}

void
x48_core_request_quit_ex(bool save_state)
{
    core_save_on_exit = save_state ? 1 : 0;
    core_quit_flag = 1;
}

bool
x48_core_should_save_on_exit(void)
{
    return core_save_on_exit != 0;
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

static bool
core_file_exists(const char *path)
{
    FILE *fp = fopen(path, "rb");
    if (!fp)
        return false;
    fclose(fp);
    return true;
}

bool
x48_core_rom_has_saved_state(const char *rom_path)
{
    if (!rom_path || !rom_path[0])
        return false;

    unsigned char *tmp_rom = NULL;
    int tmp_sz = 0;
    int saved_gx = opt_gx;
    if (!read_rom_file((char *)rom_path, &tmp_rom, &tmp_sz) || !tmp_rom) {
        opt_gx = saved_gx;
        return false;
    }
    int target_gx = opt_gx;
    opt_gx = saved_gx;

    char slot_id[64];
    char slot_dir[1120];
    char hp48_path[1152];
    char ram_path[1152];
    x48_compute_rom_slot_id(tmp_rom, (size_t)tmp_sz, target_gx, slot_id, sizeof(slot_id));
    free(tmp_rom);

    x48_get_rom_slot_dir(slot_id, slot_dir, sizeof(slot_dir));
    snprintf(hp48_path, sizeof(hp48_path), "%s/hp48", slot_dir);
    snprintf(ram_path, sizeof(ram_path), "%s/ram", slot_dir);
    return core_file_exists(hp48_path) && core_file_exists(ram_path);
}

bool
x48_core_load_rom(const char *rom_path, bool save_current, x48_model_t *out_model)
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
    int new_gx = opt_gx;
    /* Restore outgoing model flag before optionally persisting outgoing ROM slot */
    opt_gx = saved_gx;

    if (save_current && saturn.rom && saturn.ram) {
        x48_save_current_slot();
    }

    char new_slot_id[64];
    char new_slot_dir[1120];
    x48_compute_rom_slot_id(new_rom, (size_t)new_rom_size, new_gx, new_slot_id, sizeof(new_slot_id));
    x48_get_rom_slot_dir(new_slot_id, new_slot_dir, sizeof(new_slot_dir));

    free(saturn.rom);
    free(saturn.ram);
    free(saturn.port1);
    free(saturn.port2);

    saturn.rom = new_rom;
    saturn.ram = NULL;
    saturn.port1 = NULL;
    saturn.port2 = NULL;
    opt_gx = new_gx;
    rom_size = (unsigned int)new_rom_size;
    rom_is_new = 1;
    port1_size = 0;
    port1_mask = 0;
    port1_is_ram = 0;
    port2_size = 0;
    port2_mask = 0;
    port2_is_ram = 0;

    bool restored = (x48_read_state_from_dir(new_slot_dir) != 0);
    if (restored) {
        /* Resync restored HP 48 real-time clock (T2 8192 Hz) to live PC clock */
        t1_t2_ticks ticks = get_t1_t2();
        if (saturn.t2_ctrl & 0x01)
            saturn.timer2 = ticks.t2_ticks;
        saturn.timer1 = set_t1 - ticks.t1_ticks;
    } else {
        int ram_sz = opt_gx ? RAM_SIZE_GX : RAM_SIZE_SX;
        saturn.ram = (unsigned char *)calloc(1, (size_t)ram_sz);
        if (!saturn.ram)
            return false;
        init_saturn();
        saturn.card_status = 0;
    }

    x48_core_release_all_keys();
    x48_pll_reset();
    init_annunc();
    init_display();
    redraw_display();

    /* Sync active <data_dir>/{rom,hp48,ram} to newly active ROM without touching old slot */
    x48_write_active_files_only();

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
    int next = enabled ? 1 : 0;
    if (throttle != next) {
        throttle = next;
        x48_pll_reset();
    }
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

/* ============================================================================
 * Atomic In-RAM Calculator State Snapshot (for non-destructive Easter Egg)
 * ============================================================================ */

typedef struct {
    bool           valid;
    saturn_t       saturn_copy;
    display_t      display_copy;
    unsigned char *ram_copy;
    size_t         ram_bytes;
    unsigned char *port1_copy;
    size_t         port1_bytes;
    unsigned char *port2_copy;
    size_t         port2_bytes;
} x48_ram_snapshot_t;

static x48_ram_snapshot_t g_snap = { 0 };

static void
x48_snapshot_free(void)
{
    free(g_snap.ram_copy);
    free(g_snap.port1_copy);
    free(g_snap.port2_copy);
    memset(&g_snap, 0, sizeof(g_snap));
}

bool
x48_core_snapshot_save(void)
{
    x48_snapshot_free();

    size_t ram_sz = (size_t)(opt_gx ? RAM_SIZE_GX : RAM_SIZE_SX);
    if (!saturn.ram || ram_sz == 0)
        return false;

    g_snap.ram_copy = (unsigned char *)malloc(ram_sz);
    if (!g_snap.ram_copy)
        return false;
    memcpy(g_snap.ram_copy, saturn.ram, ram_sz);
    g_snap.ram_bytes = ram_sz;

    if (saturn.port1 && port1_size > 0 && port1_is_ram) {
        g_snap.port1_copy = (unsigned char *)malloc((size_t)port1_size);
        if (g_snap.port1_copy) {
            memcpy(g_snap.port1_copy, saturn.port1, (size_t)port1_size);
            g_snap.port1_bytes = (size_t)port1_size;
        }
    }
    if (saturn.port2 && port2_size > 0 && port2_is_ram) {
        g_snap.port2_copy = (unsigned char *)malloc((size_t)port2_size);
        if (g_snap.port2_copy) {
            memcpy(g_snap.port2_copy, saturn.port2, (size_t)port2_size);
            g_snap.port2_bytes = (size_t)port2_size;
        }
    }

    g_snap.saturn_copy = saturn;
    g_snap.display_copy = display;
    g_snap.valid = true;
    return true;
}

void
x48_core_snapshot_restore(void)
{
    if (!g_snap.valid)
        return;

    unsigned char *live_rom   = saturn.rom;
    unsigned char *live_ram   = saturn.ram;
    unsigned char *live_port1 = saturn.port1;
    unsigned char *live_port2 = saturn.port2;

    saturn = g_snap.saturn_copy;
    saturn.rom   = live_rom;
    saturn.ram   = live_ram;
    saturn.port1 = live_port1;
    saturn.port2 = live_port2;

    size_t ram_sz = (size_t)(opt_gx ? RAM_SIZE_GX : RAM_SIZE_SX);
    if (saturn.ram && g_snap.ram_copy && g_snap.ram_bytes == ram_sz)
        memcpy(saturn.ram, g_snap.ram_copy, ram_sz);
    if (saturn.port1 && g_snap.port1_copy && g_snap.port1_bytes == (size_t)port1_size)
        memcpy(saturn.port1, g_snap.port1_copy, g_snap.port1_bytes);
    if (saturn.port2 && g_snap.port2_copy && g_snap.port2_bytes == (size_t)port2_size)
        memcpy(saturn.port2, g_snap.port2_copy, g_snap.port2_bytes);

    display = g_snap.display_copy;
    x48_snapshot_free();

    /* Resync HP 48 real-time clock (T2 8192 Hz down-counter) to live PC clock */
    t1_t2_ticks ticks = get_t1_t2();
    if (saturn.t2_ctrl & 0x01)
        saturn.timer2 = ticks.t2_ticks;
    saturn.timer1 = set_t1 - ticks.t1_ticks;

    x48_core_release_all_keys();
    x48_pll_reset();
    redraw_display();
}

bool
x48_core_is_idle(void)
{
    return x48_core_in_shutdown != 0;
}

uint32_t
x48_core_get_kbd_scans(void)
{
    return x48_kbd_scan_count;
}

bool
x48_core_is_kbd_ready(void)
{
    if (!x48_core_in_shutdown || !saturn.kbd_ien || !saturn.ram)
        return false;
    if ((x48_core_get_annunciators() & X48_ANN_BUSY) != 0)
        return false;
    long ks_off = opt_gx ? 0x065C : 0x04DD;
    long kb_off = opt_gx ? 0x0669 : 0x04EA;
    for (int i = 0; i < 13; i++) {
        if (saturn.ram[ks_off + i] != 0)
            return false;
    }
    if ((saturn.ram[kb_off] & 0x0f) != (saturn.ram[kb_off + 1] & 0x0f))
        return false;
    return true;
}

uint8_t
x48_core_get_kbd_tail(void)
{
    if (!saturn.ram)
        return 0;
    long kb_off = opt_gx ? 0x0669 : 0x04EA;
    return (uint8_t)(saturn.ram[kb_off + 1] & 0x0f);
}
