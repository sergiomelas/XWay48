/*
 *  XWay48 — Native Wayland & Multi-OS HP 48SX/48GX Saturn Calculator Emulator
 *  Copyright (C) 2026 Sergio Melas <sergiomelas@gmail.com>
 *
 *  Zone 3A: Zero-Hardcode In-Memory GResource .mo Resolver (XWay48 ISA-88 Standard)
 */

#include "x48_i18n.h"
#include <gio/gio.h>
#include <glib.h>
#include <locale.h>
#include <stdint.h>
#include <string.h>

#ifndef XWAY48_EMBEDDED_LANGS
#define XWAY48_EMBEDDED_LANGS ""
#endif

static GBytes        *x48_mo_bytes = NULL;
static const uint8_t *x48_mo_data = NULL;
static gsize          x48_mo_size = 0;
static uint32_t       x48_mo_nstrings = 0;
static uint32_t       x48_mo_orig_offset = 0;
static uint32_t       x48_mo_trans_offset = 0;
static gboolean       x48_i18n_initialized = FALSE;
static char           x48_active_lang[32] = "";

static const char *
x48_match_embedded_lang(const char *raw)
{
    if (raw == NULL || raw[0] == '\0')
        return NULL;

    char clean[64];
    g_strlcpy(clean, raw, sizeof(clean));
    char *dot = strchr(clean, '.');
    if (dot != NULL)
        *dot = '\0';
    char *at = strchr(clean, '@');
    if (at != NULL)
        *at = '\0';

    if (clean[0] == '\0')
        return NULL;

    for (char *p = clean; *p != '\0'; p++) {
        if (*p == '-')
            *p = '_';
    }

    char base[32];
    g_strlcpy(base, clean, sizeof(base));
    char *sep = strchr(base, '_');
    if (sep != NULL)
        *sep = '\0';

    if (g_ascii_strcasecmp(clean, "C") == 0 ||
        g_ascii_strcasecmp(clean, "POSIX") == 0 ||
        g_ascii_strcasecmp(base, "en") == 0) {
        return "en";
    }

    char **avail = g_strsplit(XWAY48_EMBEDDED_LANGS, ":", -1);
    if (avail == NULL)
        return NULL;

    for (int i = 0; avail[i] != NULL; i++) {
        if (avail[i][0] != '\0' && g_ascii_strcasecmp(avail[i], clean) == 0) {
            g_strlcpy(x48_active_lang, avail[i], sizeof(x48_active_lang));
            g_strfreev(avail);
            return x48_active_lang;
        }
    }

    for (int i = 0; avail[i] != NULL; i++) {
        if (avail[i][0] != '\0' && g_ascii_strcasecmp(avail[i], base) == 0) {
            g_strlcpy(x48_active_lang, avail[i], sizeof(x48_active_lang));
            g_strfreev(avail);
            return x48_active_lang;
        }
    }

    gsize base_len = strlen(base);
    for (int i = 0; avail[i] != NULL; i++) {
        if (base_len > 0 &&
            g_ascii_strncasecmp(avail[i], base, base_len) == 0 &&
            avail[i][base_len] == '_') {
            g_strlcpy(x48_active_lang, avail[i], sizeof(x48_active_lang));
            g_strfreev(avail);
            return x48_active_lang;
        }
    }

    g_strfreev(avail);
    return NULL;
}

static const char *
x48_resolve_lang_from_env(const char *env_val)
{
    if (env_val == NULL || env_val[0] == '\0')
        return NULL;

    char **tokens = g_strsplit(env_val, ":", -1);
    const char *resolved = NULL;
    for (int i = 0; tokens != NULL && tokens[i] != NULL; i++) {
        const char *cand = x48_match_embedded_lang(tokens[i]);
        if (cand != NULL) {
            resolved = cand;
            break;
        }
    }
    g_strfreev(tokens);
    return resolved;
}

