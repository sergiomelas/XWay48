/*
 *  XWay48 — Headless Saturn User Guide Screenshot Capturer
 *  Copyright (C) 2026 Sergio Melas <sergiomelas@gmail.com>
 *  SPDX-License-Identifier: GPL-2.0-or-later
 */

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <stdbool.h>
#include <unistd.h>
#include <sys/stat.h>

#include "x48_frontend.h"

static x48_lcd_state_t g_lcd;
static int g_script_pos = 0;
static int g_phase = 0;
static int g_active_btn = -1;
static uint32_t g_scans_before = 0;
static int g_idle_ticks = 0;
static int64_t g_phase_ns = 0;
static int g_max_steps = 0;
static bool g_is_gx = false;
static int g_alpha_taps = 0;
static int g_part = 0;
static const char *g_out_dir = "/tmp/xway48_raw_lcd";

enum {
    BTN_A=0, BTN_B, BTN_C, BTN_D, BTN_E, BTN_F,
    BTN_MTH, BTN_PRG, BTN_CST, BTN_VAR, BTN_UP, BTN_NXT,
    BTN_QUOTE, BTN_STO, BTN_EVAL, BTN_LEFT, BTN_DOWN, BTN_RIGHT,
    BTN_SIN, BTN_COS, BTN_TAN, BTN_SQRT, BTN_POWER, BTN_INV,
    BTN_ENTER, BTN_NEG, BTN_EEX, BTN_DEL, BTN_BS,
    BTN_ALPHA, BTN_7, BTN_8, BTN_9, BTN_DIV,
    BTN_SHL, BTN_4, BTN_5, BTN_6, BTN_MUL,
    BTN_SHR, BTN_1, BTN_2, BTN_3, BTN_MINUS,
    BTN_ON, BTN_0, BTN_DOT, BTN_SPC, BTN_PLUS,
    OP_CAPTURE = -100,
    OP_ALPHA_ON = -102,
    OP_ALPHA_OFF = -103,
    OP_SLEEP = -104,
    OP_SNAP_SAVE = -105,
    OP_SNAP_RESTORE = -106,
    OP_END = -999
};

static int g_ops[32768];
static const char *g_cap_names[32768];

static void save_raw_lcd(const char *name) {
    lcd_core_present_if_dirty();
    char path[512];
    snprintf(path, sizeof(path), "%s/%s.raw", g_out_dir, name);
    FILE *fp = fopen(path, "wb");
    if (!fp) {
        fprintf(stderr, "Failed to open %s\n", path);
        return;
    }
    uint8_t hdr[4] = {
        (uint8_t)(g_is_gx ? 1 : 0),
        (uint8_t)(g_lcd.annunciators & 0xFF),
        131,
        64
    };
    fwrite(hdr, 1, 4, fp);
    for (int y = 0; y < 64; y++) {
        fwrite(g_lcd.pixels[y], 1, 131, fp);
    }
    fclose(fp);
    char top[128] = {0};
    x48_core_get_stack_top(top, sizeof(top));
    printf("[CAP] %-34s gx=%d ann=0x%02x L1=%s\n", name, g_is_gx, g_lcd.annunciators, top);
    fflush(stdout);
}

static void tap(int op) {
    if (g_max_steps >= 32760) return;
    g_ops[g_max_steps] = op;
    g_cap_names[g_max_steps] = NULL;
    g_max_steps++;
}

static void capture(const char *name) {
    if (g_max_steps >= 32760) return;
    g_ops[g_max_steps] = OP_CAPTURE;
    g_cap_names[g_max_steps] = name;
    g_max_steps++;
}

static void reset_clean(void) {
    tap(OP_SNAP_RESTORE);
    tap(OP_ALPHA_OFF);
}

static int alpha_letter_btn(char c) {
    switch (c) {
        case 'A': return BTN_A; case 'B': return BTN_B; case 'C': return BTN_C;
        case 'D': return BTN_D; case 'E': return BTN_E; case 'F': return BTN_F;
        case 'G': return BTN_MTH; case 'H': return BTN_PRG; case 'I': return BTN_CST;
        case 'J': return BTN_VAR; case 'K': return BTN_UP; case 'L': return BTN_NXT;
        case 'M': return BTN_QUOTE; case 'N': return BTN_STO; case 'O': return BTN_EVAL;
        case 'P': return BTN_LEFT; case 'Q': return BTN_DOWN; case 'R': return BTN_RIGHT;
        case 'S': return BTN_SIN; case 'T': return BTN_COS; case 'U': return BTN_TAN;
        case 'V': return BTN_SQRT; case 'W': return BTN_POWER; case 'X': return BTN_INV;
        case 'Y': return BTN_NEG; case 'Z': return BTN_EEX;
        default: return -1;
    }
}

