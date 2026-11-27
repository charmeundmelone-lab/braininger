# Braininger Lite (Mudita Kompakt)

Kleine Schwester der Braininger-App für das Mudita Kompakt (E-Ink 480 × 800, Helio A22, 3 GB RAM, Android 12,
keine Google-Dienste). Zweig `kompakt-lite`, gebaut von `.github/workflows/kompakt.yml` (Artefakt `braininger-lite-apk`).

## Was sie macht
- Optik wie Muditas eigene Apps (Books, CalmCast): Lato, nur reines Schwarz, dicke Linien, gepunktete Trenner.
- Kein Scrollen: Startseite passt immer ganz auf den Bildschirm (Knopf, Aufgaben, Einkauf, Aufnahmen, Laptop-Zeile).
  Alles andere ist in Seiten geteilt, Blättern mit Pfeilen unten oder Lautstärketasten (kurz drücken). Passt eine
  Liste auf eine Seite, fällt die Blätterleiste weg. Eine Aufnahme liest sich wie ein Buch (StaticLayout mit deutscher
  Silbentrennung, an Zeilengrenzen in Seiten geschnitten).
- Startseite wie ein Notizbuch-Umschlag: Wochentag klein in Versalien, Datum groß. Darunter Knopf, Aufgaben, Einkauf,
  Tagebuch. Unter „Aufgaben“ steht seit 27.11. genau eine Sache, die jetzt dran ist (die erste aus dem vordersten
  Korb), ganz lesbar mit Kästchen; Abhaken zeigt rechts oben „Rückgängig“. Darunter der Knopf „25 Minuten
  dranbleiben“ (Fokus-Zeit, siehe unten). Der alte Hinweis „Lauter-Taste 1 Sekunde halten“ war seit 10.11. falsch
  und ist weg.
- Fokus-Zeit (Pomodoro, Jans Wunsch aus der Gassi-Aufnahme 27.11.): 25 Minuten an der gezeigten Aufgabe, dann
  5 Minuten Pause. Ende per Android-Wecker (`Fokus.kt`, `FokusEmpfaenger`, exakter Wecker, geht auch bei dunklem
  Bildschirm): viermal vibrieren + Hinweis „25 Minuten geschafft“, nach der Pause einmal lang. Der Knopf zeigt „Noch
  18 Min · Beenden“ bzw. „Pause, noch 4 Min · Weiter“. Auch in jeder aufgeklappten Aufgabe.
- Aufgaben in drei ruhigen Körben nach Jans Regeln (Grill Kalender/ADHS 20.10.2026): Heute, Diese Woche, Irgendwann.
  Keine Uhrzeiten, keine Zahlen, kein „überfällig“: Liegengebliebenes steht unter Heute mit „seit Fr.“, eine Frist von
  morgen wandert schon heute nach Heute. Freier Platz gibt Aufgaben zwei Zeilen. Antippen klappt auf (ganzer Text,
  Frist, Bezug, Sprung in die Aufnahme), Kästchen hakt ab (nur lokal gespeichert). „Irgendwann“ ist zugeklappt
  („Ansehen“), damit vorn steht, was dran ist. Erledigtes steht bis Mitternacht unter „Heute geschafft“.
  Fehler bis 0.1.31: mit einer aufgeklappten Aufgabe sprang jede Seite zurück zu ihr, Blättern ging nicht mehr.
  Jetzt springt die Liste nur direkt nach dem Aufklappen dorthin (`zurAufgabeSpringen`).
- Tagebuch: jeder Tag mit Inhalt ein Kapitel auf neuer Seite (VOR 2 TAGEN · Freitag · 6. November 2026 · kurzer Strich),
  darunter der Tagesüberblick vom Laptop (ganz lesbar per Antippen) und die Gedanken mit Uhrzeit und Kurzsatz. Leere
  Aufnahmen zugeklappt in einer leisen Zeile. Der Laptop legt für jeden Kompakt-Tag den Platzhalter
  `Uebersichten/<tag>.json` an (ohne ihn schreibt `tagesuebersicht.py` nichts) und liefert sie per
  `GET /lite/uebersicht/<tag>`. Fertig wird eine Übersicht am Morgen nach dem Tag, wenn der Laptop läuft.
