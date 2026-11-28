/*
 *  XWay48 — Native Wayland HP 48SX/48GX Saturn Calculator Emulator
 *  Copyright (C) 2026 Sergio Melas <sergiomelas@gmail.com>
 *
 *  Zone 3: Native Wayland GTK3 + Cairo Frontend
 *  M2 (v0.0.1): Full Interactive 49-Button HP 48SX & HP 48GX Faceplate,
 *               Crisp HiDPI / Fractional Scaling & Aspect-Preserving Resize.
 *
 *  This program is free software; you can redistribute it and/or modify
 *  it under the terms of the GNU General Public License as published by
 *  the Free Software Foundation; either version 2 of the License, or
 *  (at your option) any later version.
 */

#include "x48_frontend.h"
#include "faceplate_layout.h"

#include <cairo.h>
#include <gdk/gdkkeysyms.h>
#include <gtk/gtk.h>
#include <math.h>
#include <pango/pangocairo.h>
#include <stdio.h>
#include <string.h>

#include "bitmaps/ann_alpha.h"
#include "bitmaps/ann_battery.h"
#include "bitmaps/ann_busy.h"
#include "bitmaps/ann_io.h"
#include "bitmaps/ann_left.h"
#include "bitmaps/ann_right.h"

/* Canonical logical faceplate coordinate space (1:2 physical HP 48 proportions) */
#define FP_LOGICAL_W   334.0
#define FP_LOGICAL_H   672.0
#define FP_KEYPAD_X     24.0
#define FP_KEYPAD_Y    224.0

/* Button indices matching src/core/core_input.c hp48_button_codes[49] */
enum {
    BTN_A = 0, BTN_B, BTN_C, BTN_D, BTN_E, BTN_F,
    BTN_MTH, BTN_PRG, BTN_CST, BTN_VAR, BTN_UP, BTN_NXT,
    BTN_QUOTE, BTN_STO, BTN_EVAL, BTN_LEFT, BTN_DOWN, BTN_RIGHT,
    BTN_SIN, BTN_COS, BTN_TAN, BTN_SQRT, BTN_POWER, BTN_INV,
    BTN_ENTER, BTN_NEG, BTN_EEX, BTN_DEL, BTN_BS,
    BTN_ALPHA, BTN_7, BTN_8, BTN_9, BTN_DIV,
    BTN_SHL, BTN_4, BTN_5, BTN_6, BTN_MUL,
    BTN_SHR, BTN_1, BTN_2, BTN_3, BTN_MINUS,
    BTN_ON, BTN_0, BTN_PERIOD, BTN_SPC, BTN_PLUS
};

typedef struct {
    uint8_t          mask_bit;
    int              width;
    int              height;
    cairo_surface_t *surface;
} ann_glyph_t;

static GtkWidget       *main_window = NULL;
static GtkWidget       *drawing_area = NULL;
static cairo_surface_t *lcd_surface = NULL;
static x48_lcd_state_t  current_lcd;
static x48_model_t      current_model = X48_MODEL_SX;
static ann_glyph_t      ann_glyphs[6];
static bool             pressed_buttons[X48_NUM_BUTTONS];
static int              mouse_active_btn = -1;
static bool             event_occurred = false;

/* Cached viewport transform for exact mouse hit-testing at any size / HiDPI */
static double           view_scale = 1.0;
static double           view_off_x = 0.0;
static double           view_off_y = 0.0;
static guint            aspect_snap_tid = 0;

static void
draw_rounded_rect(cairo_t *cr, double x, double y, double w, double h, double r)
{
    const double pi = 3.14159265358979323846;
    cairo_new_sub_path(cr);
    cairo_arc(cr, x + w - r, y + r, r, -pi / 2.0, 0.0);
    cairo_arc(cr, x + w - r, y + h - r, r, 0.0, pi / 2.0);
    cairo_arc(cr, x + r, y + h - r, r, pi / 2.0, pi);
    cairo_arc(cr, x + r, y + r, r, pi, 3.0 * pi / 2.0);
    cairo_close_path(cr);
}

static void
draw_centered_text(cairo_t *cr, const char *text, double cx, double cy,
                   double font_size, bool bold)
{
    if (!text || !text[0])
        return;

    PangoLayout *layout = pango_cairo_create_layout(cr);
    PangoFontDescription *desc = pango_font_description_new();
    pango_font_description_set_family(desc, "Sans");
    pango_font_description_set_weight(desc, bold ? PANGO_WEIGHT_BOLD : PANGO_WEIGHT_NORMAL);
    pango_font_description_set_absolute_size(desc, font_size * PANGO_SCALE);
    pango_layout_set_font_description(layout, desc);
    pango_layout_set_text(layout, text, -1);

    PangoRectangle ink, logical;
    pango_layout_get_pixel_extents(layout, &ink, &logical);
    double tx = cx - (ink.x + ink.width * 0.5);
    double ty = cy - (ink.y + ink.height * 0.5);

    cairo_move_to(cr, tx, ty);
    pango_cairo_show_layout(cr, layout);

    pango_font_description_free(desc);
    g_object_unref(layout);
}

