/*
 *  XWay48 — Native Wayland HP 48SX/48GX Saturn Calculator Emulator
 *  Copyright (C) 2026 Sergio Melas <sergiomelas@gmail.com>
 *
 *  Zone 3: Native Wayland GTK3 + Cairo Frontend (M1 / v0.2.0 — Live LCD & Keyboard)
 *  Implements hal/Interfaces/x48_frontend.h strictly via official GTK3 & Cairo APIs.
 *
 *  This program is free software; you can redistribute it and/or modify
 *  it under the terms of the GNU General Public License as published by
 *  the Free Software Foundation; either version 2 of the License, or
 *  (at your option) any later version.
 */

#include "x48_frontend.h"

#include <cairo.h>
#include <gdk/gdkkeysyms.h>
#include <gtk/gtk.h>
#include <math.h>
#include <stdio.h>
#include <string.h>

#include "bitmaps/ann_alpha.h"
#include "bitmaps/ann_battery.h"
#include "bitmaps/ann_busy.h"
#include "bitmaps/ann_io.h"
#include "bitmaps/ann_left.h"
#include "bitmaps/ann_right.h"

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
static ann_glyph_t      ann_glyphs[6];
static bool             event_occurred = false;
static char             conn_status[160] = "Wayland GTK3 • F1-F6=A-F  Esc=ON  [/CtrlL=LShift  ]/CtrlR=RShift  Alt=Alpha";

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
    const double fg_r = 20.0,  fg_g = 28.0,  fg_b = 18.0;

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

