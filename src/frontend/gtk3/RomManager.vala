/*
 *  XWay48 — Native Wayland & Multi-OS HP 48SX/48GX Saturn Calculator Emulator
 *  Copyright (C) 2026 Sergio Melas <sergiomelas@gmail.com>
 *
 *  Zone 3A: Portable ROM Library, Local Import & hpcalc.org Auto-Installer
 *  Stores user ROMs under <user_data_dir>/xway48/roms/ (never bundled in packages).
 */

namespace XWay48 {
    public struct InstalledRom {
        public string name;
        public string path;
        public bool is_gx;
    }

    public class RomManager {
        public const string URL_GX_REV_R = "https://www.hpcalc.org/hp48/pc/emulators/gxrom-r.zip";
        public const string URL_SX_REV_J = "https://www.hpcalc.org/hp48/pc/emulators/sxrom-j.zip";

        public static string get_roms_dir () {
            string dir = Path.build_filename (Environment.get_user_data_dir (), "xway48", "roms");
            DirUtils.create_with_parents (dir, 0755);
            return dir;
        }

        public static bool detect_is_gx (string path) {
            try {
                var f = File.new_for_path (path);
                var info = f.query_info (FileAttribute.STANDARD_SIZE, FileQueryInfoFlags.NONE);
                int64 sz = info.get_size ();
                /* HP 48GX ROM is 512 KB (or 1 MB unpacked nibbles); 48SX is 256 KB (or 512 KB nibbles) */
                string base_lower = Path.get_basename (path).down ();
                if ("gx" in base_lower) return true;
                if ("sx" in base_lower) return false;
                return sz >= 524288;
            } catch (Error e) {
                return false;
            }
        }

        /*
         * If an active <data_dir>/rom already exists (e.g. from read-only ~/.hp48 migration)
         * and roms/ is still empty, index a copy into roms/ so it appears in Switch ROM.
         */
        public static void ensure_active_rom_indexed () {
            string roms_dir = get_roms_dir ();
            if (list_installed_roms ().length > 0)
                return;

            string active_rom = Path.build_filename (Environment.get_user_data_dir (), "xway48", "rom");
            if (!FileUtils.test (active_rom, FileTest.IS_REGULAR))
                return;

            bool gx = detect_is_gx (active_rom);
            string dst_name = gx ? "hp48gx-migrated" : "hp48sx-migrated";
            copy_file_simple (active_rom, Path.build_filename (roms_dir, dst_name));
        }

        public static InstalledRom[] list_installed_roms () {
            string roms_dir = get_roms_dir ();
            InstalledRom[] list = {};
            try {
                var dir = Dir.open (roms_dir, 0);
                string? name;
                while ((name = dir.read_name ()) != null) {
                    if (name.has_prefix ("."))
                        continue;
                    string full = Path.build_filename (roms_dir, name);
                    if (!FileUtils.test (full, FileTest.IS_REGULAR))
                        continue;
                    var f = File.new_for_path (full);
                    var info = f.query_info (FileAttribute.STANDARD_SIZE, FileQueryInfoFlags.NONE);
                    if (info.get_size () < 131072)
                        continue;
                    list += InstalledRom () {
                        name = name,
                        path = full,
                        is_gx = detect_is_gx (full)
                    };
                }
            } catch (Error e) {}

            /* Simple deterministic alphabetical sort */
            for (int i = 0; i < list.length; i++) {
                for (int j = i + 1; j < list.length; j++) {
                    if (strcmp (list[i].name, list[j].name) > 0) {
                        var tmp = list[i];
                        list[i] = list[j];
                        list[j] = tmp;
                    }
                }
            }
            return list;
        }

        private static bool copy_file_simple (string src, string dst) {
            try {
                var f_src = File.new_for_path (src);
                var f_dst = File.new_for_path (dst);
                return f_src.copy (f_dst, FileCopyFlags.OVERWRITE);
            } catch (Error e) {
                return false;
            }
        }

        public static string? import_local_rom (string src_path) {
            if (!FileUtils.test (src_path, FileTest.IS_REGULAR))
                return null;
            string roms_dir = get_roms_dir ();
            string base_name = Path.get_basename (src_path);

            if (base_name.down ().has_suffix (".zip")) {
                return extract_zip_into_roms (src_path, base_name.substring (0, base_name.length - 4));
            }

            string dst = Path.build_filename (roms_dir, base_name);
            if (copy_file_simple (src_path, dst))
                return dst;
            return null;
        }