- Seitenpunkte statt „Seite 1 von 3“ (ab 8 Seiten „3 / 12“).
- Nachtrag (8.11., auf Jans Wunsch nur per Knopf): Auf jeder Gedankenseite steht unten fest „Weitersprechen“. Die Aufnahme
  bekommt `nachtrag_zu` in info.json, der Laptop legt den früheren Gedanken als Hinweis für Claude dazu
  (`kompakt.nachtrag_zusammenhang`). Der alte Gedanke wird nie umgeschrieben (auch damit Häkchen nicht verrutschen);
  der Nachtrag steht darunter („Nachtrag · Sonntag, 23:16“), im Tagebuch als „+ Nachtrag heute“. „Als eigenen
  Gedanken führen“ und „Wieder als Nachtrag anhängen“ sind nur am Kompakt vermerkt (Einstellung `los:<id>`).
- Einkauf: Supermarkt nach Gängen, andere Läden (dm, Bäcker) unter ihrem Namen. Der Laptop liefert Abteilungen als
  Kennung (`kuehlregal`); bis 8.11. landete deshalb alles unter „Sonstiges“.
- Seit 27.11. nur noch eine Einkaufsansicht (vorher Liste + „Im Laden“). Die Sachen fließen wie Wörter nebeneinander
  (`fliessen`), 23 Sachen passen auf 2 Seiten statt 5 (Jan: Hin- und Herblättern war nervig). Antippen legt in den
  Korb (kurzes Vibrieren), unten dann „Rückgängig: …“. Oben „Teilen“ (Android-Teilen-Fenster, Jan wählt selbst) und
  Plus. Der Bildschirm bleibt auf dieser Seite an. Lange drücken auf eine Sache: „Gang ändern“, wird gelernt
  (`Daten.gangLernen`, gilt auch vor dem Laptop-Gang).
- Aufschreiben (Plus), Jan: „wirklich schnell, damit es Spaß macht“: Vorschläge „Oft gekauft“ aus allen Aufnahmen und
  dem Verlauf (ein Tipp = drauf), beim Tippen nur Passendes („mi“ → Milch, Hafermilch). Mehrere auf einmal: „Milch,
  Eier und Brot“ tippen oder mit dem Tastatur-Mikrofon diktieren. Gang: gelernt > Verlauf > Stichwort; ein Tipp auf
  einen anderen Gang nimmt ihn und merkt ihn sich. Doppeltes wird nicht doppelt aufgeschrieben.
- Reine Einkaufs-Ansagen („Einkauf: Bananen, …“, keine Aufgabe) stehen im Tagebuch als leise Zeile
  „23:29 Einkauf: Bananen, Vollkornbrot, Zahnpasta“ und machen aus einem Tag kein Kapitel. Der Laptop legt für
  solche Ansagen schon keine Notiz an.
- Markierung: Lauter kurz drücken, während eine Aufnahme läuft = „das war wichtig“ (ein kurzes Tippen als Vibration).
  Landet als Sekunde in `info.json → markierungen`; das Laptop-Programm gibt sie Claude schon mit.
- Einkauf nach Abteilungen im Laden, die ganze Zeile hakt ab, „Leeren“ rechts neben „Im Korb“; der Korb leert sich sonst jeden Morgen um 4 Uhr von selbst.
- Aufnehmen: großer Knopf. **Seit 10.11. startet die Lauter-Taste keine Aufnahme mehr** (ein versehentliches Halten
  startete am 9.11. eine 17-Stunden-Aufnahme). Während einer Aufnahme: Lauter 1 Sekunde halten = Stopp, kurz = Markierung.
  Höchstdauer 4 Stunden. Start = einmal lang vibrieren, Stopp = zweimal kurz, stummes Mikrofon = dreimal lang.
