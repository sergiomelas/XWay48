/*
 *  XWay48 — Native Wayland & Multi-OS HP 48SX/48GX Saturn Calculator Emulator
 *  Copyright (C) 2026 Sergio Melas <sergiomelas@gmail.com>
 *
 *  Zone 3A: Vala GTK3 Application, Global Menu (GMenu/GAction), Frameless Toggle,
 *           Smart Hybrid Keyboard, Clipboard, DnD & Zone 2 C Export Bridge
 */

namespace XWay48 {
    public unowned string _ (string msgid) {
        return X48Native.i18n_get (msgid);
    }

    private enum Btn {
        A = 0, B, C, D, E, F,
        MTH, PRG, CST, VAR, UP, NXT,
        QUOTE, STO, EVAL, LEFT, DOWN, RIGHT,
        SIN, COS, TAN, SQRT, POWER, INV,
        ENTER, NEG, EEX, DEL, BS,
        ALPHA, N7, N8, N9, DIV,
        SHL, N4, N5, N6, MUL,
        SHR, N1, N2, N3, MINUS,
        ON, N0, PERIOD, SPC, PLUS
    }

    public class Frontend : Object {
        public static Frontend? instance = null;

        private Gtk.Application? app = null;
        private Gtk.ApplicationWindow? window = null;
        private FaceplateView? view = null;
        private Settings settings;
        private EasterEgg easter_egg = new EasterEgg ();

        private GLib.Menu? m_switch_rom = null;

        private bool quit_dialog_open = false;
        private int saved_chrome_h = 28;
        private string conn_wire = "None";
        private string conn_ir = "None";

        public Frontend () {
            settings = new Settings ();
        }

        public int init (int argc, [CCode (array_length = false)] string[] argv, X48Hal.Model model) {
            X48Native.i18n_init ();
            Environment.set_prgname ("xway48");
            Environment.set_application_name ("XWay48");

            unowned string[] uargv = argv;
            if (!Gtk.init_check (ref uargv)) {
                stderr.printf ("xway48: unable to initialize GTK3 display\n");
                return -1;
            }

            settings.load ();
            X48Hal.core_set_throttle (settings.throttle);
            X48Hal.audio_init ();
            X48Hal.audio_set_muted (settings.mute_beeper);

            app = new Gtk.Application ("io.github.sergiomelas.xway48", ApplicationFlags.FLAGS_NONE);
            app.activate.connect (() => {
                if (window != null) {
                    window.deiconify ();
                    window.present ();
                }
            });
            try {
                app.register ();
            } catch (Error e) {}

            setup_menubar ();

            var ic16  = X48Native.render_app_icon (16);
            var ic32  = X48Native.render_app_icon (32);
            var ic48  = X48Native.render_app_icon (48);
            var ic128 = X48Native.render_app_icon (128);
            var def_icons = new GLib.List<weak Gdk.Pixbuf> ();
            def_icons.append (ic16);
            def_icons.append (ic32);
            def_icons.append (ic48);
            def_icons.append (ic128);
            Gtk.Window.set_default_icon_list (def_icons.copy ());

            var win_icons = new GLib.List<Gdk.Pixbuf> ();
            win_icons.append (ic16);
            win_icons.append (ic32);
            win_icons.append (ic48);
            win_icons.append (ic128);

            window = new Gtk.ApplicationWindow (app);
            window.title = (model == X48Hal.Model.GX) ? "XWay48 — HP 48GX" : "XWay48 — HP 48SX";
            window.set_icon_list (win_icons);
            window.decorated = !settings.frameless;
            window.show_menubar = !settings.frameless;
            window.set_default_size (settings.window_width,
                                     settings.window_height + (settings.frameless ? 0 : saved_chrome_h));
            if (settings.window_x >= 0 && settings.window_y >= 0) {
                window.move (settings.window_x, settings.window_y);
            }

            view = new FaceplateView (model);
            window.add (view);

            /* Drag-and-Drop ROM support */
            Gtk.TargetEntry[] targets = {
                { "text/uri-list", 0, 0 }
            };
            Gtk.drag_dest_set (view, Gtk.DestDefaults.ALL, targets, Gdk.DragAction.COPY);
            view.drag_data_received.connect (on_drag_data_received);

            Gdk.Geometry geom = Gdk.Geometry () {
                min_width = 240,
                min_height = 483,
                min_aspect = FaceplateView.LOGICAL_W / FaceplateView.LOGICAL_H,
                max_aspect = FaceplateView.LOGICAL_W / FaceplateView.LOGICAL_H
            };
            window.set_geometry_hints (view, geom,
                                       Gdk.WindowHints.MIN_SIZE | Gdk.WindowHints.ASPECT);

            view.demo_interrupt_requested.connect (() => {
                easter_egg.stop ();
            });
            view.lcd_right_clicked.connect (() => {
                if (easter_egg.running) {
                    easter_egg.stop ();
                    return;
                }
                set_frameless_mode (!settings.frameless);
            });
            view.bezel_drag_requested.connect ((ev) => {
                window.begin_move_drag ((int) ev.button, (int) ev.x_root, (int) ev.y_root, ev.time);
            });

            window.key_press_event.connect ((ev) => on_key_event (ev, true));
            window.key_release_event.connect ((ev) => on_key_event (ev, false));
            window.focus_out_event.connect (on_focus_out);
            window.map_event.connect (() => {
                apply_geometry_hints ();
                return false;
            });
            window.delete_event.connect (() => {
                request_quit_with_confirmation ();
                return true;
            });

            window.show_all ();
            apply_geometry_hints ();
            X48Native.set_wayland_decor (window, settings.frameless);
            view.grab_focus ();

            while (Gtk.events_pending ())
                Gtk.main_iteration_do (false);

            return 0;
        }

