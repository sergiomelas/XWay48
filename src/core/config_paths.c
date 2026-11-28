/*
 *  XWay48 — Native Wayland & Multi-OS HP 48SX/48GX Saturn Calculator Emulator
 *  Copyright (C) 2026 Sergio Melas <sergiomelas@gmail.com>
 *
 *  Zone 1: Cross-Platform State Directory Resolution & 100% Read-Only
 *          Migration from Legacy ~/.hp48/ (Zero OS-specific headers)
 *
 *  This program is free software; you can redistribute it and/or modify
 *  it under the terms of the GNU General Public License as published by
 *  the Free Software Foundation; either version 3 of the License, or
 *  (at your option) any later version.
 */

#include "global.h"

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "resources.h"
#include "x48_frontend.h"

static bool
file_exists(const char *path)
{
    FILE *fp = fopen(path, "rb");
    if (!fp)
        return false;
    fclose(fp);
    return true;
}

static void
copy_file_readonly(const char *src_path, const char *dst_path)
{
    if (!file_exists(src_path) || file_exists(dst_path))
        return;

    FILE *src = fopen(src_path, "rb");
    if (!src)
        return;

    FILE *dst = fopen(dst_path, "wb");
    if (!dst) {
        fclose(src);
        return;
    }

    unsigned char buf[16384];
    size_t n;
    while ((n = fread(buf, 1, sizeof(buf), src)) > 0) {
        if (fwrite(buf, 1, n, dst) != n)
            break;
    }

    fclose(dst);
    fclose(src);
}

/*
 * Performs a 100% READ-ONLY copy of legacy ~/.hp48/{rom,hp48,ram,port1,port2}
 * into the canonical XWay48 data directory if no ROM exists there yet.
 * NEVER modifies, moves, or deletes anything inside ~/.hp48/.
 */
static void
migrate_legacy_hp48_readonly(const char *target_dir)
{
    char target_rom[1088];
    snprintf(target_rom, sizeof(target_rom), "%s/rom", target_dir);
    if (file_exists(target_rom))
        return;

    char legacy_dir[1024];
    if (!x48_hal_get_legacy_hp48_dir(legacy_dir, sizeof(legacy_dir)))
        return;

    char legacy_rom[1088];
    snprintf(legacy_rom, sizeof(legacy_rom), "%s/rom", legacy_dir);
    if (!file_exists(legacy_rom))
        return;

    x48_hal_mkdir_p(target_dir);

    static const char *files[] = { "rom", "hp48", "ram", "port1", "port2" };
    for (size_t i = 0; i < sizeof(files) / sizeof(files[0]); i++) {
        char src[1088], dst[1088];
        snprintf(src, sizeof(src), "%s/%s", legacy_dir, files[i]);
        snprintf(dst, sizeof(dst), "%s/%s", target_dir, files[i]);
        copy_file_readonly(src, dst);
    }

    if (!quiet) {
        fprintf(stderr, "%s: migrated state read-only from %s -> %s\n",
                progname ? progname : "xway48", legacy_dir, target_dir);
    }
}

void
x48_resolve_state_dir(char *out_path, size_t out_size)
{
    if (!out_path || out_size == 0)
        return;

    if (homeDirectory && homeDirectory[0]) {
        if (x48_hal_is_absolute_path(homeDirectory))
            snprintf(out_path, out_size, "%s", homeDirectory);
        else
            x48_hal_join_user_rel_path(homeDirectory, out_path, out_size);
        x48_hal_mkdir_p(out_path);
        return;
    }

    const char *fe_dir = x48_fe_get_default_data_dir();
    if (fe_dir && fe_dir[0]) {
        snprintf(out_path, out_size, "%s", fe_dir);
    } else {
        x48_hal_join_user_rel_path(".local/share/xway48", out_path, out_size);
    }

    migrate_legacy_hp48_readonly(out_path);
    x48_hal_mkdir_p(out_path);
}
