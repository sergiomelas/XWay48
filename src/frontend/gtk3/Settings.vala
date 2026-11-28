/*
 *  XWay48 — Native Wayland & Multi-OS HP 48SX/48GX Saturn Calculator Emulator
 *  Copyright (C) 2026 Sergio Melas <sergiomelas@gmail.com>
 *
 *  Zone 3A: Cross-Platform User Settings Persistence
 *  (~/.config/xway48/settings.ini on Linux/FreeBSD, %LOCALAPPDATA%\xway48\settings.ini on Windows)
 */

namespace XWay48 {
    public class Settings : Object {
        public bool frameless { get; set; default = false; }
        public bool throttle { get; set; default = true; }
        public bool mute_beeper { get; set; default = false; }
        public int window_width { get; set; default = 368; }
        public int window_height { get; set; default = 740; }
        public int window_x { get; set; default = -1; }
        public int window_y { get; set; default = -1; }

        private string get_settings_path () {
            string cfg_base = Environment.get_user_config_dir ();
            string dir = Path.build_filename (cfg_base, "xway48");
            DirUtils.create_with_parents (dir, 0755);
            return Path.build_filename (dir, "settings.ini");
        }

        public void load () {
            string path = get_settings_path ();
            var kf = new KeyFile ();
            try {
                kf.load_from_file (path, KeyFileFlags.NONE);
            } catch (Error e) {
                return;
            }

            try { frameless = kf.get_boolean ("ui", "frameless"); } catch (Error e) {}
            try { throttle = kf.get_boolean ("emulator", "throttle"); } catch (Error e) {}
            try { mute_beeper = kf.get_boolean ("audio", "mute_beeper"); } catch (Error e) {}
            try {
                int w = kf.get_integer ("ui", "window_width");
                if (w >= 240 && w <= 3840) window_width = w;
            } catch (Error e) {}
            try {
                int h = kf.get_integer ("ui", "window_height");
                if (h >= 483 && h <= 3840) window_height = h;
            } catch (Error e) {}
            try { window_x = kf.get_integer ("ui", "window_x"); } catch (Error e) {}
            try { window_y = kf.get_integer ("ui", "window_y"); } catch (Error e) {}
        }

        public void save () {
            var kf = new KeyFile ();
            kf.set_boolean ("ui", "frameless", frameless);
            kf.set_integer ("ui", "window_width", window_width);
            kf.set_integer ("ui", "window_height", window_height);
            kf.set_integer ("ui", "window_x", window_x);
            kf.set_integer ("ui", "window_y", window_y);
            kf.set_boolean ("emulator", "throttle", throttle);
            kf.set_boolean ("audio", "mute_beeper", mute_beeper);

            try {
                FileUtils.set_contents (get_settings_path (), kf.to_data ());
            } catch (Error e) {
                /* Non-fatal if config dir is read-only */
            }
        }
    }
}