void
x48_i18n_init(void)
{
    x48_i18n_initialized = TRUE;

    if (x48_mo_bytes != NULL) {
        g_bytes_unref(x48_mo_bytes);
        x48_mo_bytes = NULL;
    }
    x48_mo_data = NULL;
    x48_mo_size = 0;
    x48_mo_nstrings = 0;

    const char *lang = x48_resolve_lang_from_env(g_getenv("LANGUAGE"));
    if (lang == NULL)
        lang = x48_resolve_lang_from_env(g_getenv("LC_ALL"));
    if (lang == NULL)
        lang = x48_resolve_lang_from_env(g_getenv("LC_MESSAGES"));
    if (lang == NULL)
        lang = x48_resolve_lang_from_env(g_getenv("LANG"));
#ifdef LC_MESSAGES
    if (lang == NULL)
        lang = x48_resolve_lang_from_env(setlocale(LC_MESSAGES, ""));
#endif
    if (lang == NULL) {
        const char *const *sys_langs = g_get_language_names();
        for (int i = 0; sys_langs != NULL && sys_langs[i] != NULL; i++) {
            const char *cand = x48_match_embedded_lang(sys_langs[i]);
            if (cand != NULL) {
                lang = cand;
                break;
            }
        }
    }

    if (lang == NULL || g_strcmp0(lang, "en") == 0)
        return;

    char res_path[128];
    g_snprintf(res_path, sizeof(res_path), "/io/github/sergiomelas/xway48/locale/%s/xway48.mo", lang);

    GBytes *bytes = g_resources_lookup_data(res_path, G_RESOURCE_LOOKUP_FLAGS_NONE, NULL);
    if (bytes == NULL)
        return;

    gsize size = 0;
    const uint8_t *data = (const uint8_t *)g_bytes_get_data(bytes, &size);
    if (data == NULL || size < 28) {
        g_bytes_unref(bytes);
        return;
    }

    uint32_t magic = 0;
    memcpy(&magic, data, 4);
    if (magic != 0x950412deU) {
        g_bytes_unref(bytes);
        return;
    }

    uint32_t nstrings = 0, orig_off = 0, trans_off = 0;
    memcpy(&nstrings, data + 8, 4);
    memcpy(&orig_off, data + 12, 4);
    memcpy(&trans_off, data + 16, 4);

    if ((gsize)orig_off + (gsize)nstrings * 8U > size ||
        (gsize)trans_off + (gsize)nstrings * 8U > size) {
        g_bytes_unref(bytes);
        return;
    }

    x48_mo_bytes = bytes;
    x48_mo_data = data;
    x48_mo_size = size;
    x48_mo_nstrings = nstrings;
    x48_mo_orig_offset = orig_off;
    x48_mo_trans_offset = trans_off;
}

const char *
x48_i18n_get(const char *msgid)
{
    if (msgid == NULL || msgid[0] == '\0')
        return msgid;

    if (!x48_i18n_initialized)
        x48_i18n_init();

    if (x48_mo_data == NULL || x48_mo_nstrings == 0)
        return msgid;

    int32_t lo = 0;
    int32_t hi = (int32_t)x48_mo_nstrings - 1;

    while (lo <= hi) {
        int32_t mid = lo + (hi - lo) / 2;
        uint32_t o_len = 0, o_ptr = 0;
        memcpy(&o_len, x48_mo_data + x48_mo_orig_offset + (gsize)mid * 8U, 4);
        memcpy(&o_ptr, x48_mo_data + x48_mo_orig_offset + (gsize)mid * 8U + 4U, 4);

        if ((gsize)o_ptr + (gsize)o_len >= x48_mo_size)
            break;

        const char *orig_str = (const char *)(x48_mo_data + o_ptr);
        int cmp = strcmp(msgid, orig_str);
        if (cmp == 0) {
            uint32_t t_len = 0, t_ptr = 0;
            memcpy(&t_len, x48_mo_data + x48_mo_trans_offset + (gsize)mid * 8U, 4);
            memcpy(&t_ptr, x48_mo_data + x48_mo_trans_offset + (gsize)mid * 8U + 4U, 4);
            if (t_len > 0 && (gsize)t_ptr + (gsize)t_len < x48_mo_size) {
                return (const char *)(x48_mo_data + t_ptr);
            }
            return msgid;
        } else if (cmp > 0) {
            lo = mid + 1;
        } else {
            hi = mid - 1;
        }
    }

    return msgid;
}
