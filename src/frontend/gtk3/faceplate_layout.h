/*
 *  XWay48 — Native Wayland HP 48SX/48GX Saturn Calculator Emulator
 *  Copyright (C) 1994  Eddie C. Dost  (ecd@dressler.de)
 *  Copyright (C) 2026  Sergio Melas   (sergiomelas@gmail.com)
 *
 *  Zone 3: Declarative 49-Button HP 48SX & HP 48GX Faceplate Geometry
 *  Exact logical coordinates & labels ported from upstream x48_x11.c.
 *
 *  This program is free software; you can redistribute it and/or modify
 *  it under the terms of the GNU General Public License as published by
 *  the Free Software Foundation; either version 2 of the License, or
 *  (at your option) any later version.
 */

#ifndef X48_FACEPLATE_LAYOUT_H
#define X48_FACEPLATE_LAYOUT_H

#include <stdbool.h>
#include <stddef.h>

#define X48_NUM_BUTTONS 49

typedef enum {
    KEY_STYLE_NORMAL = 0,
    KEY_STYLE_MENU,      /* Top row A..F softkeys */
    KEY_STYLE_DIGIT,     /* Large white digit/operator face */
    KEY_STYLE_ENTER,     /* Wide ENTER key */
    KEY_STYLE_LSHIFT,    /* Orange (SX) / Purple (GX) Left-Shift */
    KEY_STYLE_RSHIFT     /* Blue (SX) / Green (GX) Right-Shift */
} x48_key_style_t;

typedef struct {
    int             x;
    int             y;
    int             w;
    int             h;
    x48_key_style_t style;
    const char     *label;      /* Primary face label */
    const char     *alpha;      /* Alpha letter (bottom-right) */
    const char     *left;       /* Left-shift label (top-left/center) */
    const char     *right;      /* Right-shift label (top-right) */
    const char     *sub;        /* Sub-label below key (ATTN / CANCEL) */
    bool            boxed_left; /* SX boxed menu-group shift label */
} x48_button_desc_t;

