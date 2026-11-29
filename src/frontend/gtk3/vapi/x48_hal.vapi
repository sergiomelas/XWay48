/*
 *  XWay48 — Native Wayland & Multi-OS HP 48SX/48GX Saturn Calculator Emulator
 *  Copyright (C) 2026 Sergio Melas <sergiomelas@gmail.com>
 *
 *  Zone 3A Vala Binding to Frozen Zone 2 Pure ISO C11 Contracts (hal/Interfaces/)
 */

[CCode (cheader_filename = "x48_frontend.h")]
namespace X48Hal {
    [CCode (cname = "X48_LCD_WIDTH")]
    public const int LCD_WIDTH;
    [CCode (cname = "X48_LCD_HEIGHT")]
    public const int LCD_HEIGHT;

    [CCode (cname = "X48_ANN_LEFT")]
    public const uint8 ANN_LEFT;
    [CCode (cname = "X48_ANN_RIGHT")]
    public const uint8 ANN_RIGHT;
    [CCode (cname = "X48_ANN_ALPHA")]
    public const uint8 ANN_ALPHA;
    [CCode (cname = "X48_ANN_BATTERY")]
    public const uint8 ANN_BATTERY;
    [CCode (cname = "X48_ANN_BUSY")]
    public const uint8 ANN_BUSY;
    [CCode (cname = "X48_ANN_IO")]
    public const uint8 ANN_IO;

    [CCode (cname = "x48_model_t", cprefix = "X48_MODEL_", has_type_id = false)]
    public enum Model {
        SX = 0,
        GX = 1
    }

    [CCode (cname = "x48_lcd_state_t", has_type_id = false)]
    public struct LcdState {
        public uint8 annunciators;
        public uint8 contrast;
        public bool display_on;
        public bool dirty;
    }

    /* Core control (Zone 1) */
    [CCode (cname = "x48_core_key_event")]
    public void core_key_event (int button_id, bool pressed);
    [CCode (cname = "x48_core_release_all_keys")]
    public void core_release_all_keys ();
    [CCode (cname = "x48_core_request_quit")]
    public void core_request_quit ();
    [CCode (cname = "x48_core_request_quit_ex")]
    public void core_request_quit_ex (bool save_state);
    [CCode (cname = "x48_core_save_state")]
    public void core_save_state ();
    [CCode (cname = "x48_core_warm_reset")]
    public void core_warm_reset ();
    [CCode (cname = "x48_core_cold_reset")]
    public void core_cold_reset ();
    [CCode (cname = "x48_core_rom_has_saved_state")]
    public bool core_rom_has_saved_state (string rom_path);
    [CCode (cname = "x48_core_load_rom")]
    public bool core_load_rom (string rom_path, bool save_current, out Model out_model);
    [CCode (cname = "x48_core_get_throttle")]
    public bool core_get_throttle ();
    [CCode (cname = "x48_core_set_throttle")]
    public void core_set_throttle (bool enabled);
    [CCode (cname = "x48_core_get_version")]
    public void core_get_version ([CCode (array_length_type = "size_t")] uint8[] out_buf);
    [CCode (cname = "x48_core_get_stack_top")]
    public bool core_get_stack_top ([CCode (array_length_type = "size_t")] uint8[] out_buf);
    [CCode (cname = "x48_core_snapshot_save")]
    public bool core_snapshot_save ();
    [CCode (cname = "x48_core_snapshot_restore")]
    public void core_snapshot_restore ();
    [CCode (cname = "x48_core_is_idle")]
    public bool core_is_idle ();
    [CCode (cname = "x48_core_get_kbd_scans")]
    public uint32 core_get_kbd_scans ();
    [CCode (cname = "x48_core_get_annunciators")]
    public uint8 core_get_annunciators ();
    [CCode (cname = "x48_core_get_period_seq")]
    public uint32 core_get_period_seq ();
    [CCode (cname = "x48_core_is_pll_locked")]
    public bool core_is_pll_locked ();
    [CCode (cname = "x48_core_is_kbd_ready")]
    public bool core_is_kbd_ready ();
    [CCode (cname = "x48_core_get_kbd_tail")]
    public uint8 core_get_kbd_tail ();
    [CCode (cname = "x48_resolve_state_dir")]
    public void resolve_state_dir ([CCode (array_length_type = "size_t")] uint8[] out_path);

    /* Audio HAL (Zone 2 -> Zone 3B/3C/3D) */
    [CCode (cname = "x48_hal_audio_init")]
    public void audio_init ();
    [CCode (cname = "x48_hal_audio_shutdown")]
    public void audio_shutdown ();
    [CCode (cname = "x48_hal_audio_set_muted")]
    public void audio_set_muted (bool muted);
    [CCode (cname = "x48_hal_audio_is_muted")]
    public bool audio_is_muted ();

    /* Runtime HAL (Zone 2 -> Zone 3B/3C/3D) */
    [CCode (cname = "x48_hal_download_file")]
    public bool download_file (string url, string dst_path);
    [CCode (cname = "x48_hal_extract_zip")]
    public bool extract_zip (string zip_path, string dst_dir);
    [CCode (cname = "x48_hal_open_uri")]
    public bool open_uri (string uri);
}

[CCode (cheader_filename = "x48_faceplate_data.h")]
namespace X48Native {
    [CCode (cname = "x48_button_info_t", has_type_id = false)]
    public struct ButtonInfo {
        public unowned string label;
        public unowned string letter;
        public unowned string left_label;
        public unowned string right_label;
        public unowned string sub_label;
        public int x;
        public int y;
        public int w;
        public int h;
        public int style;
        public bool boxed_left;
    }

    [CCode (cname = "x48_native_get_button")]
    public ButtonInfo get_button (bool is_gx, int index);

    [CCode (cname = "x48_native_create_ann_surface")]
    public Cairo.ImageSurface create_ann_surface (int index, out uint8 mask_bit, out int w, out int h);

    [CCode (cname = "x48_native_blit_lcd")]
    public void blit_lcd (X48Hal.LcdState* lcd, Cairo.ImageSurface surface);

    [CCode (cname = "x48_native_set_wayland_decor")]
    public void set_wayland_decor (Gtk.Window window, bool frameless);

    [CCode (cname = "x48_native_render_app_icon")]
    public Gdk.Pixbuf render_app_icon (int size);

    [CCode (cname = "x48_i18n_init")]
    public void i18n_init ();

    [CCode (cname = "x48_i18n_get")]
    public unowned string i18n_get (string msgid);
}
