/*
 *  XWay48 — Native Wayland & Multi-OS HP 48SX/48GX Saturn Calculator Emulator
 *  Copyright (C) 2026 Sergio Melas <sergiomelas@gmail.com>
 *
 *  Zone 3A: 3-Tab About Dialog (About | Credits | License) driven by VERSION
 */

namespace XWay48 {
    public class AboutDialog {
        private static KeyFile? open_release_metadata () {
            var kf = new KeyFile ();
            try {
                var bytes = GLib.resources_lookup_data ("/io/github/sergiomelas/xway48/meta/VERSION",
                                                        GLib.ResourceLookupFlags.NONE);
                if (bytes != null) {
                    string txt = (string) bytes.get_data ();
                    if (kf.load_from_data (txt, -1, KeyFileFlags.NONE))
                        return kf;
                }
            } catch (Error e) {}

            string[] candidates = {
                "VERSION",
                "/usr/share/doc/xway48/VERSION",
                "/usr/local/share/doc/xway48/VERSION"
            };
            foreach (var p in candidates) {
                try {
                    if (kf.load_from_file (p, KeyFileFlags.NONE))
                        return kf;
                } catch (Error e) {}
            }
            foreach (var dir in Environment.get_system_data_dirs ()) {
                try {
                    if (kf.load_from_file (Path.build_filename (dir, "doc", "xway48", "VERSION"), KeyFileFlags.NONE))
                        return kf;
                } catch (Error e) {}
                try {
                    if (kf.load_from_file (Path.build_filename (dir, "VERSION"), KeyFileFlags.NONE))
                        return kf;
                } catch (Error e) {}
            }
            return null;
        }

        private static string read_key (KeyFile? kf, string group, string key, string fallback) {
            if (kf != null) {
                try {
                    string val = kf.get_string (group, key).strip ();
                    if (val.length > 0)
                        return val;
                } catch (Error e) {}
            }
            return fallback;
        }

        public static string get_issues_url () {
            var kf = open_release_metadata ();
            return read_key (kf, "Release", "IssuesUrl",
                             "https://github.com/sergiomelas/XWay48/issues");
        }

        private static string load_license_text () {
            string[] candidates = {
                "/usr/share/doc/xway48/copyright",
                "/usr/share/doc/xway48/COPYING",
                "/usr/local/share/doc/xway48/COPYING",
                "COPYING"
            };
            foreach (var p in candidates) {
                try {
                    string contents;
                    if (FileUtils.get_contents (p, out contents) && contents.length > 0)
                        return contents;
                } catch (Error e) {}
            }
            return
                "XWay48 is free software: you can redistribute it and/or modify it under the\n" +
                "terms of the GNU General Public License as published by the Free Software\n" +
                "Foundation, either version 3 of the License, or (at your option) any later\n" +
                "version.\n\n" +
                "This program is distributed in the hope that it will be useful, but WITHOUT\n" +
                "ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or\n" +
                "FITNESS FOR A PARTICULAR PURPOSE. See the GNU General Public License for\n" +
                "more details:\n\n" +
                "https://www.gnu.org/licenses/gpl-3.0.html\n";
        }

        private static void open_uri (string uri, Gtk.Window? parent) {
            X48Hal.open_uri (uri);
        }

        private static string translate_credit_heading (string heading) {
            if (heading == "Lead Architect/Programmer")
                return _("Lead Architect/Programmer");
            if (heading == "Translated by")
                return _("Translated by");
            return _(heading);
        }

        private static string format_credit_entry (string entry, string layout) {
            string[] parts = entry.split ("|");
            string name  = parts.length > 0 ? parts[0].strip () : "";
            string desc  = parts.length > 1 ? parts[1].strip () : "";
            string url   = parts.length > 2 ? parts[2].strip () : "";
            string email = parts.length > 3 ? parts[3].strip () : "";
            if (name.length == 0)
                return "";

            string esc_name = Markup.escape_text (name);
            string name_mk = (url.length > 0)
                ? "<a href=\"%s\">%s</a>".printf (Markup.escape_text (url), esc_name)
                : esc_name;

            if (layout == "stacked") {
                var sb = new StringBuilder ();
                if (email.length > 0) {
                    string esc_email = Markup.escape_text (email);
                    sb.append_printf ("%s &lt;<a href=\"mailto:%s\">%s</a>&gt;", name_mk, esc_email, esc_email);
                } else {
                    sb.append (name_mk);
                }
                if (desc.length > 0)
                    sb.append_printf ("\n<span size=\"small\">%s</span>", Markup.escape_text (desc));
                return sb.str;
            }
            if (desc.length > 0)
                return "%s — <span size=\"small\">%s</span>".printf (name_mk, Markup.escape_text (desc));
            return name_mk;
        }

