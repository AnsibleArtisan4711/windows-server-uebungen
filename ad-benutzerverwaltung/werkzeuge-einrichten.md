# Labor und Werkzeuge einrichten

*Erstellt am 14.12.2026, nicht ausgeführt. Der ausführliche Aufbau steht in Teil 0 der Übung ([01.1](01-benutzerverwaltung/01.1-benutzerverwaltung-im-active-directory.md)); hier die Kurzfassung.*

## Rechner und Netz

| Name | Rolle | Adresse |
|---|---|---|
| `DC01` | Domänencontroller und DNS, Windows Server mit Desktopdarstellung | 10.99.0.10/24, DNS 10.99.0.10 |
| `CL01` | Windows 11 Pro mit Verwaltungstools (RSAT), Test-Dateiserver | 10.99.0.20/24, DNS 10.99.0.10 |

Switch: privat, `vSwitch-AD-Uebung`, Netz `10.99.0.0/24`, ohne Gateway, ohne DHCP. Domäne `alpenwerk.example` (NetBIOS `ALPENWERK`), oberste OU `Alpenwerk`. Alle Namen sind erfunden; `.example` ist für Beispiele reserviert.

## Vorbereiten

1. Zwei VMs (je 2 bis 4 GB RAM) mit Windows Server und Windows 11 Pro anlegen; ISO-Dateien und Lizenzen oder Testversionen bringst du selbst mit.
2. Privaten Switch anlegen, beide VMs anschließen, feste Adressen vergeben.
3. AD DS auf `DC01` installieren und die Gesamtstruktur `alpenwerk.example` anlegen; `CL01` in die Domäne aufnehmen; RSAT auf `CL01` installieren.
4. Die Dateien `01.1-ou-struktur-anlegen.ps1`, `01.1-benutzer-anlegen.ps1`, `01.1-aufraeumen.ps1` und `01.1-mitarbeiter.csv` nach `C:\Uebung` auf `DC01` kopieren. Sie sind UTF-8 mit BOM gespeichert; beim Kopieren in dieser Kodierung belassen.
5. Für die laufende Sitzung: `Set-ExecutionPolicy -Scope Process -ExecutionPolicy RemoteSigned`; blockierte Dateien mit `Unblock-File` freigeben.

## Testdaten

13 erfundene Personen in `01.1-mitarbeiter.csv`, zwei davon absichtlich fehlerhaft (doppelter Name, fehlender Nachname). Die Skripte enthalten und protokollieren keine Kennwörter; das Startkennwort gibst du am Prompt ein.

## Aufräumen

`01.1-aufraeumen.ps1` löscht die Übungs-OUs und prüft vorher, dass der Domänenname `alpenwerk.example` lautet. Die Test-Domäne bleibt isoliert; ein Prüfpunkt beider VMs vor Beginn ist der einfachste Rückweg.
