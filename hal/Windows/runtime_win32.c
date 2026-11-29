/*
 *  XWay48 — Native Windows HP 48SX/48GX Saturn Calculator Emulator
 *  Copyright (C) 2026 Sergio Melas <sergiomelas@gmail.com>
 *
 *  Zone 3D: Windows OS Runtime Driver (implements x48_runtime_hal.h)
 *  Evergreen Win32 APIs only (Win 7 <-> 11+).
 *
 *  This program is free software; you can redistribute it and/or modify
 *  it under the terms of the GNU General Public License as published by
 *  the Free Software Foundation; either version 3 of the License, or
 *  (at your option) any later version.
 */

#include "x48_runtime_hal.h"
#include "xway48_ver.h"

#include <direct.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <wchar.h>
#include <windows.h>
#include <objbase.h>
#include <shellapi.h>
#include <shlwapi.h>
#include <mmsystem.h>
#include <winhttp.h>
#include <zlib.h>

static void (*g_quit_cb)(void) = NULL;
static LARGE_INTEGER g_qpc_freq;
static bool g_qpc_init = false;
static bool g_timer_res_init = false;

static void
win32_signal_handler(int sig)
{
    if ((sig == SIGINT || sig == SIGTERM) && g_quit_cb) {
        g_quit_cb();
    }
}

int64_t
x48_hal_monotonic_ns(void)
{
    if (!g_qpc_init) {
        QueryPerformanceFrequency(&g_qpc_freq);
        g_qpc_init = true;
    }
    LARGE_INTEGER now;
    QueryPerformanceCounter(&now);
    int64_t freq = g_qpc_freq.QuadPart ? g_qpc_freq.QuadPart : 1;
    int64_t sec = now.QuadPart / freq;
    int64_t rem = now.QuadPart % freq;
    return sec * 1000000000LL + (rem * 1000000000LL) / freq;
}

static void
win32_cleanup_timer_res(void)
{
    if (g_timer_res_init) {
        timeEndPeriod(1);
        g_timer_res_init = false;
    }
}

static void
win32_ensure_timer_res(void)
{
    if (!g_timer_res_init) {
        timeBeginPeriod(1);
        atexit(win32_cleanup_timer_res);
        g_timer_res_init = true;
    }
}

void
x48_hal_sleep_ns(int64_t ns)
{
    if (ns <= 0)
        return;
    win32_ensure_timer_res();
    DWORD ms = (DWORD)((ns + 500000LL) / 1000000LL);
    if (ms > 0)
        Sleep(ms);
}

static uint64_t g_wall_anchor_unix_us = 0;
static int64_t  g_wall_anchor_mono_ns = 0;

void
x48_hal_wall_time(int64_t *out_sec, int32_t *out_usec)
{
    /*
     * Evergreen Win7-11 microsecond wall time:
     * Anchors GetSystemTimeAsFileTime() (15.625 ms quantum) to QPC monotonic
     * clock and re-anchors every 60 s so NTP/DST adjustments propagate cleanly
     * without 128-tick Timer 2 jumps.
     */
    int64_t mono_ns = x48_hal_monotonic_ns();
    if (g_wall_anchor_unix_us == 0 || (mono_ns - g_wall_anchor_mono_ns) >= 60000000000LL) {
        FILETIME ft;
        GetSystemTimeAsFileTime(&ft);
        uint64_t ticks = ((uint64_t)ft.dwHighDateTime << 32) | (uint64_t)ft.dwLowDateTime;
        /* FILETIME epoch (1601-01-01) -> Unix epoch (1970-01-01) in 100ns units */
        const uint64_t epoch_diff = 116444736000000000ULL;
        g_wall_anchor_unix_us = (ticks > epoch_diff) ? ((ticks - epoch_diff) / 10ULL) : 0ULL;
        g_wall_anchor_mono_ns = mono_ns;
    }
    int64_t delta_us = (mono_ns - g_wall_anchor_mono_ns) / 1000LL;
    uint64_t unix_us = g_wall_anchor_unix_us + (uint64_t)(delta_us > 0 ? delta_us : 0);
    if (out_sec)  *out_sec  = (int64_t)(unix_us / 1000000ULL);
    if (out_usec) *out_usec = (int32_t)(unix_us % 1000000ULL);
}

