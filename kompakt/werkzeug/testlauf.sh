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
  local b; b=$(a shell cat /sdcard/ui.xml | tr '>' '\n' | grep -E "(text|content-desc)=\"$1" | head -1 | grep -oE 'bounds="\[[0-9]+,[0-9]+\]\[[0-9]+,[0-9]+\]"' | grep -oE '[0-9]+')
  [ -n "$b" ] || { echo "nicht gefunden: $1"; return 1; }
  set -- $b; a shell input tap $(( ($1+$3)/2 )) $(( ($2+$4)/2 ))
}
zurueck() { a shell input keyevent 4; sleep 1.5; }

VORHER=$(vorn); echo "vorn war: $VORHER"
if [ -n "${2:-}" ]; then a install -r "$2" | tail -1; fi
a shell dumpsys package de.braininger.lite | grep -m1 versionName
a shell monkey -p de.braininger.lite -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1
foto 01_start 3

# Fokus-Knopf: starten, fotografieren, gleich wieder beenden (vibriert einmal)
tippe "25 Minuten dranbleiben" && foto 02_fokus_laeuft && tippe "Noch " && foto 03_fokus_aus
tippe "Aufgaben" && foto 04_aufgaben
# erste Aufgabe aufklappen, dann trotzdem weiterblättern (Fehler bis 0.1.31)
a shell input tap 250 215; foto 05_aufgeklappt
a shell input tap 430 760; foto 06_blaettern_trotz_aufgeklappt
zurueck
tippe "Einkauf" && foto 07_einkauf
tippe "[^\"]* in den Korb" && foto 08_einkauf_angetippt   # erste offene Kachel
tippe "Rückgängig: " && foto 09_einkauf_zurueck
a shell input tap 430 760; foto 10_einkauf_seite2
# Gang ändern: lange auf die erste Sache drücken, ansehen, ohne Wahl zurück
mitte() { a shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1; a shell cat /sdcard/ui.xml | tr '>' '\n' | grep -E "content-desc=\"$1" | head -1 | grep -oE 'bounds="\[[0-9]+,[0-9]+\]\[[0-9]+,[0-9]+\]"' | grep -oE '[0-9]+' | tr '\n' ' '; }
set -- $(mitte "[^\"]* in den Korb"); if [ $# -eq 4 ]; then X=$(( ($1+$3)/2 )); Y=$(( ($2+$4)/2 )); a shell input swipe $X $Y $X $Y 900; foto 12_gang_aendern; zurueck; fi
# Aufschreiben: Vorschläge leer und mit „mi“ getippt, nichts wird hinzugefügt
tippe "Einkauf aufschreiben" && foto 13_aufschreiben 3
a shell input text mi; foto 14_aufschreiben_mi
a shell input keyevent 67; a shell input keyevent 67; sleep 0.5
zurueck; zurueck
zurueck
tippe "Tagebuch" && foto 11_tagebuch
zurueck

# vorherige App wieder nach vorn
if [ -n "$VORHER" ] && [ "$VORHER" != "de.braininger.lite" ]; then
  a shell monkey -p "$VORHER" -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1
fi
echo "fertig: $Z"