        private void setup_menubar () {
            var act_save = new SimpleAction ("save-state", null);
            act_save.activate.connect (() => {
                easter_egg.stop ();
                X48Hal.core_save_state ();
            });
            app.add_action (act_save);

            var act_rom = new SimpleAction ("load-rom", null);
            act_rom.activate.connect (() => on_load_rom ());
            app.add_action (act_rom);

            var act_dl = new SimpleAction ("download-roms", null);
            act_dl.activate.connect (() => on_download_roms ());
            app.add_action (act_dl);

            var act_switch = new SimpleAction ("switch-rom", VariantType.STRING);
            act_switch.activate.connect ((param) => {
                if (param != null)
                    apply_rom_switch (param.get_string ());
            });
            app.add_action (act_switch);

            var act_warm = new SimpleAction ("warm-reset", null);
            act_warm.activate.connect (() => {
                easter_egg.stop ();
                X48Hal.core_warm_reset ();
            });
            app.add_action (act_warm);

            var act_cold = new SimpleAction ("cold-reset", null);
            act_cold.activate.connect (() => on_cold_reset ());
            app.add_action (act_cold);

            var act_prefs = new SimpleAction ("preferences", null);
            act_prefs.activate.connect (() => on_preferences ());
            app.add_action (act_prefs);

            var act_dir = new SimpleAction ("open-state-dir", null);
            act_dir.activate.connect (() => on_open_state_dir ());
            app.add_action (act_dir);

            var act_quit = new SimpleAction ("quit", null);
            act_quit.activate.connect (() => request_quit_with_confirmation ());
            app.add_action (act_quit);

            var act_copy = new SimpleAction ("copy-stack", null);
            act_copy.activate.connect (() => on_copy_stack ());
            app.add_action (act_copy);

            var act_paste = new SimpleAction ("paste-numbers", null);
            act_paste.activate.connect (() => on_paste_numbers ());
            app.add_action (act_paste);

            var act_guide = new SimpleAction ("user-guide", null);
            act_guide.activate.connect (() => UserGuide.open (window));
            app.add_action (act_guide);

            var act_keys = new SimpleAction ("shortcuts", null);
            act_keys.activate.connect (() => on_shortcuts ());
            app.add_action (act_keys);

            var act_about = new SimpleAction ("about", null);
            act_about.activate.connect (() => {
                if (AboutDialog.show (window)) {
                    easter_egg.start (view);
                }
            });
            app.add_action (act_about);

            var menubar = new GLib.Menu ();

            /* File */
            var m_file = new GLib.Menu ();
            var s_f1 = new GLib.Menu ();
            s_f1.append (_("_Save State"), "app.save-state");

            m_switch_rom = new GLib.Menu ();
            RomManager.ensure_active_rom_indexed ();
            rebuild_rom_submenu ();
            s_f1.append_submenu (_("S_witch ROM"), m_switch_rom);
            m_file.append_section (null, s_f1);

            var s_f2 = new GLib.Menu ();
            s_f2.append (_("_Warm Reset"), "app.warm-reset");
            s_f2.append (_("_Cold Reset (Initialize Memory)"), "app.cold-reset");
            m_file.append_section (null, s_f2);

            var s_f3 = new GLib.Menu ();
            s_f3.append (_("_Preferences…"), "app.preferences");
            s_f3.append (_("_Open State Folder"), "app.open-state-dir");
            s_f3.append (_("_Quit"), "app.quit");
            m_file.append_section (null, s_f3);
            menubar.append_submenu (_("_File"), m_file);

            /* Edit */
            var m_edit = new GLib.Menu ();
            m_edit.append (_("_Copy Stack Level 1"), "app.copy-stack");
            m_edit.append (_("_Paste Numbers"), "app.paste-numbers");
            menubar.append_submenu (_("_Edit"), m_edit);

            /* Help */
            var m_help = new GLib.Menu ();
            m_help.append (_("_User Guide…"), "app.user-guide");
            m_help.append (_("_Keyboard Shortcuts…"), "app.shortcuts");
            m_help.append (_("_About XWay48"), "app.about");
            menubar.append_submenu (_("_Help"), m_help);

            app.menubar = menubar;
        }

