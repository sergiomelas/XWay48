/*
 *  XWay48 — Native Wayland & Multi-OS HP 48SX/48GX Saturn Calculator Emulator
 *  Copyright (C) 2026 Sergio Melas <sergiomelas@gmail.com>
 *
 *  Zone 3A: Vector HP 48SX / HP 48GX Faceplate Widget (GTK3 + Cairo + PangoCairo)
 */

namespace XWay48 {
    public class FaceplateView : Gtk.DrawingArea {
        public const double LOGICAL_W = 334.0;
        public const double LOGICAL_H = 672.0;
        public const double KEYPAD_X  = 24.0;
        public const double KEYPAD_Y  = 224.0;
        public const int    NUM_KEYS  = 49;

        private struct AnnGlyph {
            public uint8 mask_bit;
            public Cairo.ImageSurface surface;
        }

        public X48Hal.Model model { get; set; default = X48Hal.Model.SX; }
        public bool event_occurred { get; set; default = false; }
        public bool demo_active { get; set; default = false; }
        public bool is_busy { get { return (current_annunciators & X48Hal.ANN_BUSY) != 0; } }
        public bool is_alpha { get { return (current_annunciators & X48Hal.ANN_ALPHA) != 0; } }

        private Cairo.ImageSurface lcd_surface;
        private AnnGlyph[] ann_glyphs;
        private uint8 current_annunciators = 0;
        private bool current_display_on = false;
        private bool[] pressed_buttons;
        private int mouse_active_btn = -1;

        private double view_scale = 1.0;
        private double view_off_x = 0.0;
        private double view_off_y = 0.0;

        public signal void lcd_right_clicked ();
        public signal void bezel_drag_requested (Gdk.EventButton ev);
        public signal void demo_interrupt_requested ();

        public FaceplateView (X48Hal.Model initial_model) {
            this.model = initial_model;
            this.pressed_buttons = new bool[NUM_KEYS];
            this.lcd_surface = new Cairo.ImageSurface (Cairo.Format.RGB24,
                                                       X48Hal.LCD_WIDTH,
                                                       X48Hal.LCD_HEIGHT);

            this.ann_glyphs = new AnnGlyph[6];
            for (int i = 0; i < 6; i++) {
                uint8 bit;
                int w, h;
                var surf = X48Native.create_ann_surface (i, out bit, out w, out h);
                ann_glyphs[i] = AnnGlyph () {
                    mask_bit = bit,
                    surface = surf
                };
            }

            set_size_request (240, 483);
            can_focus = true;
            add_events (Gdk.EventMask.KEY_PRESS_MASK |
                        Gdk.EventMask.KEY_RELEASE_MASK |
                        Gdk.EventMask.BUTTON_PRESS_MASK |
                        Gdk.EventMask.BUTTON_RELEASE_MASK);

            draw.connect (on_draw);
            button_press_event.connect (on_button_press);
            button_release_event.connect (on_button_release);
        }

        public void present_lcd (X48Hal.LcdState* lcd) {
            if (lcd == null)
                return;
            current_annunciators = lcd->annunciators;
            current_display_on = lcd->display_on;
            X48Native.blit_lcd (lcd, lcd_surface);
            queue_draw ();
        }

        public void set_key_pressed (int btn, bool pressed) {
            if (btn >= 0 && btn < NUM_KEYS) {
                pressed_buttons[btn] = pressed;
                queue_draw ();
            }
        }

        public void release_all_keys () {
            for (int i = 0; i < NUM_KEYS; i++)
                pressed_buttons[i] = false;
            mouse_active_btn = -1;
            queue_draw ();
        }

        private static void draw_rounded_rect (Cairo.Context cr, double x, double y, double w, double h, double r) {
            const double PI = Math.PI;
            cr.new_sub_path ();
            cr.arc (x + w - r, y + r, r, -PI / 2.0, 0.0);
            cr.arc (x + w - r, y + h - r, r, 0.0, PI / 2.0);
            cr.arc (x + r, y + h - r, r, PI / 2.0, PI);
            cr.arc (x + r, y + r, r, PI, 3.0 * PI / 2.0);
            cr.close_path ();
        }