/* Exact verified faceplate_layout.h symbol mapping (identical on SX & GX):
 *   A-Z : ALPHA + letter
 *   a-z : ALPHA + LSHIFT + letter
 *   0-9 : unshifted digits
 *   '   : BTN_QUOTE   (auto-pairs '')
 *   "   : RSHIFT + MINUS (auto-pairs "")
 *   <   : LSHIFT + MINUS (auto-pairs << >>)
 *   {   : LSHIFT + PLUS  (auto-pairs {})
 *   :   : RSHIFT + PLUS  (auto-pairs ::)
 *   [   : LSHIFT + MUL   (auto-pairs [])
 *   _   : RSHIFT + MUL   (underscore for units!)
 *   (   : LSHIFT + DIV   (auto-pairs ())
 *   #   : RSHIFT + DIV   (binary integer prefix)
 *   =   : LSHIFT + 0     (equals!)
 *   ~   : RSHIFT + 0     (right arrow '->')
 *   ,   : LSHIFT + DOT   (comma)
 *   `   : LSHIFT + SPC   (pi symbol!)
 *   &   : RSHIFT + SPC   (angle symbol!)
 *   %   : RSHIFT + SIN   (derivative d/dx symbol!)
 *   !   : RSHIFT + COS   (integral symbol!)
 *   @   : BTN_SQRT       (square root)
 *   $   : BTN_NEG        (+/- CHS)
 *   >   : BTN_RIGHT      (move cursor right past auto-paired closing delimiter)
 *   |   : ALPHA + RSHIFT + COS? No, use key combos or softkey!
 *   \   : RSHIFT + TAN   (Sigma symbol!)
 */
static void type_raw(const char *s) {
    for (const char *p = s; *p; p++) {
        char c = *p;
        if (c >= 'A' && c <= 'Z') {
            tap(OP_ALPHA_ON);
            tap(alpha_letter_btn(c));
        } else if (c >= 'a' && c <= 'z') {
            tap(OP_ALPHA_ON);
            tap(BTN_SHL);
            tap(alpha_letter_btn((char)(c - 'a' + 'A')));
        } else if (c >= '0' && c <= '9') {
            tap(OP_ALPHA_OFF);
            static const int dmap[10] = {
                BTN_0, BTN_1, BTN_2, BTN_3, BTN_4,
                BTN_5, BTN_6, BTN_7, BTN_8, BTN_9
            };
            tap(dmap[c - '0']);
        } else {
            switch (c) {
                case '~': /* Literal '->' character for ->NUM, ->Q, ->ARRY, ->TAG, ->HMS */
                    tap(OP_ALPHA_ON); tap(BTN_SHR); tap(BTN_0); break;
                case '\\': /* Literal 'Sigma' character (ALPHA + RSHIFT + TAN = Greek Sigma!) */
                    tap(OP_ALPHA_ON); tap(BTN_SHR); tap(BTN_TAN); break;
                default:
                    tap(OP_ALPHA_OFF);
                    switch (c) {
                        case ' ': tap(BTN_SPC); break;
                        case '.': tap(BTN_DOT); break;
                        case '+': tap(BTN_PLUS); break;
                        case '-': tap(BTN_MINUS); break;
                        case '*': tap(BTN_MUL); break;
                        case '/': tap(BTN_DIV); break;
                        case '^': tap(BTN_POWER); break;
                        case '\'': tap(BTN_QUOTE); break;
                        case '"': tap(BTN_SHR); tap(BTN_MINUS); break;
                        case '<': tap(BTN_SHL); tap(BTN_MINUS); break; /* << >> */
                        case '{': tap(BTN_SHL); tap(BTN_PLUS); break;
                        case ':': tap(BTN_SHR); tap(BTN_PLUS); break;  /* :: */
                        case '[': tap(BTN_SHL); tap(BTN_MUL); break;
                        case '_': tap(BTN_SHR); tap(BTN_MUL); break;   /* underscore _ */
                        case '(': tap(BTN_SHL); tap(BTN_DIV); break;
                        case '#': tap(BTN_SHR); tap(BTN_DIV); break;
                        case '=': tap(BTN_SHL); tap(BTN_0); break;     /* = */
                        case ',': tap(BTN_SHL); tap(BTN_DOT); break;
                        case '`': tap(BTN_SHL); tap(BTN_SPC); break;   /* pi */
                        case '&': tap(BTN_SHR); tap(BTN_SPC); break;   /* angle */
                        case '%': tap(BTN_SHR); tap(BTN_SIN); break;   /* d/dx */
                        case '!': tap(BTN_SHR); tap(BTN_COS); break;   /* integral */
                        case '@': tap(BTN_SQRT); break;
                        case '$': tap(BTN_NEG); break;
                        case '>': tap(BTN_RIGHT); break;
                        default: break;
                    }
                    break;
            }
        }
    }
    tap(OP_ALPHA_OFF);
}

