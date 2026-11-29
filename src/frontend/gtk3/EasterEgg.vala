/*
 *  XWay48 — Native Wayland & Multi-OS HP 48SX/48GX Saturn Calculator Emulator
 *  Copyright (C) 2026 Sergio Melas <sergiomelas@gmail.com>
 *
 *  Zone 3A: Non-Destructive Looping Easter Egg (HP 48SX & HP 48GX Verified)
 *  Triggered via Ctrl + Alt + Shift + Click on the XWay48 emblem in About.
 *  - Zero host timers: runs act-by-act short native HP 48 RPL snippets via
 *    XWay48Frontend's deterministic KEYSTATE/KEYBUFFER paste engine
 *  - Uses native HP 48 `7 FREEZE` to hold banners, plots & credit pages cleanly
 *    between snippets (zero blank stack flashes), renders heavy plots in Turbo
 *    (< 0.1 s), and holds each showcase frame for 2.0 s via `PVIEW` + `WAIT`
 *  - Any mouse click or keyboard key stops immediately and restores the exact
 *    pre-demo RAM snapshot, CPU registers, throttle, audio mute & RTC clock
 *  - Reads developer & translator credits dynamically from embedded VERSION
 */

namespace XWay48 {
    public class EasterEgg : Object {
        public bool running { get; private set; default = false; }

        private FaceplateView? view = null;
        private bool saved_throttle = true;
        private bool saved_muted = false;

        public void start (FaceplateView? faceplate) {
            if (running || faceplate == null)
                return;

            if (!X48Hal.core_snapshot_save ())
                return;

            view = faceplate;
            view.demo_active = true;
            saved_throttle = X48Hal.core_get_throttle ();
            saved_muted = X48Hal.audio_is_muted ();
            running = true;

            DemoLine[] lines = (faceplate.model == X48Hal.Model.GX)
                ? build_gx_lines ()
                : build_sx_lines ();

            if (Frontend.instance != null)
                Frontend.instance.start_rpl_demo_lines (lines, saved_muted);
        }

        public void stop () {
            if (!running)
                return;

            running = false;
            if (Frontend.instance != null)
                Frontend.instance.cancel_demo_paste ();

            X48Hal.core_set_throttle (saved_throttle);
            X48Hal.audio_set_muted (saved_muted);
            X48Hal.core_snapshot_restore ();

            if (view != null) {
                view.demo_active = false;
                view.release_all_keys ();
                view.queue_draw ();
                view = null;
            }
        }