static const x48_button_desc_t hp48_buttons_sx[X48_NUM_BUTTONS] = {
    /* Row 0: Soft menu keys A..F */
    {   0,   0, 36, 23, KEY_STYLE_MENU,   "",      "A", NULL,      NULL,      NULL,   false },
    {  50,   0, 36, 23, KEY_STYLE_MENU,   "",      "B", NULL,      NULL,      NULL,   false },
    { 100,   0, 36, 23, KEY_STYLE_MENU,   "",      "C", NULL,      NULL,      NULL,   false },
    { 150,   0, 36, 23, KEY_STYLE_MENU,   "",      "D", NULL,      NULL,      NULL,   false },
    { 200,   0, 36, 23, KEY_STYLE_MENU,   "",      "E", NULL,      NULL,      NULL,   false },
    { 250,   0, 36, 23, KEY_STYLE_MENU,   "",      "F", NULL,      NULL,      NULL,   false },

    /* Row 1: MTH..NXT */
    {   0,  50, 36, 26, KEY_STYLE_NORMAL, "MTH",   "G", "PRINT",   NULL,      NULL,   true  },
    {  50,  50, 36, 26, KEY_STYLE_NORMAL, "PRG",   "H", "I/O",     NULL,      NULL,   true  },
    { 100,  50, 36, 26, KEY_STYLE_NORMAL, "CST",   "I", "MODES",   NULL,      NULL,   true  },
    { 150,  50, 36, 26, KEY_STYLE_NORMAL, "VAR",   "J", "MEMORY",  NULL,      NULL,   true  },
    { 200,  50, 36, 26, KEY_STYLE_NORMAL, "▲",     "K", "LIBRARY", NULL,      NULL,   true  },
    { 250,  50, 36, 26, KEY_STYLE_NORMAL, "NXT",   "L", "PREV",    NULL,      NULL,   false },

    /* Row 2: '..RIGHT */
    {   0, 100, 36, 26, KEY_STYLE_NORMAL, "'",     "M", "UP",      "HOME",    NULL,   false },
    {  50, 100, 36, 26, KEY_STYLE_NORMAL, "STO",   "N", "DEF",     "RCL",     NULL,   false },
    { 100, 100, 36, 26, KEY_STYLE_NORMAL, "EVAL",  "O", "→Q",      "→NUM",    NULL,   false },
    { 150, 100, 36, 26, KEY_STYLE_NORMAL, "◀",     "P", "GRAPH",   NULL,      NULL,   false },
    { 200, 100, 36, 26, KEY_STYLE_NORMAL, "▼",     "Q", "REVIEW",  NULL,      NULL,   false },
    { 250, 100, 36, 26, KEY_STYLE_NORMAL, "▶",     "R", "SWAP",    NULL,      NULL,   false },

    /* Row 3: SIN..1/x */
    {   0, 150, 36, 26, KEY_STYLE_NORMAL, "SIN",   "S", "ASIN",    "∂",       NULL,   false },
    {  50, 150, 36, 26, KEY_STYLE_NORMAL, "COS",   "T", "ACOS",    "∫",       NULL,   false },
    { 100, 150, 36, 26, KEY_STYLE_NORMAL, "TAN",   "U", "ATAN",    "Σ",       NULL,   false },
    { 150, 150, 36, 26, KEY_STYLE_NORMAL, "√x",    "V", "x²",      "x√y",     NULL,   false },
    { 200, 150, 36, 26, KEY_STYLE_NORMAL, "yˣ",    "W", "10ˣ",     "LOG",     NULL,   false },
    { 250, 150, 36, 26, KEY_STYLE_NORMAL, "1/x",   "X", "eˣ",      "LN",      NULL,   false },

    /* Row 4: ENTER..BS */
    {   0, 200, 86, 26, KEY_STYLE_ENTER,  "ENTER", NULL, "EQUATION", "MATRIX", NULL,  false },
    { 100, 200, 36, 26, KEY_STYLE_NORMAL, "+/-",   "Y", "EDIT",    "VISIT",   NULL,   false },
    { 150, 200, 36, 26, KEY_STYLE_NORMAL, "EEX",   "Z", "2D",      "3D",      NULL,   false },
    { 200, 200, 36, 26, KEY_STYLE_NORMAL, "DEL",   NULL, "PURGE",  NULL,      NULL,   false },
    { 250, 200, 36, 26, KEY_STYLE_NORMAL, "←",     NULL, "DROP",   "CLR",     NULL,   false },

    /* Row 5: ALPHA, 7, 8, 9, / */
    {   0, 250, 36, 26, KEY_STYLE_NORMAL, "α",     NULL, "USR",    "ENTRY",   NULL,   false },
    {  60, 250, 46, 26, KEY_STYLE_DIGIT,  "7",     NULL, "SOLVE",  NULL,      NULL,   true  },
    { 120, 250, 46, 26, KEY_STYLE_DIGIT,  "8",     NULL, "PLOT",   NULL,      NULL,   true  },
    { 180, 250, 46, 26, KEY_STYLE_DIGIT,  "9",     NULL, "ALGEBRA",NULL,      NULL,   true  },
    { 240, 250, 46, 26, KEY_STYLE_DIGIT,  "÷",     NULL, "( )",    "#",       NULL,   false },

    /* Row 6: LSHIFT, 4, 5, 6, * */
    {   0, 300, 36, 26, KEY_STYLE_LSHIFT, "↰",     NULL, NULL,     NULL,      NULL,   false },
    {  60, 300, 46, 26, KEY_STYLE_DIGIT,  "4",     NULL, "TIME",   NULL,      NULL,   true  },
    { 120, 300, 46, 26, KEY_STYLE_DIGIT,  "5",     NULL, "STAT",   NULL,      NULL,   true  },
    { 180, 300, 46, 26, KEY_STYLE_DIGIT,  "6",     NULL, "UNITS",  NULL,      NULL,   true  },
    { 240, 300, 46, 26, KEY_STYLE_DIGIT,  "×",     NULL, "[ ]",    "_",       NULL,   false },

    /* Row 7: RSHIFT, 1, 2, 3, - */
    {   0, 350, 36, 26, KEY_STYLE_RSHIFT, "↱",     NULL, NULL,     NULL,      NULL,   false },
    {  60, 350, 46, 26, KEY_STYLE_DIGIT,  "1",     NULL, "RAD",    "POLAR",   NULL,   false },
    { 120, 350, 46, 26, KEY_STYLE_DIGIT,  "2",     NULL, "STACK",  "ARG",     NULL,   false },
    { 180, 350, 46, 26, KEY_STYLE_DIGIT,  "3",     NULL, "CMD",    "MENU",    NULL,   false },
    { 240, 350, 46, 26, KEY_STYLE_DIGIT,  "−",     NULL, "« »",    "\" \"",   NULL,   false },

    /* Row 8: ON, 0, ., SPC, + */
    {   0, 400, 36, 26, KEY_STYLE_NORMAL, "ON",    NULL, "CONT",   "OFF",     "ATTN", false },
    {  60, 400, 46, 26, KEY_STYLE_DIGIT,  "0",     NULL, "=",      "→",       NULL,   false },
    { 120, 400, 46, 26, KEY_STYLE_DIGIT,  ".",     NULL, ",",      "↵",       NULL,   false },
    { 180, 400, 46, 26, KEY_STYLE_NORMAL, "SPC",   NULL, "π",      "∠",       NULL,   false },
    { 240, 400, 46, 26, KEY_STYLE_DIGIT,  "+",     NULL, "{ }",    ": :",     NULL,   false }
};

