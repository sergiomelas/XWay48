/*
 *  XWay48 — Native Wayland & Multi-OS HP 48SX/48GX Saturn Calculator Emulator
 *  Copyright (C) 2026 Sergio Melas <sergiomelas@gmail.com>
 *
 *  Zone 3A: Compact Single-Card Preferences Dialog (File -> Preferences...)
 *  Consolidates RAM/State persistence policies, Display/CPU/Audio toggles,
 *  and Serial/Wire I/O status into one restrained, native desktop card.
 */

namespace XWay48 {
    public class PreferencesDialog : Object {
        public delegate void BoolCallback (bool value);
        public delegate void PolicyCallback (StatePolicy value);

        public static void show (Gtk.Window? parent,
                                 Settings settings,
                                 string conn_wire,
                                 string conn_ir,
                                 PolicyCallback on_rom_switch_changed,
                                 PolicyCallback on_exit_changed,
                                 BoolCallback on_frameless_changed,
                                 BoolCallback on_throttle_changed,
                                 BoolCallback on_mute_changed) {
            var dlg = new Gtk.Dialog ();
            dlg.title = _("XWay48 Preferences");
            dlg.modal = true;
            dlg.resizable = false;
            if (parent != null)
                dlg.transient_for = parent;
            dlg.set_position (Gtk.WindowPosition.CENTER_ON_PARENT);
            dlg.set_type_hint (Gdk.WindowTypeHint.DIALOG);

            var css = new Gtk.CssProvider ();
            try {
                css.load_from_data (
                    ".x48-prefs-card { border: 1px solid alpha(currentColor, 0.16); border-radius: 6px; padding: 12px 14px; background-color: alpha(currentColor, 0.025); }\n" +
                    ".x48-prefs-section { font-size: 8.5pt; font-weight: bold; opacity: 0.72; }\n" +
                    ".x48-prefs-combo button { min-height: 24px; padding: 2px 8px; font-size: 9.5pt; }\n" +
                    ".x48-prefs-check { font-size: 9.5pt; padding: 1px 0; }\n" +
                    ".x48-prefs-mono { font-family: monospace; font-size: 9pt; opacity: 0.88; }\n" +
                    ".x48-prefs-close { min-width: 82px; min-height: 26px; padding: 2px 12px; font-size: 9.5pt; }\n"
                );
            } catch (Error e) {}

            var content = dlg.get_content_area ();
            content.spacing = 0;

            var outer = new Gtk.Box (Gtk.Orientation.VERTICAL, 10);
            outer.margin_top = 12;
            outer.margin_bottom = 10;
            outer.margin_start = 14;
            outer.margin_end = 14;

            /* Single compact card */
            var card = new Gtk.Box (Gtk.Orientation.VERTICAL, 8);
            card.get_style_context ().add_class ("x48-prefs-card");
            card.get_style_context ().add_provider (css, Gtk.STYLE_PROVIDER_PRIORITY_USER);

            /* ── Section 1: State & RAM Persistence ─────────────────────── */
            var label_sg = new Gtk.SizeGroup (Gtk.SizeGroupMode.HORIZONTAL);
            card.pack_start (make_section_header (_("State & RAM Persistence"), css), false, false, 0);

            var state_grid = new Gtk.Grid ();
            state_grid.row_spacing = 6;
            state_grid.column_spacing = 10;
            state_grid.margin_start = 4;

            var lbl_sw = new Gtk.Label (_("On ROM switch:"));
            lbl_sw.halign = Gtk.Align.END;
            lbl_sw.xalign = 1.0f;
            label_sg.add_widget (lbl_sw);
            state_grid.attach (lbl_sw, 0, 0, 1, 1);

            var cb_rom_switch = new Gtk.ComboBoxText ();
            cb_rom_switch.get_style_context ().add_class ("x48-prefs-combo");
            cb_rom_switch.get_style_context ().add_provider (css, Gtk.STYLE_PROVIDER_PRIORITY_USER);
            cb_rom_switch.hexpand = true;
            cb_rom_switch.append ("save",    _("Save current RAM automatically"));
            cb_rom_switch.append ("ask",     _("Ask every time"));
            cb_rom_switch.append ("discard", _("Discard unsaved changes"));
            cb_rom_switch.active_id = settings.on_rom_switch.to_config_string ();
            cb_rom_switch.changed.connect (() => {
                StatePolicy p = StatePolicy.SAVE;
                if (cb_rom_switch.active_id != null && StatePolicy.try_parse (cb_rom_switch.active_id, out p))
                    on_rom_switch_changed (p);
            });
            state_grid.attach (cb_rom_switch, 1, 0, 1, 1);

            var lbl_ex = new Gtk.Label (_("On exit:"));
            lbl_ex.halign = Gtk.Align.END;
            lbl_ex.xalign = 1.0f;
            label_sg.add_widget (lbl_ex);
            state_grid.attach (lbl_ex, 0, 1, 1, 1);

            var cb_exit = new Gtk.ComboBoxText ();
            cb_exit.get_style_context ().add_class ("x48-prefs-combo");
            cb_exit.get_style_context ().add_provider (css, Gtk.STYLE_PROVIDER_PRIORITY_USER);
            cb_exit.hexpand = true;
            cb_exit.append ("save",    _("Save RAM automatically"));
            cb_exit.append ("ask",     _("Ask every time"));
            cb_exit.append ("discard", _("Quit without saving"));
            cb_exit.active_id = settings.on_exit.to_config_string ();
            cb_exit.changed.connect (() => {
                StatePolicy p = StatePolicy.SAVE;
                if (cb_exit.active_id != null && StatePolicy.try_parse (cb_exit.active_id, out p))
                    on_exit_changed (p);
            });
            state_grid.attach (cb_exit, 1, 1, 1, 1);

            card.pack_start (state_grid, false, false, 0);

            var sep1 = new Gtk.Separator (Gtk.Orientation.HORIZONTAL);
            sep1.margin_top = 3;
            sep1.margin_bottom = 2;
            card.pack_start (sep1, false, false, 0);

            /* ── Section 2: Display, CPU & Audio ────────────────────────── */
            card.pack_start (make_section_header (_("Display, CPU & Audio"), css), false, false, 0);

            var toggles_box = new Gtk.Box (Gtk.Orientation.VERTICAL, 4);
            toggles_box.margin_start = 4;

            var chk_frameless = new Gtk.CheckButton.with_label (_("Frameless mode (right-click LCD also toggles)"));
            chk_frameless.get_style_context ().add_class ("x48-prefs-check");
            chk_frameless.get_style_context ().add_provider (css, Gtk.STYLE_PROVIDER_PRIORITY_USER);
            chk_frameless.active = settings.frameless;
            chk_frameless.toggled.connect (() => on_frameless_changed (chk_frameless.active));
            toggles_box.pack_start (chk_frameless, false, false, 0);

            var chk_throttle = new Gtk.CheckButton.with_label (_("Throttle CPU (200 Hz real hardware PLL)"));
            chk_throttle.get_style_context ().add_class ("x48-prefs-check");
            chk_throttle.get_style_context ().add_provider (css, Gtk.STYLE_PROVIDER_PRIORITY_USER);
            chk_throttle.active = X48Hal.core_get_throttle ();
            chk_throttle.toggled.connect (() => on_throttle_changed (chk_throttle.active));
            toggles_box.pack_start (chk_throttle, false, false, 0);

            var chk_mute = new Gtk.CheckButton.with_label (_("Mute beeper audio"));
            chk_mute.get_style_context ().add_class ("x48-prefs-check");
            chk_mute.get_style_context ().add_provider (css, Gtk.STYLE_PROVIDER_PRIORITY_USER);
            chk_mute.active = X48Hal.audio_is_muted ();
            chk_mute.toggled.connect (() => on_mute_changed (chk_mute.active));
            toggles_box.pack_start (chk_mute, false, false, 0);

            card.pack_start (toggles_box, false, false, 0);

            var sep2 = new Gtk.Separator (Gtk.Orientation.HORIZONTAL);
            sep2.margin_top = 3;
            sep2.margin_bottom = 2;
            card.pack_start (sep2, false, false, 0);

            /* ── Section 3: Serial / Wire I/O ───────────────────────────── */
            card.pack_start (make_section_header (_("Serial / Wire I/O"), css), false, false, 0);

            var io_grid = new Gtk.Grid ();
            io_grid.row_spacing = 4;
            io_grid.column_spacing = 10;
            io_grid.margin_start = 4;

            var lbl_wire_k = new Gtk.Label (_("Wire PTY:"));
            lbl_wire_k.halign = Gtk.Align.END;
            lbl_wire_k.xalign = 1.0f;
            label_sg.add_widget (lbl_wire_k);
            io_grid.attach (lbl_wire_k, 0, 0, 1, 1);

            var lbl_wire_v = new Gtk.Label (conn_wire);
            lbl_wire_v.selectable = true;
            lbl_wire_v.halign = Gtk.Align.START;
            lbl_wire_v.xalign = 0.0f;
            lbl_wire_v.get_style_context ().add_class ("x48-prefs-mono");
            lbl_wire_v.get_style_context ().add_provider (css, Gtk.STYLE_PROVIDER_PRIORITY_USER);
            io_grid.attach (lbl_wire_v, 1, 0, 1, 1);

            var lbl_ir_k = new Gtk.Label (_("IR Device:"));
            lbl_ir_k.halign = Gtk.Align.END;
            lbl_ir_k.xalign = 1.0f;
            label_sg.add_widget (lbl_ir_k);
            io_grid.attach (lbl_ir_k, 0, 1, 1, 1);

            var lbl_ir_v = new Gtk.Label (conn_ir);
            lbl_ir_v.selectable = true;
            lbl_ir_v.halign = Gtk.Align.START;
            lbl_ir_v.xalign = 0.0f;
            lbl_ir_v.get_style_context ().add_class ("x48-prefs-mono");
            lbl_ir_v.get_style_context ().add_provider (css, Gtk.STYLE_PROVIDER_PRIORITY_USER);
            io_grid.attach (lbl_ir_v, 1, 1, 1, 1);

            card.pack_start (io_grid, false, false, 0);
            outer.pack_start (card, false, false, 0);

            /* Compact bottom action row */
            var btn_bar = new Gtk.Box (Gtk.Orientation.HORIZONTAL, 6);
            var close_btn = new Gtk.Button.with_mnemonic (_("_Close"));
            close_btn.get_style_context ().add_class ("x48-prefs-close");
            close_btn.get_style_context ().add_provider (css, Gtk.STYLE_PROVIDER_PRIORITY_USER);
            close_btn.can_default = true;
            close_btn.clicked.connect (() => dlg.response (Gtk.ResponseType.CLOSE));
            btn_bar.pack_end (close_btn, false, false, 0);
            outer.pack_end (btn_bar, false, false, 0);

            content.pack_start (outer, true, true, 0);
            dlg.set_default (close_btn);
            dlg.show_all ();
            dlg.run ();
            dlg.destroy ();
        }

        private static Gtk.Label make_section_header (string title, Gtk.CssProvider css) {
            var lbl = new Gtk.Label (title);
            lbl.halign = Gtk.Align.START;
            lbl.xalign = 0.0f;
            lbl.get_style_context ().add_class ("x48-prefs-section");
            lbl.get_style_context ().add_provider (css, Gtk.STYLE_PROVIDER_PRIORITY_USER);
            return lbl;
        }
    }
}
