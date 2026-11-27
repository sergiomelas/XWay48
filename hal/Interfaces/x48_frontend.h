/*
 *  XWay48 — Native Wayland HP 48SX/48GX Saturn Calculator Emulator
 *  Copyright (C) 2026 Sergio Melas <sergiomelas@gmail.com>
 *
 *  Zone 2: Agnostic Boundary Translator Layer (Frozen C11 HAL Contract)
 *  Zero X11, GTK, GDK, Cairo, Wayland, or Win32 types permitted in this file.
 *
 *  This program is free software; you can redistribute it and/or modify
 *  it under the terms of the GNU General Public License as published by
 *  the Free Software Foundation; either version 2 of the License, or
 *  (at your option) any later version.
 */

#ifndef X48_FRONTEND_H
#define X48_FRONTEND_H

#include <stdbool.h>
#include <stdint.h>

#define X48_LCD_WIDTH   131
#define X48_LCD_HEIGHT   64

/* Normalized annunciator bitmask */
#define X48_ANN_LEFT    (1u << 0)
#define X48_ANN_RIGHT   (1u << 1)
#define X48_ANN_ALPHA   (1u << 2)
#define X48_ANN_BATTERY (1u << 3)
#define X48_ANN_BUSY    (1u << 4)
#define X48_ANN_IO      (1u << 5)

typedef enum {
    X48_MODEL_SX = 0,
    X48_MODEL_GX = 1
} x48_model_t;

typedef struct {
    uint8_t pixels[X48_LCD_HEIGHT][X48_LCD_WIDTH]; /* 0 = off, 1 = on */
    uint8_t annunciators;                          /* X48_ANN_* bitmask */
    uint8_t contrast;                              /* 0..31 */
    bool    display_on;
    bool    dirty;
} x48_lcd_state_t;

/* Core -> Frontend (implemented by Zone 3 frontend driver) */
int  x48_fe_init(int argc, char **argv, x48_model_t model);
void x48_fe_shutdown(void);
void x48_fe_present_lcd(const x48_lcd_state_t *lcd);
void x48_fe_set_connections(const char *wire, const char *ir);
void x48_fe_audio_set_level(int level);
bool x48_fe_poll_events(void);
void x48_fe_wait_event(int timeout_ms);
bool x48_fe_quit_requested(void);

/* Frontend -> Core (implemented by Zone 1 core) */
void x48_core_key_event(int button_id, bool pressed);
void x48_core_release_all_keys(void);
void x48_core_request_quit(void);

/* Zone 1 pure LCD presentation helpers */
void lcd_core_present_if_dirty(void);
void lcd_core_set_contrast(int contrast);

#endif /* X48_FRONTEND_H */
