# Labor einrichten

*Erstellt am 14.12.2026, nicht ausgeführt.*

## Rechner und Netz

| Name | Rolle | Adresse |
|---|---|---|
| `DC1` | Domänencontroller mit AD DS, DNS und Gruppenrichtlinienverwaltung, Domäne `corp.example.internal` | 192.168.10.10/24 |
| `CL1` | Windows-11-Client (Enterprise, Evaluation), Mitglied der Domäne, in der OU `Pilot` | 192.168.10.50/24 |

Isoliertes Netz ohne Internet (Annahme). Alle Namen sind erfunden. Aufbau von Active Directory und der Domäne gehört zu den Kursen der Gruppe Windows Server.

## Vorbereiten

1. VMs anlegen, `CL1` in die Domäne aufnehmen, OU `Pilot` anlegen und `CL1` dorthin verschieben.
2. Auf `DC1` ist die Gruppenrichtlinienverwaltung (GPMC) und das Modul `GroupPolicy` vorhanden; sonst die Verwaltungswerkzeuge (RSAT) installieren.
3. Benötigt ein Modul Administrative Vorlagen (Edge, LAPS), prüfe, ob die ADMX-Dateien im zentralen Speicher liegen; das Skript nennt die Voraussetzungen bei der Richtlinie.
4. Snapshot beider VMs vor Beginn und nach jeder Übung.

## Testdaten

Namen, Konten und Domänenangaben sind erfunden. Kennwörter vergibst du selbst und trägst sie nur am Prompt ein.

## Aufräumen

Nach jeder Übung das Testobjekt `Uebung-MNN` entfernen (die Übung beschreibt es). Wirken Einstellungen weiter, den Snapshot wiederherstellen. Ein Snapshot ist keine Datensicherung.