        private void save_settings (bool explicit_user_edit = false) {
            if (view != null) {
                int dw = view.get_allocated_width ();
                int dh = view.get_allocated_height ();
                if (dw >= 240 && dh >= 483) {
                    settings.window_width = dw;
                    settings.window_height = dh;
                }
            }
            if (window != null) {
                int wx, wy;
                window.get_position (out wx, out wy);
                settings.window_x = wx;
                settings.window_y = wy;
            }
            settings.throttle = X48Hal.core_get_throttle ();
            settings.mute_beeper = X48Hal.audio_is_muted ();
            settings.save (explicit_user_edit);
        }

        private void set_frameless_mode (bool enabled) {
            if (settings.frameless == enabled)
                return;

            int dw = (view != null) ? view.get_allocated_width () : 0;
            int dh = (view != null) ? view.get_allocated_height () : 0;
            if (!settings.frameless && window != null && dh > 0) {
                int ww, wh;
                window.get_size (out ww, out wh);
                if (wh - dh > 0 && wh - dh < 120)
                    saved_chrome_h = wh - dh;
            }

            settings.frameless = enabled;

            if (window != null) {
                window.show_menubar = !enabled;
                window.decorated = !enabled;
                X48Native.set_wayland_decor (window, enabled);

                if (dw >= 240 && dh >= 483) {
                    int target_h = dh + (enabled ? 0 : saved_chrome_h);
                    window.resize (dw, target_h);
                }
                apply_geometry_hints ();
            }
            save_settings (true);
        }

        private void apply_geometry_hints () {
            if (window == null || view == null)
                return;
            double aspect = FaceplateView.LOGICAL_W / FaceplateView.LOGICAL_H;
            Gdk.Geometry geom = Gdk.Geometry () {
                min_width = 240,
                min_height = 483,
                min_aspect = aspect,
                max_aspect = aspect
            };
            window.set_geometry_hints (view, geom,
                Gdk.WindowHints.MIN_SIZE | Gdk.WindowHints.ASPECT);
        }