static cairo_surface_t *
create_xbm_alpha_surface(const unsigned char *bits, int w, int h)
{
    cairo_surface_t *surf = cairo_image_surface_create(CAIRO_FORMAT_A8, w, h);
    unsigned char *dst = cairo_image_surface_get_data(surf);
    int stride = cairo_image_surface_get_stride(surf);
    int row_bytes = (w + 7) / 8;

    cairo_surface_flush(surf);
    for (int y = 0; y < h; y++) {
        for (int x = 0; x < w; x++) {
            unsigned char byte = bits[y * row_bytes + (x / 8)];
            dst[y * stride + x] = (byte & (1u << (x & 7))) ? 0xff : 0x00;
        }
    }
    cairo_surface_mark_dirty(surf);
    return surf;
}

static void
update_lcd_surface_from_state(const x48_lcd_state_t *lcd)
{
    if (!lcd_surface)
        return;

    /* Classic HP 48 sage/olive LCD palette modulated by hardware contrast (0..31) */
    const double bg_r = 158.0, bg_g = 171.0, bg_b = 132.0;
    const double fg_r = 18.0,  fg_g = 26.0,  fg_b = 16.0;

    double c_norm = 0.35 + 0.65 * ((double)(lcd->contrast & 0x1f) / 31.0);
    if (c_norm > 1.0)
        c_norm = 1.0;

    uint8_t on_r = (uint8_t)(bg_r + (fg_r - bg_r) * c_norm);
    uint8_t on_g = (uint8_t)(bg_g + (fg_g - bg_g) * c_norm);
    uint8_t on_b = (uint8_t)(bg_b + (fg_b - bg_b) * c_norm);

    uint32_t bg_px = ((uint32_t)bg_r << 16) | ((uint32_t)bg_g << 8) | (uint32_t)bg_b;
    uint32_t on_px = ((uint32_t)on_r << 16) | ((uint32_t)on_g << 8) | (uint32_t)on_b;

    unsigned char *data = cairo_image_surface_get_data(lcd_surface);
    int stride = cairo_image_surface_get_stride(lcd_surface);

    cairo_surface_flush(lcd_surface);
    for (int y = 0; y < X48_LCD_HEIGHT; y++) {
        uint32_t *row = (uint32_t *)(data + y * stride);
        for (int x = 0; x < X48_LCD_WIDTH; x++) {
            row[x] = (lcd->display_on && lcd->pixels[y][x]) ? on_px : bg_px;
        }
    }
    cairo_surface_mark_dirty(lcd_surface);
}

static void
draw_faceplate_header(cairo_t *cr)
{
    bool is_gx = (current_model == X48_MODEL_GX);

    /* Classic circular HP logo badge (top-left) */
    cairo_set_source_rgb(cr, 0.25, 0.45, 0.72);
    cairo_arc(cr, 32.0, 26.0, 12.0, 0.0, 6.28318530718);
    cairo_fill(cr);
    cairo_set_source_rgb(cr, 0.94, 0.96, 0.98);
    draw_centered_text(cr, "hp", 32.0, 26.5, 13.0, true);

    /* HEWLETT PACKARD subtle wordmark */
    cairo_set_source_rgb(cr, 0.74, 0.76, 0.78);
    cairo_select_font_face(cr, "Sans", CAIRO_FONT_SLANT_NORMAL, CAIRO_FONT_WEIGHT_BOLD);
    cairo_set_font_size(cr, 8.2);
    cairo_move_to(cr, 50.0, 23.0);
    cairo_show_text(cr, "HEWLETT");
    cairo_move_to(cr, 50.0, 33.0);
    cairo_show_text(cr, "PACKARD");

    /* Model badge (top-right): 48SX (warm gold/tan) vs 48GX (silver/teal) */
    if (is_gx) {
        cairo_set_source_rgb(cr, 0.80, 0.84, 0.88);
        draw_centered_text(cr, "48GX", 290.0, 22.0, 14.5, true);
        cairo_set_source_rgb(cr, 0.24, 0.74, 0.62);
        draw_centered_text(cr, "128K RAM", 290.0, 35.0, 7.2, true);
    } else {
        cairo_set_source_rgb(cr, 0.86, 0.70, 0.44);
        draw_centered_text(cr, "48SX", 290.0, 23.0, 14.5, true);
        cairo_set_source_rgb(cr, 0.44, 0.68, 0.84);
        draw_centered_text(cr, "SCIENTIFIC", 290.0, 35.0, 6.8, true);
    }
}

