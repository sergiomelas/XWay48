#!/bin/sh
#
#  XWay48 — FAT Multi-Compositor Localization Switcher (Linux & FreeBSD)
#  Copyright (C) 2026 Sergio Melas <sergiomelas@gmail.com>
#
#  POSIX /bin/sh — Launches XWay48 in any of the 9 embedded languages
#  without altering the desktop session environment.
#
#  Usage: ./switch_lang.sh <locale>
#

set -eu

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../../../.." 2>/dev/null && pwd || echo "${SCRIPT_DIR}")"

detect_compositor() {
  desk="${XDG_CURRENT_DESKTOP:-}${XDG_SESSION_DESKTOP:-}${DESKTOP_SESSION:-}"
  if echo "$desk" | grep -qi "kde\|plasma" || pgrep -x "kwin_wayland" >/dev/null 2>&1; then
    echo "KDE Plasma 6 (KWin Wayland)"
  elif echo "$desk" | grep -qi "gnome\|ubuntu" || pgrep -x "gnome-shell" >/dev/null 2>&1; then
    echo "GNOME Shell (Mutter Wayland)"
  elif echo "$desk" | grep -qi "labwc\|wlroots" || pgrep -x "labwc" >/dev/null 2>&1; then
    echo "Labwc (wlroots Wayland)"
  else
    echo "Wayland Generic (${XDG_CURRENT_DESKTOP:-unknown})"
  fi
}

AVAILABLE_LANGS=""
for po in "${REPO_ROOT}"/po/*.po; do
  [ -f "$po" ] || continue
  lang="$(basename "$po" .po)"
  AVAILABLE_LANGS="${AVAILABLE_LANGS:+${AVAILABLE_LANGS} }${lang}"
done
if [ -z "$AVAILABLE_LANGS" ]; then
  AVAILABLE_LANGS="ca de es fr it ru uk zh_CN"
fi
AVAILABLE_LANGS="${AVAILABLE_LANGS} en"

LANG_INPUT="${1:-}"
if [ -z "$LANG_INPUT" ]; then
  echo "Usage: $0 <locale>"
  echo "Available locales: ${AVAILABLE_LANGS}"
  exit 1
fi

CLEAN_INPUT="${LANG_INPUT%%.*}"
CLEAN_INPUT="${CLEAN_INPUT%%@*}"
BASE_INPUT="${CLEAN_INPUT%%_*}"

LANG_CODE=""
if [ "$BASE_INPUT" = "en" ] || [ "$CLEAN_INPUT" = "C" ] || [ "$CLEAN_INPUT" = "POSIX" ]; then
  LANG_CODE="en"
else
  for avail in $AVAILABLE_LANGS; do
    case "$avail" in
      "$CLEAN_INPUT"|"$BASE_INPUT"|"${BASE_INPUT}_"*)
        LANG_CODE="$avail"
        break
        ;;
    esac
  done
fi

if [ -z "$LANG_CODE" ]; then
  echo "WARNING: Locale '${LANG_INPUT}' not in embedded catalogs (${AVAILABLE_LANGS}) -> fallback to English."
  LANG_CODE="$CLEAN_INPUT"
fi

case "$LANG_CODE" in
  en)  FULL_LOCALE="en_US.UTF-8" ;;
  uk)  FULL_LOCALE="uk_UA.UTF-8" ;;
  ca)  FULL_LOCALE="ca_ES.UTF-8" ;;
  *_*) FULL_LOCALE="${LANG_CODE}.UTF-8" ;;
  *)
    UP="$(echo "$LANG_CODE" | tr '[:lower:]' '[:upper:]')"
    FULL_LOCALE="${LANG_CODE}_${UP}.UTF-8"
    ;;
esac

COMPOSITOR="$(detect_compositor)"

if [ -x "${SCRIPT_DIR}/xway48" ]; then
  XWAY48_BIN="${SCRIPT_DIR}/xway48"
elif [ -x "${REPO_ROOT}/build/linux/xway48" ] && [ "$(uname -s)" = "Linux" ]; then
  XWAY48_BIN="${REPO_ROOT}/build/linux/xway48"
elif [ -x "${REPO_ROOT}/build/bsd/xway48" ] && [ "$(uname -s)" = "FreeBSD" ]; then
  XWAY48_BIN="${REPO_ROOT}/build/bsd/xway48"
elif command -v xway48 >/dev/null 2>&1; then
  XWAY48_BIN="$(command -v xway48)"
else
  echo "ERROR: xway48 binary not found!" >&2
  exit 1
fi

echo "================================================================"
echo " Compositor : ${COMPOSITOR}"
echo " Locale     : ${LANG_CODE} (${FULL_LOCALE})"
echo " Binary     : ${XWAY48_BIN}"
echo "================================================================"

pkill -x xway48 >/dev/null 2>&1 || true
sleep 1

nohup env \
  LANGUAGE="${LANG_CODE}" \
  LC_ALL="${FULL_LOCALE}" \
  LC_MESSAGES="${FULL_LOCALE}" \
  LANG="${FULL_LOCALE}" \
  "${XWAY48_BIN}" >/dev/null 2>&1 &

echo "[OK] XWay48 launched with locale '${LANG_CODE}' on ${COMPOSITOR}."