        private int map_gdk_key (uint keyval) {
            switch (keyval) {
                case Gdk.Key.@0: case Gdk.Key.KP_0: return Btn.N0;
                case Gdk.Key.@1: case Gdk.Key.KP_1: return Btn.N1;
                case Gdk.Key.@2: case Gdk.Key.KP_2: return Btn.N2;
                case Gdk.Key.@3: case Gdk.Key.KP_3: return Btn.N3;
                case Gdk.Key.@4: case Gdk.Key.KP_4: return Btn.N4;
                case Gdk.Key.@5: case Gdk.Key.KP_5: return Btn.N5;
                case Gdk.Key.@6: case Gdk.Key.KP_6: return Btn.N6;
                case Gdk.Key.@7: case Gdk.Key.KP_7: return Btn.N7;
                case Gdk.Key.@8: case Gdk.Key.KP_8: return Btn.N8;
                case Gdk.Key.@9: case Gdk.Key.KP_9: return Btn.N9;
                case Gdk.Key.period: case Gdk.Key.KP_Decimal: return Btn.PERIOD;
                case Gdk.Key.plus: case Gdk.Key.KP_Add: return Btn.PLUS;
                case Gdk.Key.minus: case Gdk.Key.KP_Subtract: return Btn.MINUS;
                case Gdk.Key.asterisk: case Gdk.Key.KP_Multiply: return Btn.MUL;
                case Gdk.Key.slash: case Gdk.Key.KP_Divide: return Btn.DIV;
                case Gdk.Key.Return: case Gdk.Key.KP_Enter: return Btn.ENTER;
                case Gdk.Key.BackSpace: return Btn.BS;
                case Gdk.Key.Delete: return Btn.DEL;
                case Gdk.Key.space: return Btn.SPC;
                case Gdk.Key.Escape: return Btn.ON;
                case Gdk.Key.Tab: return Btn.NXT;
                case Gdk.Key.Up: return Btn.UP;
                case Gdk.Key.Down: return Btn.DOWN;
                case Gdk.Key.Left: return Btn.LEFT;
                case Gdk.Key.Right: return Btn.RIGHT;
                case Gdk.Key.F1: return Btn.A;
                case Gdk.Key.F2: return Btn.B;
                case Gdk.Key.F3: return Btn.C;
                case Gdk.Key.F4: return Btn.D;
                case Gdk.Key.F5: return Btn.E;
                case Gdk.Key.F6: return Btn.F;
                case Gdk.Key.bracketleft: case Gdk.Key.Control_L: return Btn.SHL;
                case Gdk.Key.bracketright: case Gdk.Key.Control_R: return Btn.SHR;
                case Gdk.Key.Alt_L: case Gdk.Key.Alt_R: return Btn.ALPHA;
                case Gdk.Key.apostrophe: return Btn.QUOTE;
                case Gdk.Key.a: case Gdk.Key.A: return Btn.A;
                case Gdk.Key.b: case Gdk.Key.B: return Btn.B;
                case Gdk.Key.c: case Gdk.Key.C: return Btn.C;
                case Gdk.Key.d: case Gdk.Key.D: return Btn.D;
                case Gdk.Key.e: case Gdk.Key.E: return Btn.E;
                case Gdk.Key.f: case Gdk.Key.F: return Btn.F;
                case Gdk.Key.g: case Gdk.Key.G: return Btn.MTH;
                case Gdk.Key.h: case Gdk.Key.H: return Btn.PRG;
                case Gdk.Key.i: case Gdk.Key.I: return Btn.CST;
                case Gdk.Key.j: case Gdk.Key.J: return Btn.VAR;
                case Gdk.Key.k: case Gdk.Key.K: return Btn.UP;
                case Gdk.Key.l: case Gdk.Key.L: return Btn.NXT;
                case Gdk.Key.m: case Gdk.Key.M: return Btn.QUOTE;
                case Gdk.Key.n: case Gdk.Key.N: return Btn.STO;
                case Gdk.Key.o: case Gdk.Key.O: return Btn.EVAL;
                case Gdk.Key.p: case Gdk.Key.P: return Btn.LEFT;
                case Gdk.Key.q: case Gdk.Key.Q: return Btn.DOWN;
                case Gdk.Key.r: case Gdk.Key.R: return Btn.RIGHT;
                case Gdk.Key.s: case Gdk.Key.S: return Btn.SIN;
                case Gdk.Key.t: case Gdk.Key.T: return Btn.COS;
                case Gdk.Key.u: case Gdk.Key.U: return Btn.TAN;
                case Gdk.Key.v: case Gdk.Key.V: return Btn.SQRT;
                case Gdk.Key.w: case Gdk.Key.W: return Btn.POWER;
                case Gdk.Key.x: case Gdk.Key.X: return Btn.INV;
                case Gdk.Key.y: case Gdk.Key.Y: return Btn.NEG;
                case Gdk.Key.z: case Gdk.Key.Z: return Btn.EEX;
                default: return -1;
            }
        }