static void
draw_lcd_panel(cairo_t *cr)
{
    const double bezel_x = 18.0;
    const double bezel_y = 46.0;
    const double bezel_w = 298.0;
    const double bezel_h = 162.0;

    /* Outer sloped bezel */
    draw_rounded_rect(cr, bezel_x, bezel_y, bezel_w, bezel_h, 8.0);
    cairo_set_source_rgb(cr, 0.11, 0.12, 0.13);
    cairo_fill(cr);

    /* Metallic accent hairline */
    draw_rounded_rect(cr, bezel_x + 2.0, bezel_y + 2.0, bezel_w - 4.0, bezel_h - 4.0, 6.0);
    if (current_model == X48_MODEL_GX)
        cairo_set_source_rgb(cr, 0.34, 0.56, 0.52);
    else
        cairo_set_source_rgb(cr, 0.52, 0.44, 0.34);
    cairo_set_line_width(cr, 1.2);
    cairo_stroke(cr);

    /* Olive-sage LCD glass */
    const double glass_x = bezel_x + 7.0;
    const double glass_y = bezel_y + 7.0;
    const double glass_w = bezel_w - 14.0;
    const double glass_h = bezel_h - 14.0;
    cairo_set_source_rgb(cr, 158.0 / 255.0, 171.0 / 255.0, 132.0 / 255.0);
    cairo_rectangle(cr, glass_x, glass_y, glass_w, glass_h);
    cairo_fill(cr);

    /* 6 top annunciators */
    if (current_lcd.display_on) {
        double c_norm = 0.35 + 0.65 * ((double)(current_lcd.contrast & 0x1f) / 31.0);
        cairo_set_source_rgba(cr, 0.08, 0.11, 0.07, c_norm);
        double ann_step = glass_w / 6.0;
        for (int i = 0; i < 6; i++) {
            if ((current_lcd.annunciators & ann_glyphs[i].mask_bit) && ann_glyphs[i].surface) {
                double ax = glass_x + i * ann_step + (ann_step - ann_glyphs[i].width) * 0.5;
                double ay = glass_y + 3.0;
                cairo_save(cr);
                cairo_translate(cr, ax, ay);
                cairo_mask_surface(cr, ann_glyphs[i].surface, 0.0, 0.0);
                cairo_restore(cr);
            }
        }
    }

    /* 131x64 LCD pixels (2.06x logical scale, CAIRO_FILTER_NEAREST for crisp pixels) */
    if (lcd_surface) {
        const double lcd_sx = (glass_w - 10.0) / (double)X48_LCD_WIDTH;
        const double lcd_sy = (glass_h - 22.0) / (double)X48_LCD_HEIGHT;
        double s = fmin(lcd_sx, lcd_sy);
        double lx = glass_x + (glass_w - X48_LCD_WIDTH * s) * 0.5;
        double ly = glass_y + 18.0 + ((glass_h - 20.0) - X48_LCD_HEIGHT * s) * 0.5;

        cairo_save(cr);
        cairo_translate(cr, lx, ly);
        cairo_scale(cr, s, s);
        cairo_set_source_surface(cr, lcd_surface, 0.0, 0.0);
        cairo_pattern_set_filter(cairo_get_source(cr), CAIRO_FILTER_NEAREST);
        cairo_paint(cr);
        cairo_restore(cr);
    }
}