        private static void draw_centered_text (Cairo.Context cr, string text, double cx, double cy,
                                                double font_size, bool bold) {
            if (text.length == 0)
                return;

            var layout = Pango.cairo_create_layout (cr);
            var desc = new Pango.FontDescription ();
            desc.set_family ("Sans");
            desc.set_weight (bold ? Pango.Weight.BOLD : Pango.Weight.NORMAL);
            desc.set_absolute_size (font_size * Pango.SCALE);
            layout.set_font_description (desc);
            layout.set_text (text, -1);

            Pango.Rectangle ink, logical;
            layout.get_pixel_extents (out ink, out logical);

            double x = cx - (ink.x + ink.width * 0.5);
            double y = cy - (ink.y + ink.height * 0.5);
            cr.move_to (x, y);
            Pango.cairo_show_layout (cr, layout);
        }

        private static void draw_left_text (Cairo.Context cr, string text, double x, double cy,
                                            double font_size, bool bold) {
            if (text.length == 0)
                return;

            var layout = Pango.cairo_create_layout (cr);
            var desc = new Pango.FontDescription ();
            desc.set_family ("Sans");
            desc.set_weight (bold ? Pango.Weight.BOLD : Pango.Weight.NORMAL);
            desc.set_absolute_size (font_size * Pango.SCALE);
            layout.set_font_description (desc);
            layout.set_text (text, -1);

            Pango.Rectangle ink, logical;
            layout.get_pixel_extents (out ink, out logical);

            double y = cy - (ink.y + ink.height * 0.5);
            cr.move_to (x, y);
            Pango.cairo_show_layout (cr, layout);
        }