        private static string? extract_zip_into_roms (string zip_path, string fallback_name) {
            string tmp_dir = Path.build_filename (
                Environment.get_tmp_dir (),
                "xway48-rom-%" + int64.FORMAT
            ).printf (get_monotonic_time ());
            DirUtils.create_with_parents (tmp_dir, 0700);

            bool extracted = X48Hal.extract_zip (zip_path, tmp_dir);

            string? best_file = null;
            int64 best_size = 0;
            if (extracted) {
                find_largest_file (tmp_dir, ref best_file, ref best_size);
            }

            string? installed_path = null;
            if (best_file != null && best_size >= 131072) {
                string out_name = Path.get_basename (best_file);
                if (out_name.length == 0)
                    out_name = fallback_name;
                string dst = Path.build_filename (get_roms_dir (), out_name);
                if (copy_file_simple (best_file, dst))
                    installed_path = dst;
            }

            remove_dir_recursive (tmp_dir);
            return installed_path;
        }

        private static void find_largest_file (string dir_path, ref string? best_file, ref int64 best_size) {
            try {
                var d = Dir.open (dir_path, 0);
                string? name;
                while ((name = d.read_name ()) != null) {
                    string full = Path.build_filename (dir_path, name);
                    if (FileUtils.test (full, FileTest.IS_DIR)) {
                        find_largest_file (full, ref best_file, ref best_size);
                    } else if (FileUtils.test (full, FileTest.IS_REGULAR)) {
                        var info = File.new_for_path (full).query_info (FileAttribute.STANDARD_SIZE, FileQueryInfoFlags.NONE);
                        int64 sz = info.get_size ();
                        if (sz > best_size) {
                            best_size = sz;
                            best_file = full;
                        }
                    }
                }
            } catch (Error e) {}
        }

        private static void remove_dir_recursive (string dir_path) {
            try {
                var d = Dir.open (dir_path, 0);
                string? name;
                while ((name = d.read_name ()) != null) {
                    string full = Path.build_filename (dir_path, name);
                    if (FileUtils.test (full, FileTest.IS_DIR))
                        remove_dir_recursive (full);
                    else
                        FileUtils.unlink (full);
                }
            } catch (Error e) {}
            DirUtils.remove (dir_path);
        }

        public static string? download_rom_from_hpcalc (string url, string fallback_name, out string err_msg) {
            err_msg = "";
            string tmp_zip = Path.build_filename (
                Environment.get_tmp_dir (),
                ("xway48-%s-%" + int64.FORMAT + ".zip").printf (fallback_name, get_monotonic_time ())
            );

            bool ok = X48Hal.download_file (url, tmp_zip);
            if (!ok) {
                err_msg = "Could not download %s (check network connection).".printf (url);
                FileUtils.unlink (tmp_zip);
                return null;
            }

            string? installed = extract_zip_into_roms (tmp_zip, fallback_name);
            FileUtils.unlink (tmp_zip);
            if (installed == null)
                err_msg = "Downloaded archive could not be extracted (ensure unzip or tar is installed).";
            return installed;
        }