static void
draw_single_button(cairo_t *cr, int idx, const x48_button_desc_t *b)
{
    bool is_gx = (current_model == X48_MODEL_GX);
    bool pressed = pressed_buttons[idx];

    double bx = FP_KEYPAD_X + (double)b->x;
    double by = FP_KEYPAD_Y + (double)b->y;
    double bw = (double)b->w;
    double bh = (double)b->h;

    /* Shift colors: SX = Orange / Sky Blue; GX = Violet / Teal Green */
    double ls_r = is_gx ? 0.67 : 0.90;
    double ls_g = is_gx ? 0.47 : 0.52;
    double ls_b = is_gx ? 0.84 : 0.22;

    double rs_r = is_gx ? 0.24 : 0.36;
    double rs_g = is_gx ? 0.78 : 0.68;
    double rs_b = is_gx ? 0.66 : 0.88;

    /* Left-shift & Right-shift labels printed above the button */
    double label_y = by - 7.5;
    if (b->left && b->right) {
        cairo_set_source_rgb(cr, ls_r, ls_g, ls_b);
        draw_centered_text(cr, b->left, bx + bw * 0.16, label_y, 5.8, true);
        cairo_set_source_rgb(cr, rs_r, rs_g, rs_b);
        draw_centered_text(cr, b->right, bx + bw * 0.86, label_y, 5.8, true);
    } else if (b->left) {
        if (b->boxed_left) {
            draw_rounded_rect(cr, bx + 1.0, by - 13.0, bw - 2.0, 10.0, 2.0);
            cairo_set_source_rgb(cr, ls_r, ls_g, ls_b);
            cairo_set_line_width(cr, 0.8);
            cairo_stroke(cr);
        }
        cairo_set_source_rgb(cr, ls_r, ls_g, ls_b);
        draw_centered_text(cr, b->left, bx + bw * 0.5, label_y, 6.9, true);
    } else if (b->right) {
        cairo_set_source_rgb(cr, rs_r, rs_g, rs_b);
        draw_centered_text(cr, b->right, bx + bw * 0.5, label_y, 6.9, true);
    }

    /* Key well recess */
    draw_rounded_rect(cr, bx - 1.5, by - 1.5, bw + 3.0, bh + 3.0, 4.5);
    cairo_set_source_rgb(cr, 0.08, 0.09, 0.10);
    cairo_fill(cr);

    /* Keycap body (shifts +1.5px down when pressed) */
    double dy = pressed ? 1.5 : 0.0;
    double cap_r, cap_g, cap_b;
    if (b->style == KEY_STYLE_LSHIFT) {
        cap_r = ls_r * (pressed ? 0.78 : 0.92);
        cap_g = ls_g * (pressed ? 0.78 : 0.92);
        cap_b = ls_b * (pressed ? 0.78 : 0.92);
    } else if (b->style == KEY_STYLE_RSHIFT) {
        cap_r = rs_r * (pressed ? 0.78 : 0.92);
        cap_g = rs_g * (pressed ? 0.78 : 0.92);
        cap_b = rs_b * (pressed ? 0.78 : 0.92);
    } else if (b->style == KEY_STYLE_MENU) {
        cap_r = pressed ? 0.14 : 0.20;
        cap_g = pressed ? 0.15 : 0.21;
        cap_b = pressed ? 0.16 : 0.23;
    } else {
        cap_r = pressed ? 0.15 : 0.22;
        cap_g = pressed ? 0.16 : 0.23;
        cap_b = pressed ? 0.18 : 0.25;
    }

    draw_rounded_rect(cr, bx, by + dy, bw, bh - dy * 0.5, 3.8);
    cairo_set_source_rgb(cr, cap_r, cap_g, cap_b);
    cairo_fill(cr);

    /* Subtle top bevel highlight when unpressed */
    if (!pressed) {
        cairo_set_source_rgba(cr, 1.0, 1.0, 1.0, 0.14);
        cairo_set_line_width(cr, 1.0);
        cairo_move_to(cr, bx + 4.0, by + 1.0);
        cairo_line_to(cr, bx + bw - 4.0, by + 1.0);
        cairo_stroke(cr);
    }

    /* Menu softkey top white bar */
    if (b->style == KEY_STYLE_MENU) {
        cairo_set_source_rgb(cr, 0.88, 0.90, 0.92);
        cairo_rectangle(cr, bx + 8.0, by + dy + 6.0, bw - 16.0, 3.0);
        cairo_fill(cr);
    }

    /* Primary keycap label */
    if (b->label && b->label[0]) {
        if (b->style == KEY_STYLE_LSHIFT || b->style == KEY_STYLE_RSHIFT)
            cairo_set_source_rgb(cr, 0.08, 0.09, 0.10);
        else
            cairo_set_source_rgb(cr, 0.94, 0.95, 0.96);

        double fsize = 9.0;
        if (b->style == KEY_STYLE_DIGIT) fsize = 12.5;
        else if (b->style == KEY_STYLE_ENTER) fsize = 10.5;
        else if (b->style == KEY_STYLE_LSHIFT || b->style == KEY_STYLE_RSHIFT) fsize = 13.0;

        draw_centered_text(cr, b->label, bx + bw * 0.5, by + dy + bh * 0.5, fsize, true);
    }

    /* White Alpha letter on lower-right corner outside the key */
    if (b->alpha) {
        cairo_set_source_rgb(cr, 0.86, 0.88, 0.90);
        draw_centered_text(cr, b->alpha, bx + bw + 5.5, by + bh - 2.0, 7.8, true);
    }

    /* Sub-label below ON key (ATTN / CANCEL) */
    if (b->sub) {
        cairo_set_source_rgb(cr, 0.78, 0.80, 0.82);
        draw_centered_text(cr, b->sub, bx + bw * 0.5, by + bh + 9.0, 6.8, true);
    }
}

