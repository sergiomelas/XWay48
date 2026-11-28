/*
 *  XWay48 — Native FreeBSD HP 48SX/48GX Saturn Calculator Emulator
 *  Copyright (C) 2026 Sergio Melas <sergiomelas@gmail.com>
 *
 *  Zone 3C: FreeBSD OS Runtime Driver (implements x48_runtime_hal.h)
 *  Zero /proc, zero /sys, strictly base FreeBSD POSIX APIs.
 *
 *  This program is free software; you can redistribute it and/or modify
 *  it under the terms of the GNU General Public License as published by
 *  the Free Software Foundation; either version 3 of the License, or
 *  (at your option) any later version.
 */

#include "x48_runtime_hal.h"

#include <fcntl.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/file.h>
#include <sys/stat.h>
#include <sys/time.h>
#include <sys/wait.h>
#include <time.h>
#include <unistd.h>

static void (*g_quit_cb)(void) = NULL;

static void
bsd_signal_handler(int sig)
{
    if ((sig == SIGINT || sig == SIGTERM) && g_quit_cb) {
        g_quit_cb();
    }
}

int64_t
x48_hal_monotonic_ns(void)
{
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return (int64_t)ts.tv_sec * 1000000000LL + (int64_t)ts.tv_nsec;
}

void
x48_hal_sleep_ns(int64_t ns)
{
    if (ns <= 0)
        return;
    struct timespec ts;
    ts.tv_sec  = (time_t)(ns / 1000000000LL);
    ts.tv_nsec = (long)(ns % 1000000000LL);
    nanosleep(&ts, NULL);
}

void
x48_hal_wall_time(int64_t *out_sec, int32_t *out_usec)
{
    struct timeval tv;
    gettimeofday(&tv, NULL);
    if (out_sec)  *out_sec  = (int64_t)tv.tv_sec;
    if (out_usec) *out_usec = (int32_t)tv.tv_usec;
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
        if (*p == '/') {
            *p = '\0';
            mkdir(tmp, 0755);
            *p = '/';
        }
    }
    mkdir(tmp, 0755);
}

bool
x48_hal_get_legacy_hp48_dir(char *out_path, size_t out_size)
{
    const char *home = getenv("HOME");
    if (!home || !home[0] || !out_path || out_size == 0)
        return false;
    snprintf(out_path, out_size, "%s/.hp48", home);
    return true;
}

bool
x48_hal_is_absolute_path(const char *path)
{
    return path && path[0] == '/';
}

void
x48_hal_join_user_rel_path(const char *rel, char *out_path, size_t out_size)
{
    const char *home = getenv("HOME");
    snprintf(out_path, out_size, "%s/%s", home && home[0] ? home : "/tmp", rel ? rel : "");
}

void
x48_hal_install_quit_signals(void (*on_quit)(void))
{
    g_quit_cb = on_quit;
    struct sigaction sa;
    memset(&sa, 0, sizeof(sa));
    sa.sa_handler = bsd_signal_handler;
    sigemptyset(&sa.sa_mask);
    sigaction(SIGINT, &sa, NULL);
    sigaction(SIGTERM, &sa, NULL);
    signal(SIGPIPE, SIG_IGN);
}

static bool
run_posix_cmd(char *const argv[])
{
    pid_t pid = fork();
    if (pid < 0)
        return false;
    if (pid == 0) {
        int devnull = open("/dev/null", O_RDWR);
        if (devnull >= 0) {
            dup2(devnull, STDOUT_FILENO);
            dup2(devnull, STDERR_FILENO);
            close(devnull);
        }
        execvp(argv[0], argv);
        _exit(127);
    }
    int status = 0;
    if (waitpid(pid, &status, 0) < 0)
        return false;
    return WIFEXITED(status) && WEXITSTATUS(status) == 0;
}

bool
x48_hal_download_file(const char *url, const char *dst_path)
{
    if (!url || !url[0] || !dst_path || !dst_path[0])
        return false;
    char *const fetch_argv[] = {
        "fetch", "-q", "-T", "30", "-o", (char *)dst_path, (char *)url, NULL
    };
    if (run_posix_cmd(fetch_argv))
        return true;
    char *const curl_argv[] = {
        "curl", "-fsSL", "--max-time", "30", "-o", (char *)dst_path, (char *)url, NULL
    };
    return run_posix_cmd(curl_argv);
}

bool
x48_hal_extract_zip(const char *zip_path, const char *dst_dir)
{
    if (!zip_path || !zip_path[0] || !dst_dir || !dst_dir[0])
        return false;
    char *const unzip_argv[] = {
        "unzip", "-oq", (char *)zip_path, "-d", (char *)dst_dir, NULL
    };
    if (run_posix_cmd(unzip_argv))
        return true;
    char *const tar_argv[] = {
        "tar", "-xf", (char *)zip_path, "-C", (char *)dst_dir, NULL
    };
    return run_posix_cmd(tar_argv);
}

static int g_single_instance_fd = -1;

bool
x48_hal_acquire_single_instance(void)
{
    if (g_single_instance_fd >= 0)
        return true;

    const char *rt = getenv("XDG_RUNTIME_DIR");
    if (!rt || !rt[0])
        rt = "/tmp";

    char lock_path[512];
    snprintf(lock_path, sizeof(lock_path), "%s/xway48-%lu.lock",
             rt, (unsigned long)geteuid());

    int fd = open(lock_path, O_CREAT | O_RDWR | O_CLOEXEC, 0600);
    if (fd < 0)
        return true;

    if (flock(fd, LOCK_EX | LOCK_NB) != 0) {
        close(fd);
        return false;
    }
    g_single_instance_fd = fd;
    return true;
}

void
x48_hal_release_single_instance(void)
{
    if (g_single_instance_fd >= 0) {
        flock(g_single_instance_fd, LOCK_UN);
        close(g_single_instance_fd);
        g_single_instance_fd = -1;
    }
}

bool
x48_hal_open_uri(const char *uri)
{
    if (!uri || !uri[0])
        return false;

    pid_t pid = fork();
    if (pid < 0)
        return false;
    if (pid == 0) {
        pid_t pid2 = fork();
        if (pid2 == 0) {
            setsid();
            int devnull = open("/dev/null", O_RDWR);
            if (devnull >= 0) {
                dup2(devnull, STDIN_FILENO);
                dup2(devnull, STDOUT_FILENO);
                dup2(devnull, STDERR_FILENO);
                if (devnull > 2)
                    close(devnull);
            }
            char *const xdg_argv[] = { "xdg-open", (char *)uri, NULL };
            execvp("xdg-open", xdg_argv);
            char *const gio_argv[] = { "gio", "open", (char *)uri, NULL };
            execvp("gio", gio_argv);
            _exit(127);
        }
        _exit(0);
    }
    int status = 0;
    (void)waitpid(pid, &status, 0);
    return true;
}