        private static void populate_xway48_credits (Gtk.Grid grid, KeyFile? kf, Gtk.Window dlg) {
            int row = 0;
            bool populated = false;

            if (kf != null) {
                string groups_raw = read_key (kf, "Credits", "Groups", "");
                foreach (string raw_id in groups_raw.split (";")) {
                    string gid = raw_id.strip ();
                    if (gid.length == 0)
                        continue;
                    string sec = "Credits:%s".printf (gid);
                    if (!kf.has_group (sec))
                        continue;

                    string heading = read_key (kf, sec, "Heading", "");
                    string layout  = read_key (kf, sec, "Layout", "inline");
                    var lines = new StringBuilder ();
                    for (int i = 1; ; i++) {
                        string key = "Entry%d".printf (i);
                        string val = read_key (kf, sec, key, "");
                        if (val.length == 0)
                            break;
                        string line = format_credit_entry (val, layout);
                        if (line.length > 0) {
                            if (lines.len > 0)
                                lines.append ("\n");
                            lines.append (line);
                        }
                    }

                    if (heading.length > 0 && lines.len > 0) {
                        add_credit_row (grid, ref row, translate_credit_heading (heading), lines.str, dlg);
                        populated = true;
                        if (gid == "lead") {
                            add_credit_row (grid, ref row, _("Documented & Packaged by"),
                                "<a href=\"https://github.com/sergiomelas\">Sergio Melas</a> " +
                                "&lt;<a href=\"mailto:sergiomelas@gmail.com\">sergiomelas@gmail.com</a>&gt;", dlg);
                        }
                    }
                }
            }

            if (!populated) {
                add_credit_row (grid, ref row, _("Lead Architect/Programmer"),
                    "<a href=\"https://github.com/sergiomelas\">Sergio Melas</a> " +
                    "&lt;<a href=\"mailto:sergiomelas@gmail.com\">sergiomelas@gmail.com</a>&gt;\n" +
                    "<span size=\"small\">Wayland HAL, 3-Zone Core Engine, Multi-OS Architecture &amp; Vala GTK3 UI</span>", dlg);
                add_credit_row (grid, ref row, _("Documented & Packaged by"),
                    "<a href=\"https://github.com/sergiomelas\">Sergio Melas</a> " +
                    "&lt;<a href=\"mailto:sergiomelas@gmail.com\">sergiomelas@gmail.com</a>&gt;", dlg);
            }
        }

        private static void add_credit_row (Gtk.Grid grid, ref int row, string heading, string markup, Gtk.Window parent) {
            var h_lbl = new Gtk.Label (null);
            h_lbl.set_markup ("<b>%s</b>".printf (Markup.escape_text (heading)));
            h_lbl.halign = Gtk.Align.END;
            h_lbl.valign = Gtk.Align.START;
            grid.attach (h_lbl, 0, row, 1, 1);

            var v_lbl = new Gtk.Label (null);
            v_lbl.set_markup (markup);
            v_lbl.track_visited_links = false;
            v_lbl.wrap = true;
            v_lbl.max_width_chars = 52;
            v_lbl.xalign = 0.0f;
            v_lbl.halign = Gtk.Align.START;
            v_lbl.valign = Gtk.Align.START;
            v_lbl.hexpand = true;
            v_lbl.activate_link.connect ((uri) => {
                open_uri (uri, parent);
                return true;
            });
            grid.attach (v_lbl, 1, row, 1, 1);
            row++;
        }