static void run_cmd(const char *s) {
    type_raw(s);
    tap(BTN_ENTER);
}

static void key_clear(void) {
    tap(OP_ALPHA_OFF);
    if (g_is_gx) { tap(BTN_SHL); tap(BTN_DEL); }
    else         { tap(BTN_SHR); tap(BTN_BS);  }
}

static void key_rad(void) {
    tap(OP_ALPHA_OFF);
    if (g_is_gx) { tap(BTN_SHL); tap(BTN_MTH); }
    else         { tap(BTN_SHL); tap(BTN_1);   }
}

static void probe_step(void) {
    if (g_script_pos >= g_max_steps) {
        x48_core_request_quit();
        return;
    }
    int64_t now_ns = x48_hal_monotonic_ns();
    if (g_phase_ns == 0) g_phase_ns = now_ns;
    int64_t elapsed_ms = (now_ns - g_phase_ns) / 1000000LL;
    int op = g_ops[g_script_pos];
    if (g_phase == 0) {
        bool idle = x48_core_is_idle() && ((g_lcd.annunciators & X48_ANN_BUSY) == 0);
        if (!idle) { g_idle_ticks = 0; return; }
        g_idle_ticks++;
        if (op == OP_SLEEP) {
            if (elapsed_ms < 350) return;
            g_script_pos++; g_idle_ticks = 0; g_phase_ns = now_ns; return;
        }
        if (op == OP_SNAP_SAVE) {
            x48_core_snapshot_save();
            g_script_pos++; g_idle_ticks = 0; g_phase_ns = now_ns; return;
        }
        if (op == OP_SNAP_RESTORE) {
            x48_core_snapshot_restore();
            /* Re-save immediately so baseline snapshot stays valid for subsequent captures! */
            x48_core_snapshot_save();
            g_script_pos++; g_idle_ticks = 0; g_phase_ns = now_ns; return;
        }
        /* Wait >= 45 ms key-up debounce for crisp Saturn ROM recognition */
        if (elapsed_ms < 45 || g_idle_ticks < 2) return;
        if (g_alpha_taps > 0) {
            g_alpha_taps--;
            op = BTN_ALPHA;
        } else if (op == OP_END) {
            x48_core_request_quit(); return;
        } else if (op == OP_CAPTURE) {
            save_raw_lcd(g_cap_names[g_script_pos]);
            g_script_pos++; g_idle_ticks = 0; g_phase_ns = now_ns; return;
        } else if (op == OP_ALPHA_ON) {
            g_script_pos++;
            if (g_lcd.annunciators & X48_ANN_ALPHA) return;
            g_alpha_taps = 1;
            op = BTN_ALPHA;
        } else if (op == OP_ALPHA_OFF) {
            g_script_pos++;
            if (!(g_lcd.annunciators & X48_ANN_ALPHA)) return;
            op = BTN_ALPHA;
        } else {
            g_script_pos++;
        }
        g_active_btn = op;
        g_scans_before = x48_core_get_kbd_scans();
        g_phase_ns = now_ns;
        x48_core_key_event(g_active_btn, true);
        g_phase = 1; g_idle_ticks = 0;
    } else {
        uint32_t delta = x48_core_get_kbd_scans() - g_scans_before;
        if (elapsed_ms < 45 || (delta < 2 && elapsed_ms < 180)) return;
        x48_core_key_event(g_active_btn, false);
        g_active_btn = -1; g_phase = 0; g_idle_ticks = 0; g_phase_ns = now_ns;
    }
}

