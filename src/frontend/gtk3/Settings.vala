/*
 *  XWay48 — Native Wayland & Multi-OS HP 48SX/48GX Saturn Calculator Emulator
 *  Copyright (C) 2026 Sergio Melas <sergiomelas@gmail.com>
 *
 *  Zone 3A: Non-Destructive Fault-Tolerant User Settings Persistence
 *  (~/.config/xway48/settings.ini on Linux/FreeBSD, %LOCALAPPDATA%\xway48\settings.ini on Windows)
 *
 *  Follows XWay48 ISA-88 Fault-Tolerance: validates existence, types, and ranges.
 *  If settings.ini on disk is corrupted or out-of-range, safe RAM defaults are used
 *  and the faulty file on disk is preserved untouched until an explicit user UI edit.
 */

namespace XWay48 {
    public enum StatePolicy {
        SAVE = 0,
        ASK = 1,
        DISCARD = 2;

        public string to_config_string () {
            switch (this) {
                case ASK:     return "ask";
                case DISCARD: return "discard";
                default:      return "save";
            }
        }

        public static bool try_parse (string raw, out StatePolicy result) {
            string norm = raw.strip ().down ();
            if (norm == "save")    { result = StatePolicy.SAVE;    return true; }
            if (norm == "ask")     { result = StatePolicy.ASK;     return true; }
            if (norm == "discard") { result = StatePolicy.DISCARD; return true; }
            result = StatePolicy.SAVE;
            return false;
        }
    }

    public class Settings : Object {
        public const int MIN_WIDTH  = 240;
        public const int MAX_WIDTH  = 3840;
        public const int MIN_HEIGHT = 483;
        public const int MAX_HEIGHT = 3840;
        public const int MIN_POS    = -1;
        public const int MAX_POS    = 16384;

        public bool frameless { get; set; default = false; }
        public bool throttle { get; set; default = true; }
        public bool mute_beeper { get; set; default = false; }
        public StatePolicy on_rom_switch { get; set; default = StatePolicy.SAVE; }
        public StatePolicy on_exit { get; set; default = StatePolicy.SAVE; }
        public int window_width { get; set; default = 368; }
        public int window_height { get; set; default = 740; }
        public int window_x { get; set; default = -1; }
        public int window_y { get; set; default = -1; }
        public bool loaded_faulty { get; private set; default = false; }

        private string get_settings_path (bool create_dir) {
            string cfg_base = Environment.get_user_config_dir ();
            string dir = Path.build_filename (cfg_base, "xway48");
            if (create_dir)
                DirUtils.create_with_parents (dir, 0755);
            return Path.build_filename (dir, "settings.ini");
        }

        private bool read_bool_checked (KeyFile kf, string group, string key, bool fallback) {
            if (!kf.has_group (group))
                return fallback;
            try {
                if (!kf.has_key (group, key))
                    return fallback;
                return kf.get_boolean (group, key);
            } catch (Error e) {
                loaded_faulty = true;
                return fallback;
            }
        }

        private int read_int_checked (KeyFile kf, string group, string key, int min_v, int max_v, int fallback) {
            if (!kf.has_group (group))
                return fallback;
            try {
                if (!kf.has_key (group, key))
                    return fallback;
                int v = kf.get_integer (group, key);
                if (v < min_v || v > max_v) {
                    loaded_faulty = true;
                    return fallback;
                }
                return v;
            } catch (Error e) {
                loaded_faulty = true;
                return fallback;
            }
        }

        private StatePolicy read_policy_checked (KeyFile kf, string group, string key, StatePolicy fallback) {
            if (!kf.has_group (group))
                return fallback;
            try {
                if (!kf.has_key (group, key))
                    return fallback;
                StatePolicy parsed;
                if (!StatePolicy.try_parse (kf.get_string (group, key), out parsed)) {
                    loaded_faulty = true;
                    return fallback;
                }
                return parsed;
            } catch (Error e) {
                loaded_faulty = true;
                return fallback;
            }
        }

        public void load () {
            loaded_faulty = false;
            string path = get_settings_path (false);
            if (!FileUtils.test (path, FileTest.EXISTS))
                return;

            if (!FileUtils.test (path, FileTest.IS_REGULAR)) {
                loaded_faulty = true;
                return;
            }

            var kf = new KeyFile ();
            try {
                kf.load_from_file (path, KeyFileFlags.NONE);
            } catch (Error e) {
                loaded_faulty = true;
                return;
            }

            frameless     = read_bool_checked   (kf, "ui", "frameless", false);
            window_width  = read_int_checked    (kf, "ui", "window_width", MIN_WIDTH, MAX_WIDTH, 368);
            window_height = read_int_checked    (kf, "ui", "window_height", MIN_HEIGHT, MAX_HEIGHT, 740);
            window_x      = read_int_checked    (kf, "ui", "window_x", MIN_POS, MAX_POS, -1);
            window_y      = read_int_checked    (kf, "ui", "window_y", MIN_POS, MAX_POS, -1);
            throttle      = read_bool_checked   (kf, "emulator", "throttle", true);
            mute_beeper   = read_bool_checked   (kf, "audio", "mute_beeper", false);
            on_rom_switch = read_policy_checked (kf, "state", "on_rom_switch", StatePolicy.SAVE);
            on_exit       = read_policy_checked (kf, "state", "on_exit", StatePolicy.SAVE);
        }

        public void save (bool explicit_user_edit = false) {
            /* Non-destructive protection: never overwrite a faulty file on implicit shutdown */
            if (loaded_faulty && !explicit_user_edit)
                return;

            int safe_w = window_width.clamp (MIN_WIDTH, MAX_WIDTH);
            int safe_h = window_height.clamp (MIN_HEIGHT, MAX_HEIGHT);
            int safe_x = window_x.clamp (MIN_POS, MAX_POS);
            int safe_y = window_y.clamp (MIN_POS, MAX_POS);

            var kf = new KeyFile ();
            kf.set_boolean ("ui", "frameless", frameless);
            kf.set_integer ("ui", "window_width", safe_w);
            kf.set_integer ("ui", "window_height", safe_h);
            kf.set_integer ("ui", "window_x", safe_x);
            kf.set_integer ("ui", "window_y", safe_y);
            kf.set_boolean ("emulator", "throttle", throttle);
            kf.set_boolean ("audio", "mute_beeper", mute_beeper);
            kf.set_string  ("state", "on_rom_switch", on_rom_switch.to_config_string ());
            kf.set_string  ("state", "on_exit", on_exit.to_config_string ());

            try {
                FileUtils.set_contents (get_settings_path (true), kf.to_data ());
                loaded_faulty = false;
            } catch (Error e) {
                /* Non-fatal if config dir is read-only */
            }
        }
    }
}