        private bool on_draw (Cairo.Context cr) {
            int alloc_w = get_allocated_width ();
            int alloc_h = get_allocated_height ();
            if (alloc_w <= 0 || alloc_h <= 0)
                return false;

            /* Authentic warm dark graphite HP 48 chassis (zero side matte) */
            cr.set_source_rgb (0.13, 0.135, 0.145);
            cr.paint ();

            double sx = (double) alloc_w / LOGICAL_W;
            double sy = (double) alloc_h / LOGICAL_H;
            view_scale = (sx < sy) ? sx : sy;
            view_off_x = ((double) alloc_w - LOGICAL_W * view_scale) * 0.5;
            view_off_y = ((double) alloc_h - LOGICAL_H * view_scale) * 0.5;

            cr.save ();
            cr.translate (view_off_x, view_off_y);
            cr.scale (view_scale, view_scale);

            bool is_gx = (model == X48Hal.Model.GX);

            /* Header: HP Vector Logo + HEWLETT PACKARD + Model Badge */
            cr.set_source_rgb (0.24, 0.44, 0.72);
            cr.arc (40.0, 27.0, 12.5, 0.0, 2.0 * Math.PI);
            cr.fill ();
            cr.set_source_rgb (0.96, 0.97, 0.98);
            draw_centered_text (cr, "hp", 40.0, 27.0, 12.0, true);

            cr.set_source_rgb (0.84, 0.86, 0.88);
            draw_left_text (cr, "HEWLETT", 58.0, 22.0, 8.2, true);
            draw_left_text (cr, "PACKARD", 58.0, 32.0, 8.2, true);

            if (is_gx) {
                cr.set_source_rgb (0.80, 0.84, 0.88);
                draw_centered_text (cr, "48GX", 282.0, 21.5, 14.5, true);
                cr.set_source_rgb (0.24, 0.84, 0.76);
                draw_centered_text (cr, "128K RAM", 282.0, 33.5, 6.8, true);
            } else {
                cr.set_source_rgb (0.95, 0.56, 0.18);
                draw_centered_text (cr, "48SX", 282.0, 21.5, 14.5, true);
                cr.set_source_rgb (0.26, 0.72, 0.94);
                draw_centered_text (cr, "SCIENTIFIC", 282.0, 33.5, 6.8, true);
            }

            /* Recessed LCD Bezel */
            draw_rounded_rect (cr, 20.0, 44.0, 294.0, 162.0, 7.0);
            cr.set_source_rgb (0.07, 0.075, 0.08);
            cr.fill ();

            draw_rounded_rect (cr, 20.5, 44.5, 293.0, 161.0, 7.0);
            if (is_gx)
                cr.set_source_rgb (0.24, 0.68, 0.62);
            else
                cr.set_source_rgb (0.72, 0.48, 0.22);
            cr.set_line_width (1.2);
            cr.stroke ();

            /* Olive-green LCD glass */
            draw_rounded_rect (cr, 26.0, 50.0, 282.0, 150.0, 3.0);
            cr.set_source_rgb (158.0 / 255.0, 169.0 / 255.0, 124.0 / 255.0);
            cr.fill ();

            /* 6 Annunciators */
            const double[] ann_xs = { 38.0, 82.0, 126.0, 174.0, 220.0, 268.0 };
            for (int i = 0; i < 6; i++) {
                bool on = current_display_on && ((current_annunciators & ann_glyphs[i].mask_bit) != 0);
                if (on) {
                    cr.set_source_rgba (0.08, 0.10, 0.06, 0.95);
                } else {
                    cr.set_source_rgba (0.08, 0.10, 0.06, 0.035);
                }
                cr.mask_surface (ann_glyphs[i].surface, ann_xs[i], 55.0);
            }

            /* 131x64 LCD Pixel Matrix (exact 2x nearest-neighbor) */
            cr.save ();
            cr.translate (36.0, 68.0);
            cr.scale (2.0, 2.0);
            cr.set_source_surface (lcd_surface, 0.0, 0.0);
            cr.get_source ().set_filter (Cairo.Filter.NEAREST);
            cr.rectangle (0.0, 0.0, (double) X48Hal.LCD_WIDTH, (double) X48Hal.LCD_HEIGHT);
            cr.fill ();
            cr.restore ();

            /* 49 Interactive Keys */
            for (int i = 0; i < NUM_KEYS; i++) {
                var b = X48Native.get_button (is_gx, i);
                double bx = KEYPAD_X + (double) b.x;
                double by = KEYPAD_Y + (double) b.y;
                double bw = (double) b.w;
                double bh = (double) b.h;
                bool pressed = pressed_buttons[i];

                /* Left & Right shift legends above key */
                bool has_left  = b.left_label.length > 0;
                bool has_right = b.right_label.length > 0;
                double leg_y = by - 7.0;

                if (has_left && has_right) {
                    if (is_gx)
                        cr.set_source_rgb (0.76, 0.62, 0.96);
                    else
                        cr.set_source_rgb (0.95, 0.56, 0.18);
                    draw_centered_text (cr, b.left_label, bx + bw * 0.22, leg_y, 6.0, true);

                    if (is_gx)
                        cr.set_source_rgb (0.24, 0.84, 0.76);
                    else
                        cr.set_source_rgb (0.26, 0.72, 0.94);
                    draw_centered_text (cr, b.right_label, bx + bw * 0.78, leg_y, 6.0, true);
                } else if (has_left) {
                    if (!is_gx && b.boxed_left) {
                        draw_rounded_rect (cr, bx + 0.5, by - 13.0, bw - 1.0, 11.5, 2.0);
                        cr.set_source_rgba (0.95, 0.56, 0.18, 0.82);
                        cr.set_line_width (0.9);
                        cr.stroke ();
                    }
                    if (is_gx)
                        cr.set_source_rgb (0.76, 0.62, 0.96);
                    else
                        cr.set_source_rgb (0.95, 0.56, 0.18);
                    draw_centered_text (cr, b.left_label, bx + bw * 0.5, leg_y, 7.8, true);
                } else if (has_right) {
                    if (is_gx)
                        cr.set_source_rgb (0.24, 0.84, 0.76);
                    else
                        cr.set_source_rgb (0.26, 0.72, 0.94);
                    draw_centered_text (cr, b.right_label, bx + bw * 0.5, leg_y, 7.8, true);
                }

                /* Key body with subtle 3D sculpted HP 48 depth & press depression */
                double py = pressed ? by + 1.4 : by;

                /* Base RGB (unchanged SX/GX authentic palette) */
                double kr, kg, kb;
                if (b.style == 4) { /* KEY_STYLE_LSHIFT */
                    if (is_gx) { kr = 0.54; kg = 0.38; kb = 0.76; }
                    else       { kr = 0.90; kg = 0.50; kb = 0.14; }
                } else if (b.style == 5) { /* KEY_STYLE_RSHIFT */
                    if (is_gx) { kr = 0.14; kg = 0.64; kb = 0.58; }
                    else       { kr = 0.18; kg = 0.58; kb = 0.84; }
                } else {
                    kr = pressed ? 0.18 : 0.22;
                    kg = pressed ? 0.19 : 0.23;
                    kb = pressed ? 0.20 : 0.25;
                }

                /* Soft drop shadow onto chassis */
                if (!pressed) {
                    draw_rounded_rect (cr, bx + 1.0, by + 2.4, bw, bh, 3.5);
                    cr.set_source_rgba (0.0, 0.0, 0.0, 0.62);
                    cr.fill ();
                }

                /* Lower 3D skirt / side wall */
                draw_rounded_rect (cr, bx, py, bw, bh, 3.5);
                cr.set_source_rgb (kr * 0.66, kg * 0.66, kb * 0.66);
                cr.fill ();

                /* Sculpted top keycap face (subtle vertical bevel gradient) */
                double cap_h = pressed ? (bh - 1.2) : (bh - 2.6);
                draw_rounded_rect (cr, bx + 1.2, py + 0.6, bw - 2.4, cap_h, 2.8);
                var grad = new Cairo.Pattern.linear (bx, py, bx, py + cap_h);
                if (!pressed) {
                    grad.add_color_stop_rgb (0.0, double.min (1.0, kr * 1.14),
                                                  double.min (1.0, kg * 1.14),
                                                  double.min (1.0, kb * 1.14));
                    grad.add_color_stop_rgb (1.0, kr * 0.92, kg * 0.92, kb * 0.92);
                } else {
                    grad.add_color_stop_rgb (0.0, kr * 0.86, kg * 0.86, kb * 0.86);
                    grad.add_color_stop_rgb (1.0, kr * 0.96, kg * 0.96, kb * 0.96);
                }
                cr.set_source (grad);
                cr.fill ();

                /* Subtle top highlight line on sculpted cap */
                cr.move_to (bx + 3.5, py + 1.0);
                cr.line_to (bx + bw - 3.5, py + 1.0);
                cr.set_source_rgba (1.0, 1.0, 1.0, pressed ? 0.08 : 0.26);
                cr.set_line_width (0.9);
                cr.stroke ();

                /* Crisp outer contour */
                draw_rounded_rect (cr, bx + 0.4, py + 0.4, bw - 0.8, bh - 0.8, 3.3);
                cr.set_source_rgba (0.0, 0.0, 0.0, 0.45);
                cr.set_line_width (0.8);
                cr.stroke ();

                /* Soft menu white bar on top row A..F */
                double face_cy = py + 0.6 + cap_h * 0.5;
                if (i < 6) {
                    draw_rounded_rect (cr, bx + 8.0, face_cy - 1.6, bw - 16.0, 3.2, 1.2);
                    cr.set_source_rgb (0.92, 0.93, 0.95);
                    cr.fill ();
                } else {
                    if (b.style == 4 || b.style == 5)
                        cr.set_source_rgb (0.06, 0.06, 0.06);
                    else
                        cr.set_source_rgb (0.97, 0.97, 0.98);

                    double fsz;
                    if (b.style == 2) { /* KEY_STYLE_DIGIT (0-9, ., +, -, *, /, SPC) */
                        fsz = (b.label.length <= 2) ? 15.5 : 11.0;
                    } else if (b.style == 3) { /* KEY_STYLE_ENTER */
                        fsz = 12.2;
                    } else if (b.style == 4 || b.style == 5) {
                        fsz = 14.0;
                    } else {
                        fsz = (b.label.length <= 2) ? 12.5 : ((b.label.length <= 4) ? 11.0 : 9.4);
                    }
                    draw_centered_text (cr, b.label, bx + bw * 0.5, face_cy, fsz, true);
                }

                /* Alpha letter at bottom-right */
                if (b.letter.length > 0) {
                    cr.set_source_rgb (0.90, 0.92, 0.94);
                    draw_centered_text (cr, b.letter, bx + bw + 4.2, by + bh + 2.8, 8.0, true);
                }

                /* Sub-label (e.g. ATTN under ON) */
                if (b.sub_label.length > 0) {
                    cr.set_source_rgb (0.82, 0.84, 0.86);
                    draw_centered_text (cr, b.sub_label, bx + bw * 0.5, by + bh + 8.0, 7.4, true);
                }
            }

            cr.restore ();
            return false;
        }