        public static bool show (Gtk.Window? parent) {
            bool easter_egg_triggered = false;
            uint8[] ver_buf = new uint8[32];
            X48Hal.core_get_version (ver_buf);
            string compiled_ver = (string) ver_buf;

            var kf = open_release_metadata ();
            string prog_name  = read_key (kf, "Release", "ProgramName", "XWay48");
            string ver_str    = read_key (kf, "Release", "Version", compiled_ver);
            string deco_str   = read_key (kf, "Release", "Decoration", "M3 Bring-Up");
            string year_str   = read_key (kf, "Release", "Year", "2026");
            string holder_str = read_key (kf, "Release", "CopyrightHolder", "Sergio Melas");
            string home_url   = read_key (kf, "Release", "Homepage", "https://github.com/sergiomelas/xway48");
            string supp_os    = read_key (kf, "Release", "SupportedOS", "Linux, FreeBSD, Windows");
            string full_comp  = read_key (kf, "Release", "FullySupportedCompositors",
                                          "KWin (KDE Plasma 6), GNOME Shell (Mutter), Labwc (wlroots), Windows (Win32/DWM)");
            string part_comp  = read_key (kf, "Release", "PartiallySupportedCompositors",
                                          "wlroots-compatible compositors");
            string tab_title  = read_key (kf, "Credits", "TabTitle", "🚀 XWay48 (2026)");

            var dlg = new Gtk.Dialog ();
            dlg.title = _("About %s").printf (prog_name);
            dlg.modal = true;
            if (parent != null)
                dlg.transient_for = parent;
            dlg.set_default_size (540, 440);
            dlg.resizable = true;

            var content = dlg.get_content_area ();
            content.spacing = 0;

            var top_stack = new Gtk.Stack ();
            top_stack.transition_type = Gtk.StackTransitionType.NONE;
            top_stack.homogeneous = true;
            top_stack.hexpand = true;
            top_stack.vexpand = true;

            // ── Tab 1: About ─────────────────────────────────────────────
            var main_page = new Gtk.Box (Gtk.Orientation.VERTICAL, 8);
            main_page.margin_top = 18;
            main_page.margin_bottom = 18;
            main_page.margin_start = 28;
            main_page.margin_end = 28;
            main_page.halign = Gtk.Align.CENTER;
            main_page.valign = Gtk.Align.CENTER;

            var logo_img = new Gtk.Image.from_pixbuf (X48Native.render_app_icon (96));
            logo_img.halign = Gtk.Align.CENTER;
            var logo_eb = new Gtk.EventBox ();
            logo_eb.visible_window = false;
            logo_eb.halign = Gtk.Align.CENTER;
            logo_eb.margin_bottom = 4;
            logo_eb.add (logo_img);
            logo_eb.button_press_event.connect ((ev) => {
                Gdk.ModifierType combo = Gdk.ModifierType.CONTROL_MASK |
                                         Gdk.ModifierType.MOD1_MASK |
                                         Gdk.ModifierType.SHIFT_MASK;
                if (ev.button == 1 && (ev.state & combo) == combo) {
                    easter_egg_triggered = true;
                    dlg.response (Gtk.ResponseType.CLOSE);
                    return true;
                }
                return false;
            });
            main_page.pack_start (logo_eb, false, false, 0);

            var title_lbl = new Gtk.Label (null);
            title_lbl.set_markup ("<b><span size=\"x-large\">%s</span></b>".printf (Markup.escape_text (prog_name)));
            title_lbl.halign = Gtk.Align.CENTER;
            main_page.pack_start (title_lbl, false, false, 0);

            var ver_lbl = new Gtk.Label ("%s\n%s".printf (ver_str, deco_str));
            ver_lbl.justify = Gtk.Justification.CENTER;
            ver_lbl.halign = Gtk.Align.CENTER;
            ver_lbl.opacity = 0.85;
            main_page.pack_start (ver_lbl, false, false, 0);

            var comments_lbl = new Gtk.Label (
                _("%s — Native Wayland & Multi-OS HP 48SX / HP 48GX Saturn Emulator.\n").printf (prog_name) +
                _("Supported operating systems: %s\n").printf (supp_os) +
                _("Fully supported compositors: %s\n").printf (full_comp) +
                _("Partially supported compositors: %s").printf (part_comp)
            );
            comments_lbl.justify = Gtk.Justification.CENTER;
            comments_lbl.halign = Gtk.Align.CENTER;
            comments_lbl.wrap = true;
            comments_lbl.max_width_chars = 64;
            comments_lbl.margin_top = 4;
            main_page.pack_start (comments_lbl, false, false, 0);

            var web_lbl = new Gtk.Label (null);
            web_lbl.set_markup ("<a href=\"%s\">%s</a>".printf (Markup.escape_text (home_url), Markup.escape_text (_("Website"))));
            web_lbl.track_visited_links = false;
            web_lbl.halign = Gtk.Align.CENTER;
            web_lbl.margin_top = 4;
            web_lbl.activate_link.connect ((uri) => {
                open_uri (uri, dlg);
                return true;
            });
            main_page.pack_start (web_lbl, false, false, 0);

            var copy_lbl = new Gtk.Label (null);
            copy_lbl.set_markup ("<span size=\"small\">Copyright © %s %s</span>".printf (
                Markup.escape_text (year_str), Markup.escape_text (holder_str)
            ));
            copy_lbl.halign = Gtk.Align.CENTER;
            copy_lbl.margin_top = 4;
            copy_lbl.opacity = 0.82;
            main_page.pack_start (copy_lbl, false, false, 0);

            var short_lic = new Gtk.Label (null);
            short_lic.set_markup (
                "<span size=\"x-small\">%s <a href=\"license\">%s</a></span>".printf (
                    Markup.escape_text (_("This program comes with absolutely no warranty.")),
                    Markup.escape_text (_("GNU General Public License, version 3 or later"))
                )
            );
            short_lic.track_visited_links = false;
            short_lic.justify = Gtk.Justification.CENTER;
            short_lic.halign = Gtk.Align.CENTER;
            short_lic.opacity = 0.78;
            short_lic.activate_link.connect ((uri) => {
                if (uri == "license") {
                    top_stack.visible_child_name = "license";
                    return true;
                }
                open_uri (uri, dlg);
                return true;
            });
            main_page.pack_start (short_lic, false, false, 0);

            top_stack.add_titled (main_page, "main", _("About"));

            // ── Tab 2: Credits ───────────────────────────────────────────
            var credits_page = new Gtk.Box (Gtk.Orientation.VERTICAL, 8);
            credits_page.margin_top = 10;
            credits_page.margin_bottom = 12;
            credits_page.margin_start = 16;
            credits_page.margin_end = 16;

            var credits_stack = new Gtk.Stack ();
            credits_stack.transition_type = Gtk.StackTransitionType.NONE;
            credits_stack.vhomogeneous = false;
            credits_stack.hexpand = true;
            credits_stack.vexpand = true;

            var credits_switcher = new Gtk.StackSwitcher ();
            credits_switcher.stack = credits_stack;
            credits_switcher.halign = Gtk.Align.FILL;
            credits_switcher.hexpand = true;
            credits_switcher.homogeneous = true;
            credits_page.pack_start (credits_switcher, false, true, 0);

            var xw_grid = new Gtk.Grid ();
            xw_grid.row_spacing = 8;
            xw_grid.column_spacing = 12;
            xw_grid.margin_top = 10;
            xw_grid.margin_start = 8;
            xw_grid.margin_end = 8;
            populate_xway48_credits (xw_grid, kf, dlg);

            var hist_grid = new Gtk.Grid ();
            hist_grid.row_spacing = 8;
            hist_grid.column_spacing = 12;
            hist_grid.margin_top = 10;
            hist_grid.margin_start = 8;
            hist_grid.margin_end = 8;
            int h_row = 0;
            add_credit_row (hist_grid, ref h_row, _("Original x48 Author"),
                "Eddie C. Dost &lt;ecd@dressler.de&gt;\n" +
                "<span size=\"small\">Original 1994 HP 48SX/48GX Saturn CPU Emulator</span>", dlg);
            add_credit_row (hist_grid, ref h_row, _("Upstream Maintainer"),
                "G. Allen Morris III", dlg);
            add_credit_row (hist_grid, ref h_row, _("Upstream Tribute"),
                Markup.escape_text (_("Modernized for native Wayland, FreeBSD & Windows from the classic X11 x48 project (GPL).")), dlg);

            credits_stack.add_titled (xw_grid, "xway48", tab_title);
            credits_stack.add_titled (hist_grid, "x48_historic", "🏛️ x48 (Historic)");

            var credits_sw = new Gtk.ScrolledWindow (null, null);
            credits_sw.set_policy (Gtk.PolicyType.AUTOMATIC, Gtk.PolicyType.AUTOMATIC);
            credits_sw.shadow_type = Gtk.ShadowType.NONE;
            credits_sw.hexpand = true;
            credits_sw.vexpand = true;
            credits_sw.add (credits_stack);
            credits_page.pack_start (credits_sw, true, true, 0);

            top_stack.add_titled (credits_page, "credits", _("Credits"));

            // ── Tab 3: License ───────────────────────────────────────────
            var lic_page = new Gtk.Box (Gtk.Orientation.VERTICAL, 8);
            lic_page.margin_top = 10;
            lic_page.margin_bottom = 12;
            lic_page.margin_start = 16;
            lic_page.margin_end = 16;

            var lic_sw = new Gtk.ScrolledWindow (null, null);
            lic_sw.set_policy (Gtk.PolicyType.AUTOMATIC, Gtk.PolicyType.ALWAYS);
            lic_sw.overlay_scrolling = false;
            lic_sw.shadow_type = Gtk.ShadowType.IN;
            lic_sw.hexpand = true;
            lic_sw.vexpand = true;

            var lic_tv = new Gtk.TextView ();
            lic_tv.editable = false;
            lic_tv.cursor_visible = false;
            lic_tv.wrap_mode = Gtk.WrapMode.WORD_CHAR;
            lic_tv.left_margin = 12;
            lic_tv.right_margin = 12;
            lic_tv.top_margin = 10;
            lic_tv.bottom_margin = 10;
            lic_tv.buffer.set_text (load_license_text ());
            lic_sw.add (lic_tv);

            var lic_css = new Gtk.CssProvider ();
            try {
                lic_css.load_from_data (
                    "scrolledwindow { border: 1px solid alpha(currentColor, 0.22); border-radius: 4px; background-color: @theme_base_color; } " +
                    "textview, textview text { font-family: monospace; font-size: 9pt; background-color: @theme_base_color; color: @theme_fg_color; }"
                );
                lic_sw.get_style_context ().add_provider (lic_css, Gtk.STYLE_PROVIDER_PRIORITY_USER);
                lic_tv.get_style_context ().add_provider (lic_css, Gtk.STYLE_PROVIDER_PRIORITY_USER);
            } catch (Error e) {}

            lic_page.pack_start (lic_sw, true, true, 0);

            var lic_footer = new Gtk.Label (null);
            lic_footer.set_markup (
                "<span size=\"small\">GNU General Public License v3.0 — " +
                "<a href=\"https://www.gnu.org/licenses/gpl-3.0.html\">www.gnu.org/licenses/gpl-3.0.html</a></span>"
            );
            lic_footer.track_visited_links = false;
            lic_footer.halign = Gtk.Align.CENTER;
            lic_footer.activate_link.connect ((uri) => {
                open_uri (uri, dlg);
                return true;
            });
            lic_page.pack_end (lic_footer, false, true, 0);

            top_stack.add_titled (lic_page, "license", _("License"));
            content.pack_start (top_stack, true, true, 0);

            // ── Bottom Switcher + Close ──────────────────────────────────
            var bottom_bar = new Gtk.Box (Gtk.Orientation.HORIZONTAL, 8);
            bottom_bar.margin_top = 6;
            bottom_bar.margin_bottom = 10;
            bottom_bar.margin_start = 14;
            bottom_bar.margin_end = 14;

            var top_switcher = new Gtk.StackSwitcher ();
            top_switcher.stack = top_stack;
            bottom_bar.pack_start (top_switcher, false, false, 0);

            var close_btn = new Gtk.Button.with_mnemonic (_("_Close"));
            close_btn.clicked.connect (() => dlg.response (Gtk.ResponseType.CLOSE));
            bottom_bar.pack_end (close_btn, false, false, 0);

            content.pack_end (bottom_bar, false, true, 0);

            dlg.show_all ();
            dlg.run ();
            dlg.destroy ();
            return easter_egg_triggered;
        }
    }
}