void
x48_hal_mkdir_p(const char *dir)
{
    if (!dir || !dir[0])
        return;
    char tmp[1024];
    size_t len = strlen(dir);
    if (len >= sizeof(tmp))
        return;
    memcpy(tmp, dir, len + 1);
    for (char *p = tmp + 1; *p; p++) {
        if (*p == '/' || *p == '\\') {
            if (p == tmp + 2 && tmp[1] == ':')
                continue; /* Skip drive letter C:\ */
            char saved = *p;
            *p = '\0';
            _mkdir(tmp);
            *p = saved;
        }
    }
    _mkdir(tmp);
}

bool
x48_hal_get_legacy_hp48_dir(char *out_path, size_t out_size)
{
    const char *prof = getenv("USERPROFILE");
    if (!prof || !prof[0] || !out_path || out_size == 0)
        return false;
    snprintf(out_path, out_size, "%s\\.hp48", prof);
    return true;
}

bool
x48_hal_is_absolute_path(const char *path)
{
    if (!path || !path[0])
        return false;
    if (path[0] == '/' || path[0] == '\\')
        return true;
    return ((path[0] >= 'A' && path[0] <= 'Z') || (path[0] >= 'a' && path[0] <= 'z')) &&
           path[1] == ':';
}

void
x48_hal_join_user_rel_path(const char *rel, char *out_path, size_t out_size)
{
    const char *prof = getenv("USERPROFILE");
    snprintf(out_path, out_size, "%s\\%s", prof && prof[0] ? prof : ".", rel ? rel : "");
}

void
x48_hal_install_quit_signals(void (*on_quit)(void))
{
    win32_ensure_timer_res();
    g_quit_cb = on_quit;
    signal(SIGINT, win32_signal_handler);
    signal(SIGTERM, win32_signal_handler);
}

static uint16_t
rd_le16(const uint8_t *p)
{
    return (uint16_t)((uint16_t)p[0] | ((uint16_t)p[1] << 8));
}

static uint32_t
rd_le32(const uint8_t *p)
{
    return (uint32_t)p[0] | ((uint32_t)p[1] << 8) |
           ((uint32_t)p[2] << 16) | ((uint32_t)p[3] << 24);
}