static const x48_button_desc_t hp48_buttons_gx[X48_NUM_BUTTONS] = {
    /* Row 0: Soft menu keys A..F */
    {   0,   0, 36, 23, KEY_STYLE_MENU,   "",      "A", NULL,      NULL,      NULL,     false },
    {  50,   0, 36, 23, KEY_STYLE_MENU,   "",      "B", NULL,      NULL,      NULL,     false },
    { 100,   0, 36, 23, KEY_STYLE_MENU,   "",      "C", NULL,      NULL,      NULL,     false },
    { 150,   0, 36, 23, KEY_STYLE_MENU,   "",      "D", NULL,      NULL,      NULL,     false },
    { 200,   0, 36, 23, KEY_STYLE_MENU,   "",      "E", NULL,      NULL,      NULL,     false },
    { 250,   0, 36, 23, KEY_STYLE_MENU,   "",      "F", NULL,      NULL,      NULL,     false },

    /* Row 1: MTH..NXT */
    {   0,  50, 36, 26, KEY_STYLE_NORMAL, "MTH",   "G", "RAD",     "POLAR",   NULL,     false },
    {  50,  50, 36, 26, KEY_STYLE_NORMAL, "PRG",   "H", NULL,      "CHARS",   NULL,     false },
    { 100,  50, 36, 26, KEY_STYLE_NORMAL, "CST",   "I", NULL,      "MODES",   NULL,     false },
    { 150,  50, 36, 26, KEY_STYLE_NORMAL, "VAR",   "J", NULL,      "MEMORY",  NULL,     false },
    { 200,  50, 36, 26, KEY_STYLE_NORMAL, "▲",     "K", NULL,      "STACK",   NULL,     false },
    { 250,  50, 36, 26, KEY_STYLE_NORMAL, "NXT",   "L", "PREV",    "MENU",    NULL,     false },

    /* Row 2: '..RIGHT */
    {   0, 100, 36, 26, KEY_STYLE_NORMAL, "'",     "M", "UP",      "HOME",    NULL,     false },
    {  50, 100, 36, 26, KEY_STYLE_NORMAL, "STO",   "N", "DEF",     "RCL",     NULL,     false },
    { 100, 100, 36, 26, KEY_STYLE_NORMAL, "EVAL",  "O", "→NUM",    "UNDO",    NULL,     false },
    { 150, 100, 36, 26, KEY_STYLE_NORMAL, "◀",     "P", "PICTURE", NULL,      NULL,     false },
    { 200, 100, 36, 26, KEY_STYLE_NORMAL, "▼",     "Q", "VIEW",    NULL,      NULL,     false },
    { 250, 100, 36, 26, KEY_STYLE_NORMAL, "▶",     "R", "SWAP",    NULL,      NULL,     false },

    /* Row 3: SIN..1/x */
    {   0, 150, 36, 26, KEY_STYLE_NORMAL, "SIN",   "S", "ASIN",    "∂",       NULL,     false },
    {  50, 150, 36, 26, KEY_STYLE_NORMAL, "COS",   "T", "ACOS",    "∫",       NULL,     false },
    { 100, 150, 36, 26, KEY_STYLE_NORMAL, "TAN",   "U", "ATAN",    "Σ",       NULL,     false },
    { 150, 150, 36, 26, KEY_STYLE_NORMAL, "√x",    "V", "x²",      "x√y",     NULL,     false },
    { 200, 150, 36, 26, KEY_STYLE_NORMAL, "yˣ",    "W", "10ˣ",     "LOG",     NULL,     false },
    { 250, 150, 36, 26, KEY_STYLE_NORMAL, "1/x",   "X", "eˣ",      "LN",      NULL,     false },

    /* Row 4: ENTER..BS */
    {   0, 200, 86, 26, KEY_STYLE_ENTER,  "ENTER", NULL, "EQUATION", "MATRIX", NULL,    false },
    { 100, 200, 36, 26, KEY_STYLE_NORMAL, "+/-",   "Y", "EDIT",    "CMD",     NULL,     false },
    { 150, 200, 36, 26, KEY_STYLE_NORMAL, "EEX",   "Z", "PURG",    "ARG",     NULL,     false },
    { 200, 200, 36, 26, KEY_STYLE_NORMAL, "DEL",   NULL, "CLEAR",  NULL,      NULL,     false },
    { 250, 200, 36, 26, KEY_STYLE_NORMAL, "←",     NULL, "DROP",   NULL,      NULL,     false },

    /* Row 5: ALPHA, 7, 8, 9, / */
    {   0, 250, 36, 26, KEY_STYLE_NORMAL, "α",     NULL, "USER",   "ENTRY",   NULL,     false },
    {  60, 250, 46, 26, KEY_STYLE_DIGIT,  "7",     NULL, NULL,     "SOLVE",   NULL,     false },
    { 120, 250, 46, 26, KEY_STYLE_DIGIT,  "8",     NULL, NULL,     "PLOT",    NULL,     false },
    { 180, 250, 46, 26, KEY_STYLE_DIGIT,  "9",     NULL, NULL,     "SYMBOLIC",NULL,     false },
    { 240, 250, 46, 26, KEY_STYLE_DIGIT,  "÷",     NULL, "( )",    "#",       NULL,     false },

    /* Row 6: LSHIFT, 4, 5, 6, * */
    {   0, 300, 36, 26, KEY_STYLE_LSHIFT, "↰",     NULL, NULL,     NULL,      NULL,     false },
    {  60, 300, 46, 26, KEY_STYLE_DIGIT,  "4",     NULL, NULL,     "TIME",    NULL,     false },
    { 120, 300, 46, 26, KEY_STYLE_DIGIT,  "5",     NULL, NULL,     "STAT",    NULL,     false },
    { 180, 300, 46, 26, KEY_STYLE_DIGIT,  "6",     NULL, NULL,     "UNITS",   NULL,     false },
    { 240, 300, 46, 26, KEY_STYLE_DIGIT,  "×",     NULL, "[ ]",    "_",       NULL,     false },

    /* Row 7: RSHIFT, 1, 2, 3, - */
    {   0, 350, 36, 26, KEY_STYLE_RSHIFT, "↱",     NULL, NULL,     NULL,      NULL,     false },
    {  60, 350, 46, 26, KEY_STYLE_DIGIT,  "1",     NULL, NULL,     "I/O",     NULL,     false },
    { 120, 350, 46, 26, KEY_STYLE_DIGIT,  "2",     NULL, NULL,     "LIBRARY", NULL,     false },
    { 180, 350, 46, 26, KEY_STYLE_DIGIT,  "3",     NULL, NULL,     "EQ LIB",  NULL,     false },
    { 240, 350, 46, 26, KEY_STYLE_DIGIT,  "−",     NULL, "« »",    "\" \"",   NULL,     false },

    /* Row 8: ON, 0, ., SPC, + */
    {   0, 400, 36, 26, KEY_STYLE_NORMAL, "ON",    NULL, "CONT",   "OFF",     "CANCEL", false },
    {  60, 400, 46, 26, KEY_STYLE_DIGIT,  "0",     NULL, "=",      "→",       NULL,     false },
    { 120, 400, 46, 26, KEY_STYLE_DIGIT,  ".",     NULL, ",",      "↵",       NULL,     false },
    { 180, 400, 46, 26, KEY_STYLE_NORMAL, "SPC",   NULL, "π",      "∠",       NULL,     false },
    { 240, 400, 46, 26, KEY_STYLE_DIGIT,  "+",     NULL, "{ }",    ": :",     NULL,     false }
};

#endif /* X48_FACEPLATE_LAYOUT_H */