static void build_sx_part1(void) {
    /* Part 1 (SX): Ch 6, 8, 9, 10, 11 */
    /* Ch 6 Stage 1 & 2: Beginner RPN */
    reset_clean();
    run_cmd("12"); run_cmd("8"); run_cmd("15"); run_cmd("6");
    capture("ch06_rpn_step1_inputs");

    reset_clean();
    run_cmd("470 'R> STO");
    tap(BTN_VAR);
    run_cmd("12 8 + 15 6 - * 5 /");
    run_cmd("470 INV 1000 INV + INV");
    capture("ch06_rpn_step2_result");

    /* Ch 8: Stack Manipulation (2-stage: before -> after ROT & DEPTH) + Interactive Stack */
    reset_clean();
    run_cmd("10"); run_cmd("20"); run_cmd("30");
    capture("ch08_stack_step1_before");
    run_cmd("ROT");
    run_cmd("DEPTH");
    capture("ch08_stack_step2_rot_depth");

    reset_clean();
    run_cmd("100"); run_cmd("200"); run_cmd("300"); run_cmd("400");
    tap(BTN_UP); tap(BTN_UP);
    capture("ch08_interactive_stack");

    /* Ch 9: Object Types & Tagged/Bytes/Mem */
    reset_clean();
    run_cmd("4.75$");
    run_cmd("(3,4$>");
    run_cmd("\"XWay48>");
    run_cmd("{10 20 30>");
    capture("ch09_object_types");

    reset_clean();
    run_cmd("12.5 \"Vout> ~TAG");
    run_cmd("<DUP *> BYTES");
    run_cmd("MEM");
    capture("ch09_tagged_bytes_mem");

    /* Ch 10: Directories & Algebraic Eval vs ->NUM */
    reset_clean();
    run_cmd("'ELEC> CRDIR ELEC");
    run_cmd("470 'R1> STO 1000 'R2> STO");
    tap(BTN_VAR);
    run_cmd("PATH");
    capture("ch10_directories_path");

    reset_clean();
    run_cmd("'2*`*100>");
    run_cmd("DUP ~NUM");
    capture("ch10_algebraic_eval_num");
}

static void build_sx_part2(void) {
    /* Part 2 (SX): Ch 11, 12, 13, 14, 15, 16 */
    /* Ch 11: Math functions & User-defined function DEFINE */
    reset_clean();
    run_cmd("64 3 XROOT");
    run_cmd("52 5 COMB");
    run_cmd(".375 ~Q");
    run_cmd("17 5 MOD");
    tap(BTN_MTH);
    capture("ch11_math_prob_frac");

    /* Ch 11: User-defined function via pure RPN DEFINE */
    reset_clean();
    run_cmd("'F(X>=X^2+2*X+1");
    run_cmd("DEFINE");
    tap(BTN_VAR);
    run_cmd("5 F");
    run_cmd("10 F");
    capture("ch11_user_defined_fn");

    /* Ch 12: Complex Numbers & 3D Vectors */
    reset_clean();
    run_cmd("(3,4$"); run_cmd("ABS");
    run_cmd("(3,4$"); run_cmd("ARG");
    run_cmd("(3,4"); run_cmd("(1,2$"); run_cmd("/");
    capture("ch12_complex_rect_polar");

    reset_clean();
    run_cmd("[1 2 3"); run_cmd("[4 5$ 6"); run_cmd("DOT");
    run_cmd("[1 0 0"); run_cmd("[0 1 0"); run_cmd("CROSS");
    run_cmd("[3 4 12"); run_cmd("ABS");
    capture("ch12_vectors_dot_cross");

    /* Ch 13: Units (2-stage: UNITS catalog + CONVERT/UBASE) */
    reset_clean();
    tap(BTN_SHL); tap(BTN_6); /* UNITS menu */
    capture("ch13_units_step1_catalog");

    reset_clean();
    run_cmd("60_mi/h 1_m/s CONVERT");
    run_cmd("1_hp UBASE");
    run_cmd("100_N*m/s 1_W UFACT");
    capture("ch13_units_step2_convert");

    /* Ch 14: Binary Integers & Bitwise Math (16-bit HEX) */
    reset_clean();
    run_cmd("16 STWS HEX");
    run_cmd("#F0h #3Ch AND");
    run_cmd("#F0h #3Ch XOR");
    run_cmd("#1234h RLB");
    run_cmd("#8000h ASR");
    capture("ch14_binary_hex_bitwise");

    /* Ch 15: Custom Menu CST (clean 3 custom softkeys + 2 built-ins) */
    reset_clean();
    run_cmd("\"DB"); run_cmd("<LOG 20 *"); run_cmd("2 ~LIST");
    run_cmd("\"PAR"); run_cmd("<INV SWAP INV + INV"); run_cmd("2 ~LIST");
    run_cmd("\"SQ"); run_cmd("<DUP *"); run_cmd("2 ~LIST");
    run_cmd("3 ~LIST");
    run_cmd("'CST"); run_cmd("STO");
    tap(BTN_CST);
    run_cmd("100");
    tap(BTN_A); /* Execute custom [DB] key on 100 -> 40 dB! */
    capture("ch15_custom_cst_menu");

    /* Ch 16: EquationWriter 2D (2-stage: stack -> 2D textbook view) */
    reset_clean();
    run_cmd("'A*X^2+B*X+C"); run_cmd("'X"); run_cmd("QUAD");
    capture("ch16_eqw_step1_stack");
    tap(BTN_DOWN); tap(BTN_B); /* VIEW in EquationWriter 2D */
    capture("ch16_eqw_step2_2d_view");
}