static gboolean
on_draw(GtkWidget *widget, cairo_t *cr, gpointer user_data)
{
    (void)user_data;
    int alloc_w = gtk_widget_get_allocated_width(widget);
    int alloc_h = gtk_widget_get_allocated_height(widget);

    /* Chassis background flush to window edges (no ugly matte bars) */
    cairo_set_source_rgb(cr, 0.18, 0.19, 0.21);
    cairo_paint(cr);

    double avail_w = (double)alloc_w;
    double avail_h = (double)alloc_h;
    if (avail_w < 100.0) avail_w = 100.0;
    if (avail_h < 200.0) avail_h = 200.0;

    view_scale = fmin(avail_w / FP_LOGICAL_W, avail_h / FP_LOGICAL_H);
    view_off_x = ((double)alloc_w - FP_LOGICAL_W * view_scale) * 0.5;
    view_off_y = ((double)alloc_h - FP_LOGICAL_H * view_scale) * 0.5;

    cairo_save(cr);
    cairo_translate(cr, view_off_x, view_off_y);
    cairo_scale(cr, view_scale, view_scale);

    /* Main HP 48 calculator chassis */
    cairo_rectangle(cr, 0.0, 0.0, FP_LOGICAL_W, FP_LOGICAL_H);
    cairo_set_source_rgb(cr, 0.18, 0.19, 0.21);
    cairo_fill(cr);

    draw_faceplate_header(cr);
    draw_lcd_panel(cr);

    /* Subtle divider line between menu/scientific section and keypad */
    cairo_set_source_rgba(cr, 1.0, 1.0, 1.0, 0.08);
    cairo_set_line_width(cr, 1.0);
    cairo_move_to(cr, 18.0, FP_KEYPAD_Y + 236.0);
    cairo_line_to(cr, FP_LOGICAL_W - 18.0, FP_KEYPAD_Y + 236.0);
    cairo_stroke(cr);

    const x48_button_desc_t *layout =
        (current_model == X48_MODEL_GX) ? hp48_buttons_gx : hp48_buttons_sx;

    for (int i = 0; i < X48_NUM_BUTTONS; i++) {
        draw_single_button(cr, i, &layout[i]);
    }

    cairo_restore(cr);
    return FALSE;
}

static int
hit_test_button(double widget_x, double widget_y)
{
    if (view_scale <= 0.0)
        return -1;

    double lx = (widget_x - view_off_x) / view_scale - FP_KEYPAD_X;
    double ly = (widget_y - view_off_y) / view_scale - FP_KEYPAD_Y;

    const x48_button_desc_t *layout =
        (current_model == X48_MODEL_GX) ? hp48_buttons_gx : hp48_buttons_sx;

    for (int i = 0; i < X48_NUM_BUTTONS; i++) {
        const x48_button_desc_t *b = &layout[i];
        if (lx >= (double)b->x - 2.0 && lx <= (double)(b->x + b->w) + 2.0 &&
            ly >= (double)b->y - 2.0 && ly <= (double)(b->y + b->h) + 2.0) {
            return i;
        }
    }
    return -1;
}

static gboolean
on_button_press(GtkWidget *widget, GdkEventButton *event, gpointer user_data)
{
    (void)user_data;
    if (event->button != 1)
        return FALSE;

    gtk_widget_grab_focus(widget);
    int btn = hit_test_button(event->x, event->y);
    if (btn >= 0) {
        mouse_active_btn = btn;
        pressed_buttons[btn] = true;
        x48_core_key_event(btn, true);
        event_occurred = true;
        gtk_widget_queue_draw(widget);
        return TRUE;
    }
    return FALSE;
}

static gboolean
on_button_release(GtkWidget *widget, GdkEventButton *event, gpointer user_data)
{
    (void)user_data;
    if (event->button != 1)
        return FALSE;

    if (mouse_active_btn >= 0) {
        int btn = mouse_active_btn;
        mouse_active_btn = -1;
        pressed_buttons[btn] = false;
        x48_core_key_event(btn, false);
        event_occurred = true;
        gtk_widget_queue_draw(widget);
        return TRUE;
    }
    return FALSE;
}

