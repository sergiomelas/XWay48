/*
 *  XWay48 — Native Wayland & Multi-OS HP 48SX/48GX Saturn Calculator Emulator
 *  Copyright (C) 2026 Sergio Melas <sergiomelas@gmail.com>
 *
 *  Zone 3A: Thin C helper exposing faceplate_layout.h, XBM annunciators,
 *           fast 131x64 LCD RGB24 blit, and GDK3 Wayland CSD/SSD announce.
 */

#include "x48_faceplate_data.h"
#include "faceplate_layout.h"

#ifdef GDK_WINDOWING_WAYLAND
#include <gdk/gdkwayland.h>
#endif

#include <math.h>
#include <string.h>

#include "bitmaps/ann_alpha.h"
#include "bitmaps/ann_battery.h"
#include "bitmaps/ann_busy.h"
#include "bitmaps/ann_io.h"
#include "bitmaps/ann_left.h"
#include "bitmaps/ann_right.h"

void
x48_native_get_button(bool is_gx, int index, x48_button_info_t *out)
{
    if (!out)
        return;
    const x48_button_desc_t *layout = is_gx ? hp48_buttons_gx : hp48_buttons_sx;
    if (index < 0 || index >= X48_NUM_BUTTONS)
        index = 0;
    const x48_button_desc_t *b = &layout[index];
    out->label       = b->label ? b->label : "";
    out->letter      = b->alpha ? b->alpha : "";
    out->left_label  = b->left  ? b->left  : "";
    out->right_label = b->right ? b->right : "";
    out->sub_label   = b->sub   ? b->sub   : "";
    out->x           = b->x;
    out->y           = b->y;
    out->w           = b->w;
    out->h           = b->h;
    out->style       = (int)b->style;
    out->boxed_left  = b->boxed_left;
}

cairo_surface_t *
x48_native_create_ann_surface(int index, uint8_t *mask_bit, int *w, int *h)
{
    const unsigned char *bits = NULL;
    int bw = 0, bh = 0;
    uint8_t bit = 0;

    switch (index) {
        case 0: bit = X48_ANN_LEFT;    bits = ann_left_bits;    bw = ann_left_width;    bh = ann_left_height;    break;
        case 1: bit = X48_ANN_RIGHT;   bits = ann_right_bits;   bw = ann_right_width;   bh = ann_right_height;   break;
        case 2: bit = X48_ANN_ALPHA;   bits = ann_alpha_bits;   bw = ann_alpha_width;   bh = ann_alpha_height;   break;
        case 3: bit = X48_ANN_BATTERY; bits = ann_battery_bits; bw = ann_battery_width; bh = ann_battery_height; break;
        case 4: bit = X48_ANN_BUSY;    bits = ann_busy_bits;    bw = ann_busy_width;    bh = ann_busy_height;    break;
        default: bit = X48_ANN_IO;     bits = ann_io_bits;      bw = ann_io_width;      bh = ann_io_height;      break;
    }

    if (mask_bit) *mask_bit = bit;
    if (w) *w = bw;
    if (h) *h = bh;

    cairo_surface_t *surf = cairo_image_surface_create(CAIRO_FORMAT_A8, bw, bh);
    unsigned char *dst = cairo_image_surface_get_data(surf);
    int stride = cairo_image_surface_get_stride(surf);
    int row_bytes = (bw + 7) / 8;

    cairo_surface_flush(surf);
    memset(dst, 0, (size_t)(stride * bh));
    for (int y = 0; y < bh; y++) {
        for (int x = 0; x < bw; x++) {
            unsigned char byte = bits[y * row_bytes + (x / 8)];
            if (byte & (1u << (x & 7))) {
                dst[y * stride + x] = 0xff;
            }
        }
    }
    cairo_surface_mark_dirty(surf);
    return surf;
}

void
x48_native_blit_lcd(const x48_lcd_state_t *lcd, cairo_surface_t *surface)
{
    if (!lcd || !surface)
        return;

    cairo_surface_flush(surface);
    uint8_t *data = cairo_image_surface_get_data(surface);
    int stride = cairo_image_surface_get_stride(surface);

    const uint32_t bg = (158u << 16) | (169u << 8) | 124u;
    int c = (int)lcd->contrast;
    if (c < 0) c = 0;
    if (c > 31) c = 31;
    double alpha = 0.45 + 0.55 * ((double)c / 31.0);
    uint32_t pr = (uint32_t)(158.0 * (1.0 - alpha) + 22.0 * alpha);
    uint32_t pg = (uint32_t)(169.0 * (1.0 - alpha) + 28.0 * alpha);
    uint32_t pb = (uint32_t)(124.0 * (1.0 - alpha) + 18.0 * alpha);
    const uint32_t fg = (pr << 16) | (pg << 8) | pb;

    for (int y = 0; y < X48_LCD_HEIGHT; y++) {
        uint32_t *row = (uint32_t *)(void *)(data + y * stride);
        for (int x = 0; x < X48_LCD_WIDTH; x++) {
            row[x] = (lcd->display_on && lcd->pixels[y][x]) ? fg : bg;
        }
    }
    cairo_surface_mark_dirty(surface);
}