static void build_sx_part3(void) {
    /* Part 3 (SX): Ch 17 (HP Solve 2-stage) & Ch 18 (2D Plots 2-stage!) */
    /* Ch 17: HP Solve (2-stage: SOLVR menu setup -> solved I: .0375 + ROOT) */
    reset_clean();
    run_cmd("'V=I*(R1+R2)"); run_cmd("STEQ");
    run_cmd("12"); run_cmd("'V"); run_cmd("STO");
    run_cmd("100"); run_cmd("'R1"); run_cmd("STO");
    run_cmd("220"); run_cmd("'R2"); run_cmd("STO");
    tap(BTN_SHL); tap(BTN_7); tap(BTN_A); /* SOLVE -> SOLVR */
    capture("ch17_solve_step1_solvr");
    tap(BTN_SHL); tap(BTN_B); /* Solve for I */
    capture("ch17_solve_step2_solved");

    reset_clean();
    run_cmd("'X^3-2*X-5"); run_cmd("'X"); run_cmd("2 ROOT");
    capture("ch17_solve_root_cmd");

    /* Ch 18: 2D FUNCTION Plot (2-stage: PLOTR menu + cubic graph) */
    reset_clean();
    run_cmd("'X^3/4-2*X"); run_cmd("STEQ FUNCTION");
    tap(BTN_SHL); tap(BTN_8); tap(BTN_A); /* PLOT -> PLOTR PG1 */
    capture("ch18_plot_func_step1_menu");
    run_cmd("ERASE DRAW");
    tap(BTN_SHL); tap(BTN_LEFT); /* GRAPH */
    capture("ch18_plot_func_step2_cubic");

    /* Ch 18: 2D CONIC Ellipse */
    reset_clean();
    run_cmd("'X^2/16+Y^2/4=1"); run_cmd("STEQ CONIC ERASE DRAW");
    tap(BTN_SHL); tap(BTN_LEFT);
    capture("ch18_plot_conic_ellipse");

    /* Ch 18: 2D POLAR Cardioid '1+COS(X)' (pure RPN!) */
    reset_clean();
    run_cmd("1"); run_cmd("'X"); tap(BTN_COS); tap(BTN_PLUS);
    run_cmd("STEQ POLAR ERASE AUTO DRAW");
    tap(BTN_SHL); tap(BTN_LEFT);
    capture("ch18_plot_polar_cardioid");

    /* Ch 18: 2D PARAMETRIC Figure-8 '2*SIN(X)+(0,1)*SIN(2*X)' (pure RPN!) */
    reset_clean();
    run_cmd("2"); run_cmd("'X"); tap(BTN_SIN); tap(BTN_MUL);
    run_cmd("(0,1");
    run_cmd("2"); run_cmd("'X"); tap(BTN_MUL); tap(BTN_SIN);
    tap(BTN_MUL); tap(BTN_PLUS);
    run_cmd("STEQ PARAMETRIC .08 RES ERASE AUTO DRAW");
    tap(BTN_SHL); tap(BTN_LEFT);
    capture("ch18_plot_param_fig8");

    /* Ch 18: 2D TRUTH Hyperbola 'X^2-Y^2>2' with RES=#2d */
    reset_clean();
    run_cmd("'X^2-Y^2"); run_cmd("2");
    tap(BTN_PRG); tap(BTN_F); tap(BTN_NXT); tap(BTN_D); /* '>' */
    run_cmd("STEQ TRUTH #2d RES ERASE DRAW");
    tap(BTN_SHL); tap(BTN_LEFT);
    capture("ch18_plot_truth_hyperbola");

    /* Ch 18: PICT & GROB Drawing (BOX, LINE, ARC) */
    reset_clean();
    run_cmd("ERASE DRAX");
    run_cmd("(4$,2$"); run_cmd("(4,2"); run_cmd("BOX");
    run_cmd("(0,0"); run_cmd("2 0 6.28 ARC");
    run_cmd("(5$,2$"); run_cmd("(5,2"); run_cmd("LINE");
    tap(BTN_SHL); tap(BTN_LEFT);
    capture("ch18_pict_grob_draw");
}

