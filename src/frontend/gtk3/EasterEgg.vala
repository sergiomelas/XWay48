/*
 *  XWay48 — Native Wayland & Multi-OS HP 48SX/48GX Saturn Calculator Emulator
 *  Copyright (C) 2026 Sergio Melas <sergiomelas@gmail.com>
 *
 *  Zone 3A: Non-Destructive Looping Easter Egg (HP 48SX & HP 48GX Verified)
 *  Triggered via Ctrl + Alt + Shift + Click on the XWay48 emblem in About.
 *  - Atomic in-RAM snapshot save/restore + PC real-time clock resync on exit
 *  - Deterministic Saturn SHUTDN + IN scan handshake with 55 ms hardware debounce
 *  - 100% real hardware keys, pure RPN & native softkeys (zero text-typed commands)
 *  - Bypasses faceplate keycap animation so focus stays cleanly on the LCD
 *  - Reads developer & translator credits dynamically from embedded VERSION
 */

namespace XWay48 {
    public class EasterEgg : Object {
        private enum StepKind {
            KEY_TAP,
            VISUAL_HOLD,
            ENSURE_ALPHA_ON,
            ENSURE_ALPHA_OFF
        }

        private enum Phase {
            WAIT_IDLE,
            WAIT_CONSUMED,
            WAIT_HOLD
        }

        private struct Step {
            public StepKind kind;
            public int btn;
            public uint hold_ms;
        }

        public bool running { get; private set; default = false; }

        private FaceplateView? view = null;
        private Step[] script = {};
        private int step_idx = 0;
        private Phase phase = Phase.WAIT_IDLE;
        private int active_btn = -1;
        private uint32 scans_before = 0;
        private int idle_ticks = 0;
        private int64 phase_start_us = 0;
        private uint poll_id = 0;
        private bool saved_throttle = true;
        private int alpha_lock_taps_left = 0;

        public void start (FaceplateView? faceplate) {
            if (running || faceplate == null)
                return;

            if (!X48Hal.core_snapshot_save ())
                return;

            view = faceplate;
            view.demo_active = true;
            saved_throttle = X48Hal.core_get_throttle ();
            /* Disable PLL throttle for crisp, fast demo execution */
            X48Hal.core_set_throttle (false);

            running = true;
            step_idx = 0;
            phase = Phase.WAIT_IDLE;
            active_btn = -1;
            idle_ticks = 0;
            alpha_lock_taps_left = 0;
            phase_start_us = get_monotonic_time ();

            build_script (faceplate.model == X48Hal.Model.GX);
            poll_id = Timeout.add (10, on_handshake_poll);
        }

        public void stop () {
            if (!running)
                return;

            if (poll_id != 0) {
                Source.remove (poll_id);
                poll_id = 0;
            }
            if (active_btn >= 0) {
                X48Hal.core_key_event (active_btn, false);
                active_btn = -1;
            }

            running = false;
            idle_ticks = 0;
            alpha_lock_taps_left = 0;
            X48Hal.core_set_throttle (saved_throttle);
            X48Hal.core_snapshot_restore ();
            if (view != null) {
                view.demo_active = false;
                view.release_all_keys ();
                view.queue_draw ();
            }
            view = null;
        }

        /* Send hardware key directly to Saturn core without ghost keycap animation */
        private void press_btn (int btn, int64 now_us) {
            active_btn = btn;
            scans_before = X48Hal.core_get_kbd_scans ();
            X48Hal.core_key_event (active_btn, true);
            if (view != null)
                view.event_occurred = true;
            phase = Phase.WAIT_CONSUMED;
            phase_start_us = now_us;
            idle_ticks = 0;
        }