- Warnt, sobald das Mikrofon 2 s lang nur Stille liefert, auch mitten in der Aufnahme: Offline+ (trennt die Mikrofone
  per Hardware, ≥ 90 % der Werte praktisch 0) oder Android-Sperre (`AudioRecordingConfiguration.isClientSilenced`).
- Schickt fertige Aufnahmen an den Laptop und holt die Ergebnisse ab: Kurzfassung, Notizen, Aufgaben mit Frist, Einkauf.

## Aufnahme bei dunklem Bildschirm (gelöst am 8.11.2026)
Mudita stellt nachinstallierte Apps auf „Akku eingeschränkt“ (App-Op `RUN_ANY_IN_BACKGROUND = ignore`, gilt für fast
alle Apps auf Jans Kompakt). Dann schaltete Android das Mikrofon etwa 7 s nach dem Ausschalten des Bildschirms stumm und
stoppte den Dienst nach einer Minute (`am_stop_idle_service … AufnahmeDienst`). Abhilfe:
- Der Laptop hebt die Einschränkung beim Anstecken auf (`kompakt.akku_sparen_aufheben()`: App-Op auf `allow`, dazu
  `deviceidle whitelist`; entspricht „Akku: Uneingeschränkt“). Nach einer Neuinstallation also einmal Kabel anstecken.
- Die Startseite warnt, solange die Einschränkung aktiv ist (`ActivityManager.isBackgroundRestricted`).
- Getestet: 109 s Aufnahme bei dunklem Bildschirm, `silenced:false`, kein Abbruch.

## Lauter-Taste
`AufnahmeDienst` läuft dauerhaft als Vordergrund-Dienst (Typ Mikrofon, Hinweis „Braininger ist bereit“) und hält eine
Mediensitzung mit eigener Lautstärke (`setPlaybackToRemote`, `VolumeProvider`). Lautstärketasten, die keine App selbst
verbraucht, landen dort, bei dunklem Bildschirm ebenso. +1 = Lauter gedrückt, 0 = losgelassen, −1 = Leiser.
Halten ≥ 900 ms schaltet die Aufnahme, kurze Drücke gehen als normale Klingelton-Lautstärke weiter (bei dunklem
Bildschirm gar nichts). Spielt eine andere App Ton ab oder läuft ein Anruf, ist die Sitzung aus und die Tasten gehören
wieder dem System. In der App selbst übernimmt `LiteActivity.onKeyDown/onKeyUp` dasselbe (kurz = blättern).
Getestet per virtueller HID-Taste (`hid`-Werkzeug, Verbraucher-Tasten 0xE9/0xEA) bei dunklem und hellem Bildschirm.
Die echte Taste muss Jan einmal selbst probieren.

Nach Neustart (`BOOT_COMPLETED`) oder Update (`MY_PACKAGE_REPLACED`) startet der Dienst im Hintergrund und hat zunächst
kein Mikrofon-Recht (`allowWhileInUsePermissionInFgs=false`). Beim Tastendruck ruft `beginnen()` erneut `startForeground()`
auf, Android prüft dann neu, und die Mediensitzung gibt der App in dem Moment Vordergrund-Rechte: gemessen am 8.11.2026
false → true, Aufnahme nicht stumm. Sollte es doch einmal stumm sein, warnt die App mit dreimal Vibrieren.

Apps, die die Lautstärketasten selbst nutzen (Books, Jans Blatt-/Claude-App), behalten sie: dort geht die Taste nicht,
wohl aber bei dunklem Bildschirm, auf dem Startbildschirm und in Braininger selbst.

## Warum der Laptop auswertet
Whisper large-v3-turbo braucht auf dem Nothing Phone (Snapdragon) schon 0,75–0,9 × Aufnahmelänge. Der Helio A22 hat nur
vier langsame A53-Kerne: eine Stunde Aufnahme würde mehrere Stunden rechnen und viel Akku kosten. Google Drive geht ohne
Google-Dienste nicht wie in der großen App. Deshalb: Kompakt nimmt nur auf, der Laptop macht alles wie in Stufe 1.

