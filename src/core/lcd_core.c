/*
 *  XWay48 — Native Wayland HP 48SX/48GX Saturn Calculator Emulator
 *  Copyright (C) 1994  Eddie C. Dost  (ecd@dressler.de)
 *  Copyright (C) 2026  Sergio Melas   (sergiomelas@gmail.com)
 *
 *  Zone 1: Pure Display-Agnostic HP 48 LCD Framebuffer & Annunciator Decoder
 *  Extracted from legacy src/lcd.c — zero X11, GTK, Cairo, or Wayland headers.
 *
 *  This program is free software; you can redistribute it and/or modify
 *  it under the terms of the GNU General Public License as published by
 *  the Free Software Foundation; either version 2 of the License, or
 *  (at your option) any later version.
 */

#include "global.h"

#include <string.h>

#include "hp48.h"
#include "hp48_emu.h"
#include "device.h"
#include "x48_frontend.h"

display_t display;

static x48_lcd_state_t lcd_state;
static int last_annunc_state = -1;

static uint8_t
normalize_annunciators(int raw_annunc)
{
    uint8_t mask = 0;

    if ((raw_annunc & ANN_LEFT) == ANN_LEFT)       mask |= X48_ANN_LEFT;
    if ((raw_annunc & ANN_RIGHT) == ANN_RIGHT)     mask |= X48_ANN_RIGHT;
    if ((raw_annunc & ANN_ALPHA) == ANN_ALPHA)     mask |= X48_ANN_ALPHA;
    if ((raw_annunc & ANN_BATTERY) == ANN_BATTERY) mask |= X48_ANN_BATTERY;
    if ((raw_annunc & ANN_BUSY) == ANN_BUSY)       mask |= X48_ANN_BUSY;
    if ((raw_annunc & ANN_IO) == ANN_IO)           mask |= X48_ANN_IO;

    return mask;
}

static inline void
write_nibble_pixels(int row, int col_nibble, int val, int bit_offset)
{
    if (row < 0 || row >= X48_LCD_HEIGHT)
        return;

    int base_x = (col_nibble * 4) - bit_offset;
    for (int bit = 0; bit < 4; bit++) {
        int px = base_x + bit;
        if (px >= 0 && px < X48_LCD_WIDTH) {
            uint8_t on = (uint8_t)((val >> bit) & 0x01);
            if (lcd_state.pixels[row][px] != on) {
                lcd_state.pixels[row][px] = on;
                lcd_state.dirty = true;
            }
        }
    }
}

static void
decode_row(long addr, int row, int bit_offset)
{
    int line_length = NIBBLES_PER_ROW;
    if (bit_offset > 3 && row <= display.lines)
        line_length += 2;

    for (int i = 0; i < line_length; i++) {
        int v = read_nibble(addr + i);
        write_nibble_pixels(row, i, v, bit_offset);
    }
}

void
init_display(void)
{
    display.on = (int)(saturn.disp_io & 0x8) >> 3;

    display.disp_start = (saturn.disp_addr & 0xffffe);
    display.offset = (saturn.disp_io & 0x7);

    display.lines = (saturn.line_count & 0x3f);
    if (display.lines == 0)
        display.lines = 63;

    if (display.offset > 3)
        display.nibs_per_line = (NIBBLES_PER_ROW + saturn.line_offset + 2) & 0xfff;
    else
        display.nibs_per_line = (NIBBLES_PER_ROW + saturn.line_offset) & 0xfff;

    display.disp_end = display.disp_start +
                       (display.nibs_per_line * (display.lines + 1));

    display.menu_start = saturn.menu_addr;
    display.menu_end = saturn.menu_addr + 0x110;

    display.contrast = saturn.contrast_ctrl;
    display.contrast |= ((saturn.disp_test & 0x1) << 4);

    display.annunc = saturn.annunc;

    memset(&lcd_state, 0, sizeof(lcd_state));
    lcd_state.display_on = (display.on != 0);
    lcd_state.contrast = (uint8_t)(display.contrast & 0x1f);
    lcd_state.annunciators = normalize_annunciators(display.annunc);
    lcd_state.dirty = true;
    last_annunc_state = -1;
}

void
update_display(void)
{
    bool on = (display.on != 0);
    if (lcd_state.display_on != on) {
        lcd_state.display_on = on;
        lcd_state.dirty = true;
    }

    if (display.on) {
        long addr = display.disp_start;
        int i;
        for (i = 0; i <= display.lines && i < X48_LCD_HEIGHT; i++) {
            decode_row(addr, i, display.offset);
            addr += display.nibs_per_line;
        }
        if (i < X48_LCD_HEIGHT) {
            addr = display.menu_start;
            for (; i < X48_LCD_HEIGHT; i++) {
                decode_row(addr, i, 0);
                addr += NIBBLES_PER_ROW;
            }
        }
    } else {
        memset(lcd_state.pixels, 0, sizeof(lcd_state.pixels));
        lcd_state.dirty = true;
    }
}

void
redraw_display(void)
{
    memset(lcd_state.pixels, 0, sizeof(lcd_state.pixels));
    lcd_state.dirty = true;
    update_display();
    lcd_core_present_if_dirty();
}

void
disp_draw_nibble(word_20 addr, word_4 val)
{
    long offset = (addr - display.disp_start);
    if (offset < 0)
        return;

    if (display.nibs_per_line != 0) {
        int x = (int)(offset % display.nibs_per_line);
        int y = (int)(offset / display.nibs_per_line);
        if (x < 0 || x > 35 || y < 0 || y >= X48_LCD_HEIGHT)
            return;
        write_nibble_pixels(y, x, val & 0x0f, display.offset);
    } else {
        int x = (int)offset;
        if (x < 0 || x > 35)
            return;
        for (int y = 0; y < display.lines && y < X48_LCD_HEIGHT; y++) {
            write_nibble_pixels(y, x, val & 0x0f, display.offset);
        }
    }
}

void
menu_draw_nibble(word_20 addr, word_4 val)
{
    long offset = (addr - display.menu_start);
    if (offset < 0)
        return;

    int x = (int)(offset % NIBBLES_PER_ROW);
    int y = display.lines + (int)(offset / NIBBLES_PER_ROW) + 1;
    if (y >= 0 && y < X48_LCD_HEIGHT) {
        write_nibble_pixels(y, x, val & 0x0f, 0);
    }
}

void
draw_annunc(void)
{
    int val = display.annunc;
    if (val == last_annunc_state)
        return;
    last_annunc_state = val;
    lcd_state.annunciators = normalize_annunciators(val);
    lcd_state.dirty = true;
}

void
redraw_annunc(void)
{
    last_annunc_state = -1;
    draw_annunc();
}

void
init_annunc(void)
{
    last_annunc_state = -1;
}

void
lcd_core_set_contrast(int contrast)
{
    uint8_t c = (uint8_t)(contrast & 0x1f);
    if (lcd_state.contrast != c) {
        lcd_state.contrast = c;
        lcd_state.dirty = true;
    }
}

void
lcd_core_present_if_dirty(void)
{
    if (lcd_state.dirty) {
        x48_fe_present_lcd(&lcd_state);
        lcd_state.dirty = false;
    }
}

uint8_t
x48_core_get_annunciators(void)
{
    return normalize_annunciators(saturn.annunc);
}