        private bool on_key_event (Gdk.EventKey ev, bool pressed) {
            if (pressed && easter_egg.running) {
                easter_egg.stop ();
                return true;
            }
            if (pressed &&
                (ev.state & (Gdk.ModifierType.CONTROL_MASK | Gdk.ModifierType.SHIFT_MASK)) ==
                (Gdk.ModifierType.CONTROL_MASK | Gdk.ModifierType.SHIFT_MASK) &&
                (ev.keyval == Gdk.Key.Q || ev.keyval == Gdk.Key.q)) {
                request_quit_with_confirmation ();
                return true;
            }

            int btn = map_gdk_key (ev.keyval);
            if (btn >= 0) {
                X48Hal.core_key_event (btn, pressed);
                if (view != null) {
                    view.set_key_pressed (btn, pressed);
                    view.event_occurred = true;
                }
                return true;
            }
            return false;
        }

        private bool on_focus_out (Gdk.EventFocus ev) {
            X48Hal.core_release_all_keys ();
            if (view != null)
                view.release_all_keys ();
            return false;
        }

        private void on_preferences () {
            easter_egg.stop ();
            PreferencesDialog.show (
                window,
                settings,
                conn_wire,
                conn_ir,
                (p) => {
                    settings.on_rom_switch = p;
                    save_settings (true);
                },
                (p) => {
                    settings.on_exit = p;
                    save_settings (true);
                },
                (en) => {
                    set_frameless_mode (en);
                },
                (en) => {
                    X48Hal.core_set_throttle (en);
                    settings.throttle = en;
                    save_settings (true);
                },
                (en) => {
                    X48Hal.audio_set_muted (en);
                    settings.mute_beeper = en;
                    save_settings (true);
                }
            );
        }

        private void request_quit_with_confirmation () {
            if (quit_dialog_open)
                return;
            easter_egg.stop ();

            if (settings.on_exit == StatePolicy.SAVE) {
                X48Hal.core_request_quit_ex (true);
                return;
            }
            if (settings.on_exit == StatePolicy.DISCARD) {
                X48Hal.core_request_quit_ex (false);
                return;
            }

            quit_dialog_open = true;
            string model_name = (view != null && view.model == X48Hal.Model.GX) ? "HP 48GX" : "HP 48SX";
            var confirm = new Gtk.MessageDialog (
                window, Gtk.DialogFlags.DESTROY_WITH_PARENT | Gtk.DialogFlags.MODAL,
                Gtk.MessageType.QUESTION, Gtk.ButtonsType.NONE,
                _("Save calculator RAM state before quitting?")
            );
            confirm.secondary_text =
                _("Your current %s RAM and registers will be preserved for the next launch and across ROM switches.").printf (model_name);
            confirm.add_button (_("_Cancel"), Gtk.ResponseType.CANCEL);
            confirm.add_button (_("_Quit Without Saving"), Gtk.ResponseType.NO);
            confirm.add_button (_("_Save & Quit"), Gtk.ResponseType.YES);
            confirm.set_default_response (Gtk.ResponseType.YES);

            int resp = confirm.run ();
            confirm.destroy ();
            quit_dialog_open = false;

            if (resp == Gtk.ResponseType.YES) {
                X48Hal.core_request_quit_ex (true);
            } else if (resp == Gtk.ResponseType.NO) {
                X48Hal.core_request_quit_ex (false);
            }
        }