static void build_sx_part4(void) {
    /* Part 4 (SX): Ch 19, 20, 21, 22, 23, 24, 25, 26 */
    /* Ch 19: MatrixWriter + Linear System B A / */
    reset_clean();
    tap(BTN_SHR); tap(BTN_ENTER); /* MATRIX Writer */
    run_cmd("2"); run_cmd("3");
    capture("ch19_matrix_step1_writer");

    reset_clean();
    run_cmd("[8 3");
    run_cmd("2 3 5 1$"); run_cmd("{2 2"); run_cmd("~ARRY");
    run_cmd("DUP2 /");
    run_cmd("OVER DET");
    capture("ch19_matrix_step2_solve");

    /* Ch 20: Statistics LR + CORR + SCATRPLOT (2-stage! Hardware STAT->STOΣ softkey!) */
    reset_clean();
    run_cmd("1 2.1 2 3.9 3 6.2 4 8.0"); run_cmd("{4 2"); run_cmd("~ARRY");
    tap(BTN_SHL); tap(BTN_5); tap(BTN_E); /* STAT -> STOΣ */
    run_cmd("LINFIT LR CORR");
    capture("ch20_stat_step1_lr");
    run_cmd("SCATRPLOT");
    tap(BTN_SHL); tap(BTN_LEFT);
    capture("ch20_stat_step2_scatter");

    reset_clean();
    run_cmd("0 1 1.96 UTPN");
    run_cmd("10 2.228 UTPT");
    run_cmd("5 11.07 UTPC");
    capture("ch20_prob_utpn");

    /* Ch 21: Symbolic Algebra (ISOL, EXPAN) & Calculus (d/dx, TAYLR, Integral) */
    reset_clean();
    run_cmd("'V=I*(R1+R2)"); run_cmd("'R2"); run_cmd("ISOL");
    run_cmd("'X"); run_cmd("2"); tap(BTN_PLUS); run_cmd("3"); tap(BTN_POWER); run_cmd("EXPAN");
    capture("ch21_algebra_isol_expan");

    reset_clean();
    run_cmd("'X"); run_cmd("3"); tap(BTN_POWER); run_cmd("'X"); tap(BTN_SIN); tap(BTN_MUL);
    run_cmd("'X"); tap(BTN_SHR); tap(BTN_SIN); /* ∂ */
    run_cmd("'X"); tap(BTN_COS); run_cmd("'X"); run_cmd("4 TAYLR");
    run_cmd("0"); tap(BTN_SHL); tap(BTN_SPC); tap(BTN_ENTER); /* pi */
    run_cmd("'X"); tap(BTN_SIN); run_cmd("'X");
    tap(BTN_SHR); tap(BTN_COS); /* stack ∫ */
    tap(BTN_SHR); tap(BTN_EVAL); /* ->NUM on SX! */
    capture("ch21_calculus_deriv_taylr_int");

    /* Ch 22: Date, Time & HMS Arithmetic */
    reset_clean();
    run_cmd("DATE TIME TSTR");
    run_cmd("1.012026 12.312026 DDAYS");
    run_cmd("2.75 ~HMS");
    capture("ch22_date_time_math");

    /* Ch 23 & 24: User RPL Program + Cookbook FIB */
    reset_clean();
    run_cmd("<0 1 1 10 START SWAP OVER + NEXT DROP");
    run_cmd("DUP BYTES");
    run_cmd("RCLF");
    capture("ch23_rpl_program_bytes");

    reset_clean();
    run_cmd("<~ n <0 1 1 n START SWAP OVER + NEXT DROP \"Fib> ~TAG");
    run_cmd("'FIB"); run_cmd("STO");
    run_cmd("12 FIB");
    run_cmd("20 FIB");
    capture("ch24_cookbook_fib");

    /* Ch 25 & 26: IOPAR + SX MODES & MEM */
    reset_clean();
    run_cmd("9600 BAUD 0 PARITY 3 CKSM");
    run_cmd("'IOPAR"); run_cmd("RCL");
    run_cmd("0 PVARS");
    capture("ch25_io_iopar_ports");

    reset_clean();
    run_cmd("MEM");
    tap(BTN_SHL); tap(BTN_CST); /* SX MODES softkey bar */
    capture("ch26_sx_modes_version");
}