static gboolean
on_draw(GtkWidget *widget, cairo_t *cr, gpointer user_data)
{
    (void)user_data;
    int alloc_w = gtk_widget_get_allocated_width(widget);
    int alloc_h = gtk_widget_get_allocated_height(widget);

    /* Dark slate HP 48 bezel background */
    cairo_set_source_rgb(cr, 0.16, 0.17, 0.19);
    cairo_paint(cr);

    /* Inner LCD frame preserving aspect ratio */
    const double pad = 16.0;
    const double status_h = 22.0;
    double avail_w = (double)alloc_w - 2.0 * pad;
    double avail_h = (double)alloc_h - 2.0 * pad - status_h;
    if (avail_w < 64.0) avail_w = 64.0;
    if (avail_h < 40.0) avail_h = 40.0;

    /* Logical LCD unit: 131x(64 + 12 annunciator strip) */
    const double logical_w = (double)X48_LCD_WIDTH + 6.0;
    const double logical_h = (double)X48_LCD_HEIGHT + 16.0;
    double scale = fmin(avail_w / logical_w, avail_h / logical_h);
    if (scale < 1.0)
        scale = 1.0;

    double lcd_box_w = logical_w * scale;
    double lcd_box_h = logical_h * scale;
    double box_x = ((double)alloc_w - lcd_box_w) * 0.5;
    double box_y = pad + (avail_h - lcd_box_h) * 0.5;

    /* Recessed bezel border */
    cairo_set_source_rgb(cr, 0.09, 0.10, 0.11);
    cairo_rectangle(cr, box_x - 4.0, box_y - 4.0, lcd_box_w + 8.0, lcd_box_h + 8.0);
    cairo_fill(cr);

    /* Olive-sage LCD glass */
    cairo_set_source_rgb(cr, 158.0 / 255.0, 171.0 / 255.0, 132.0 / 255.0);
    cairo_rectangle(cr, box_x, box_y, lcd_box_w, lcd_box_h);
    cairo_fill(cr);

    /* Draw 6 top annunciators */
    if (current_lcd.display_on) {
        double c_norm = 0.35 + 0.65 * ((double)(current_lcd.contrast & 0x1f) / 31.0);
        cairo_set_source_rgba(cr, 0.08, 0.11, 0.07, c_norm);
        double ann_step = (X48_LCD_WIDTH * scale) / 6.0;
        double ann_scale = scale * 0.55;
        for (int i = 0; i < 6; i++) {
            if ((current_lcd.annunciators & ann_glyphs[i].mask_bit) && ann_glyphs[i].surface) {
                double ax = box_x + 3.0 * scale + i * ann_step +
                            (ann_step - ann_glyphs[i].width * ann_scale) * 0.5;
                double ay = box_y + 2.5 * scale;
                cairo_save(cr);
                cairo_translate(cr, ax, ay);
                cairo_scale(cr, ann_scale, ann_scale);
                cairo_mask_surface(cr, ann_glyphs[i].surface, 0.0, 0.0);
                cairo_restore(cr);
            }
        }
    }

    /* Blit 131x64 LCD pixels with CAIRO_FILTER_NEAREST for razor-sharp HiDPI clarity */
    if (lcd_surface) {
        cairo_save(cr);
        cairo_translate(cr, box_x + 3.0 * scale, box_y + 13.0 * scale);
        cairo_scale(cr, scale, scale);
        cairo_set_source_surface(cr, lcd_surface, 0.0, 0.0);
        cairo_pattern_set_filter(cairo_get_source(cr), CAIRO_FILTER_NEAREST);
        cairo_paint(cr);
        cairo_restore(cr);
    }

    /* Subtle status line at bottom */
    cairo_set_source_rgb(cr, 0.68, 0.70, 0.72);
    cairo_select_font_face(cr, "Sans", CAIRO_FONT_SLANT_NORMAL, CAIRO_FONT_WEIGHT_NORMAL);
    cairo_set_font_size(cr, 11.0);
    cairo_move_to(cr, pad, (double)alloc_h - 8.0);
    cairo_show_text(cr, conn_status);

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

        case GDK_KEY_period: case GDK_KEY_KP_Decimal:  return BTN_PERIOD;
        case GDK_KEY_plus:   case GDK_KEY_KP_Add:      return BTN_PLUS;
        case GDK_KEY_minus:  case GDK_KEY_KP_Subtract: return BTN_MINUS;
        case GDK_KEY_asterisk: case GDK_KEY_KP_Multiply: return BTN_MUL;
        case GDK_KEY_slash:  case GDK_KEY_KP_Divide:   return BTN_DIV;

        case GDK_KEY_Return: case GDK_KEY_KP_Enter:    return BTN_ENTER;
        case GDK_KEY_BackSpace:                        return BTN_BS;
        case GDK_KEY_Delete:                           return BTN_DEL;
        case GDK_KEY_Escape:                           return BTN_ON;
        case GDK_KEY_space:                            return BTN_SPC;
        case GDK_KEY_apostrophe: case GDK_KEY_grave:   return BTN_QUOTE;

        case GDK_KEY_Up:    return BTN_UP;
        case GDK_KEY_Down:  return BTN_DOWN;
        case GDK_KEY_Left:  return BTN_LEFT;
        case GDK_KEY_Right: return BTN_RIGHT;

        case GDK_KEY_F1: return BTN_A;
        case GDK_KEY_F2: return BTN_B;
        case GDK_KEY_F3: return BTN_C;
        case GDK_KEY_F4: return BTN_D;
        case GDK_KEY_F5: return BTN_E;
        case GDK_KEY_F6: return BTN_F;
        case GDK_KEY_Tab: return BTN_NXT;

        /* Dedicated HP 48 modifiers (PC Shift stays a pure PC modifier for +, *, etc.) */
        case GDK_KEY_bracketleft:  case GDK_KEY_Control_L: return BTN_SHL;
        case GDK_KEY_bracketright: case GDK_KEY_Control_R: return BTN_SHR;
        case GDK_KEY_Alt_L:        case GDK_KEY_Alt_R:     return BTN_ALPHA;

        /* Alpha / primary row shortcuts */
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

    /* Ctrl+Shift+Q clean quit shortcut (keeps Left Ctrl free for HP 48 Left-Shift) */
    if (pressed && (event->state & GDK_CONTROL_MASK) && (event->state & GDK_SHIFT_MASK) &&
        (event->keyval == GDK_KEY_q || event->keyval == GDK_KEY_Q)) {
        x48_core_request_quit();
        return TRUE;
    }

    int btn = map_gdk_key_to_hp48(event->keyval);
    if (btn >= 0) {
        x48_core_key_event(btn, pressed);
        event_occurred = true;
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
    x48_core_release_all_keys();
    return FALSE;
}

static gboolean
on_delete_event(GtkWidget *widget, GdkEvent *event, gpointer user_data)
{
    (void)widget;
    (void)event;
    (void)user_data;
    x48_core_request_quit();
    return TRUE; /* Let core save state cleanly before destroying window */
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

    memset(&current_lcd, 0, sizeof(current_lcd));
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
    gtk_window_set_default_size(GTK_WINDOW(main_window), 580, 360);

    GtkWidget *header = gtk_header_bar_new();
    gtk_header_bar_set_show_close_button(GTK_HEADER_BAR(header), TRUE);
    gtk_header_bar_set_title(GTK_HEADER_BAR(header),
                             model == X48_MODEL_GX ? "XWay48 — HP 48GX" : "XWay48 — HP 48SX");
    gtk_header_bar_set_subtitle(GTK_HEADER_BAR(header), "Native Wayland (M1 Live LCD)");
    gtk_window_set_titlebar(GTK_WINDOW(main_window), header);

    drawing_area = gtk_drawing_area_new();
    gtk_widget_set_can_focus(drawing_area, TRUE);
    gtk_widget_add_events(drawing_area, GDK_KEY_PRESS_MASK | GDK_KEY_RELEASE_MASK);
    gtk_container_add(GTK_CONTAINER(main_window), drawing_area);

    g_signal_connect(drawing_area, "draw", G_CALLBACK(on_draw), NULL);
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
    snprintf(conn_status, sizeof(conn_status),
             "Wire: %s • IR: %s • Esc=ON  F1-F6=A-F  [/CtrlL=LShift  ]/CtrlR=RShift  Alt=Alpha",
             wire ? wire : "none", ir ? ir : "none");
    if (drawing_area)
        gtk_widget_queue_draw(drawing_area);
}

void
x48_fe_audio_set_level(int level)
{
    (void)level; /* Wired to PulseAudio/PipeWire in M3 / v0.4.0 */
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