bool
x48_hal_download_file(const char *url, const char *dst_path)
{
    if (!url || !url[0] || !dst_path || !dst_path[0])
        return false;

    wchar_t wurl[1024];
    if (MultiByteToWideChar(CP_UTF8, 0, url, -1, wurl, 1024) <= 0)
        return false;

    URL_COMPONENTSW uc;
    wchar_t host[256] = { 0 };
    wchar_t path[1024] = { 0 };
    memset(&uc, 0, sizeof(uc));
    uc.dwStructSize = sizeof(uc);
    uc.lpszHostName = host;
    uc.dwHostNameLength = 256;
    uc.lpszUrlPath = path;
    uc.dwUrlPathLength = 1024;
    if (!WinHttpCrackUrl(wurl, 0, 0, &uc))
        return false;

    HINTERNET hSession = WinHttpOpen(L"XWay48/" XWAY48_VER_WSTR,
                                     WINHTTP_ACCESS_TYPE_DEFAULT_PROXY,
                                     WINHTTP_NO_PROXY_NAME,
                                     WINHTTP_NO_PROXY_BYPASS, 0);
    if (!hSession)
        return false;

    WinHttpSetTimeouts(hSession, 15000, 15000, 15000, 30000);
    {
        /* Ensure TLS 1.2 is enabled on Windows 7/8 as well as 10/11 (best-effort) */
        DWORD sec_protos = 0x00000800u; /* WINHTTP_FLAG_SECURE_PROTOCOL_TLS1_2 */
        WinHttpSetOption(hSession, WINHTTP_OPTION_SECURE_PROTOCOLS,
                         &sec_protos, sizeof(sec_protos));
    }

    HINTERNET hConnect = WinHttpConnect(hSession, host, uc.nPort, 0);
    if (!hConnect) {
        WinHttpCloseHandle(hSession);
        return false;
    }

    DWORD flags = (uc.nScheme == INTERNET_SCHEME_HTTPS) ? WINHTTP_FLAG_SECURE : 0;
    HINTERNET hRequest = WinHttpOpenRequest(hConnect, L"GET",
                                            path[0] ? path : L"/",
                                            NULL, WINHTTP_NO_REFERER,
                                            WINHTTP_DEFAULT_ACCEPT_TYPES, flags);
    if (!hRequest) {
        WinHttpCloseHandle(hConnect);
        WinHttpCloseHandle(hSession);
        return false;
    }

    bool ok = false;
    if (WinHttpSendRequest(hRequest, WINHTTP_NO_ADDITIONAL_HEADERS, 0,
                           WINHTTP_NO_REQUEST_DATA, 0, 0, 0) &&
        WinHttpReceiveResponse(hRequest, NULL)) {
        DWORD status = 0;
        DWORD status_sz = sizeof(status);
        WinHttpQueryHeaders(hRequest,
                            WINHTTP_QUERY_STATUS_CODE | WINHTTP_QUERY_FLAG_NUMBER,
                            WINHTTP_HEADER_NAME_BY_INDEX, &status, &status_sz,
                            WINHTTP_NO_HEADER_INDEX);
        if (status >= 200 && status < 300) {
            FILE *fp = fopen(dst_path, "wb");
            if (fp) {
                uint8_t buf[16384];
                DWORD avail = 0;
                ok = true;
                while (WinHttpQueryDataAvailable(hRequest, &avail) && avail > 0) {
                    DWORD to_read = (avail < sizeof(buf)) ? avail : (DWORD)sizeof(buf);
                    DWORD got = 0;
                    if (!WinHttpReadData(hRequest, buf, to_read, &got) || got == 0) {
                        ok = false;
                        break;
                    }
                    if (fwrite(buf, 1, got, fp) != got) {
                        ok = false;
                        break;
                    }
                }
                fclose(fp);
            }
        }
    }

    WinHttpCloseHandle(hRequest);
    WinHttpCloseHandle(hConnect);
    WinHttpCloseHandle(hSession);
    return ok;
}

/*
 * Pure in-process ZIP extractor using statically linked zlib (zero child processes).
 * Reads End-of-Central-Directory + Central Directory entries (supports Store & Deflate).
 */
