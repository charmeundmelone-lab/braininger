#!/usr/bin/env bash
# Testlauf Braininger Lite auf dem Kompakt: fotografiert alle Seiten in einem Durchgang.
# Aufruf: bash kompakt/werkzeug/testlauf.sh <zielordner> [apk]
# Tippt nur Dinge an, die sich zurücknehmen lassen (Einkauf: antippen + Rückgängig), und holt am Ende die App
# zurück, die vorher vorn war.
set -u
export MSYS_NO_PATHCONV=1  # Git Bash würde /sdcard sonst in einen Windows-Pfad verwandeln
ADB="$LOCALAPPDATA/Android/Sdk/platform-tools/adb.exe"
S=$("$ADB" devices -l | grep "model:Kompakt" | cut -d' ' -f1)
[ -n "$S" ] || { echo "Kompakt nicht angesteckt"; exit 1; }
Z="${1:?Zielordner fehlt}"; mkdir -p "$Z"
a() { "$ADB" -s "$S" "$@"; }
vorn() { a shell dumpsys window | grep mCurrentFocus | sed -E 's/.* u0 ([^/]+)\/.*/\1/'; }
foto() { sleep "${2:-2}"; a exec-out screencap -p > "$Z/$1.png"; echo "Foto $1"; }
# Mitte eines Elements mit genau diesem Text (oder Textanfang) per uiautomator finden und antippen
tippe() {
  a shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1
  local b; b=$(a shell cat /sdcard/ui.xml | tr '>' '\n' | grep -F "text=\"$1" | head -1 | grep -oE 'bounds="\[[0-9]+,[0-9]+\]\[[0-9]+,[0-9]+\]"' | grep -oE '[0-9]+')
  [ -n "$b" ] || { echo "nicht gefunden: $1"; return 1; }
  set -- $b; a shell input tap $(( ($1+$3)/2 )) $(( ($2+$4)/2 ))
}
zurueck() { a shell input keyevent 4; sleep 1.5; }

VORHER=$(vorn); echo "vorn war: $VORHER"
if [ -n "${2:-}" ]; then a install -r "$2" | tail -1; fi
a shell dumpsys package de.braininger.lite | grep -m1 versionName
a shell monkey -p de.braininger.lite -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1
foto 01_start 3

tippe "Aufgaben" && foto 02_aufgaben
a shell input tap 430 760; foto 03_aufgaben_seite2   # Pfeil rechts unten
zurueck
# Startseite: Text der nächsten Aufgabe öffnet sie aufgeklappt
a shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1
foto 04_start_wieder 1
zurueck 2>/dev/null; a shell monkey -p de.braininger.lite -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1; sleep 2

tippe "Einkauf" && foto 05_einkauf
a shell input tap 120 330; foto 06_einkauf_angetippt   # erste Kachel links
tippe "Rückgängig: " && foto 07_einkauf_zurueck
a shell input tap 430 760; foto 08_einkauf_seite2
zurueck
tippe "Tagebuch" && foto 09_tagebuch
zurueck

# vorherige App wieder nach vorn
if [ -n "$VORHER" ] && [ "$VORHER" != "de.braininger.lite" ]; then
  a shell monkey -p "$VORHER" -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1
fi
echo "fertig: $Z"