        private void apply_rom_switch (string path) {
            if (path.length == 0)
                return;
            easter_egg.stop ();

            bool save_current = true;
            if (settings.on_rom_switch == StatePolicy.DISCARD) {
                save_current = false;
            } else if (settings.on_rom_switch == StatePolicy.ASK) {
                bool has_saved = X48Hal.core_rom_has_saved_state (path);
                string base_name = Path.get_basename (path);

                var confirm = new Gtk.MessageDialog (
                    window, Gtk.DialogFlags.DESTROY_WITH_PARENT | Gtk.DialogFlags.MODAL,
                    Gtk.MessageType.QUESTION, Gtk.ButtonsType.NONE,
                    _("Switch ROM?")
                );
                if (has_saved) {
                    confirm.secondary_text =
                        _("Target ROM: %s\n\nA saved RAM state was found for this ROM and will be restored automatically.\nDo you want to save the current calculator RAM before switching?").printf (base_name);
                } else {
                    confirm.secondary_text =
                        _("Target ROM: %s\n\nNo saved state exists yet for this ROM (it will start with a fresh boot).\nDo you want to save the current calculator RAM before switching?").printf (base_name);
                }
                confirm.add_button (_("_Cancel"), Gtk.ResponseType.CANCEL);
                confirm.add_button (_("_Don't Save & Switch"), Gtk.ResponseType.NO);
                confirm.add_button (_("_Save & Switch"), Gtk.ResponseType.YES);
                confirm.set_default_response (Gtk.ResponseType.YES);

                int resp = confirm.run ();
                confirm.destroy ();
                if (resp != Gtk.ResponseType.YES && resp != Gtk.ResponseType.NO)
                    return;
                save_current = (resp == Gtk.ResponseType.YES);
            }

            X48Hal.Model new_model;
            if (!X48Hal.core_load_rom (path, save_current, out new_model)) {
                var err = new Gtk.MessageDialog (
                    window, Gtk.DialogFlags.DESTROY_WITH_PARENT,
                    Gtk.MessageType.ERROR, Gtk.ButtonsType.CLOSE,
                    _("Failed to load HP 48 ROM image")
                );
                err.secondary_text = _("The file could not be parsed as a valid HP 48SX or HP 48GX ROM:\n%s").printf (path);
                err.run ();
                err.destroy ();
                return;
            }

            if (view != null) {
                view.model = new_model;
                view.queue_draw ();
            }
            if (window != null)
                window.title = (new_model == X48Hal.Model.GX) ? "XWay48 — HP 48GX" : "XWay48 — HP 48SX";
        }

        private void rebuild_rom_submenu () {
            if (m_switch_rom == null)
                return;
            m_switch_rom.remove_all ();

            var installed = RomManager.list_installed_roms ();
            if (installed.length > 0) {
                var s_roms = new GLib.Menu ();
                foreach (var r in installed) {
                    string label = "%s — %s".printf (r.is_gx ? "HP 48GX" : "HP 48SX", r.name);
                    var item = new GLib.MenuItem (label, null);
                    item.set_action_and_target_value ("app.switch-rom", new Variant.string (r.path));
                    s_roms.append_item (item);
                }
                m_switch_rom.append_section (_("Installed ROMs"), s_roms);
            }

            var s_actions = new GLib.Menu ();
            s_actions.append (_("_Download ROMs from hpcalc.org…"), "app.download-roms");
            s_actions.append (_("_Import Local ROM File…"), "app.load-rom");
            m_switch_rom.append_section (null, s_actions);
        }

        private void on_load_rom () {
            string? picked = prompt_rom_file_dialog (window);
            if (picked != null) {
                string? imported = RomManager.import_local_rom (picked);
                rebuild_rom_submenu ();
                apply_rom_switch ((imported != null) ? imported : picked);
            }
        }

        private void on_download_roms () {
            string? installed = RomManager.show_download_dialog (window);
            rebuild_rom_submenu ();
            if (installed != null) {
                apply_rom_switch (installed);
            }
        }

        private void on_cold_reset () {
            easter_egg.stop ();
            var confirm = new Gtk.MessageDialog (
                window, Gtk.DialogFlags.DESTROY_WITH_PARENT,
                Gtk.MessageType.WARNING, Gtk.ButtonsType.YES_NO,
                _("Cold Reset (Initialize Memory)?")
            );
            confirm.secondary_text = _("This clears calculator RAM and reboots from the loaded ROM (same as --initialize).");
            int resp = confirm.run ();
            confirm.destroy ();
            if (resp == Gtk.ResponseType.YES)
                X48Hal.core_cold_reset ();
        }