        private bool on_handshake_poll () {
            if (!running || script.length == 0) {
                poll_id = 0;
                return false;
            }

            int64 now_us = get_monotonic_time ();
            int64 elapsed_ms = (now_us - phase_start_us) / 1000;
            Step st = script[step_idx];

            if (phase == Phase.WAIT_IDLE) {
                bool idle = X48Hal.core_is_idle () && (view == null || !view.is_busy);
                if (!idle && elapsed_ms < 45000) {
                    idle_ticks = 0;
                    return true;
                }
                idle_ticks++;

                if (st.kind == StepKind.VISUAL_HOLD) {
                    phase = Phase.WAIT_HOLD;
                    phase_start_us = now_us;
                    idle_ticks = 0;
                    return true;
                }

                /* Enforce >= 55 ms key-up debounce so Saturn ROM never merges consecutive keys */
                if (elapsed_ms < 55 || idle_ticks < 2)
                    return true;

                if (alpha_lock_taps_left > 0) {
                    alpha_lock_taps_left--;
                    press_btn (Btn.ALPHA, now_us);
                    return true;
                }

                if (st.kind == StepKind.ENSURE_ALPHA_ON) {
                    step_idx = (step_idx + 1) % script.length;
                    if (view != null && view.is_alpha) {
                        /* Already in Alpha (e.g. auto-enabled by RSHIFT+- "") */
                        phase_start_us = now_us;
                        idle_ticks = 0;
                        return true;
                    }
                    /* Tap ALPHA twice to lock Alpha mode cleanly */
                    alpha_lock_taps_left = 1;
                    press_btn (Btn.ALPHA, now_us);
                    return true;
                }

                if (st.kind == StepKind.ENSURE_ALPHA_OFF) {
                    step_idx = (step_idx + 1) % script.length;
                    if (view == null || !view.is_alpha) {
                        phase_start_us = now_us;
                        idle_ticks = 0;
                        return true;
                    }
                    press_btn (Btn.ALPHA, now_us);
                    return true;
                }

                step_idx = (step_idx + 1) % script.length;
                press_btn (st.btn, now_us);
                return true;
            }

            if (phase == Phase.WAIT_CONSUMED) {
                uint32 delta = X48Hal.core_get_kbd_scans () - scans_before;
                /* Guarantee BOTH Saturn scan handshake AND >= 55 ms key-down debounce */
                if (elapsed_ms < 55 || (delta < 2 && elapsed_ms < 220))
                    return true;

                if (active_btn >= 0) {
                    X48Hal.core_key_event (active_btn, false);
                    if (view != null)
                        view.event_occurred = true;
                    active_btn = -1;
                }
                phase = Phase.WAIT_IDLE;
                phase_start_us = now_us;
                idle_ticks = 0;
                return true;
            }

            /* Phase.WAIT_HOLD */
            if (elapsed_ms >= (int64) st.hold_ms) {
                step_idx = (step_idx + 1) % script.length;
                phase = Phase.WAIT_IDLE;
                phase_start_us = now_us;
                idle_ticks = 0;
            }
            return true;
        }

        private void tap (int btn) {
            script += Step () { kind = StepKind.KEY_TAP, btn = btn, hold_ms = 0 };
        }

        private void hold (uint ms) {
            script += Step () { kind = StepKind.VISUAL_HOLD, btn = -1, hold_ms = ms };
        }

        private void alpha_on () {
            script += Step () { kind = StepKind.ENSURE_ALPHA_ON, btn = -1, hold_ms = 0 };
        }

        private void alpha_off () {
            script += Step () { kind = StepKind.ENSURE_ALPHA_OFF, btn = -1, hold_ms = 0 };
        }