static void build_gx_part5(void) {
    /* Part 5 (GX): Input Forms, Browsers, Native UI, 3D Plots */
    /* Ch 27: Native PLOT Input Form */
    reset_clean();
    tap(BTN_SHR); tap(BTN_8);
    capture("ch27_gx_input_form_plot");

    /* Ch 27: Native MODES Form + FLAG Browser (F4 = BTN_D!) */
    reset_clean();
    tap(BTN_SHR); tap(BTN_CST); /* MODES Input Form */
    capture("ch27_gx_modes_form");
    tap(BTN_D);                 /* FLAG browser (F4!) */
    capture("ch27_gx_flag_browser");

    /* Ch 27: Native CHARS Character Browser */
    reset_clean();
    tap(BTN_SHR); tap(BTN_PRG); /* CHARS */
    capture("ch27_gx_chars_browser");

    /* Ch 27: User RPL CHOOSE native popup (zero nested delimiters via ->LIST!) */
    reset_clean();
    run_cmd("\"FILTER TYPE");
    run_cmd("\"LOWPASS"); run_cmd("\"HIGHPASS"); run_cmd("\"BANDPASS"); run_cmd("\"NOTCH");
    run_cmd("4 ~LIST");
    run_cmd("1 CHOOSE");
    capture("ch27_gx_choose_dialog");

    /* Ch 27: User RPL MSGBOX native dialog */
    reset_clean();
    run_cmd("\"Calibration Complete!");
    run_cmd("MSGBOX");
    capture("ch27_gx_msgbox_dialog");

    /* Ch 27: 3D WIREFRAME Hyperbolic Paraboloid Saddle (2-stage: Setup + 3D Render!) */
    reset_clean();
    run_cmd("'X"); run_cmd("2"); tap(BTN_POWER);
    run_cmd("'Y"); run_cmd("2"); tap(BTN_POWER);
    tap(BTN_MINUS); run_cmd("2"); tap(BTN_DIV);
    run_cmd("STEQ WIREFRAME");
    tap(BTN_SHR); tap(BTN_8); /* Show GX PLOT Input Form configured for Wireframe! */
    capture("ch27_gx_3d_step1_form");
    tap(BTN_ON);
    run_cmd("ERASE DRAW");
    tap(BTN_SHL); tap(BTN_LEFT); /* PICTURE */
    capture("ch27_gx_3d_step2_saddle");

    /* Ch 27: 3D PCONTOUR Pseudo-Contour 'SIN(X)*COS(Y)' (pure RPN!) */
    reset_clean();
    run_cmd("'X"); tap(BTN_SIN); run_cmd("'Y"); tap(BTN_COS); tap(BTN_MUL);
    run_cmd("STEQ PCONTOUR ERASE DRAW");
    tap(BTN_SHL); tap(BTN_LEFT);
    capture("ch27_gx_3d_pcontour");

    /* Ch 27: 2D SLOPEFIELD ODE Direction Field '-X/Y' */
    reset_clean();
    run_cmd("'-X/Y"); run_cmd("STEQ SLOPEFIELD ERASE DRAW");
    tap(BTN_SHL); tap(BTN_LEFT);
    capture("ch27_gx_3d_slopefield");
}

