/*
 *  XWay48 — Native Wayland HP 48SX/48GX Saturn Calculator Emulator
 *  Copyright (C) 1994  Eddie C. Dost  (ecd@dressler.de)
 *  Copyright (C) 2026  Sergio Melas   (sergiomelas@gmail.com)
 *
 *  Zone 3B: Linux Wire/IR Serial Driver (Unix98 /dev/ptmx PTY)
 *  Implements hal/Interfaces/x48_serial_hal.h.
 *
 *  This program is free software; you can redistribute it and/or modify
 *  it under the terms of the GNU General Public License as published by
 *  the Free Software Foundation; either version 2 of the License, or
 *  (at your option) any later version.
 */

#ifndef _GNU_SOURCE
#define _GNU_SOURCE
#endif

#include "global.h"

#include <errno.h>
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/select.h>
#include <termios.h>
#include <unistd.h>

#include "hp48.h"
#include "device.h"
#include "hp48_emu.h"
#include "resources.h"
#include "x48_frontend.h"

static int   wire_fd = -1;
static int   ir_fd = -1;
static int   ttyp = -1;
static char *wire_name = NULL;
static char *ir_name = NULL;

extern int rece_instr;

static void
update_connection_display(void)
{
    if (wire_fd == -1 && wire_name) {
        free(wire_name);
        wire_name = NULL;
    }
    if (ir_fd == -1 && ir_name) {
        free(ir_name);
        ir_name = NULL;
    }
    x48_fe_set_connections(wire_name, ir_name);
}

int
x48_hal_serial_init(void)
{
    char tty_dev_name[128];
    struct termios ttybuf;
    memset(&ttybuf, 0, sizeof(ttybuf));

    wire_fd = -1;
    ttyp = -1;
    if (useTerminal) {
        wire_fd = open("/dev/ptmx", O_RDWR | O_NONBLOCK, 0666);
        if (wire_fd >= 0) {
            if (grantpt(wire_fd) == 0 && unlockpt(wire_fd) == 0 &&
                ptsname_r(wire_fd, tty_dev_name, sizeof(tty_dev_name)) == 0) {
                ttyp = open(tty_dev_name, O_RDWR | O_NONBLOCK, 0666);
                if (ttyp >= 0) {
                    if (tcgetattr(ttyp, &ttybuf) == 0) {
                        cfmakeraw(&ttybuf);
                        cfsetispeed(&ttybuf, B9600);
                        cfsetospeed(&ttybuf, B9600);
                        tcsetattr(ttyp, TCSANOW, &ttybuf);
                    }
                    wire_name = strdup(tty_dev_name);
                }
            }
        }
    }

    ir_fd = -1;
    if (useSerial && serialLine && serialLine[0]) {
        ir_fd = open(serialLine, O_RDWR | O_NONBLOCK, 0666);
        if (ir_fd >= 0) {
            if (tcgetattr(ir_fd, &ttybuf) == 0) {
                cfmakeraw(&ttybuf);
                cfsetispeed(&ttybuf, B9600);
                cfsetospeed(&ttybuf, B9600);
                tcsetattr(ir_fd, TCSANOW, &ttybuf);
            }
            ir_name = strdup(serialLine);
        }
    }

    update_connection_display();
    return 1;
}

void
x48_hal_serial_baud(int baud)
{
    static const speed_t speeds[8] = {
        B1200, B19200, B2400, B38400, B4800, B9600, B9600, B9600
    };
    speed_t spd = speeds[baud & 0x7];
    struct termios ttybuf;

    if (ttyp >= 0 && tcgetattr(ttyp, &ttybuf) == 0) {
        cfsetispeed(&ttybuf, spd);
        cfsetospeed(&ttybuf, spd);
        tcsetattr(ttyp, TCSANOW, &ttybuf);
    }
    if (ir_fd >= 0 && tcgetattr(ir_fd, &ttybuf) == 0) {
        cfsetispeed(&ttybuf, spd);
        cfsetospeed(&ttybuf, spd);
        tcsetattr(ir_fd, TCSANOW, &ttybuf);
    }
}

void
x48_hal_serial_transmit(void)
{
    unsigned char ch = (unsigned char)saturn.tbr;
    if (saturn.ir_ctrl & 0x04) {
        if (ir_fd >= 0) {
            if (write(ir_fd, &ch, 1) < 0 && errno != EAGAIN) {
                close(ir_fd);
                ir_fd = -1;
                update_connection_display();
            }
        }
    } else if (wire_fd >= 0) {
        if (write(wire_fd, &ch, 1) < 0 && errno != EAGAIN) {
            close(wire_fd);
            wire_fd = -1;
            update_connection_display();
        }
    }
    saturn.tcs &= 0x0e;
    if (saturn.io_ctrl & 0x04) {
        do_interupt();
    }
}

void
x48_hal_serial_receive(void)
{
    int fd = (saturn.ir_ctrl & 0x04) ? ir_fd : wire_fd;
    if (fd < 0)
        return;

    fd_set rfds;
    struct timeval tv = { 0, 0 };
    FD_ZERO(&rfds);
    FD_SET(fd, &rfds);
    if (select(fd + 1, &rfds, NULL, NULL, &tv) > 0 && FD_ISSET(fd, &rfds)) {
        unsigned char ch = 0;
        ssize_t n = read(fd, &ch, 1);
        if (n == 1) {
            saturn.rbr = ch;
            saturn.rcs |= 0x01;
            rece_instr = 0;
            if (saturn.io_ctrl & 0x02) {
                do_interupt();
            }
        }
    }
}