        private int hit_test_button (double wx, double wy) {
            if (view_scale <= 0.0)
                return -1;
            double lx = (wx - view_off_x) / view_scale - KEYPAD_X;
            double ly = (wy - view_off_y) / view_scale - KEYPAD_Y;
            bool is_gx = (model == X48Hal.Model.GX);

            for (int i = 0; i < NUM_KEYS; i++) {
                var b = X48Native.get_button (is_gx, i);
                if (lx >= (double) b.x - 2.0 && lx <= (double) (b.x + b.w) + 2.0 &&
                    ly >= (double) b.y - 2.0 && ly <= (double) (b.y + b.h) + 2.0) {
                    return i;
                }
            }
            return -1;
        }

        private bool hit_test_lcd (double wx, double wy) {
            if (view_scale <= 0.0)
                return false;
            double lx = (wx - view_off_x) / view_scale;
            double ly = (wy - view_off_y) / view_scale;
            return (lx >= 20.0 && lx <= 314.0 && ly >= 40.0 && ly <= 212.0);
        }

        private bool on_button_press (Gdk.EventButton ev) {
            if (demo_active) {
                demo_interrupt_requested ();
                return true;
            }

            if (ev.button == 3 && ev.type == Gdk.EventType.BUTTON_PRESS) {
                if (hit_test_lcd (ev.x, ev.y)) {
                    lcd_right_clicked ();
                    return true;
                }
                return false;
            }

            if (ev.button != 1)
                return false;

            grab_focus ();
            int btn = hit_test_button (ev.x, ev.y);
            if (btn >= 0) {
                mouse_active_btn = btn;
                pressed_buttons[btn] = true;
                X48Hal.core_key_event (btn, true);
                event_occurred = true;
                queue_draw ();
                return true;
            }

            if (ev.type == Gdk.EventType.BUTTON_PRESS) {
                bezel_drag_requested (ev);
                return true;
            }
            return false;
        }

        private bool on_button_release (Gdk.EventButton ev) {
            if (ev.button != 1)
                return false;

            if (mouse_active_btn >= 0) {
                int btn = mouse_active_btn;
                mouse_active_btn = -1;
                pressed_buttons[btn] = false;
                X48Hal.core_key_event (btn, false);
                event_occurred = true;
                queue_draw ();
                return true;
            }
            return false;
        }
    }
}
