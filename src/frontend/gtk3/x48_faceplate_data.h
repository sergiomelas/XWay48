/*
 *  XWay48 — Native Wayland & Multi-OS HP 48SX/48GX Saturn Calculator Emulator
 *  Copyright (C) 2026 Sergio Melas <sergiomelas@gmail.com>
 *
 *  Zone 3A: Thin C data/pixel helper header for Vala GTK3 frontend
 */

#ifndef X48_FACEPLATE_DATA_H
#define X48_FACEPLATE_DATA_H

#include "x48_frontend.h"
#include "x48_i18n.h"
#include <cairo.h>
#include <gtk/gtk.h>

typedef struct {
    const char *label;
    const char *letter;
    const char *left_label;
    const char *right_label;
    const char *sub_label;
    int x;
    int y;
    int w;
    int h;
    int style;
    bool boxed_left;
} x48_button_info_t;

void              x48_native_get_button(bool is_gx, int index, x48_button_info_t *out);
cairo_surface_t  *x48_native_create_ann_surface(int index, uint8_t *mask_bit, int *w, int *h);
void              x48_native_blit_lcd(const x48_lcd_state_t *lcd, cairo_surface_t *surface);
void              x48_native_set_wayland_decor(GtkWindow *window, bool frameless);
GdkPixbuf        *x48_native_render_app_icon(int size);

#endif /* X48_FACEPLATE_DATA_H */
