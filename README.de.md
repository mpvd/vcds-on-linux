# VCDS unter Linux (Wine / Bottles) – inklusive Zugangsberechtigung

*English version: [README.md](README.md)*

> ## ✅ 100 % der VCDS-Funktionen unter Linux mit Wine 11.18
>
> Ross-Tech VCDS 26.9.0.4 mit einem originalen **HEX-V2** läuft unter Wine **11.18**
> ([Kron4ek-Build](https://github.com/Kron4ek/Wine-Builds/releases/tag/11.18) `wine-11.18-staging-amd64-wow64`) in Bottles **vollständig**:
> Auto-Scan, Fehlerspeicher, Messwerte, Codierung, **Zugangsberechtigung (Login-Codes) und Anpassung mit Login** sowie **Options → Config**.
> Getestet unter Kubuntu 26.04 mit einem Škoda Superb III (2022).

Viele andere Wine-Versionen machen eines von zwei Dingen kaputt: Entweder scheitert die Zugangsberechtigung nach etwa 5 Sekunden mit

```
Controller refused the key 31347!
Error FFFFFF91: Torque Converter locked
```

(Wine ≤ 11.12, auch der Standard-Runner von Bottles), oder Options → Config hängt ohne Fenster (Wine ≥ 11.21). Dieses Repository erklärt
beide Wine-Fehler, zeigt, welche Versionen funktionieren, beschreibt die Einrichtung und sammelt die technischen Details, die wir dabei
gefunden haben.

> Keine Verbindung zu Ross-Tech. VCDS ist **nicht** enthalten – nötig sind ein originales, lizenziertes Interface und VCDS von
> [ross-tech.com](https://www.ross-tech.com/). Ross-Tech unterstützt Wine nicht. Alles auf eigene Gefahr; falsche Codierungen oder
> Anpassungen können Steuergeräte außer Funktion setzen.

## Welche Wine-Version kann was

| Wine-Version | Zugangsberechtigung (Login-Codes, Funktion 16) | Options → Config (VCIConfig) | Grund | Woher wir es wissen |
|---|---|---|---|---|
| bis 11.12 – z. B. `soda-11.0`, Standard in Bottles | ❌ **scheitert** mit „Error FFFFFF91“ | ✅ geht | HID-Schreibfehler in Wine (Ursache 1) | getestet mit 11.0 |
| **11.13 – 11.18** | ✅ **geht** | ✅ **geht** | keiner der beiden Fehler | **getestet mit 11.18 – empfohlen** |
| 11.19 – 11.20 | sollte gehen | sollte gehen | laut Quelltext keiner der beiden Fehler | hier nicht nutzbar: die Kron4ek-Builds 11.20 stürzen auf dem Testsystem schon beim Start ab (im `wine-preloader`); 11.19 nicht probiert |
| ab 11.21 – z. B. 11.22-staging | ✅ geht | ❌ **hängt** – kein Fenster, 100 % CPU | SysLink-Regression in Wine (Ursache 2, [Bug 60937](https://bugs.winehq.org/show_bug.cgi?id=60937)) | getestet mit 11.22 |

Alles andere (Scans, Fehlerspeicher, Messwerte, Codierung, Anpassung ohne Login) lief mit jeder Version, die wir starten konnten.

## Einrichtung

### Schnell: Einrichtungsskript

[`setup-bottle.sh`](setup-bottle.sh) erledigt alles außer den Klicks im VCDS-Installer:

```sh
git clone https://github.com/mpvd/vcds-on-linux && cd vcds-on-linux
./setup-bottle.sh                       # fragt nach dem VCDS-Installer
./setup-bottle.sh --installer ~/Downloads/VCDS-Release-26.9.0-Installer-EN.exe   # oder direkt übergeben
```

Es prüft Flatpak/Bottles und die Geräte-Berechtigung des Flatpaks, bietet an, die udev-Regel zu installieren (sudo), lädt den
Kron4ek-Runner und prüft seine SHA-256-Summe, legt die Bottle an (`bottles-cli new … --runner wine-11.18-staging-amd64-wow64`), kopiert
deinen VCDS-Installer in die Bottle und startet ihn, trägt `VCDS.EXE` als Bottles-Programm ein und legt einen Menüeintrag an.
Optionen: `--name`, `--yes`, `--skip-installer`, `--no-desktop` (siehe `--help`).

**VCDS ist nicht enthalten, und das Skript lädt es nirgendwo anders her als aus der Datei oder URL, die du angibst.** Den Installer selbst
von [ross-tech.com/vcds/download](https://www.ross-tech.com/vcds/download/) laden und dort die Lizenz von Ross-Tech akzeptieren.

### Von Hand (getestet)

1. **USB-Zugriff (udev):** [`config/70-vcds-hexv2.rules`](config/70-vcds-hexv2.rules) nach `/etc/udev/rules.d/` kopieren,
   `sudo udevadm control --reload && sudo udevadm trigger`. Die Dateinummer muss **unter 73** liegen, sonst greift `uaccess` nicht.
2. **Bottles:** `com.usebottles.bottles` von Flathub installieren. Es braucht die Geräte-Berechtigung (`devices=all`, bei Flathub Standard;
   prüfen mit `flatpak info --show-permissions com.usebottles.bottles`), um `/dev/hidraw*` zu erreichen.
3. **Runner:** `wine-11.18-staging-amd64-wow64.tar.xz` von
   [Kron4ek/Wine-Builds Release 11.18](https://github.com/Kron4ek/Wine-Builds/releases/tag/11.18) laden, gegen `sha256sums.txt` prüfen und
   nach `~/.var/app/com.usebottles.bottles/data/bottles/runners/` entpacken. **Bottles neu starten**, damit es den Runner sieht.
4. **Bottle:** Bottle `VCDS` anlegen, Umgebung *Anwendung*, Runner `wine-11.18-staging-amd64-wow64`
   (Oberfläche, oder `flatpak run --command=bottles-cli com.usebottles.bottles new --bottle-name VCDS --environment application --arch win64 --runner wine-11.18-staging-amd64-wow64`).
5. **VCDS-Installer:** Das Bottles-Flatpak sieht beliebige Ordner wie `~/Downloads` nicht. Den Installer in die Bottle kopieren, z. B. nach
   `…/bottles/VCDS/drive_c/vcds-setup/`, und dort starten („Ausführbare Datei ausführen“ in Bottles, oder `bottles-cli run -b VCDS -e <Pfad>`).
   Ziel `C:\Ross-Tech\VCDS`. Legacy-Treiber und „Fix Windows HID power management“ abwählen (unter Wine unnötig); „Open Firewall“ betrifft
   nur das WLAN-Interface HEX-NET.
6. **Programmeintrag:** `C:\Ross-Tech\VCDS\VCDS.EXE` als Programm `VCDS` hinzufügen (Bottles → „Verknüpfungen hinzufügen“, oder
   `bottles-cli add -b VCDS -n VCDS -p ~/.var/app/com.usebottles.bottles/data/bottles/bottles/VCDS/drive_c/Ross-Tech/VCDS/VCDS.EXE`).
   Der Menüeintrag [`config/vcds.desktop`](config/vcds.desktop) startet genau dieses Programm (`bottles-cli run -b VCDS -p VCDS`).
7. **Erster Start:** VCDS → Options → Port **USB** → **Test** muss „Interface: Found!“ zeigen. Ohne Auto sind „Status: Questionable“ und
   0,00 V normal. Options → **Config** muss sein Fenster öffnen.
8. **Optional:** ein Ordner, in den die Bottle Scans speichern darf: `flatpak override --user --filesystem=<Ordner> com.usebottles.bottles`.

**Nicht nötig:** keine Änderungen in der Wine-Registry, keine DLL-Overrides, kein Mono/Gecko, keine Windows-Treiber – Wines `winebus.sys`
spricht den HEX-V2 ohne weiteres über hidraw an.

**Registrierung des Interface:** Ein neuer HEX-V2 wird einmal in Options → Config registriert/aktiviert. Hier geschah das unter Wine 11.0;
unter 11.18 öffnet Config und zeigt „Unit Registered“, eine neue Registrierung wurde aber nicht wiederholt. Die FIN des Autos registriert
VCDS beim ersten Verbinden selbst.

**Getestet mit:** Kubuntu 26.04 (KDE Plasma, Wayland, Kernel 7.0), Bottles 67.7 (Flatpak), Kron4ek `wine-11.18-staging-amd64-wow64`,
VCDS 26.9.0.4 (EN-Installer), HEX-V2 Firmware 2.63, Škoda Superb III (3V, 2022).

**Runner später wechseln:** VCDS schließen, Runner ändern, einmal `wineboot -u` mit dem neuen Runner ausführen (mit
`WINEDLLOVERRIDES='mscoree,mshtml='`, sonst fragt Wine nach Mono, das VCDS nicht braucht), dann Port-Test, Config **und** einen Login
prüfen. Der Wechsel 11.0 → 11.22 → 11.18 auf demselben Prefix lief hier ohne Probleme.

## Am Auto

- Zündung an (Start-Knopf ohne Bremse), Motor aus, Wählhebel P, Feststellbremse an.
- **Motorhaube entriegeln:** VCDS hat einmal gemeldet, dass die Motorhaube offen sein muss (es sprach von SFD, obwohl der Auto-Scan bei
  keinem Steuergerät SFD zeigte). Es genügt, die Haube per Innenraum-Entriegelung aufspringen zu lassen – ganz öffnen ist nicht nötig.
  Die Fahrertür war dabei ebenfalls offen.
- An diesem Auto (Škoda Superb III) lassen sich die Anpassungskanäle von 09 erst nach der Zugangsberechtigung schreiben
  (31347 ist der öffentlich bekannte Code für 09).

## Options → Config und Firmware-Updates

Config (VCIConfig.exe) verwaltet das **Interface**, nicht das Auto: Registrierung/Aktivierung, **Firmware-Update**, VIN-Erweiterung,
WLAN (nur HEX-NET). Für die tägliche Arbeit braucht man es nicht, aber ein VCDS-Update verlangt oft neue Interface-Firmware, und die kommt
über Config. Wine 11.13–11.18 kann beides. **Firmware-Updates mit Wine ≤ 11.12:** von uns nicht getestet. Ein Nutzer im
[Ross-Tech-Forum](https://forums.ross-tech.com/index.php?threads/52417/) berichtet von einem erfolgreichen HEX-V2-Firmware-Update unter
Wine 11.0, und Ross-Tech hält es in den meisten Fällen für unbedenklich – da Ursache 1 aber lange HID-Übertragungen betrifft, ist eine
Wine-Version ab 11.13 die sicherere Wahl.

## Ross-Tech arbeitet daran

Ross-Tech hat das Problem mit der Zugangsberechtigung unter Wine im Forums-Thread
[Debian Linux Success](https://forums.ross-tech.com/index.php?threads/52417/) bestätigt (November 2026) und am 01.12.2026 einen Fix in den
HID-Senderoutinen von VCDS für die nächste Beta angekündigt, der auch die Übertragung von SFD-Tokens abdecken soll. Sobald diese Beta da ist,
sollte die Zugangsberechtigung auch mit älteren Wine-Versionen funktionieren. Offiziell unterstützt Ross-Tech Wine nicht, freut sich aber über
Rückmeldungen, was funktioniert.
Die hier beschriebene Ursache steht als Antwort im selben Thread
([Beitrag vom 05.12.2026](https://forums.ross-tech.com/index.php?threads/52417/post-465949)).

## Ursache 1: HID-Schreibfehler (Wine ≤ 11.12) – Zugangsberechtigung scheitert

VCDS spricht mit dem HEX-V2 über 64-Byte-HID-Reports. Fast jede Nachricht passt in einen Report. Die Anfrage zur Zugangsberechtigung
ist die einzige **mehrteilige** Nachricht vom PC zum Interface: 134 Byte, aufgeteilt auf drei Reports mit 60 + 60 + 14 Byte. VCDS rückt im
Puffer um *geschriebene Bytes minus 4 Kopfbytes* vor.

Bis Wine 11.12 meldet `hidclass.sys` bei Geräten mit Report-ID **ein Byte weniger** als geschrieben (`WriteFile` liefert 63 statt 64).
VCDS rückt deshalb um **59** statt 60 vor: Teil 3 trägt 16 statt 14 Byte, ab Byte 60 ist alles um eins verschoben. Das Interface verwirft
das Paket nach 1 ms, VCDS wartet ~5 s auf eine richtige Antwort und meldet dann FFFFFF91 – der Login erreicht das Auto gar nicht.

| | Teillängen (Byte 1 je Report) | Summe | Antwort des Interface |
|---|---|---|---|
| Windows | `3c` / `3c` / `0e` = 60 + 60 + 14 | 134 ✅ | verschlüsselt nach ~82 ms |
| Wine ≤ 11.12 | `3c` / `3c` / `10` = 60 + 60 + 16 | 136 ❌ | Ablehnung nach 1 ms |
| Wine 11.18 / 11.22 | `3c` / `3c` / `0e` | 134 ✅ | verschlüsselt nach ~82 ms |

In Wine behoben ab **11.13** durch Commit
[`135ae82`](https://github.com/wine-mirror/wine/commit/135ae829199108e7168662c740fc076b0d841bce)
„hidclass: Return the full report length from IOCTL_HID_WRITE_REPORT.“ (30.06.2026). USB-Mitschnitte: [`evidence/`](evidence/).

## Ursache 2: SysLink-Regression (Wine ≥ 11.21) – Options → Config hängt

VCIConfig enthält ein SysLink-Steuerelement mit dem Text `<A HREF="http://www.ross-tech.com/privacy.php">privacy policy.</A>`. Seit Wine
11.21 kommt die Zeilenumbruch-Schleife in `SYSLINK_Render` bei diesem Text nicht mehr voran; VCIConfig läuft mit 100 % CPU, bevor sein
Fenster erscheint. Mit `WINEDEBUG=+syslink` ist der letzte Eintrag `SYSLINK_ParseText` dieses Textes; mit Wine 11.18 arbeitet dasselbe
Steuerelement normal weiter.

Sehr wahrscheinliche Ursache: Commit [`1e3979f`](https://github.com/wine-mirror/wine/commit/1e3979fd3ce8696ca3f8887d97a46386f044895c)
„comctl32_v6: Don't skip BreakChar in SYSLINK_Render.“ (26.10.2026, erstmals in Wine 11.21). Zwischen 11.18 und 11.22 setzt die einzige
andere Änderung an `syslink.c` nur eine Variable auf null; genauer eingrenzen ließ es sich nicht, weil die 11.20-Builds hier nicht starteten.
`syslink.c` ist in 11.23 und 12.0-rc1 unverändert, die sind also vermutlich ebenfalls betroffen.
**Bei Wine gemeldet als [Bug 60937](https://bugs.winehq.org/show_bug.cgi?id=60937).**
Vom Wine-Entwickler in Bug 60937 bestätigt: Die vorhandenen Tests deckten den Fall nicht ab, in dem das Steuerelement nur eine
Breite und Höhe von 1 hat; dann verbraucht die Schleife in `SYSLINK_Render` kein Zeichen und läuft endlos. Ein Patch ist in Vorbereitung
([Merge-Request 12907](https://gitlab.winehq.org/wine/wine/-/merge_requests/12907)).

## Fehlersuche

- **„Error FFFFFF91: Torque Converter locked“ nach einer Pause** → Wine ≤ 11.12; Runner wechseln (siehe Tabelle).
- **Config zeigt kein Fenster** → Wine ≥ 11.21; `VCIConfig.exe` beenden (VCDS läuft weiter) und auf 11.13–11.18 wechseln.
- **Verbindungsabbrüche** → `power/control` des Adapters unter `/sys/bus/usb/devices` muss `on` sein (optionale Zeile in der udev-Regel).
- **Debug-Ausgaben unter Bottles:** Bottles reicht nur die Variablen aus `Inherited_Environment_Variables` durch, `WINEDEBUG` kommt also
  nicht an. Den Runner direkt starten – siehe [`tools/`](tools/).

## Technische Details (für weitere Analysen)

Was wir beim Mitschneiden von VCDS 26.9.0.4 mit dem HEX-V2 unter Wine (`+hid`, `+relay`) und unter Windows (USBPcap, Process Monitor)
beobachtet haben:

**USB / HID**
- HEX-V2: USB `0483:a0cb`, eine HID-Collection (Usage Page `0xFF00`, Usage `0x0001`), Input- und Output-Reports je 64 Byte einschließlich
  Report-ID, keine Feature-Reports. Unter Windows mit dem Standardtreiber `HidUsb` (`hexnet.inf` setzt nur `EnhancedPowerManagementEnabled=0`).
- Nur Interrupt-Transfers (OUT-Endpunkt `0x01`, IN-Endpunkt `0x81`); während einer Sitzung keine Control-Transfers, SET_REPORT/GET_REPORT
  oder Feature-Reports.

**Aufbau der Nachrichten** (die Nutzdaten vom Typ `04` verschlüsselt VCDS)
- Byte 0 Report-ID (`01` PC → Interface, `02` Interface → PC), Byte 1 Nutzlänge in diesem Report (max. `0x3c` = 60),
  Byte 2 / 3 Teil / Anzahl Teile, Nutzdaten ab Byte 4.
- Typ `04` = verschlüsselter Kanal: Byte 5 Gesamtlänge, Byte 6–7 ein doppeltes Byte – `f0`…`ff` bei normalen Nachrichten,
  `80 80` bei der Anfrage zur Zugangsberechtigung, `ff ff` bei der eigenen dreiteiligen Nachricht des Interface beim Verbindungsaufbau
  (ebenfalls Länge `0x86`).
- Typen `53` / `4d` = unverschlüsselte Abfrage / Antwort, z. B. `53 04 15 42` → `4d 09 15 00 69 12 01 01 …`.
  Die Ablehnung eines fehlerhaften Pakets lautet `4d 06 ff 00 01 b5`.
- Keep-alive: ein kurzer `04 16 …`-Austausch etwa alle 0,75–0,8 s.

**Ablauf der Zugangsberechtigung**
1. Beim Klick liest VCDS `d1.bin` … `d4.bin` aus seinem Programmordner (geschrieben beim Öffnen eines Steuergeräts und auch bei
   Options → Test) und schreibt die erste Hälfte der Zeile in `Debug\SECLog.CSV`.
2. Zwei kurze Nachrichten, dann 32 Zufallsbytes, dann die 134-Byte-Anfrage (`04 86 80 80 …`) in drei Reports im Abstand von etwa 1 ms.
3. Windows: verschlüsselte Antwort nach ~82 ms, „Security access … accepted!“. Wine ≤ 11.12: Ablehnung nach 1 ms; VCDS wartet 5 s
   (`WaitForSingleObject(…, 5000)`), bricht das Lesen ab (`CancelIo`), öffnet das HID-Gerät etwa 4 s später neu und zeigt erst dann
   FFFFFF91. Die Meldung führt in die Irre (`0x91` ist der UDS-Code für „Wandlerkupplung geschlossen“, aber kein Steuergerät hat geantwortet).
4. Unter Wine entstand zum Zeitpunkt der Fehlversuche `Debug\DEBUG-VIN.DLM` (verschlüsselt, für den Ross-Tech-Support gedacht); unter
   Windows nicht. Anpassungen protokolliert VCDS in `Debug\AdpLog.CSV`.

**Zufallszahlen**
- Vor **jeder** Zufallszahl versucht VCDS zuerst `/dev/urandom` zu öffnen, dann `/dev/random`, und erst danach nutzt es die
  Windows-CryptoAPI (`CryptAcquireContext` mit „Microsoft Base Cryptographic Provider v1.0“) – unter Windows 155-mal in einer kurzen
  Sitzung, wobei beide Pfade scheitern (`C:\dev\…` nicht gefunden).
- Wine reicht Pfade mit `/` an Linux weiter, unter Wine nutzt VCDS also tatsächlich die Linux-Geräte: 2 Byte je normaler Nachricht,
  32 Byte vor der Anfrage zur Zugangsberechtigung. Das ist **nicht** die Ursache des Login-Problems – beide Geräte vor Wine zu verstecken
  änderte nichts.

**Weitere Beobachtungen**
- `VCDS.EXE` ist gepackt (Importe werden zur Laufzeit aufgelöst); beim Start werden die Authenticode-Signaturen von `VCDS.EXE` und
  `RTUS64.DLL` geprüft (`WinVerifyTrust`, unter Wine erfolgreich). Während der Zugangsberechtigung gibt es keinen Netzzugriff.
- Während der Zugangsberechtigung greift VCDS unter Windows nur auf die Registry der CryptoAPI zu
  (`…\Cryptography\Defaults\Provider\…`, `MachineGuid`).
- Der VCDS-Build war unter Windows und Linux byte-gleich; Firmware und Registrierung des Interface waren dieselben.

## Wie es gefunden wurde

1. Wine-Protokolle zeigten den Ablauf oben: Das Interface lehnt ein dreiteiliges Paket ab, der Login erreicht das Auto nie.
2. Ein USB-Mitschnitt desselben Logins unter Windows zeigte Teillängen 60/60/14 statt 60/60/16. Der Versatz um ein Byte führte zur
   Byte-Zählung in `hidclass`, die in Wine 11.13 schon behoben war – ein Runner mit Wine 11.22 brachte die Zugangsberechtigung zum Laufen.
3. Mit 11.22 hing Config; das `+syslink`-Protokoll und der Vergleich der Wine-Quelltexte je Version führten zur SysLink-Regression in 11.21,
   und Wine 11.18 erwies sich als die Version, mit der alles funktioniert.

## Inhalt

| Pfad | Inhalt |
|---|---|
| [`setup-bottle.sh`](setup-bottle.sh) | richtet Runner, Bottle, VCDS-Installation, Programmeintrag und Menüeintrag ein |
| [`config/`](config/) | udev-Regel, Menüeintrag, Hinweise zu den Bottle-Einstellungen |
| [`tools/`](tools/) | Skripte, um VCDS/VCIConfig mit Wine-Debug-Kanälen zu starten und `+hid`-Protokolle lesbar zu machen |
| [`evidence/`](evidence/) | USB-Mitschnitte der Anfrage zur Zugangsberechtigung: Wine 11.0 (scheitert), Windows (klappt), Wine 11.18 und 11.22 (klappen) |

## Lizenz

[MIT](LICENSE). VCDS, HEX-V2 und Ross-Tech sind Marken der Ross-Tech, LLC.