static int
map_gdk_key_to_hp48(guint keyval)
{
    switch (keyval) {
        case GDK_KEY_0: case GDK_KEY_KP_0: return BTN_0;
        case GDK_KEY_1: case GDK_KEY_KP_1: return BTN_1;
        case GDK_KEY_2: case GDK_KEY_KP_2: return BTN_2;
        case GDK_KEY_3: case GDK_KEY_KP_3: return BTN_3;
        case GDK_KEY_4: case GDK_KEY_KP_4: return BTN_4;
        case GDK_KEY_5: case GDK_KEY_KP_5: return BTN_5;
        case GDK_KEY_6: case GDK_KEY_KP_6: return BTN_6;
        case GDK_KEY_7: case GDK_KEY_KP_7: return BTN_7;
        case GDK_KEY_8: case GDK_KEY_KP_8: return BTN_8;
        case GDK_KEY_9: case GDK_KEY_KP_9: return BTN_9;

        case GDK_KEY_period:   case GDK_KEY_KP_Decimal:  return BTN_PERIOD;
        case GDK_KEY_plus:     case GDK_KEY_KP_Add:      return BTN_PLUS;
        case GDK_KEY_minus:    case GDK_KEY_KP_Subtract: return BTN_MINUS;
        case GDK_KEY_asterisk: case GDK_KEY_KP_Multiply: return BTN_MUL;
        case GDK_KEY_slash:    case GDK_KEY_KP_Divide:   return BTN_DIV;

        case GDK_KEY_Return: case GDK_KEY_KP_Enter:      return BTN_ENTER;
        case GDK_KEY_BackSpace:                          return BTN_BS;
        case GDK_KEY_Delete:                             return BTN_DEL;
        case GDK_KEY_Escape:                             return BTN_ON;
        case GDK_KEY_space:                              return BTN_SPC;
        case GDK_KEY_apostrophe: case GDK_KEY_grave:     return BTN_QUOTE;

        case GDK_KEY_Up:    return BTN_UP;
        case GDK_KEY_Down:  return BTN_DOWN;
        case GDK_KEY_Left:  return BTN_LEFT;
        case GDK_KEY_Right: return BTN_RIGHT;

        case GDK_KEY_F1:  return BTN_A;
        case GDK_KEY_F2:  return BTN_B;
        case GDK_KEY_F3:  return BTN_C;
        case GDK_KEY_F4:  return BTN_D;
        case GDK_KEY_F5:  return BTN_E;
        case GDK_KEY_F6:  return BTN_F;
        case GDK_KEY_Tab: return BTN_NXT;

        /* Dedicated HP 48 modifiers (PC Shift stays a pure PC modifier for +, *, etc.) */
        case GDK_KEY_bracketleft:  case GDK_KEY_Control_L: return BTN_SHL;
        case GDK_KEY_bracketright: case GDK_KEY_Control_R: return BTN_SHR;
        case GDK_KEY_Alt_L:        case GDK_KEY_Alt_R:     return BTN_ALPHA;

        /* Alpha keys A..Z */
        case GDK_KEY_a: case GDK_KEY_A: return BTN_A;
        case GDK_KEY_b: case GDK_KEY_B: return BTN_B;
        case GDK_KEY_c: case GDK_KEY_C: return BTN_C;
        case GDK_KEY_d: case GDK_KEY_D: return BTN_D;
        case GDK_KEY_e: case GDK_KEY_E: return BTN_E;
        case GDK_KEY_f: case GDK_KEY_F: return BTN_F;
        case GDK_KEY_g: case GDK_KEY_G: return BTN_MTH;
        case GDK_KEY_h: case GDK_KEY_H: return BTN_PRG;
        case GDK_KEY_i: case GDK_KEY_I: return BTN_CST;
        case GDK_KEY_j: case GDK_KEY_J: return BTN_VAR;
        case GDK_KEY_k: case GDK_KEY_K: return BTN_UP;
        case GDK_KEY_l: case GDK_KEY_L: return BTN_NXT;
        case GDK_KEY_m: case GDK_KEY_M: return BTN_QUOTE;
        case GDK_KEY_n: case GDK_KEY_N: return BTN_STO;
        case GDK_KEY_o: case GDK_KEY_O: return BTN_EVAL;
        case GDK_KEY_p: case GDK_KEY_P: return BTN_LEFT;
        case GDK_KEY_q: case GDK_KEY_Q: return BTN_DOWN;
        case GDK_KEY_r: case GDK_KEY_R: return BTN_RIGHT;
        case GDK_KEY_s: case GDK_KEY_S: return BTN_SIN;
        case GDK_KEY_t: case GDK_KEY_T: return BTN_COS;
        case GDK_KEY_u: case GDK_KEY_U: return BTN_TAN;
        case GDK_KEY_v: case GDK_KEY_V: return BTN_SQRT;
        case GDK_KEY_w: case GDK_KEY_W: return BTN_POWER;
        case GDK_KEY_x: case GDK_KEY_X: return BTN_INV;
        case GDK_KEY_y: case GDK_KEY_Y: return BTN_NEG;
        case GDK_KEY_z: case GDK_KEY_Z: return BTN_EEX;
        default:
            return -1;
    }
}

static gboolean
on_key_event(GtkWidget *widget, GdkEventKey *event, gpointer user_data)
{
    (void)widget;
    bool pressed = GPOINTER_TO_INT(user_data) != 0;

    /* Ctrl+Shift+Q clean quit shortcut */
    if (pressed && (event->state & GDK_CONTROL_MASK) && (event->state & GDK_SHIFT_MASK) &&
        (event->keyval == GDK_KEY_q || event->keyval == GDK_KEY_Q)) {
        x48_core_request_quit();
        return TRUE;
    }

    int btn = map_gdk_key_to_hp48(event->keyval);
    if (btn >= 0) {
        pressed_buttons[btn] = pressed;
        x48_core_key_event(btn, pressed);
        event_occurred = true;
        if (drawing_area)
            gtk_widget_queue_draw(drawing_area);
        return TRUE;
    }
    return FALSE;
}

