/*
 *  XWay48 — Native Wayland HP 48SX/48GX Saturn Calculator Emulator
 *  Copyright (C) 2026 Sergio Melas <sergiomelas@gmail.com>
 *
 *  Zone 1: Portable getopt_long CLI Options Parser (replaces X11 XrmDatabase)
 *
 *  This program is free software; you can redistribute it and/or modify
 *  it under the terms of the GNU General Public License as published by
 *  the Free Software Foundation; either version 2 of the License, or
 *  (at your option) any later version.
 */

#include "global.h"

#include <getopt.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "cli_options.h"
#include "disasm.h"
#include "resources.h"

/* Core configuration globals (previously defined in X11 resources.c) */
int   verbose = 0;
int   quiet = 0;
int   useTerminal = 1;
int   useSerial = 0;
int   useXShm = 0;
int   useDebugger = 0;
int   netbook = 0;
int   throttle = 1;
int   initialize = 0;
int   resetOnStartup = 0;
char *serialLine = NULL;
char *romFileName = NULL;
char *homeDirectory = NULL;

void
usage(void)
{
    fprintf(stdout,
        "\nXWay48 %d.%d.%d — Native Wayland HP 48SX/48GX Saturn Emulator\n"
        "Based on x48 (Copyright 1994-2005 Eddie C. Dost); Wayland port (C) 2026 Sergio Melas.\n\n"
        "Usage:\n  %s [OPTIONS]\n\n"
        "Options:\n"
        "  -h, --help                Show this help message and exit\n"
        "  -V, --version             Print version information and exit\n"
        "  -r, --rom <file>          Path to HP 48SX / HP 48GX ROM image\n"
        "  -H, --home <dir>          State directory (default: .hp48 or XDG data dir)\n"
        "  -i, --initialize          Initialize fresh calculator state from ROM\n"
        "      --reset               Perform warm reset (PC = 0) on startup\n"
        "  -t, --throttle            Pace CPU speed closer to real HP 48 hardware\n"
        "      --terminal            Enable Unix98 PTY wire serial link (default)\n"
        "      --no-terminal         Disable PTY wire serial link\n"
        "      --serial              Enable IR serial device\n"
        "      --line <device>       Serial device path for IR connection\n"
        "      --debug               Enable interactive CLI Saturn debugger\n"
        "      --disasm <mode>       Disassembler mnemonics ('HP' or 'class')\n"
        "  -v, --verbose             Enable verbose diagnostic logging\n"
        "  -q, --quiet               Suppress non-essential messages\n\n",
        VERSION_MAJOR, VERSION_MINOR, PATCHLEVEL,
        progname ? progname : "xway48");
}

void
show_version(void)
{
    fprintf(stdout, "XWay48 %d.%d.%d (compiled %s)\n",
            VERSION_MAJOR, VERSION_MINOR, PATCHLEVEL, COMPILE_TIME);
}

int
x48_parse_cli_options(int argc, char **argv)
{
    static const struct option long_opts[] = {
        { "help",        no_argument,       NULL, 'h' },
        { "version",     no_argument,       NULL, 'V' },
        { "rom",         required_argument, NULL, 'r' },
        { "home",        required_argument, NULL, 'H' },
        { "initialize",  no_argument,       NULL, 'i' },
        { "reset",       no_argument,       NULL, 1001 },
        { "throttle",    no_argument,       NULL, 't' },
        { "terminal",    no_argument,       NULL, 1002 },
        { "no-terminal", no_argument,       NULL, 1003 },
        { "serial",      no_argument,       NULL, 1004 },
        { "line",        required_argument, NULL, 1005 },
        { "debug",       no_argument,       NULL, 1006 },
        { "disasm",      required_argument, NULL, 1007 },
        { "verbose",     no_argument,       NULL, 'v' },
        { "quiet",       no_argument,       NULL, 'q' },
        { NULL,          0,                 NULL, 0 }
    };

    /* Sensible defaults (homeDirectory NULL -> XDG/AppData default + read-only ~/.hp48 migration) */
    homeDirectory = NULL;
    romFileName = NULL;
    serialLine = "/dev/ttyS0";
    disassembler_mode = CLASS_MNEMONICS;

    int opt;
    while ((opt = getopt_long(argc, argv, "hVr:H:itvq", long_opts, NULL)) != -1) {
        switch (opt) {
            case 'h':
                usage();
                return 1;
            case 'V':
                show_version();
                return 1;
            case 'r':
                romFileName = optarg;
                break;
            case 'H':
                homeDirectory = optarg;
                break;
            case 'i':
                initialize = 1;
                break;
            case 1001:
                resetOnStartup = 1;
                break;
            case 't':
                throttle = 1;
                break;
            case 1002:
                useTerminal = 1;
                break;
            case 1003:
                useTerminal = 0;
                break;
            case 1004:
                useSerial = 1;
                break;
            case 1005:
                serialLine = optarg;
                break;
            case 1006:
                useDebugger = 1;
                break;
            case 1007:
                if (strcmp(optarg, "HP") == 0 || strcmp(optarg, "hp") == 0)
                    disassembler_mode = HP_MNEMONICS;
                else
                    disassembler_mode = CLASS_MNEMONICS;
                break;
            case 'v':
                verbose = 1;
                break;
            case 'q':
                quiet = 1;
                break;
            default:
                usage();
                return -1;
        }
    }

    return 0;
}