        private int alpha_btn_for_char (char c) {
            switch (c) {
                case 'A': return Btn.A;
                case 'B': return Btn.B;
                case 'C': return Btn.C;
                case 'D': return Btn.D;
                case 'E': return Btn.E;
                case 'F': return Btn.F;
                case 'G': return Btn.MTH;
                case 'H': return Btn.PRG;
                case 'I': return Btn.CST;
                case 'J': return Btn.VAR;
                case 'K': return Btn.UP;
                case 'L': return Btn.NXT;
                case 'M': return Btn.QUOTE;
                case 'N': return Btn.STO;
                case 'O': return Btn.EVAL;
                case 'P': return Btn.LEFT;
                case 'Q': return Btn.DOWN;
                case 'R': return Btn.RIGHT;
                case 'S': return Btn.SIN;
                case 'T': return Btn.COS;
                case 'U': return Btn.TAN;
                case 'V': return Btn.SQRT;
                case 'W': return Btn.POWER;
                case 'X': return Btn.INV;
                case 'Y': return Btn.NEG;
                case 'Z': return Btn.EEX;
                case '0': return Btn.N0;
                case '1': return Btn.N1;
                case '2': return Btn.N2;
                case '3': return Btn.N3;
                case '4': return Btn.N4;
                case '5': return Btn.N5;
                case '6': return Btn.N6;
                case '7': return Btn.N7;
                case '8': return Btn.N8;
                case '9': return Btn.N9;
                case '.': return Btn.PERIOD;
                case ' ': return Btn.SPC;
                case '-': return Btn.MINUS;
                case '+': return Btn.PLUS;
                case '*': return Btn.MUL;
                case '/': return Btn.DIV;
                default:  return -1;
            }
        }

        /* Hardware CLEAR key (ZERO text typing) */
        private void key_clear (bool is_gx) {
            alpha_off ();
            if (is_gx) {
                tap (Btn.SHL); tap (Btn.DEL);
            } else {
                tap (Btn.SHR); tap (Btn.BS);
            }
        }

        /* Hardware RAD mode key (ZERO text typing) */
        private void key_rad (bool is_gx) {
            alpha_off ();
            if (is_gx) {
                tap (Btn.SHL); tap (Btn.MTH);
            } else {
                tap (Btn.SHL); tap (Btn.N1);
            }
        }

        /* Push string via hardware RSHIFT + MINUS ("") which auto-enables ALPHA */
        private void push_string (string text, uint view_ms = 700) {
            alpha_off ();
            tap (Btn.SHR);
            tap (Btn.MINUS);
            alpha_on ();
            string up = text.up ();
            for (int i = 0; i < up.length; i++) {
                int b = alpha_btn_for_char (up[i]);
                if (b >= 0)
                    tap (b);
            }
            tap (Btn.ENTER);
            alpha_off ();
            if (view_ms > 0)
                hold (view_ms);
        }

        private void push_number (string num) {
            alpha_off ();
            for (int i = 0; i < num.length; i++) {
                int b = alpha_btn_for_char (num[i]);
                if (b >= 0)
                    tap (b);
            }
            tap (Btn.ENTER);
        }

        /* Play 3-note opening fanfare via native PRG softkeys (ZERO text typing!) */
        private void play_fanfare (bool is_gx) {
            alpha_off ();
            int beep_btn;
            if (is_gx) {
                /* HP 48GX: PRG -> NXT -> B (OUT) -> NXT -> [A]=BEEP */
                tap (Btn.PRG); tap (Btn.NXT); tap (Btn.B); tap (Btn.NXT);
                beep_btn = Btn.A;
            } else {
                /* HP 48SX: PRG -> D (CTRL) -> NXT -> NXT -> [E]=BEEP */
                tap (Btn.PRG); tap (Btn.D); tap (Btn.NXT); tap (Btn.NXT);
                beep_btn = Btn.E;
            }
            push_number ("440"); push_number (".06"); tap (beep_btn);
            push_number ("554"); push_number (".06"); tap (beep_btn);
            push_number ("659"); push_number (".10"); tap (beep_btn);
        }

        /* Play 4-note finale arpeggio (C5-E5-G5-C6) via native PRG softkeys */
        private void play_finale_arpeggio (bool is_gx) {
            alpha_off ();
            int beep_btn;
            if (is_gx) {
                tap (Btn.PRG); tap (Btn.NXT); tap (Btn.B); tap (Btn.NXT);
                beep_btn = Btn.A;
            } else {
                tap (Btn.PRG); tap (Btn.D); tap (Btn.NXT); tap (Btn.NXT);
                beep_btn = Btn.E;
            }
            push_number ("523");  push_number (".05"); tap (beep_btn);
            push_number ("659");  push_number (".05"); tap (beep_btn);
            push_number ("784");  push_number (".05"); tap (beep_btn);
            push_number ("1047"); push_number (".12"); tap (beep_btn);
        }