        /* Center a sanitized ASCII string across the 21-column HP 48 LCD DISP width */
        private static string center_lcd (string text, int width = 21) {
            if (text.length >= width)
                return text.substring (0, width);
            int pad = (width - text.length) / 2;
            return string.nfill (pad, ' ') + text;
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

        /* Wrap long credit names cleanly onto <= 21-char lines for HP 48 DISP */
        private static string[] wrap_hp48_credit (string raw_name, int max_chars = 21) {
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

        private static string[] load_credits_from_version () {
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

            lines += "WAYLAND GTK3 HAL";
            return lines;
        }

        private static void add_act (GLib.Array<DemoLine> acts, string rpl, bool realtime_exec) {
            DemoLine dl = DemoLine () { rpl = rpl, realtime_exec = realtime_exec };
            acts.append_val (dl);
        }

        /* Plot act: frozen title splash while Turbo renders PICT, then 2.0 s PVIEW hold */
        private static void add_plot_act (GLib.Array<DemoLine> acts, string title, string draw_rpl) {
            add_act (acts,
                "« TEXT CLLCD \"" + center_lcd (title) + "\" 3 DISP 7 FREEZE »",
                false
            );
            add_act (acts, draw_rpl, false);
            add_act (acts, "« { #0d #0d } PVIEW 2 WAIT »", true);
        }

        /* Append paginated 5-row HP 48 DISP Hall of Fame pages (2.0 s Real-Time hold + FREEZE) */
        private static void append_credits_acts (GLib.Array<DemoLine> acts) {
            add_act (acts,
                "« TEXT CLLCD \"" + center_lcd ("HALL OF FAME") + "\" 3 DISP " +
                "523 .05 BEEP 659 .05 BEEP 784 .05 BEEP 1047 .12 BEEP 1 WAIT 7 FREEZE »",
                true
            );

            string[] lines = load_credits_from_version ();
            int per_page = 5;
            for (int i = 0; i < lines.length; i += per_page) {
                var sb = new StringBuilder ("« TEXT CLLCD ");
                for (int r = 0; r < per_page && (i + r) < lines.length; r++) {
                    sb.append ("\"");
                    sb.append (center_lcd (lines[i + r]));
                    sb.append ("\" %d DISP ".printf (r + 2));
                }
                sb.append ("2 WAIT 7 FREEZE »");
                add_act (acts, sb.str, true);
            }
        }

        private static DemoLine[] to_array (GLib.Array<DemoLine> acts) {
            DemoLine[] arr = new DemoLine[acts.length];
            for (uint i = 0; i < acts.length; i++)
                arr[i] = acts.index (i);
            return arr;
        }

        /* =====================================================================
         * HP 48GX Act-by-Act Native RPL Showcase
         * ===================================================================== */
        private static DemoLine[] build_gx_lines () {
            var acts = new GLib.Array<DemoLine> ();

            /* Act 1: Welcome Banner + Opening Fanfare (held with 7 FREEZE) */
            add_act (acts,
                "« RAD CLEAR TEXT CLLCD " +
                "\"" + center_lcd ("XWAY48 2026") + "\" 2 DISP " +
                "\"" + center_lcd ("HP 48GX SATURN") + "\" 4 DISP " +
                "\"" + center_lcd ("NATIVE RPL DEMO") + "\" 6 DISP " +
                "440 .06 BEEP 554 .06 BEEP 659 .10 BEEP 2 WAIT 7 FREEZE »",
                true
            );

            /* Act 2: EquationWriter 2D Pretty-Print & Symbolic Derivative (seamless single act) */
            add_act (acts,
                "« TEXT CLLCD \"" + center_lcd ("SYMBOLIC CALCULUS") + "\" 3 DISP 7 FREEZE »",
                false
            );
            add_act (acts,
                "« 'SIN(X)*EXP(-(X/3))' DUP 0 →GROB CLLCD →LCD 2 WAIT " +
                "'X' ∂ 0 →GROB CLLCD →LCD 2 WAIT CLEAR 7 FREEZE »",
                true
            );

            /* Act 3: 2D Sinc Wave FUNCTION Plot (Turbo draw + 2.0 s PVIEW hold) */
            add_plot_act (acts, "2D SINC WAVE",
                "« 'PPAR' PURGE 'SIN(X)/X' STEQ FUNCTION " +
                "10 NEG 10 XRNG .4 NEG 1.2 YRNG ERASE DRAX DRAW 7 FREEZE »"
            );

            /* Act 4: HP 48GX Native 3D Water Drop WIREFRAME (Turbo draw + 2.0 s PVIEW hold) */
            add_plot_act (acts, "3D WATER DROP",
                "« 'VPAR' PURGE 'PPAR' PURGE " +
                "'COS(9*√(X^2+Y^2))/(1+1.5*(X^2+Y^2))' STEQ WIREFRAME " +
                "{ -1 1 -1 1 -1 1 -1 1 -1 1 0 -2.5 1.4 13 11 } 'VPAR' STO " +
                "ERASE DRAW 7 FREEZE »"
            );

            /* Finale: Arpeggio + Paginated VERSION Hall of Fame (2.0 s per page) */
            append_credits_acts (acts);
            return to_array (acts);
        }

        /* =====================================================================
         * HP 48SX Act-by-Act Native RPL Showcase
         * ===================================================================== */
        private static DemoLine[] build_sx_lines () {
            var acts = new GLib.Array<DemoLine> ();

            /* Act 1: Welcome Banner + Opening Fanfare (held with 7 FREEZE) */
            add_act (acts,
                "« RAD CLEAR TEXT CLLCD " +
                "\"" + center_lcd ("XWAY48 2026") + "\" 2 DISP " +
                "\"" + center_lcd ("HP 48SX SATURN") + "\" 4 DISP " +
                "\"" + center_lcd ("NATIVE RPL DEMO") + "\" 6 DISP " +
                "440 .06 BEEP 554 .06 BEEP 659 .10 BEEP 2 WAIT 7 FREEZE »",
                true
            );

            /* Act 2: EquationWriter 2D Pretty-Print & Symbolic Derivative (seamless single act) */
            add_act (acts,
                "« TEXT CLLCD \"" + center_lcd ("SYMBOLIC CALCULUS") + "\" 3 DISP 7 FREEZE »",
                false
            );
            add_act (acts,
                "« 'SIN(X)*EXP(-(X/3))' DUP 0 →GROB CLLCD →LCD 2 WAIT " +
                "'X' ∂ 0 →GROB CLLCD →LCD 2 WAIT CLEAR 7 FREEZE »",
                true
            );

            /* Act 3: 2D Sinc Wave FUNCTION Plot */
            add_plot_act (acts, "2D SINC WAVE",
                "« 'PPAR' PURGE 'SIN(X)/X' STEQ FUNCTION " +
                "10 NEG 10 XRNG .4 NEG 1.2 YRNG ERASE DRAX DRAW 7 FREEZE »"
            );

            /* Act 4: HP 48SX 5-Petal POLAR Rose */
            add_plot_act (acts, "5-PETAL ROSE",
                "« 'PPAR' PURGE 'SIN(5*X)' STEQ POLAR " +
                "1.8 NEG 1.8 XRNG 1.2 NEG 1.2 YRNG ERASE DRAW 7 FREEZE »"
            );

            /* Act 5: HP 48SX Parametric 3:4 Lissajous Harmonic Knot */
            add_plot_act (acts, "LISSAJOUS 3-4",
                "« 'PPAR' PURGE 'SIN(3*X)+(0,1)*COS(4*X)' STEQ PARAMETRIC " +
                "1.8 NEG 1.8 XRNG 1.2 NEG 1.2 YRNG .08 RES ERASE DRAW 7 FREEZE »"
            );

            /* Act 6: HP 48SX Parametric 6-Petal Spirograph Star */
            add_plot_act (acts, "SPIROGRAPH STAR",
                "« 'PPAR' PURGE '(COS(X)+.4*COS(5*X))+(0,1)*(SIN(X)-.4*SIN(5*X))' STEQ PARAMETRIC " +
                "2 NEG 2 XRNG 1.5 NEG 1.5 YRNG .08 RES ERASE DRAW 7 FREEZE »"
            );

            /* Act 7: HP 48SX TRUTH Top-Down Water-Drop Ripples */
            add_plot_act (acts, "WATER RIPPLES",
                "« 'PPAR' PURGE 'SIGN(COS(2*√(X^2+Y^2)))==1' STEQ TRUTH " +
                "4 NEG 4 XRNG 2.5 NEG 2.5 YRNG #3d RES ERASE DRAW 7 FREEZE »"
            );

            /* Finale: Arpeggio + Paginated VERSION Hall of Fame (2.0 s per page) */
            append_credits_acts (acts);
            return to_array (acts);
        }
    }
}
