/*
 *  XWay48 — Native Wayland & Multi-OS HP 48SX/48GX Saturn Calculator Emulator
 *  Copyright (C) 2026 Sergio Melas <sergiomelas@gmail.com>
 *
 *  Zone 2: Frozen Pure ISO C11 Display, Input & Lifecycle Boundary Translator
 *  Strictly <stdint.h>, <stdbool.h>, <stddef.h> only.
 *
 *  This program is free software; you can redistribute it and/or modify
 *  it under the terms of the GNU General Public License as published by
 *  the Free Software Foundation; either version 3 of the License, or
 *  (at your option) any later version.
 */

#ifndef X48_DISPLAY_HAL_H
#define X48_DISPLAY_HAL_H

#include <stdbool.h>
#include <stddef.h>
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

/* Core -> Frontend (implemented by Zone 3A shared GTK3/Cairo/PangoCairo UI) */
int         x48_fe_init(int argc, char **argv, x48_model_t model);
void        x48_fe_shutdown(void);
void        x48_fe_present_lcd(const x48_lcd_state_t *lcd);
void        x48_fe_set_connections(const char *wire, const char *ir);
bool        x48_fe_poll_events(void);
void        x48_fe_wait_event(int timeout_ms);
bool        x48_fe_quit_requested(void);
const char *x48_fe_get_default_data_dir(void);
bool        x48_fe_prompt_rom_file(char *out_path, size_t out_size);
void        x48_fe_notify_running_instance(void);

/* Frontend -> Core (implemented by Zone 1 core) */
void x48_core_key_event(int button_id, bool pressed);
void x48_core_release_all_keys(void);
void x48_core_request_quit(void);
void x48_core_request_quit_ex(bool save_state);
void x48_core_save_state(void);
void x48_core_warm_reset(void);
void x48_core_cold_reset(void);
bool x48_core_rom_has_saved_state(const char *rom_path);
bool x48_core_load_rom(const char *rom_path, bool save_current, x48_model_t *out_model);
bool x48_core_get_throttle(void);
void x48_core_set_throttle(bool enabled);
void x48_core_get_version(char *out_buf, size_t out_size);
bool x48_core_get_stack_top(char *out_buf, size_t out_size);
bool x48_core_snapshot_save(void);
void x48_core_snapshot_restore(void);
bool x48_core_is_idle(void);
uint32_t x48_core_get_kbd_scans(void);
uint8_t x48_core_get_annunciators(void);
uint32_t x48_core_get_period_seq(void);
bool x48_core_is_pll_locked(void);
bool x48_core_is_kbd_ready(void);
uint8_t x48_core_get_kbd_tail(void);

/* Zone 1 pure LCD & path helpers */
void lcd_core_present_if_dirty(void);
void lcd_core_set_contrast(int contrast);
void x48_resolve_state_dir(char *out_path, size_t out_size);

#endif /* X48_DISPLAY_HAL_H */