bool
x48_hal_extract_zip(const char *zip_path, const char *dst_dir)
{
    if (!zip_path || !zip_path[0] || !dst_dir || !dst_dir[0])
        return false;

    FILE *fp = fopen(zip_path, "rb");
    if (!fp)
        return false;
    if (fseek(fp, 0, SEEK_END) != 0) {
        fclose(fp);
        return false;
    }
    long fsz_l = ftell(fp);
    if (fsz_l < 22 || fsz_l > 32 * 1024 * 1024) {
        fclose(fp);
        return false;
    }
    size_t fsz = (size_t)fsz_l;
    rewind(fp);

    uint8_t *zbuf = (uint8_t *)malloc(fsz);
    if (!zbuf) {
        fclose(fp);
        return false;
    }
    if (fread(zbuf, 1, fsz, fp) != fsz) {
        free(zbuf);
        fclose(fp);
        return false;
    }
    fclose(fp);

    /* Locate End of Central Directory (PK\x05\x06) */
    size_t eocd = 0;
    bool found_eocd = false;
    size_t min_pos = (fsz > 65557) ? (fsz - 65557) : 0;
    for (size_t i = fsz - 22; ; i--) {
        if (rd_le32(zbuf + i) == 0x06054b50u) {
            eocd = i;
            found_eocd = true;
            break;
        }
        if (i == min_pos)
            break;
    }
    if (!found_eocd) {
        free(zbuf);
        return false;
    }

    uint16_t num_entries = rd_le16(zbuf + eocd + 10);
    uint32_t cd_off = rd_le32(zbuf + eocd + 16);
    if (cd_off >= fsz) {
        free(zbuf);
        return false;
    }

    x48_hal_mkdir_p(dst_dir);
    int extracted_count = 0;
    size_t pos = cd_off;

    for (uint16_t idx = 0; idx < num_entries; idx++) {
        if (pos + 46 > fsz || rd_le32(zbuf + pos) != 0x02014b50u)
            break;
        uint16_t method  = rd_le16(zbuf + pos + 10);
        uint32_t comp_sz = rd_le32(zbuf + pos + 20);
        uint32_t uncp_sz = rd_le32(zbuf + pos + 24);
        uint16_t fn_len  = rd_le16(zbuf + pos + 28);
        uint16_t ex_len  = rd_le16(zbuf + pos + 30);
        uint16_t cm_len  = rd_le16(zbuf + pos + 32);
        uint32_t lh_off  = rd_le32(zbuf + pos + 42);

        if (pos + 46 + fn_len + ex_len + cm_len > fsz)
            break;

        char name[512];
        size_t copy_len = (fn_len < sizeof(name) - 1) ? fn_len : (sizeof(name) - 1);
        memcpy(name, zbuf + pos + 46, copy_len);
        name[copy_len] = '\0';
        pos += 46 + fn_len + ex_len + cm_len;

        /* Skip directories and reject path traversal */
        if (copy_len == 0 || name[copy_len - 1] == '/' || name[copy_len - 1] == '\\')
            continue;
        if (strstr(name, "..") != NULL)
            continue;

        /* Flatten to basename inside dst_dir */
        const char *base = name;
        for (const char *p = name; *p; p++) {
            if (*p == '/' || *p == '\\')
                base = p + 1;
        }
        if (!base[0])
            continue;

        if (lh_off + 30 > fsz || rd_le32(zbuf + lh_off) != 0x04034b50u)
            continue;
        uint16_t l_fn = rd_le16(zbuf + lh_off + 26);
        uint16_t l_ex = rd_le16(zbuf + lh_off + 28);
        size_t data_off = (size_t)lh_off + 30 + l_fn + l_ex;
        if (data_off + comp_sz > fsz)
            continue;

        char out_path[1024];
        snprintf(out_path, sizeof(out_path), "%s\\%s", dst_dir, base);

        if (method == 0) {
            /* Stored (uncompressed) */
            FILE *ofp = fopen(out_path, "wb");
            if (ofp) {
                if (fwrite(zbuf + data_off, 1, comp_sz, ofp) == comp_sz)
                    extracted_count++;
                fclose(ofp);
            }
        } else if (method == 8 && uncp_sz <= 16 * 1024 * 1024) {
            /* Deflate via statically linked zlib */
            uint8_t *out_buf = (uint8_t *)malloc(uncp_sz > 0 ? uncp_sz : 1);
            if (!out_buf)
                continue;
            z_stream zs;
            memset(&zs, 0, sizeof(zs));
            zs.next_in   = zbuf + data_off;
            zs.avail_in  = (uInt)comp_sz;
            zs.next_out  = out_buf;
            zs.avail_out = (uInt)uncp_sz;
            if (inflateInit2(&zs, -MAX_WBITS) == Z_OK) {
                int zret = inflate(&zs, Z_FINISH);
                inflateEnd(&zs);
                if (zret == Z_STREAM_END || zret == Z_OK) {
                    FILE *ofp = fopen(out_path, "wb");
                    if (ofp) {
                        if (fwrite(out_buf, 1, zs.total_out, ofp) == zs.total_out)
                            extracted_count++;
                        fclose(ofp);
                    }
                }
            }
            free(out_buf);
        }
    }

    free(zbuf);
    return extracted_count > 0;
}