static gboolean
on_focus_out(GtkWidget *widget, GdkEventFocus *event, gpointer user_data)
{
    (void)widget;
    (void)event;
    (void)user_data;
    memset(pressed_buttons, 0, sizeof(pressed_buttons));
    mouse_active_btn = -1;
    x48_core_release_all_keys();
    if (drawing_area)
        gtk_widget_queue_draw(drawing_area);
    return FALSE;
}

static gboolean
aspect_snap_cb(gpointer user_data)
{
    (void)user_data;
    aspect_snap_tid = 0;

    if (!main_window || !drawing_area)
        return G_SOURCE_REMOVE;

    int dw = gtk_widget_get_allocated_width(drawing_area);
    int dh = gtk_widget_get_allocated_height(drawing_area);
    if (dw <= 0 || dh <= 0)
        return G_SOURCE_REMOVE;

    int target_dw = (int)lround((double)dh * (FP_LOGICAL_W / FP_LOGICAL_H));
    if (abs(dw - target_dw) > 2) {
        int ww = 0, wh = 0;
        gtk_window_get_size(GTK_WINDOW(main_window), &ww, &wh);
        int extra_w = ww - dw;
        int new_ww = target_dw + (extra_w > 0 ? extra_w : 0);
        if (new_ww >= 240) {
            gtk_window_resize(GTK_WINDOW(main_window), new_ww, wh);
        }
    }
    return G_SOURCE_REMOVE;
}

static gboolean
on_configure_event(GtkWidget *widget, GdkEventConfigure *event, gpointer user_data)
{
    (void)widget;
    (void)event;
    (void)user_data;

    if (aspect_snap_tid != 0) {
        g_source_remove(aspect_snap_tid);
        aspect_snap_tid = 0;
    }
    aspect_snap_tid = g_timeout_add(90, aspect_snap_cb, NULL);
    return FALSE;
}

static gboolean
on_delete_event(GtkWidget *widget, GdkEvent *event, gpointer user_data)
{
    (void)widget;
    (void)event;
    (void)user_data;
    x48_core_request_quit();
    return TRUE;
}

int
x48_fe_init(int argc, char **argv, x48_model_t model)
{
    g_set_prgname("xway48");
    g_set_application_name("XWay48");

    if (!gtk_init_check(&argc, &argv)) {
        fprintf(stderr, "xway48: unable to initialize GTK3 Wayland display\n");
        return -1;
    }

    current_model = model;
    memset(&current_lcd, 0, sizeof(current_lcd));
    memset(pressed_buttons, 0, sizeof(pressed_buttons));
    current_lcd.contrast = 12;

    lcd_surface = cairo_image_surface_create(CAIRO_FORMAT_RGB24,
                                             X48_LCD_WIDTH, X48_LCD_HEIGHT);

    ann_glyphs[0] = (ann_glyph_t){ X48_ANN_LEFT, ann_left_width, ann_left_height,
        create_xbm_alpha_surface(ann_left_bits, ann_left_width, ann_left_height) };
    ann_glyphs[1] = (ann_glyph_t){ X48_ANN_RIGHT, ann_right_width, ann_right_height,
        create_xbm_alpha_surface(ann_right_bits, ann_right_width, ann_right_height) };
    ann_glyphs[2] = (ann_glyph_t){ X48_ANN_ALPHA, ann_alpha_width, ann_alpha_height,
        create_xbm_alpha_surface(ann_alpha_bits, ann_alpha_width, ann_alpha_height) };
    ann_glyphs[3] = (ann_glyph_t){ X48_ANN_BATTERY, ann_battery_width, ann_battery_height,
        create_xbm_alpha_surface(ann_battery_bits, ann_battery_width, ann_battery_height) };
    ann_glyphs[4] = (ann_glyph_t){ X48_ANN_BUSY, ann_busy_width, ann_busy_height,
        create_xbm_alpha_surface(ann_busy_bits, ann_busy_width, ann_busy_height) };
    ann_glyphs[5] = (ann_glyph_t){ X48_ANN_IO, ann_io_width, ann_io_height,
        create_xbm_alpha_surface(ann_io_bits, ann_io_width, ann_io_height) };

    main_window = gtk_window_new(GTK_WINDOW_TOPLEVEL);
    gtk_window_set_default_size(GTK_WINDOW(main_window), 368, 740);

    GtkWidget *header = gtk_header_bar_new();
    gtk_header_bar_set_show_close_button(GTK_HEADER_BAR(header), TRUE);
    gtk_header_bar_set_title(GTK_HEADER_BAR(header),
                             model == X48_MODEL_GX ? "XWay48 — HP 48GX" : "XWay48 — HP 48SX");
    gtk_window_set_titlebar(GTK_WINDOW(main_window), header);

    drawing_area = gtk_drawing_area_new();
    gtk_widget_set_size_request(drawing_area, 240, 483);
    gtk_widget_set_can_focus(drawing_area, TRUE);
    gtk_widget_add_events(drawing_area,
                          GDK_KEY_PRESS_MASK | GDK_KEY_RELEASE_MASK |
                          GDK_BUTTON_PRESS_MASK | GDK_BUTTON_RELEASE_MASK);
    gtk_container_add(GTK_CONTAINER(main_window), drawing_area);

    GdkGeometry geom;
    memset(&geom, 0, sizeof(geom));
    geom.min_width = 240;
    geom.min_height = 483;
    geom.min_aspect = FP_LOGICAL_W / FP_LOGICAL_H;
    geom.max_aspect = FP_LOGICAL_W / FP_LOGICAL_H;
    gtk_window_set_geometry_hints(GTK_WINDOW(main_window), drawing_area, &geom,
                                  GDK_HINT_MIN_SIZE | GDK_HINT_ASPECT);

    g_signal_connect(drawing_area, "draw", G_CALLBACK(on_draw), NULL);
    g_signal_connect(drawing_area, "button-press-event", G_CALLBACK(on_button_press), NULL);
    g_signal_connect(drawing_area, "button-release-event", G_CALLBACK(on_button_release), NULL);
    g_signal_connect(main_window, "configure-event", G_CALLBACK(on_configure_event), NULL);
    g_signal_connect(main_window, "key-press-event",
                     G_CALLBACK(on_key_event), GINT_TO_POINTER(1));
    g_signal_connect(main_window, "key-release-event",
                     G_CALLBACK(on_key_event), GINT_TO_POINTER(0));
    g_signal_connect(main_window, "focus-out-event", G_CALLBACK(on_focus_out), NULL);
    g_signal_connect(main_window, "delete-event", G_CALLBACK(on_delete_event), NULL);

    gtk_widget_show_all(main_window);
    gtk_widget_grab_focus(drawing_area);

    while (gtk_events_pending())
        gtk_main_iteration_do(FALSE);

    return 0;
}