        private void push_var_x () {
            tap (Btn.QUOTE); tap (Btn.ALPHA); tap (Btn.INV); tap (Btn.ENTER);
        }

        private void push_var_y () {
            tap (Btn.QUOTE); tap (Btn.ALPHA); tap (Btn.NEG); tap (Btn.ENTER);
        }

        /* Pure hardware complex unit (0,1) via LSHIFT+DIV () and LSHIFT+DOT , */
        private void push_imag_unit () {
            tap (Btn.SHL); tap (Btn.DIV);
            tap (Btn.N0); tap (Btn.SHL); tap (Btn.PERIOD); tap (Btn.N1);
            tap (Btn.ENTER);
        }

        /* Transliterate UTF-8 names (including CJK -> Pinyin) to clean HP 48 LCD ASCII */
        private static string sanitize_hp48_credit (string raw_name) {
            string s = raw_name.replace ("史有虎", "SHI YOUHU");

            /* Strip parenthesized @handles like (@reni001) or (@Gabenoh) */
            try {
                var re_handle = new Regex ("\\(@[^)]*\\)");
                s = re_handle.replace (s, -1, 0, "");
            } catch (Error e) {}

            var sb = new StringBuilder ();
            bool prev_space = true;
            string up = s.up ();
            for (int i = 0; i < up.length; i++) {
                char c = up[i];
                bool ok = (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '.';
                if (ok) {
                    sb.append_c (c);
                    prev_space = false;
                } else if (!prev_space) {
                    sb.append_c (' ');
                    prev_space = true;
                }
            }
            return sb.str.strip ();
        }

        /* Wrap long credit names cleanly onto <= 17-char lines (usable width inside "" on HP 48 stack) */
        private static string[] wrap_hp48_credit (string raw_name, int max_chars = 17) {
            string clean = sanitize_hp48_credit (raw_name);
            string[] out_lines = {};
            if (clean.length == 0)
                return out_lines;
            if (clean.length <= max_chars) {
                out_lines += clean;
                return out_lines;
            }

            string current = "";
            foreach (string word in clean.split (" ")) {
                if (word.length == 0)
                    continue;
                if (current.length == 0) {
                    if (word.length <= max_chars) {
                        current = word;
                    } else {
                        out_lines += word.substring (0, max_chars);
                        current = word.substring (max_chars);
                    }
                } else if (current.length + 1 + word.length <= max_chars) {
                    current += " " + word;
                } else {
                    out_lines += current;
                    current = (word.length <= max_chars) ? word : word.substring (0, max_chars);
                }
            }
            if (current.length > 0)
                out_lines += current;
            return out_lines;
        }

        private string[] load_credits_from_version () {
            string[] lines = {};
            var kf = new KeyFile ();
            bool loaded = false;

            try {
                var bytes = GLib.resources_lookup_data ("/io/github/sergiomelas/xway48/meta/VERSION",
                                                        GLib.ResourceLookupFlags.NONE);
                if (bytes != null) {
                    string txt = (string) bytes.get_data ();
                    kf.load_from_data (txt, -1, KeyFileFlags.NONE);
                    loaded = true;
                }
            } catch (Error e) {}

            if (!loaded) {
                try {
                    if (kf.load_from_file ("VERSION", KeyFileFlags.NONE))
                        loaded = true;
                } catch (Error e) {}
            }

            string prog = "XWAY48";
            uint8[] vbuf = new uint8[64];
            X48Hal.core_get_version (vbuf);
            string ver = ((string) vbuf).strip ();
            if (ver == "") ver = "0.0.0";
            string year = "2026";
            string holder = "SERGIO MELAS";

            if (loaded) {
                try { prog = kf.get_string ("Release", "ProgramName").strip (); } catch (Error e) {}
                try { ver = kf.get_string ("Release", "Version").strip (); } catch (Error e) {}
                try { year = kf.get_string ("Release", "Year").strip (); } catch (Error e) {}
                try { holder = kf.get_string ("Release", "CopyrightHolder").strip (); } catch (Error e) {}
            }

            string holder_clean = sanitize_hp48_credit (holder);
            foreach (string l in wrap_hp48_credit ("%s %s %s".printf (prog, ver, year)))
                lines += l;
            foreach (string l in wrap_hp48_credit ("BY %s".printf (holder_clean)))
                lines += l;

            if (loaded) {
                try {
                    string groups = kf.get_string ("Credits", "Groups").strip ();
                    foreach (string g in groups.split (";")) {
                        string grp = "Credits:" + g.strip ();
                        if (!kf.has_group (grp))
                            continue;
                        for (int i = 1; ; i++) {
                            string key = "Entry%d".printf (i);
                            if (!kf.has_key (grp, key))
                                break;
                            string raw = kf.get_string (grp, key).strip ();
                            string raw_person = raw.split ("|")[0].strip ();
                            string clean_person = sanitize_hp48_credit (raw_person);
                            if (clean_person.length > 0 && clean_person != holder_clean) {
                                foreach (string l in wrap_hp48_credit (raw_person))
                                    lines += l;
                            }
                        }
                    }
                } catch (Error e) {}
            }

            lines += "X48 EDDIE C DOST";
            lines += "G ALLEN MORRIS";
            return lines;
        }

        /* Display a brief readable act title banner on stack, pause ~1.1s, then clear */
        private void announce_act (bool is_gx, string title, uint hold_ms = 1100) {
            key_clear (is_gx);
            push_string (title, hold_ms);
            key_clear (is_gx);
        }

        private void build_script (bool is_gx) {
            script = {};

            /* Clean slate & Radians mode via real hardware keys */
            tap (Btn.ON);
            tap (Btn.ON);
            key_clear (is_gx);
            key_rad (is_gx);

            /* Act 1: XWay48 Banner + Explained Beeper Fanfare */
            push_string ("XWAY48 2026", 1200);
            push_string ("BEEP FANFARE", 1000);
            play_fanfare (is_gx);
            hold (400);

            /* Act 2: Pure RPN Symbolic Calculus + 2D Equation Writer + Derivative (SX & GX) */
            announce_act (is_gx, "SYMBOLIC DERIV");
            tap (Btn.QUOTE); tap (Btn.ALPHA); tap (Btn.INV); tap (Btn.ENTER); /* 'X' */
            tap (Btn.SIN);                                                    /* 'SIN(X)' */
            tap (Btn.QUOTE); tap (Btn.ALPHA); tap (Btn.INV); tap (Btn.ENTER); /* 'X' */
            tap (Btn.N3); tap (Btn.ENTER);                                    /* 3 */
            tap (Btn.DIV);                                                    /* 'X/3' */
            tap (Btn.NEG);                                                    /* '-(X/3)' */
            tap (Btn.SHL); tap (Btn.INV);                                     /* 'EXP(-(X/3))' */
            tap (Btn.MUL);                                                    /* 'SIN(X)*EXP(-(X/3))' */
            hold (650);

            /* Open 2D Equation Writer Pretty-Print */
            if (is_gx) {
                tap (Btn.SHL); tap (Btn.DOWN);                                /* VIEW (GX) */
            } else {
                tap (Btn.DOWN); tap (Btn.B);                                  /* DOWN -> VIEW (SX) */
            }
            hold (2200);
            tap (Btn.ON);
            tap (Btn.ON);                                                     /* Exit to stack */
            hold (250);

            /* Exact Symbolic Derivative d/dX via hardware RSHIFT + SIN (∂) */
            tap (Btn.QUOTE); tap (Btn.ALPHA); tap (Btn.INV); tap (Btn.ENTER); /* 'X' */
            tap (Btn.SHR); tap (Btn.SIN);                                     /* ∂ */
            hold (2600);

            /* Act 3: Pure RPN 2D Sinc Plot 'SIN(X)/X' (SX & GX) */
            announce_act (is_gx, "2D SINC WAVE");
            tap (Btn.QUOTE); tap (Btn.ALPHA); tap (Btn.INV); tap (Btn.ENTER); /* 'X' */
            tap (Btn.SIN);                                                    /* 'SIN(X)' */
            tap (Btn.QUOTE); tap (Btn.ALPHA); tap (Btn.INV); tap (Btn.ENTER); /* 'X' */
            tap (Btn.DIV);                                                    /* 'SIN(X)/X' */
            if (!is_gx) {
                tap (Btn.SHL); tap (Btn.N8); tap (Btn.E);                     /* PLOT -> STEQ */
                tap (Btn.B); tap (Btn.A);                                     /* PTYPE -> FUNC */
                tap (Btn.SHL); tap (Btn.N8); tap (Btn.A);                     /* PLOTR PG1 */
                tap (Btn.NXT); tap (Btn.F);                                   /* PLOTR PG2 -> RESET */
                tap (Btn.SHL); tap (Btn.N8); tap (Btn.A);                     /* PLOTR PG1 */
                tap (Btn.A);                                                  /* ERASE */
                tap (Btn.C);                                                  /* AUTO (scales & draws!) */
            } else {
                tap (Btn.QUOTE); tap (Btn.ALPHA); tap (Btn.E); tap (Btn.ALPHA); tap (Btn.DOWN); tap (Btn.STO);
                tap (Btn.SHL); tap (Btn.N8); tap (Btn.A); tap (Btn.A);        /* PLOT -> PTYPE -> FUNC */
                tap (Btn.SHL); tap (Btn.N8); tap (Btn.B); tap (Btn.F);        /* PLOT -> PPAR -> RESET */
                tap (Btn.SHL); tap (Btn.N8); tap (Btn.D);                     /* ERASE */
                tap (Btn.NXT); tap (Btn.E);                                   /* AUTO */
                tap (Btn.SHL); tap (Btn.N8); tap (Btn.E);                     /* DRAX */
                tap (Btn.F);                                                  /* DRAW */
                tap (Btn.SHL); tap (Btn.LEFT);                                /* PICTURE */
            }
            hold (3400);
            tap (Btn.ON);

            /* Act 4+: Model-Native Showcase Finale */
            if (!is_gx) {
                /* HP 48SX Act 4: 5-Petal Polar Rose — pure RPN 'SIN(5*X)' */
                announce_act (false, "5-PETAL ROSE");
                tap (Btn.N5); tap (Btn.ENTER);
                push_var_x ();
                tap (Btn.MUL);
                tap (Btn.SIN);
                tap (Btn.SHL); tap (Btn.N8); tap (Btn.E);                     /* PLOT -> STEQ */
                tap (Btn.B); tap (Btn.C);                                     /* PTYPE -> POLAR */
                tap (Btn.SHL); tap (Btn.N8); tap (Btn.A);                     /* PLOTR PG1 */
                tap (Btn.NXT); tap (Btn.F);                                   /* PLOTR PG2 -> RESET */
                tap (Btn.SHL); tap (Btn.N8); tap (Btn.A);                     /* PLOTR PG1 */
                tap (Btn.A);                                                  /* ERASE */
                tap (Btn.C);                                                  /* AUTO (scales & draws!) */
                hold (3400);
                tap (Btn.ON);

                /* HP 48SX Act 5: Parametric 3:4 Lissajous Harmonic Knot — 'SIN(3*X)+(0,1)*COS(4*X)' */
                announce_act (false, "LISSAJOUS 3-4");
                tap (Btn.N3); tap (Btn.ENTER); push_var_x (); tap (Btn.MUL); tap (Btn.SIN);
                push_imag_unit ();
                tap (Btn.N4); tap (Btn.ENTER); push_var_x (); tap (Btn.MUL); tap (Btn.COS);
                tap (Btn.MUL); tap (Btn.PLUS);
                tap (Btn.SHL); tap (Btn.N8); tap (Btn.E);                     /* PLOT -> STEQ */
                tap (Btn.B); tap (Btn.D);                                     /* PTYPE -> PARAM */
                tap (Btn.SHL); tap (Btn.N8); tap (Btn.A); tap (Btn.NXT); tap (Btn.F); /* RESET */
                tap (Btn.SHL); tap (Btn.N8); tap (Btn.A);
                tap (Btn.NXT); tap (Btn.PERIOD); tap (Btn.N0); tap (Btn.N8); tap (Btn.C); /* RES = .08 */
                tap (Btn.SHL); tap (Btn.N8); tap (Btn.A);
                tap (Btn.A); tap (Btn.C);                                     /* ERASE -> AUTO */
                hold (3600);
                tap (Btn.ON);

                /* HP 48SX Act 6: Parametric 6-Petal Spirograph Star — '(COS(X)+.4*COS(5*X))+(0,1)*(SIN(X)-.4*SIN(5*X))' */
                announce_act (false, "SPIROGRAPH STAR");
                push_var_x (); tap (Btn.COS);
                tap (Btn.PERIOD); tap (Btn.N4); tap (Btn.ENTER);
                tap (Btn.N5); tap (Btn.ENTER); push_var_x (); tap (Btn.MUL); tap (Btn.COS);
                tap (Btn.MUL); tap (Btn.PLUS);
                push_imag_unit ();
                push_var_x (); tap (Btn.SIN);
                tap (Btn.PERIOD); tap (Btn.N4); tap (Btn.ENTER);
                tap (Btn.N5); tap (Btn.ENTER); push_var_x (); tap (Btn.MUL); tap (Btn.SIN);
                tap (Btn.MUL); tap (Btn.MINUS);
                tap (Btn.MUL); tap (Btn.PLUS);
                tap (Btn.SHL); tap (Btn.N8); tap (Btn.E);                     /* PLOT -> STEQ */
                tap (Btn.B); tap (Btn.D);                                     /* PTYPE -> PARAM */
                tap (Btn.SHL); tap (Btn.N8); tap (Btn.A); tap (Btn.NXT); tap (Btn.F); /* RESET */
                tap (Btn.SHL); tap (Btn.N8); tap (Btn.A);
                tap (Btn.NXT); tap (Btn.PERIOD); tap (Btn.N0); tap (Btn.N8); tap (Btn.C); /* RES = .08 */
                tap (Btn.SHL); tap (Btn.N8); tap (Btn.A);
                tap (Btn.A); tap (Btn.C);                                     /* ERASE -> AUTO */
                hold (3800);
                tap (Btn.ON);

                /* HP 48SX Act 7: TRUTH Top-Down Water-Drop Ripples — 'COS(2*√(X^2+Y^2))>0' (RES = #2) */
                announce_act (false, "WATER RIPPLES");
                tap (Btn.PRG); tap (Btn.F); tap (Btn.NXT);                    /* TEST PG2: [D]='>' */
                push_var_x (); tap (Btn.N2); tap (Btn.POWER);
                push_var_y (); tap (Btn.N2); tap (Btn.POWER);
                tap (Btn.PLUS); tap (Btn.SQRT);
                tap (Btn.N2); tap (Btn.MUL); tap (Btn.COS);
                tap (Btn.N0); tap (Btn.ENTER);
                tap (Btn.D);                                                  /* '>' */
                tap (Btn.SHL); tap (Btn.N8); tap (Btn.E);                     /* PLOT -> STEQ */
                tap (Btn.B); tap (Btn.E);                                     /* PTYPE -> TRUTH */
                tap (Btn.SHL); tap (Btn.N8); tap (Btn.A); tap (Btn.NXT); tap (Btn.F); /* RESET */
                tap (Btn.SHL); tap (Btn.N8); tap (Btn.A);
                tap (Btn.NXT); tap (Btn.SHR); tap (Btn.DIV); tap (Btn.N2); tap (Btn.ENTER); tap (Btn.C); /* RES = #2 */
                tap (Btn.SHL); tap (Btn.N8); tap (Btn.A);
                tap (Btn.A); tap (Btn.B);                                     /* ERASE -> DRAW */
                tap (Btn.SHL); tap (Btn.LEFT);                                /* GRAPH */
                hold (4200);
            } else {
                /* HP 48GX Act 4: 3D Water Drop (3x ripples, elevated camera, 15x13 wireframe grid):
                 * Pure RPN: 'COS(9*√(X^2+Y^2))/(1+1.5*(X^2+Y^2))' */
                announce_act (true, "3D WATER DROP");
                push_var_x (); tap (Btn.N2); tap (Btn.POWER);                     /* 'X^2' */
                push_var_y (); tap (Btn.N2); tap (Btn.POWER);                     /* 'Y^2' */
                tap (Btn.PLUS);                                                   /* 'X^2+Y^2' */
                tap (Btn.ENTER);                                                  /* DUP r^2 */
                tap (Btn.SQRT);                                                   /* '√(X^2+Y^2)' */
                tap (Btn.N9); tap (Btn.MUL);                                      /* '9*r' (3x ripples!) */
                tap (Btn.COS);                                                    /* 'COS(9*r)' */
                tap (Btn.SHL); tap (Btn.RIGHT);                                   /* SWAP */
                tap (Btn.N1); tap (Btn.PERIOD); tap (Btn.N5); tap (Btn.MUL);      /* '1.5*r^2' */
                tap (Btn.N1); tap (Btn.PLUS);                                     /* '1+1.5*r^2' */
                tap (Btn.DIV);                                                    /* Water Drop */
                tap (Btn.QUOTE); tap (Btn.ALPHA); tap (Btn.E); tap (Btn.ALPHA); tap (Btn.DOWN); tap (Btn.STO);
                tap (Btn.SHL); tap (Btn.N8); tap (Btn.NXT); tap (Btn.A);          /* PLOT -> 3D */
                tap (Btn.A); tap (Btn.B);                                         /* PTYPE -> WIREF */
                tap (Btn.SHL); tap (Btn.N8); tap (Btn.NXT); tap (Btn.A);          /* PLOT -> 3D */
                tap (Btn.B); tap (Btn.NXT); tap (Btn.E);                          /* VPAR -> PG2 -> RESET */
                /* Elevated 3/4 camera EYEPT=(0, -2.5, 1.4) + dense 15x13 grid */
                tap (Btn.N0); tap (Btn.ENTER);
                tap (Btn.N2); tap (Btn.PERIOD); tap (Btn.N5); tap (Btn.NEG); tap (Btn.ENTER);
                tap (Btn.N1); tap (Btn.PERIOD); tap (Btn.N4); tap (Btn.ENTER);
                tap (Btn.A);                                                      /* EYEPT */
                tap (Btn.N1); tap (Btn.N5); tap (Btn.B);                          /* XSTEP = 15 */
                tap (Btn.N1); tap (Btn.N3); tap (Btn.C);                          /* YSTEP = 13 */
                tap (Btn.SHL); tap (Btn.N8); tap (Btn.D);                         /* ERASE */
                tap (Btn.F);                                                      /* DRAW */
                tap (Btn.SHL); tap (Btn.LEFT);                                    /* PICTURE */
                hold (4800);
            }
            tap (Btn.ON);

            /* Finale Arpeggio + Developer & Translator Credits from VERSION (Single Source of Truth) */
            key_clear (is_gx);
            push_string ("FINALE CREDITS", 1000);
            play_finale_arpeggio (is_gx);
            key_clear (is_gx);
            foreach (string line in load_credits_from_version ()) {
                push_string (line, 850);
            }
            hold (2600);
        }
    }
}