        private void on_copy_stack () {
            uint8[] buf = new uint8[512];
            if (X48Hal.core_get_stack_top (buf)) {
                var cb = Gtk.Clipboard.get (Gdk.SELECTION_CLIPBOARD);
                cb.set_text ((string) buf, -1);
            }
        }

        private void on_paste_numbers () {
            var cb = Gtk.Clipboard.get (Gdk.SELECTION_CLIPBOARD);
            cb.request_text ((clip, text) => {
                if (text == null) return;
                int limit = (text.length < 64) ? text.length : 64;
                for (int i = 0; i < limit; i++) {
                    char ch = text[i];
                    int btn = -1;
                    if (ch >= '0' && ch <= '9') {
                        int[] digits = { Btn.N0, Btn.N1, Btn.N2, Btn.N3, Btn.N4, Btn.N5, Btn.N6, Btn.N7, Btn.N8, Btn.N9 };
                        btn = digits[ch - '0'];
                    } else if (ch == '.') btn = Btn.PERIOD;
                    else if (ch == '-') btn = Btn.NEG;
                    else if (ch == ' ') btn = Btn.SPC;
                    else if (ch == 'e' || ch == 'E') btn = Btn.EEX;
                    else if (ch == '\n' || ch == '\r') btn = Btn.ENTER;
                    if (btn >= 0) {
                        X48Hal.core_key_event (btn, true);
                        X48Hal.core_key_event (btn, false);
                    }
                }
                if (view != null) view.event_occurred = true;
            });
        }

        private void on_open_state_dir () {
            uint8[] dir_buf = new uint8[1024];
            X48Hal.resolve_state_dir (dir_buf);
            try {
                string uri = Filename.to_uri ((string) dir_buf);
                X48Hal.open_uri (uri);
            } catch (Error e) {}
        }

        private void on_shortcuts () {
            var dlg = new Gtk.MessageDialog (
                window, Gtk.DialogFlags.DESTROY_WITH_PARENT,
                Gtk.MessageType.INFO, Gtk.ButtonsType.CLOSE,
                _("XWay48 Keyboard Shortcuts")
            );
            dlg.secondary_text =
                _("0–9, . + - * /   Digits & operators (PC Shift stays pure)\n") +
                _("Enter / Return   ENTER\n") +
                _("BackSpace / Del  DROP/BS and DEL\n") +
                _("Escape           ON / CANCEL\n") +
                _("F1 – F6          Soft menu keys A – F\n") +
                _("Arrow Keys       Cursor Up / Down / Left / Right\n") +
                _("Tab              NXT\n") +
                _("[ or Left Ctrl   Orange / Purple Left-Shift\n") +
                _("] or Right Ctrl  Blue / Green Right-Shift\n") +
                _("Alt              Alpha (then A–Z to type)\n") +
                _("Right-Click LCD  Toggle Frameless Mode\n") +
                _("Ctrl+Shift+Q     Save state & quit");
            dlg.run ();
            dlg.destroy ();
        }

        private void on_drag_data_received (Gdk.DragContext ctx, int x, int y,
                                            Gtk.SelectionData data, uint info, uint time) {
            string[] uris = data.get_uris ();
            bool ok = false;
            if (uris.length > 0 && uris[0] != null) {
                try {
                    string path = Filename.from_uri (uris[0]);
                    string? imported = RomManager.import_local_rom (path);
                    rebuild_rom_submenu ();
                    apply_rom_switch ((imported != null) ? imported : path);
                    ok = true;
                } catch (Error e) {}
            }
            Gtk.drag_finish (ctx, ok, false, time);
        }

        public static string? prompt_rom_file_dialog (Gtk.Window? parent) {
            var native = new Gtk.FileChooserNative (
                _("Select HP 48SX or HP 48GX ROM Image (e.g. sxrom-j / gxrom-r)"),
                parent, Gtk.FileChooserAction.OPEN, _("_Open"), _("_Cancel")
            );
            string? result = null;
            if (native.run () == Gtk.ResponseType.ACCEPT) {
                result = native.get_filename ();
            }
            native.destroy ();
            return result;
        }

        public void present_lcd (X48Hal.LcdState* lcd) {
            if (view != null)
                view.present_lcd (lcd);
        }