void
x48_fe_shutdown(void)
{
    if (aspect_snap_tid != 0) {
        g_source_remove(aspect_snap_tid);
        aspect_snap_tid = 0;
    }
    for (int i = 0; i < 6; i++) {
        if (ann_glyphs[i].surface) {
            cairo_surface_destroy(ann_glyphs[i].surface);
            ann_glyphs[i].surface = NULL;
        }
    }
    if (lcd_surface) {
        cairo_surface_destroy(lcd_surface);
        lcd_surface = NULL;
    }
    if (main_window) {
        gtk_widget_destroy(main_window);
        main_window = NULL;
        drawing_area = NULL;
    }
    while (gtk_events_pending())
        gtk_main_iteration_do(FALSE);
}

void
x48_fe_present_lcd(const x48_lcd_state_t *lcd)
{
    if (!lcd)
        return;
    current_lcd = *lcd;
    update_lcd_surface_from_state(&current_lcd);
    if (drawing_area) {
        gtk_widget_queue_draw(drawing_area);
    }
}

void
x48_fe_set_connections(const char *wire, const char *ir)
{
    if (main_window) {
        GtkWidget *hb = gtk_window_get_titlebar(GTK_WINDOW(main_window));
        if (hb && GTK_IS_HEADER_BAR(hb) && wire) {
            char sub[96];
            snprintf(sub, sizeof(sub), "Wire: %s%s%s", wire, ir ? " • IR: " : "", ir ? ir : "");
            gtk_header_bar_set_subtitle(GTK_HEADER_BAR(hb), sub);
        }
    }
}

void
x48_fe_audio_set_level(int level)
{
    (void)level; /* Wired to PulseAudio/PipeWire in M3 */
}

bool
x48_fe_poll_events(void)
{
    event_occurred = false;
    while (gtk_events_pending()) {
        gtk_main_iteration_do(FALSE);
    }
    return event_occurred;
}

static gboolean
wait_timeout_cb(gpointer user_data)
{
    gboolean *timed_out = (gboolean *)user_data;
    *timed_out = TRUE;
    return G_SOURCE_REMOVE;
}

void
x48_fe_wait_event(int timeout_ms)
{
    if (timeout_ms <= 0) {
        x48_fe_poll_events();
        return;
    }

    gboolean timed_out = FALSE;
    guint tid = g_timeout_add((guint)timeout_ms, wait_timeout_cb, &timed_out);
    g_main_context_iteration(NULL, TRUE);
    if (!timed_out) {
        g_source_remove(tid);
    }
    while (gtk_events_pending()) {
        gtk_main_iteration_do(FALSE);
    }
}