void
x48_native_set_wayland_decor(GtkWindow *window, bool frameless)
{
#ifdef GDK_WINDOWING_WAYLAND
    if (!window)
        return;
    GdkWindow *gdk_win = gtk_widget_get_window(GTK_WIDGET(window));
    if (gdk_win && GDK_IS_WAYLAND_WINDOW(gdk_win)) {
        if (frameless)
            gdk_wayland_window_announce_csd(gdk_win);
        else
            gdk_wayland_window_announce_ssd(gdk_win);
    }
#else
    (void)window;
    (void)frameless;
#endif
}

static void
icon_rounded_rect(cairo_t *cr, double x, double y, double w, double h, double r)
{
    double pi = 3.14159265358979323846;
    cairo_new_sub_path(cr);
    cairo_arc(cr, x + w - r, y + r,     r, -pi / 2.0, 0.0);
    cairo_arc(cr, x + w - r, y + h - r, r, 0.0,       pi / 2.0);
    cairo_arc(cr, x + r,     y + h - r, r, pi / 2.0,  pi);
    cairo_arc(cr, x + r,     y + r,     r, pi,        1.5 * pi);
    cairo_close_path(cr);
}

GdkPixbuf *
x48_native_render_app_icon(int size)
{
    if (size < 16)
        size = 16;
    cairo_surface_t *surf = cairo_image_surface_create(CAIRO_FORMAT_ARGB32, size, size);
    cairo_t *cr = cairo_create(surf);
    double s = (double)size / 128.0;
    cairo_scale(cr, s, s);

    /* Calculator body */
    icon_rounded_rect(cr, 24.0, 6.0, 80.0, 116.0, 10.0);
    cairo_set_source_rgb(cr, 0.17, 0.18, 0.20);
    cairo_fill_preserve(cr);
    cairo_set_source_rgb(cr, 0.30, 0.33, 0.37);
    cairo_set_line_width(cr, 2.5);
    cairo_stroke(cr);

    /* HP blue badge */
    cairo_arc(cr, 39.0, 18.0, 5.5, 0.0, 6.283185307);
    cairo_set_source_rgb(cr, 0.25, 0.45, 0.72);
    cairo_fill(cr);

    /* Orange 48SX accent bar */
    icon_rounded_rect(cr, 72.0, 14.5, 22.0, 5.0, 2.0);
    cairo_set_source_rgb(cr, 0.94, 0.56, 0.18);
    cairo_fill(cr);

    /* LCD recessed bezel */
    icon_rounded_rect(cr, 31.0, 27.0, 66.0, 30.0, 3.0);
    cairo_set_source_rgb(cr, 0.09, 0.10, 0.11);
    cairo_fill(cr);

    /* Olive LCD glass */
    icon_rounded_rect(cr, 34.0, 30.0, 60.0, 24.0, 1.5);
    cairo_set_source_rgb(cr, 158.0 / 255.0, 169.0 / 255.0, 124.0 / 255.0);
    cairo_fill(cr);

    /* LCD stack lines */
    cairo_set_source_rgb(cr, 0.12, 0.16, 0.09);
    cairo_rectangle(cr, 38.0, 34.0, 18.0, 2.5);
    cairo_rectangle(cr, 38.0, 40.0, 26.0, 2.5);
    cairo_rectangle(cr, 66.0, 46.0, 24.0, 3.5);
    cairo_fill(cr);

    /* Keypad grid */
    static const double keys[][4] = {
        {32, 64, 13, 8}, {49, 64, 13, 8}, {66, 64, 13, 8}, {83, 64, 13, 8},
        {32, 76, 30, 9},                  {66, 76, 13, 9}, {83, 76, 13, 9},
                         {49, 89, 13, 9}, {66, 89, 13, 9}, {83, 89, 13, 9},
                         {49, 102, 13, 9},{66, 102, 13, 9},{83, 102, 13, 9}
    };
    cairo_set_source_rgb(cr, 0.25, 0.27, 0.30);
    for (size_t i = 0; i < sizeof(keys) / sizeof(keys[0]); i++) {
        icon_rounded_rect(cr, keys[i][0], keys[i][1], keys[i][2], keys[i][3], 2.0);
        cairo_fill(cr);
    }

    /* Orange Left-Shift & Blue Right-Shift keys */
    icon_rounded_rect(cr, 32.0, 89.0, 13.0, 9.0, 2.0);
    cairo_set_source_rgb(cr, 0.90, 0.50, 0.14);
    cairo_fill(cr);

    icon_rounded_rect(cr, 32.0, 102.0, 13.0, 9.0, 2.0);
    cairo_set_source_rgb(cr, 0.18, 0.58, 0.84);
    cairo_fill(cr);

    cairo_destroy(cr);
    GdkPixbuf *pb = gdk_pixbuf_get_from_surface(surf, 0, 0, size, size);
    cairo_surface_destroy(surf);
    return pb;
}

/* Thin ISO C11 (_Bool / const) ABI bridge to Vala-exported Zone 2 symbols */
extern void     x48_vala_fe_present_lcd(x48_lcd_state_t *lcd);
extern gboolean x48_vala_fe_poll_events(void);
extern gboolean x48_vala_fe_prompt_rom_file(gchar *out_path, size_t out_size);

void
x48_fe_present_lcd(const x48_lcd_state_t *lcd)
{
    x48_vala_fe_present_lcd((x48_lcd_state_t *)lcd);
}

bool
x48_fe_poll_events(void)
{
    return x48_vala_fe_poll_events() != FALSE;
}

bool
x48_fe_prompt_rom_file(char *out_path, size_t out_size)
{
    return x48_vala_fe_prompt_rom_file((gchar *)out_path, out_size) != FALSE;
}