        public void set_connections (string? wire, string? ir) {
            conn_wire = (wire != null && wire.length > 0) ? wire : "None";
            conn_ir   = (ir   != null && ir.length > 0)   ? ir   : "None";
        }

        public bool poll_events () {
            if (view != null)
                view.event_occurred = false;
            while (Gtk.events_pending ())
                Gtk.main_iteration_do (false);
            return (view != null) ? view.event_occurred : false;
        }

        public void wait_event (int timeout_ms) {
            if (timeout_ms <= 0) {
                poll_events ();
                return;
            }
            bool timed_out = false;
            uint tid = Timeout.add ((uint) timeout_ms, () => {
                timed_out = true;
                return false;
            });
            MainContext.default ().iteration (true);
            if (!timed_out)
                Source.remove (tid);
            while (Gtk.events_pending ())
                Gtk.main_iteration_do (false);
        }

        public void shutdown () {
            easter_egg.stop ();
            save_settings ();
            X48Hal.audio_shutdown ();
            if (window != null) {
                window.destroy ();
                window = null;
                view = null;
            }
            m_switch_rom = null;
            app = null;
            while (Gtk.events_pending ())
                Gtk.main_iteration_do (false);
        }
    }
}

/* ============================================================================
 * Zone 2 C Export Bridge (implements hal/Interfaces/x48_display_hal.h)
 * ============================================================================ */

private string? g_default_data_dir = null;

[CCode (cname = "x48_fe_init")]
public int x48_fe_init (int argc, [CCode (array_length = false)] string[] argv, X48Hal.Model model) {
    XWay48.Frontend.instance = new XWay48.Frontend ();
    return XWay48.Frontend.instance.init (argc, argv, model);
}

[CCode (cname = "x48_fe_shutdown")]
public void x48_fe_shutdown () {
    if (XWay48.Frontend.instance != null) {
        XWay48.Frontend.instance.shutdown ();
        XWay48.Frontend.instance = null;
    }
}

[CCode (cname = "x48_vala_fe_present_lcd")]
public void x48_vala_fe_present_lcd (X48Hal.LcdState* lcd) {
    if (XWay48.Frontend.instance != null)
        XWay48.Frontend.instance.present_lcd (lcd);
}

[CCode (cname = "x48_fe_set_connections")]
public void x48_fe_set_connections (string? wire, string? ir) {
    if (XWay48.Frontend.instance != null)
        XWay48.Frontend.instance.set_connections (wire, ir);
}

[CCode (cname = "x48_vala_fe_poll_events")]
public bool x48_vala_fe_poll_events () {
    return (XWay48.Frontend.instance != null) ? XWay48.Frontend.instance.poll_events () : false;
}

[CCode (cname = "x48_fe_wait_event")]
public void x48_fe_wait_event (int timeout_ms) {
    if (XWay48.Frontend.instance != null)
        XWay48.Frontend.instance.wait_event (timeout_ms);
}

[CCode (cname = "x48_fe_get_default_data_dir")]
public unowned string x48_fe_get_default_data_dir () {
    if (g_default_data_dir == null) {
        g_default_data_dir = Path.build_filename (Environment.get_user_data_dir (), "xway48");
    }
    return g_default_data_dir;
}

[CCode (cname = "x48_vala_fe_prompt_rom_file")]
public bool x48_vala_fe_prompt_rom_file ([CCode (array_length_type = "size_t")] char[] out_path) {
    if (out_path.length == 0)
        return false;
    string[] empty_argv = {};
    unowned string[] uargv = empty_argv;
    if (!Gtk.init_check (ref uargv))
        return false;
    string? picked = XWay48.RomManager.prompt_initial_rom ();
    if (picked == null)
        return false;
    int max_len = (int) out_path.length - 1;
    int n = (picked.length < max_len) ? picked.length : max_len;
    Memory.copy (out_path, picked.data, n);
    out_path[n] = 0;
    return true;
}

[CCode (cname = "x48_fe_notify_running_instance")]
public void x48_fe_notify_running_instance () {
    var remote = new GLib.Application ("io.github.sergiomelas.xway48", ApplicationFlags.FLAGS_NONE);
    try {
        if (remote.register () && remote.get_is_remote ()) {
            remote.activate ();
        }
    } catch (Error e) {}
}
