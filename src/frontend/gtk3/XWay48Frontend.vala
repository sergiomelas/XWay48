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

    private enum PasteKind {
        KEY_TAP,
        ENSURE_ALPHA_ON,
        ENSURE_ALPHA_OFF,
        PREPARE_DEMO_EXEC
    }

    private struct PasteStep {
        public PasteKind kind;
        public int       btn;
    }

    private enum PastePhase {
        WAIT_IDLE,
        WAIT_CONSUMED
    }

    public struct DemoLine {
        public string rpl;
        public bool   realtime_exec;
    }

    public class Frontend : Object {
        public static Frontend? instance = null;

        private Gtk.Application? app = null;
        private Gtk.ApplicationWindow? window = null;
        private FaceplateView? view = null;
        private Settings settings;
        private EasterEgg easter_egg = new EasterEgg ();

        /* Deterministic zero-timer hardware clipboard paste state machine (KEYSTATE/KEYBUFFER) */
        private PasteStep[] paste_queue = {};
        private int paste_idx = 0;
        private bool paste_running = false;
        private PastePhase paste_phase = PastePhase.WAIT_IDLE;
        private int paste_active_btn = -1;
        private uint8 paste_tail_before = 0;
        private int paste_alpha_taps = 0;
        private int paste_alpha_retries = 0;
        private bool paste_turbo_active = false;
        private bool paste_saved_throttle = true;
        private bool paste_saved_muted = false;
        private bool paste_is_demo = false;
        private DemoLine[] demo_lines = {};
        private int demo_line_idx = 0;
        private bool demo_loop_active = false;
        private bool demo_user_muted = false;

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
                cancel_paste ();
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
                cancel_paste ();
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

            var act_paste_str = new SimpleAction ("paste-string", null);
            act_paste_str.activate.connect (() => on_paste_string ());
            app.add_action (act_paste_str);

            var act_guide = new SimpleAction ("user-guide", null);
            act_guide.activate.connect (() => UserGuide.open (window));
            app.add_action (act_guide);

            var act_keys = new SimpleAction ("shortcuts", null);
            act_keys.activate.connect (() => on_shortcuts ());
            app.add_action (act_keys);

            var act_bug = new SimpleAction ("report-bug", null);
            act_bug.activate.connect (() => X48Hal.open_uri (AboutDialog.get_issues_url ()));
            app.add_action (act_bug);

            var act_about = new SimpleAction ("about", null);
            act_about.activate.connect (() => {
                if (AboutDialog.show (window)) {
                    cancel_paste ();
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
            m_edit.append (_("Paste _String / Command"), "app.paste-string");
            menubar.append_submenu (_("_Edit"), m_edit);

            /* Help */
            var m_help = new GLib.Menu ();
            m_help.append (_("_User Guide…"), "app.user-guide");
            m_help.append (_("_Keyboard Shortcuts…"), "app.shortcuts");
            m_help.append (_("Report a _Bug Online..."), "app.report-bug");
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
            if (paste_running) {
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
            if (!paste_running)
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
            cancel_paste ();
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
            cancel_paste ();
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
            cancel_paste ();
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

        private void cancel_paste () {
            paste_running = false;
            paste_is_demo = false;
            demo_loop_active = false;
            demo_lines = {};
            demo_line_idx = 0;
            if (paste_active_btn >= 0) {
                X48Hal.core_key_event (paste_active_btn, false);
                paste_active_btn = -1;
            }
            if (paste_turbo_active) {
                paste_turbo_active = false;
                X48Hal.core_set_throttle (paste_saved_throttle);
                X48Hal.audio_set_muted (paste_saved_muted);
            }
            paste_queue = {};
            paste_idx = 0;
            paste_alpha_taps = 0;
            paste_alpha_retries = 0;
        }

        public void cancel_demo_paste () {
            if (!paste_is_demo && !demo_loop_active)
                return;
            paste_running = false;
            paste_is_demo = false;
            demo_loop_active = false;
            demo_lines = {};
            demo_line_idx = 0;
            paste_turbo_active = false;
            if (paste_active_btn >= 0) {
                X48Hal.core_key_event (paste_active_btn, false);
                paste_active_btn = -1;
            }
            paste_queue = {};
            paste_idx = 0;
            paste_alpha_taps = 0;
            paste_alpha_retries = 0;
        }

        private static int paste_alpha_btn (char c) {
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

        private static void add_paste_tap (GLib.Array<PasteStep> q, int btn) {
            PasteStep st = PasteStep () { kind = PasteKind.KEY_TAP, btn = btn };
            q.append_val (st);
        }

        private static void add_paste_alpha (GLib.Array<PasteStep> q, bool on) {
            PasteKind k = on ? PasteKind.ENSURE_ALPHA_ON : PasteKind.ENSURE_ALPHA_OFF;
            if (q.length > 0 && q.index (q.length - 1).kind == k)
                return;
            PasteStep st = PasteStep () { kind = k, btn = -1 };
            q.append_val (st);
        }

        private void start_paste (GLib.Array<PasteStep> steps, bool is_demo = false) {
            if (!is_demo) {
                cancel_paste ();
                if (steps.length == 0)
                    return;
                easter_egg.stop ();
            } else {
                if (paste_active_btn >= 0) {
                    X48Hal.core_key_event (paste_active_btn, false);
                    paste_active_btn = -1;
                }
                if (steps.length == 0)
                    return;
            }
            X48Hal.core_release_all_keys ();
            PasteStep[] arr = new PasteStep[steps.length];
            for (uint i = 0; i < steps.length; i++)
                arr[i] = steps.index (i);
            paste_queue = arr;
            paste_idx = 0;
            paste_running = true;
            paste_is_demo = is_demo;
            paste_phase = PastePhase.WAIT_IDLE;
            paste_active_btn = -1;
            paste_alpha_taps = 0;
            paste_alpha_retries = 0;
            if (!is_demo) {
                paste_saved_throttle = X48Hal.core_get_throttle ();
                paste_saved_muted = X48Hal.audio_is_muted ();
                paste_turbo_active = true;
                if (paste_saved_throttle)
                    X48Hal.core_set_throttle (false);
                if (!paste_saved_muted)
                    X48Hal.audio_set_muted (true);
            } else {
                /* Demo line typing always runs in Turbo + Muted; PREPARE_DEMO_EXEC
                 * switches to 1x Real-Time + user audio only for musical BEEP acts. */
                paste_turbo_active = false;
                X48Hal.core_set_throttle (false);
                X48Hal.audio_set_muted (true);
            }
            if (view != null)
                view.event_occurred = true;
        }

        private void launch_next_demo_line () {
            if (!demo_loop_active || demo_lines.length == 0) {
                cancel_demo_paste ();
                return;
            }
            DemoLine ln = demo_lines[demo_line_idx];
            demo_line_idx = (demo_line_idx + 1) % demo_lines.length;

            var q = compile_rpl_string (ln.rpl);
            if (q.length == 0)
                return;
            add_paste_tap (q, Btn.ENTER);
            if (ln.realtime_exec) {
                PasteStep prep = PasteStep () { kind = PasteKind.PREPARE_DEMO_EXEC, btn = -1 };
                q.append_val (prep);
            }
            add_paste_tap (q, Btn.EVAL);
            start_paste (q, true);
        }

        public void start_rpl_demo_lines (DemoLine[] lines, bool user_muted) {
            cancel_paste ();
            if (lines.length == 0)
                return;
            demo_lines = lines;
            demo_line_idx = 0;
            demo_loop_active = true;
            demo_user_muted = user_muted;
            launch_next_demo_line ();
        }

        private void paste_press_btn (int btn) {
            paste_active_btn = btn;
            paste_tail_before = X48Hal.core_get_kbd_tail ();
            X48Hal.core_key_event (paste_active_btn, true);
            if (view != null)
                view.event_occurred = true;
            paste_phase = PastePhase.WAIT_CONSUMED;
        }

        /* 100% zero-timer pure hardware handshake (HP 48 KEYSTATE == 0 + KEYBUFFER head/tail) */
        private void step_paste_handshake () {
            if (!paste_running) {
                cancel_paste ();
                return;
            }

            if (paste_phase == PastePhase.WAIT_IDLE) {
                if (!X48Hal.core_is_kbd_ready ())
                    return;

                if (paste_idx >= paste_queue.length && paste_alpha_taps == 0) {
                    if (demo_loop_active) {
                        launch_next_demo_line ();
                    } else {
                        cancel_paste ();
                    }
                    return;
                }

                if (paste_alpha_taps > 0) {
                    paste_alpha_taps--;
                    paste_press_btn (Btn.ALPHA);
                    return;
                }

                bool is_alpha = (X48Hal.core_get_annunciators () & X48Hal.ANN_ALPHA) != 0;
                PasteStep st = paste_queue[paste_idx];
                if (st.kind == PasteKind.ENSURE_ALPHA_ON) {
                    if (is_alpha || paste_alpha_retries >= 4) {
                        paste_idx++;
                        paste_alpha_retries = 0;
                        if (paste_idx >= paste_queue.length)
                            cancel_paste ();
                        return;
                    }
                    paste_alpha_retries++;
                    paste_alpha_taps = 1;
                    paste_press_btn (Btn.ALPHA);
                    return;
                }

                if (st.kind == PasteKind.ENSURE_ALPHA_OFF) {
                    if (!is_alpha || paste_alpha_retries >= 4) {
                        paste_idx++;
                        paste_alpha_retries = 0;
                        if (paste_idx >= paste_queue.length)
                            cancel_paste ();
                        return;
                    }
                    paste_alpha_retries++;
                    paste_press_btn (Btn.ALPHA);
                    return;
                }

                if (st.kind == PasteKind.PREPARE_DEMO_EXEC) {
                    paste_idx++;
                    paste_alpha_retries = 0;
                    X48Hal.core_set_throttle (true);
                    X48Hal.audio_set_muted (demo_user_muted);
                    if (paste_idx >= paste_queue.length) {
                        if (demo_loop_active)
                            launch_next_demo_line ();
                        else
                            cancel_paste ();
                    }
                    return;
                }

                paste_alpha_retries = 0;
                paste_idx++;
                paste_press_btn (st.btn);
                return;
            }

            /* PastePhase.WAIT_CONSUMED: ROM incremented KEYBUFFER tail -> release immediately */
            if (X48Hal.core_get_kbd_tail () == paste_tail_before)
                return;

            if (paste_active_btn >= 0) {
                X48Hal.core_key_event (paste_active_btn, false);
                if (view != null)
                    view.event_occurred = true;
                paste_active_btn = -1;
            }
            paste_phase = PastePhase.WAIT_IDLE;
        }

        private void on_paste_numbers () {
            var cb = Gtk.Clipboard.get (Gdk.SELECTION_CLIPBOARD);
            cb.request_text ((clip, raw_text) => {
                if (raw_text == null || raw_text.length == 0)
                    return;

                string text = raw_text.chomp ();
                if (text.length == 0)
                    return;

                var q = new GLib.Array<PasteStep> ();
                add_paste_alpha (q, false);

                bool pending_neg = false;
                bool in_exp = false;
                bool has_digit = false;
                int pos = 0;
                int count = 0;
                unichar uc = 0;
                while (count < 512 && text.get_next_char (ref pos, out uc)) {
                    count++;
                    if (uc >= '0' && uc <= '9') {
                        int[] digits = { Btn.N0, Btn.N1, Btn.N2, Btn.N3, Btn.N4, Btn.N5, Btn.N6, Btn.N7, Btn.N8, Btn.N9 };
                        add_paste_tap (q, digits[(int) (uc - '0')]);
                        if (pending_neg) {
                            add_paste_tap (q, Btn.NEG);
                            pending_neg = false;
                        }
                        has_digit = true;
                    } else if (uc == '.') {
                        add_paste_tap (q, Btn.PERIOD);
                    } else if (uc == '-' || uc == 0x2212) {
                        if (!has_digit || in_exp)
                            pending_neg = true;
                        else
                            add_paste_tap (q, Btn.NEG);
                    } else if (uc == 'e' || uc == 'E') {
                        add_paste_tap (q, Btn.EEX);
                        in_exp = true;
                        has_digit = false;
                    } else if (uc == ' ' || uc == '\t') {
                        add_paste_tap (q, Btn.SPC);
                        pending_neg = false;
                        in_exp = false;
                        has_digit = false;
                    } else if (uc == '\r' || uc == '\n') {
                        if (uc == '\r' && pos < text.length && text[pos] == '\n')
                            pos++;
                        add_paste_tap (q, Btn.ENTER);
                        pending_neg = false;
                        in_exp = false;
                        has_digit = false;
                    }
                }
                start_paste (q);
            });
        }

        private static bool paste_peek_guillemet (string text, int from_pos, out int next_pos) {
            int p = from_pos;
            while (p < text.length && (text[p] == ' ' || text[p] == '\t'))
                p++;
            next_pos = p;
            if (p >= text.length)
                return false;
            if (text[p] == '\\' && p + 2 < text.length) {
                char a = text[p + 1];
                char b = text[p + 2];
                if ((a == '<' && b == '<') || (a == '>' && b == '>'))
                    return true;
            }
            if (p + 1 < text.length) {
                char a = text[p];
                char b = text[p + 1];
                if ((a == '<' && b == '<') || (a == '>' && b == '>'))
                    return true;
            }
            int tmp = p;
            unichar u = 0;
            if (text.get_next_char (ref tmp, out u) && (u == 0x00AB || u == 0x00BB))
                return true;
            return false;
        }

        private static GLib.Array<PasteStep> compile_rpl_string (string raw_text) {
            var q = new GLib.Array<PasteStep> ();
            string text = raw_text.chomp ();
            if (text.length == 0)
                return q;

            int guillemet_depth = 0;
            int paren_depth = 0;
            int bracket_depth = 0;
            int brace_depth = 0;
            bool in_quote = false;
            bool in_tick = false;
            bool just_closed_guil = false;

            int pos = 0;
            int count = 0;
            unichar uc = 0;
            while (count < 8192 && text.get_next_char (ref pos, out uc)) {
                    count++;

                    /* Collapse CRLF / LF / CR into native HP 48 editor newline (RSHIFT + . = ↵).
                     * Skip redundant newline/indent right before nested « or » because the
                     * HP 48 ROM already auto-inserts newlines around multi-line « » delimiters. */
                    if (uc == '\r' || uc == '\n') {
                        if (uc == '\r' && pos < text.length && text[pos] == '\n')
                            pos++;
                        int next_p = pos;
                        if (!in_quote && guillemet_depth > 0 && paste_peek_guillemet (text, pos, out next_p)) {
                            pos = next_p;
                            continue;
                        }
                        add_paste_alpha (q, false);
                        add_paste_tap (q, Btn.SHR);
                        add_paste_tap (q, Btn.PERIOD);
                        just_closed_guil = false;
                        continue;
                    }

                    /* Double quotes "" (tracked so <<, >>, -> inside strings stay literal!) */
                    if (uc == '"') {
                        add_paste_alpha (q, false);
                        if (!in_quote) {
                            add_paste_tap (q, Btn.SHR);
                            add_paste_tap (q, Btn.MINUS);
                            in_quote = true;
                        } else {
                            add_paste_tap (q, Btn.RIGHT);
                            in_quote = false;
                        }
                        just_closed_guil = false;
                        continue;
                    }

                    /* Optional classic HP 48 / Kermit backslash prefix (\<<, \>>, \->) outside strings */
                    if (!in_quote && uc == '\\' && pos + 1 < text.length) {
                        char n1 = text[pos];
                        char n2 = text[pos + 1];
                        if ((n1 == '<' && n2 == '<') || (n1 == '>' && n2 == '>') || (n1 == '-' && n2 == '>')) {
                            text.get_next_char (ref pos, out uc);
                        }
                    }

                    /* Program delimiters « » (or ASCII << >> / \<< \>>) outside strings */
                    if (!in_quote && (uc == 0x00AB || (uc == '<' && pos < text.length && text[pos] == '<'))) {
                        if (uc == '<') pos++;
                        add_paste_alpha (q, false);
                        add_paste_tap (q, Btn.SHL);
                        add_paste_tap (q, Btn.MINUS);
                        guillemet_depth++;
                        if (pos < text.length && text[pos] == ' ')
                            pos++;
                        just_closed_guil = false;
                        continue;
                    }
                    if (!in_quote && (uc == 0x00BB || (uc == '>' && pos < text.length && text[pos] == '>'))) {
                        if (uc == '>') pos++;
                        if (guillemet_depth > 0) {
                            add_paste_alpha (q, false);
                            add_paste_tap (q, Btn.RIGHT);
                            add_paste_tap (q, Btn.RIGHT);
                            if (!just_closed_guil)
                                add_paste_tap (q, Btn.RIGHT);
                            guillemet_depth--;
                            just_closed_guil = true;
                        }
                        continue;
                    }

                    /* HP 48 Right Arrow → (Unicode →, or ASCII -> / \-> outside strings): ALPHA ON + RSHIFT + 0 */
                    if (uc == 0x2192 || (!in_quote && uc == '-' && pos < text.length && text[pos] == '>')) {
                        if (uc == '-') pos++;
                        add_paste_alpha (q, true);
                        add_paste_tap (q, Btn.SHR);
                        add_paste_tap (q, Btn.N0);
                        just_closed_guil = false;
                        continue;
                    }

                    /* Single quotes '' (variable names & algebraic expressions) outside strings */
                    if (!in_quote && uc == '\'') {
                        add_paste_alpha (q, false);
                        if (!in_tick) {
                            add_paste_tap (q, Btn.QUOTE);
                            in_tick = true;
                        } else {
                            add_paste_tap (q, Btn.RIGHT);
                            in_tick = false;
                        }
                        just_closed_guil = false;
                        continue;
                    }

                    /* Paired brackets (), [], {} outside strings */
                    if (!in_quote && uc == '(') {
                        add_paste_alpha (q, false);
                        add_paste_tap (q, Btn.SHL);
                        add_paste_tap (q, Btn.DIV);
                        paren_depth++;
                        just_closed_guil = false;
                        continue;
                    }
                    if (!in_quote && uc == ')' && paren_depth > 0) {
                        add_paste_alpha (q, false);
                        add_paste_tap (q, Btn.RIGHT);
                        paren_depth--;
                        just_closed_guil = false;
                        continue;
                    }
                    if (!in_quote && uc == '[') {
                        add_paste_alpha (q, false);
                        add_paste_tap (q, Btn.SHL);
                        add_paste_tap (q, Btn.MUL);
                        bracket_depth++;
                        if (pos < text.length && text[pos] == ' ')
                            pos++;
                        just_closed_guil = false;
                        continue;
                    }
                    if (!in_quote && uc == ']' && bracket_depth > 0) {
                        add_paste_alpha (q, false);
                        add_paste_tap (q, Btn.RIGHT);
                        add_paste_tap (q, Btn.RIGHT);
                        bracket_depth--;
                        just_closed_guil = false;
                        continue;
                    }
                    if (!in_quote && uc == '{') {
                        add_paste_alpha (q, false);
                        add_paste_tap (q, Btn.SHL);
                        add_paste_tap (q, Btn.PLUS);
                        brace_depth++;
                        if (pos < text.length && text[pos] == ' ')
                            pos++;
                        just_closed_guil = false;
                        continue;
                    }
                    if (!in_quote && uc == '}' && brace_depth > 0) {
                        add_paste_alpha (q, false);
                        add_paste_tap (q, Btn.RIGHT);
                        add_paste_tap (q, Btn.RIGHT);
                        brace_depth--;
                        just_closed_guil = false;
                        continue;
                    }

                    /* Common HP 48 symbols identical on SX & GX */
                    if (!in_quote && uc == '=') {
                        add_paste_alpha (q, false);
                        add_paste_tap (q, Btn.SHL);
                        add_paste_tap (q, Btn.N0);
                        just_closed_guil = false;
                        continue;
                    }
                    if (!in_quote && uc == ',') {
                        add_paste_alpha (q, false);
                        add_paste_tap (q, Btn.SHL);
                        add_paste_tap (q, Btn.PERIOD);
                        just_closed_guil = false;
                        continue;
                    }
                    if (!in_quote && uc == '#') {
                        add_paste_alpha (q, false);
                        add_paste_tap (q, Btn.SHR);
                        add_paste_tap (q, Btn.DIV);
                        just_closed_guil = false;
                        continue;
                    }
                    if (!in_quote && uc == '_') {
                        add_paste_alpha (q, false);
                        add_paste_tap (q, Btn.SHR);
                        add_paste_tap (q, Btn.MUL);
                        just_closed_guil = false;
                        continue;
                    }
                    if (uc == 0x03C0) { /* π */
                        add_paste_alpha (q, false);
                        add_paste_tap (q, Btn.SHL);
                        add_paste_tap (q, Btn.SPC);
                        just_closed_guil = false;
                        continue;
                    }
                    if (!in_quote && uc == 0x221A) { /* √ */
                        add_paste_alpha (q, false);
                        add_paste_tap (q, Btn.SQRT);
                        just_closed_guil = false;
                        continue;
                    }
                    if (!in_quote && uc == 0x2202) { /* ∂ */
                        add_paste_alpha (q, false);
                        add_paste_tap (q, Btn.SHR);
                        add_paste_tap (q, Btn.SIN);
                        just_closed_guil = false;
                        continue;
                    }
                    if (!in_quote && uc == '^') {
                        add_paste_alpha (q, false);
                        add_paste_tap (q, Btn.POWER);
                        just_closed_guil = false;
                        continue;
                    }

                    /* Lowercase letters a..z: ALPHA + LSHIFT + letter */
                    if (uc >= 'a' && uc <= 'z') {
                        int lb = paste_alpha_btn ((char) (uc - 'a' + 'A'));
                        if (lb >= 0) {
                            add_paste_alpha (q, true);
                            add_paste_tap (q, Btn.SHL);
                            add_paste_tap (q, lb);
                        }
                        just_closed_guil = false;
                        continue;
                    }

                    /* Normalize Unicode math signs & tabs */
                    char ascii = '\0';
                    if (uc == '\t') ascii = ' ';
                    else if (uc == 0x2212) ascii = '-'; /* − */
                    else if (uc == 0x00D7) ascii = '*'; /* × */
                    else if (uc == 0x00F7) ascii = '/'; /* ÷ */
                    else if (uc < 128) ascii = (char) uc;

                    int ab = paste_alpha_btn (ascii);
                    if (ab >= 0) {
                        add_paste_alpha (q, true);
                        add_paste_tap (q, ab);
                        just_closed_guil = false;
                    }
                }

                add_paste_alpha (q, false);
                return q;
        }

        private void on_paste_string () {
            var cb = Gtk.Clipboard.get (Gdk.SELECTION_CLIPBOARD);
            cb.request_text ((clip, raw_text) => {
                if (raw_text == null || raw_text.length == 0)
                    return;
                var q = compile_rpl_string (raw_text);
                start_paste (q, false);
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
            if (paste_running)
                step_paste_handshake ();
            while (Gtk.events_pending ())
                Gtk.main_iteration_do (false);
            return (view != null) ? view.event_occurred : false;
        }

        public void wait_event (int timeout_ms) {
            if (paste_running && (paste_idx < paste_queue.length || paste_alpha_taps > 0 || paste_phase == PastePhase.WAIT_CONSUMED)) {
                step_paste_handshake ();
                while (Gtk.events_pending ())
                    Gtk.main_iteration_do (false);
                return;
            }
            if (paste_running) {
                step_paste_handshake ();
            }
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
            cancel_paste ();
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
