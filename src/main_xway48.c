/*
 *  XWay48 — Native Wayland HP 48SX/48GX Saturn Calculator Emulator
 *  Copyright (C) 1994  Eddie C. Dost  (ecd@dressler.de)
 *  Copyright (C) 2026  Sergio Melas   (sergiomelas@gmail.com)
 *
 *  Clean XWay48 Entry Point (Zero X11, Zero SIGALRM / setitimer)
 *
 *  This program is free software; you can redistribute it and/or modify
 *  it under the terms of the GNU General Public License as published by
 *  the Free Software Foundation; either version 2 of the License, or
 *  (at your option) any later version.
 */

#include "global.h"

#include <locale.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "core/cli_options.h"
#include "debugger.h"
#include "hp48.h"
#include "resources.h"
#include "romio.h"
#include "x48_frontend.h"

char *progname = "xway48";
char *res_name = "xway48";
char *res_class = "XWay48";

int    saved_argc = 0;
char **saved_argv = NULL;

saturn_t saturn;

int
main(int argc, char **argv)
{
    setlocale(LC_ALL, "C");

    const char *slash = strrchr(argv[0], '/');
    const char *bslash = strrchr(argv[0], '\\');
    const char *sep = (bslash && (!slash || bslash > slash)) ? bslash : slash;
    progname = sep ? (char *)(sep + 1) : argv[0];
    saved_argc = argc;
    saved_argv = argv;

    int cli_rc = x48_parse_cli_options(argc, argv);
    if (cli_rc > 0)
        return 0;
    if (cli_rc < 0)
        return 1;

    if (!x48_hal_acquire_single_instance()) {
        x48_fe_notify_running_instance();
        fprintf(stderr, "%s: another instance is already running.\n", progname);
        return 0;
    }

    x48_hal_install_quit_signals(x48_core_request_quit);

    init_emulator();

    x48_model_t model = opt_gx ? X48_MODEL_GX : X48_MODEL_SX;
    if (x48_fe_init(argc, argv, model) < 0) {
        fprintf(stderr, "%s: failed to initialize frontend\n", progname);
        x48_hal_release_single_instance();
        return 1;
    }

    init_active_stuff();

    while (!x48_fe_quit_requested()) {
        if (!exec_flags)
            emulate();
        else
            emulate_debug();

        if (!x48_fe_quit_requested())
            debug();
    }

    exit_emulator();
    x48_fe_shutdown();
    x48_hal_release_single_instance();
    return 0;
}