## Weg zum Laptop
Per USB-Kabel. Der Empfang läuft im Laptop-Programm mit (`laptop/braininger/kompakt.py`, nur 127.0.0.1:8765, Schlüssel im
Windows-Tresor „Braininger/kompakt_schluessel“). Die Kabelwache öffnet `adb reverse`, sobald der Kompakt angesteckt ist,
hebt bei Bedarf die Akku-Einschränkung auf und stößt den Abgleich in der App an (gleich und dann jede Minute). Die App
gleicht zusätzlich beim Laden alle 15 Minuten ab. Aufnahmen landen im Drive-Eingang ohne `"auswertung": "handy"`, das
normale Laptop-Programm wertet sie ganz aus.
Einmalig nach Neuinstallation der App: `python kompakt_empfang.py einrichten` (gibt den Schlüssel per adb).

Gestoppte App (gelöst am 27.11.2026): Android beendete Lite wegen Speichermangel, danach stand sie auf `stopped=true`.
In dem Zustand kommt der Abgleich-Broadcast nicht an, auf MuditaOS K 2.0 auch nicht mit `--include-stopped-packages`;
die Aufnahme von 08:32 lag deshalb zwei Stunden am Kompakt. Die Kabelwache prüft jetzt vor jedem Anstoß
`dumpsys package` und ruft bei `stopped=true` die unsichtbare `StartActivity` mit `--es was wecken` auf (nur per adb
erlaubt, `WRITE_SECURE_SETTINGS`). Die hält den Dienst bereit und gleicht ab; der Bildschirm bleibt, wie er war.
Getestet mit `am force-stop` (0.1.31). Ohne Kabel bleibt eine gestoppte App gestoppt, bis Jan sie öffnet.
WLAN ist bewusst aus: das Öffnen eines Ports im Netz hat der Auto-Mode blockiert, Jan müsste es selbst freigeben.

## Prüfen per adb
- Protokoll: `adb shell cat /sdcard/Android/data/de.braininger.lite/files/lite.log`
- Laptop-Seite: `Braininger\daten\protokoll.txt` (Zeilen mit „Kompakt“)
- Akku-Einschränkung: `adb shell cmd appops get de.braininger.lite RUN_ANY_IN_BACKGROUND` (soll `allow` sein)
- Taste ohne Finger: JSON für `hid` mit Verbraucher-Deskriptor nach `/data/local/tmp`, dann `adb shell hid datei.json`
- Aufnahme am Kompakt löschen (nur nach Jans OK): `adb shell am broadcast -a de.braininger.lite.LOESCHEN -n de.braininger.lite/.EinrichtungEmpfaenger --es id <id>`.
  Am Laptop dazu die ID in `daten/endgueltig_geloescht.json`, `daten/aufnahmen/<id>` und den Eingang-Ordner entfernen.

## Offen
- Offline+-Warnung mit echtem Schalter, Akku über einen Tag mit Dienst.
- Nach MuditaOS K 2.0 (21.11.) geprüft am 27.11.: Rechte, Mikrofon, Abgleich ok. Die Akku-Einschränkung stand
  wieder auf „ignore“ (Ursache unklar, Update oder Mudita selbst), der Laptop hob sie beim Anstecken auf.
- Testlauf: `bash kompakt/werkzeug/testlauf.sh <ordner> [apk]` fotografiert alle Seiten und holt danach die App
  zurück, die vorn war.
- Geprüft und verworfen (8.11.): „Abgelegt“-Bildschirm nach dem Stoppen (Vibration reicht, E-Ink würde zweimal
  flackern), Fragen an alle Notizen (Antwort käme erst am Kabel), Tageszeile auf der Startseite (steht im Tagebuch).
  Nachsprechen ist inzwischen als Knopf „Weitersprechen“ gebaut.
- WLAN-Weg (braucht Jans Firewall-Klick), Ansteckmikrofon am USB-C.
- Die alte Bedienungshilfe „Braininger Lite: Tasten“ (Headset-Taste) ist noch drin, aber unnötig, solange Jan kein
  Mikro mit Knopf hat.