        /*
         * Shows the hpcalc.org Download & Auto-Install dialog.
         * Returns the path of the first newly installed ROM (or null if cancelled/failed).
         */
        public static string? show_download_dialog (Gtk.Window? parent) {
            var dlg = new Gtk.Dialog.with_buttons (
                "Download HP 48 ROMs from hpcalc.org",
                parent,
                Gtk.DialogFlags.MODAL | Gtk.DialogFlags.DESTROY_WITH_PARENT,
                "_Cancel", Gtk.ResponseType.CANCEL,
                "_Download & Install", Gtk.ResponseType.ACCEPT
            );
            dlg.set_default_size (460, 220);

            var box = dlg.get_content_area ();
            box.spacing = 10;
            box.margin_top = 14;
            box.margin_bottom = 14;
            box.margin_start = 18;
            box.margin_end = 18;

            var intro = new Gtk.Label (
                "Download official HP 48 ROM archives directly from hpcalc.org\n" +
                "and install them into your XWay48 ROM library:"
            );
            intro.xalign = 0.0f;
            intro.wrap = true;
            box.pack_start (intro, false, false, 0);

            var chk_gx = new Gtk.CheckButton.with_label ("HP 48GX — Revision R (gxrom-r.zip, 321 KB)");
            chk_gx.active = true;
            box.pack_start (chk_gx, false, false, 0);

            var chk_sx = new Gtk.CheckButton.with_label ("HP 48SX — Revision J (sxrom-j.zip, 187 KB)");
            chk_sx.active = true;
            box.pack_start (chk_sx, false, false, 0);

            var status_lbl = new Gtk.Label ("");
            status_lbl.xalign = 0.0f;
            status_lbl.wrap = true;
            box.pack_start (status_lbl, false, false, 4);

            dlg.show_all ();
            int resp = dlg.run ();
            if (resp != Gtk.ResponseType.ACCEPT) {
                dlg.destroy ();
                return null;
            }

            bool want_gx = chk_gx.active;
            bool want_sx = chk_sx.active;
            if (!want_gx && !want_sx) {
                dlg.destroy ();
                return null;
            }

            string? first_installed = null;
            string errors = "";

            if (want_gx) {
                status_lbl.label = "Downloading HP 48GX (Rev R) from hpcalc.org…";
                while (Gtk.events_pending ()) Gtk.main_iteration_do (false);
                string err;
                string? p = download_rom_from_hpcalc (URL_GX_REV_R, "gxrom-r", out err);
                if (p != null) {
                    first_installed = p;
                } else {
                    errors += "HP 48GX: %s\n".printf (err);
                }
            }

            if (want_sx) {
                status_lbl.label = "Downloading HP 48SX (Rev J) from hpcalc.org…";
                while (Gtk.events_pending ()) Gtk.main_iteration_do (false);
                string err;
                string? p = download_rom_from_hpcalc (URL_SX_REV_J, "sxrom-j", out err);
                if (p != null && first_installed == null) {
                    first_installed = p;
                } else if (p == null) {
                    errors += "HP 48SX: %s\n".printf (err);
                }
            }

            dlg.destroy ();

            if (errors.length > 0) {
                var edlg = new Gtk.MessageDialog (
                    parent, Gtk.DialogFlags.DESTROY_WITH_PARENT,
                    (first_installed != null) ? Gtk.MessageType.WARNING : Gtk.MessageType.ERROR,
                    Gtk.ButtonsType.CLOSE,
                    (first_installed != null) ? "Partial ROM Download" : "ROM Download Failed"
                );
                edlg.secondary_text = errors.strip ();
                edlg.run ();
                edlg.destroy ();
            }

            return first_installed;
        }

        /*
         * First-Run Setup Wizard (called when no ROM exists yet):
         * Lets user either download & auto-install from hpcalc.org OR import a local ROM file.
         */
        public static string? prompt_initial_rom () {
            /* If user already has ROMs in roms/, pick the first automatically */
            var existing = list_installed_roms ();
            if (existing.length > 0)
                return existing[0].path;

            var dlg = new Gtk.Dialog ();
            dlg.title = "XWay48 — HP 48 ROM Setup";
            dlg.modal = true;
            dlg.set_default_size (480, 220);

            dlg.add_button ("_Cancel", Gtk.ResponseType.CANCEL);
            dlg.add_button ("Import _Local File…", 101);
            var dl_btn = dlg.add_button ("_Download from hpcalc.org…", 102);
            dl_btn.get_style_context ().add_class ("suggested-action");

            var box = dlg.get_content_area ();
            box.spacing = 10;
            box.margin_top = 18;
            box.margin_bottom = 14;
            box.margin_start = 20;
            box.margin_end = 20;

            var title = new Gtk.Label (null);
            title.set_markup ("<b><span size=\"large\">No HP 48 ROM Found</span></b>");
            title.xalign = 0.0f;
            box.pack_start (title, false, false, 0);

            var desc = new Gtk.Label (
                "XWay48 requires an HP 48SX or HP 48GX ROM image to boot.\n\n" +
                "• Download & Auto-Install official HP 48GX (Rev R) / 48SX (Rev J) ROMs from hpcalc.org\n" +
                "• Or import an existing ROM file (.rom / sxrom-j / gxrom-r / .zip) from your computer."
            );
            desc.xalign = 0.0f;
            desc.wrap = true;
            box.pack_start (desc, false, false, 0);

            dlg.show_all ();
            int resp = dlg.run ();
            dlg.destroy ();

            if (resp == 102) {
                return show_download_dialog (null);
            } else if (resp == 101) {
                string? picked = Frontend.prompt_rom_file_dialog (null);
                if (picked != null) {
                    string? imported = import_local_rom (picked);
                    return (imported != null) ? imported : picked;
                }
            }
            return null;
        }
    }
}