static HANDLE g_single_instance_mutex = NULL;

static BOOL CALLBACK
win32_focus_xway48_cb(HWND hwnd, LPARAM lparam)
{
    (void)lparam;
    if (!IsWindowVisible(hwnd))
        return TRUE;
    wchar_t title[128] = { 0 };
    if (GetWindowTextW(hwnd, title, 128) > 0 && wcsncmp(title, L"XWay48", 6) == 0) {
        if (IsIconic(hwnd))
            ShowWindow(hwnd, SW_RESTORE);
        SetForegroundWindow(hwnd);
        return FALSE;
    }
    return TRUE;
}

bool
x48_hal_acquire_single_instance(void)
{
    if (g_single_instance_mutex != NULL)
        return true;

    HANDLE h = CreateMutexW(NULL, TRUE, L"Local\\XWay48_SingleInstance");
    DWORD err = GetLastError();
    if (h == NULL)
        return true;

    if (err == ERROR_ALREADY_EXISTS) {
        CloseHandle(h);
        EnumWindows(win32_focus_xway48_cb, 0);
        return false;
    }

    g_single_instance_mutex = h;
    return true;
}

void
x48_hal_release_single_instance(void)
{
    if (g_single_instance_mutex != NULL) {
        ReleaseMutex(g_single_instance_mutex);
        CloseHandle(g_single_instance_mutex);
        g_single_instance_mutex = NULL;
    }
}

bool
x48_hal_open_uri(const char *uri)
{
    if (!uri || !uri[0])
        return false;

    int wlen = MultiByteToWideChar(CP_UTF8, 0, uri, -1, NULL, 0);
    if (wlen <= 0)
        return false;
    wchar_t *wuri = (wchar_t *)malloc((size_t)wlen * sizeof(wchar_t));
    if (!wuri)
        return false;
    MultiByteToWideChar(CP_UTF8, 0, uri, -1, wuri, wlen);

    const wchar_t *target = wuri;
    wchar_t local_path[4096];
    if (wcsncmp(wuri, L"file://", 7) == 0) {
        DWORD out_len = (DWORD)(sizeof(local_path) / sizeof(local_path[0]));
        if (SUCCEEDED(PathCreateFromUrlW(wuri, local_path, &out_len, 0))) {
            target = local_path;
        }
    }

    HRESULT hr = CoInitializeEx(NULL, COINIT_APARTMENTTHREADED | COINIT_DISABLE_OLE1DDE);
    HINSTANCE res = ShellExecuteW(NULL, L"open", target, NULL, NULL, SW_SHOWNORMAL);
    if (SUCCEEDED(hr))
        CoUninitialize();

    free(wuri);
    return ((INT_PTR)res > 32);
}

/*
 * Static GTK3 MinGW-w64 proxy-libintl bridge:
 * Forward GLib's g_libintl_* symbols to static libintl.a.
 */
extern char *libintl_bindtextdomain(const char *domainname, const char *dirname);
extern char *libintl_bind_textdomain_codeset(const char *domainname, const char *codeset);
extern char *libintl_dngettext(const char *domainname, const char *msgid1,
                               const char *msgid2, unsigned long int n);

char *
g_libintl_bindtextdomain(const char *domainname, const char *dirname)
{
    return libintl_bindtextdomain(domainname, dirname);
}

char *
g_libintl_bind_textdomain_codeset(const char *domainname, const char *codeset)
{
    return libintl_bind_textdomain_codeset(domainname, codeset);
}

char *
g_libintl_dngettext(const char *domainname, const char *msgid1,
                    const char *msgid2, unsigned long int n)
{
    return libintl_dngettext(domainname, msgid1, msgid2, n);
}
