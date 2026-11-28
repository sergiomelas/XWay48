/*
 *  XWay48 — Native Wayland & Multi-OS HP 48SX/48GX Saturn Calculator Emulator
 *  Copyright (C) 2026 Sergio Melas <sergiomelas@gmail.com>
 *
 *  Zone 2: Frozen Pure ISO C11 OS Runtime Boundary Translator
 *  Implemented by hal/{Linux,BSD,Windows}/runtime_*.c
 *
 *  This program is free software; you can redistribute it and/or modify
 *  it under the terms of the GNU General Public License as published by
 *  the Free Software Foundation; either version 3 of the License, or
 *  (at your option) any later version.
 */

#ifndef X48_RUNTIME_HAL_H
#define X48_RUNTIME_HAL_H

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

int64_t x48_hal_monotonic_ns(void);
void    x48_hal_sleep_ns(int64_t ns);
void    x48_hal_wall_time(int64_t *out_sec, int32_t *out_usec);
void    x48_hal_mkdir_p(const char *dir);
bool    x48_hal_get_legacy_hp48_dir(char *out_path, size_t out_size);
bool    x48_hal_is_absolute_path(const char *path);
void    x48_hal_join_user_rel_path(const char *rel, char *out_path, size_t out_size);
void    x48_hal_install_quit_signals(void (*on_quit)(void));
bool    x48_hal_download_file(const char *url, const char *dst_path);
bool    x48_hal_extract_zip(const char *zip_path, const char *dst_dir);
bool    x48_hal_acquire_single_instance(void);
void    x48_hal_release_single_instance(void);
bool    x48_hal_open_uri(const char *uri);

#endif /* X48_RUNTIME_HAL_H */
