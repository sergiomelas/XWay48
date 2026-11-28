/*
 *  XWay48 — Native Wayland & Multi-OS HP 48SX/48GX Saturn Calculator Emulator
 *  Copyright (C) 2026 Sergio Melas <sergiomelas@gmail.com>
 *
 *  Zone 3A: Monolithic In-Memory GResource Localization Engine (.mo in RAM)
 */

#ifndef X48_I18N_H
#define X48_I18N_H

void        x48_i18n_init(void);
const char *x48_i18n_get(const char *msgid);

#endif /* X48_I18N_H */