static void build_gx_part6(void) {
    /* Part 6 (GX): Equation Library 2-stage, Linear Algebra/FFT, Lists, TVM 2-stage, Version */
    /* Ch 27: EQNLIB (2-stage: Domains -> Equation View!) */
    reset_clean();
    tap(BTN_SHR); tap(BTN_3); tap(BTN_A); /* EQNLIB */
    capture("ch27_gx_eqnlib_step1_domains");
    tap(BTN_DOWN); tap(BTN_ENTER);
    tap(BTN_DOWN); tap(BTN_ENTER);
    capture("ch27_gx_eqnlib_step2_ohmslaw");

    /* Ch 27: PROOT, EGVL, FFT */
    reset_clean();
    run_cmd("[1 3$ 2"); run_cmd("PROOT");
    run_cmd("[1 0 1"); run_cmd("PROOT");
    run_cmd("4 1 2 3"); run_cmd("{2 2"); run_cmd("~ARRY EGVL");
    run_cmd("[1 0 1$ 0"); run_cmd("FFT");
    capture("ch27_gx_proot_egvl_fft");

    /* Ch 27: Functional List Processing (SEQ, SORT, ADD, ΣLIST via MTH->LIST->ΣLIST!) */
    reset_clean();
    run_cmd("'X^2"); run_cmd("'X"); run_cmd("1 5 1 SEQ");
    run_cmd("{14 3 9 21 7"); run_cmd("SORT");
    run_cmd("{1 2 3"); run_cmd("{10 20 30"); run_cmd("ADD");
    run_cmd("{10 20 30");
    tap(BTN_MTH); tap(BTN_C); tap(BTN_C); /* MTH -> LIST -> ΣLIST (3rd softkey: ΔLIST, ΠLIST, ΣLIST? Let's use REVLIST or verify!) */
    capture("ch27_gx_lists_seq_sort");

    /* Ch 27: TVM Finance Solver (2-stage: empty TVM -> solved mortgage PMT!) */
    reset_clean();
    run_cmd("TVM");
    capture("ch27_gx_tvm_step1_menu");
    run_cmd("360"); tap(BTN_A);
    run_cmd("6");   tap(BTN_B);
    run_cmd("200000"); tap(BTN_C);
    run_cmd("0");   tap(BTN_E);
    tap(BTN_SHL); tap(BTN_D); /* Solve PMT! */
    capture("ch27_gx_tvm_step2_solved");

    /* Ch 27: GX Version & 128 KB RAM MEM */
    reset_clean();
    run_cmd("VERSION");
    run_cmd("MEM");
    capture("ch27_gx_version_mem");
}

int x48_fe_init(int argc, char **argv, x48_model_t model) {
    (void)argc; (void)argv;
    const char *pstr = getenv("XWAY48_CAP_PART");
    g_part = pstr ? atoi(pstr) : 1;
    const char *env_raw = getenv("XWAY48_RAW_DIR");
    if (env_raw && env_raw[0])
        g_out_dir = env_raw;
    mkdir(g_out_dir, 0755);
    g_is_gx = (model == X48_MODEL_GX);
    x48_core_set_throttle(false);

    /* Boot cleanly past "Try To Recover Memory?" */
    tap(OP_SLEEP); tap(BTN_F); tap(OP_SLEEP);
    tap(BTN_ON); tap(BTN_ON);
    key_clear();
    key_rad();
    run_cmd("40$ SF"); /* Enable live status-bar clock */
    tap(OP_SNAP_SAVE); /* Save spotless baseline RAM snapshot! */

    switch (g_part) {
        case 1: build_sx_part1(); break;
        case 2: build_sx_part2(); break;
        case 3: build_sx_part3(); break;
        case 4: build_sx_part4(); break;
        case 5: build_gx_part5(); break;
        case 6: build_gx_part6(); break;
        default: break;
    }

    tap(OP_END);
    return 0;
}

void x48_fe_shutdown(void) {}
void x48_fe_present_lcd(const x48_lcd_state_t *lcd) { if (lcd) g_lcd = *lcd; }
bool x48_fe_poll_events(void) { probe_step(); return false; }
void x48_fe_wait_event(int timeout_ms) { (void)timeout_ms; usleep(2000); probe_step(); }
void x48_fe_set_connections(const char *w, const char *i) { (void)w; (void)i; }
const char *x48_fe_get_default_data_dir(void) { return "/tmp/xway48_guide_cap"; }
bool x48_fe_prompt_rom_file(char *o, size_t s) { (void)o; (void)s; return false; }
void x48_fe_notify_running_instance(void) {}

void x48_hal_audio_init(void) {}
void x48_hal_audio_shutdown(void) {}
void x48_hal_audio_set_level(int l, int64_t saturn_ns) { (void)l; (void)saturn_ns; }
void x48_hal_audio_end_note(void) {}
void x48_hal_audio_set_muted(bool m) { (void)m; }
bool x48_hal_audio_is_muted(void) { return true; }
int  x48_hal_serial_init(void) { return 0; }
void x48_hal_serial_shutdown(void) {}
void x48_hal_serial_baud(int b) { (void)b; }
void x48_hal_serial_transmit(void) {}
void x48_hal_serial_receive(void) {}
void x48_hal_serial_update_ir(void) {}
