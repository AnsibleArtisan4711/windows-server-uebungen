# Windows Server Hybrid Administrator (A04)

Übungsreihe zum Windows Server Hybrid Administrator: Rollenbild und Hybrid-Betrieb, AD DS und Hybrid Identity, Gruppenrichtlinien, Hybrid-Serververwaltung mit Azure, Virtualisierung und Container, Netzwerkinfrastruktur, Speicher und Dateidienste, Sicherheit, Hochverfügbarkeit, Disaster Recovery, Migration sowie Lernplanung ohne Prüfungsfragen. 12 Module, 115 Unterrichtseinheiten zu 45 Minuten, davon 1 Modul mit Priorität 3. Keine Prüfungsfragen. Die Aufgabentexte und Kontrollfragen stammen aus dem Lehrplan A04 (Reihe „Lehrplan-Prompts“, Datei `A04-microsoft-windows-server-hybrid-administrator.md`) und sind unverändert; Hinweise, Musterlösungen und Ergänzungen sind Teil der Ausarbeitung und gekennzeichnet.

> **Prüfstand, ehrlich:** **Als Python-Modell im Cloud-Container ausgeführt (Ubuntu 24.04.5), nicht auf Windows.** Es lief kein Windows, kein Active Directory, kein Azure und kein PowerShell; die Skripte rechnen mit erfundenen Daten. Windows- und Azure-Aussagen sind Fachwissen und nicht bestätigt. Es wurde keine externe Quelle gelesen, nur der Excel-Lehrplan. Offene Punkte: [`befehle-nicht-bestaetigt.md`](befehle-nicht-bestaetigt.md); Anmerkungen zum Lehrplan: [`lehrplan-korrekturen.md`](lehrplan-korrekturen.md).

## Umgebung

Es ist kein eigenes Labor vorgegeben; ein Windows-Server-Labor (z. B. Hyper-V-VMs) für den optionalen Teil der Aufgaben wurde **nicht** aufgebaut. Die Skripte arbeiten unter `/tmp/ws04`.

## Module

| Nr. | Modul | Zeit | Prüfstand |
|---|---|---|---|
| 01 | [Windows Server Hybrid Administrator Grundlagen](01-grundlagen-und-hybrid-betriebsmodell/) | 6 h | Skripte als Python-Modell im Container ausgeführt; nichts auf Windows, Active Directory oder Azure. |
| 02 | [Identity Infrastructure mit AD DS und Hybrid Identity](02-identitaet-ad-ds-und-hybrid-identity/) | 7,5 h | Skripte als Python-Modell im Container ausgeführt; nichts auf Windows, Active Directory oder Azure. |
| 03 | [Group Policy, Security Principals und Administration](03-gruppenrichtlinien-und-verwaltung/) | 6,75 h | Skripte als Python-Modell im Container ausgeführt; nichts auf Windows, Active Directory oder Azure. |
| 04 | [Hybrid Server Management mit Azure Services](04-hybrid-serververwaltung-mit-azure/) | 7,5 h | Skripte als Python-Modell im Container ausgeführt; nichts auf Windows, Active Directory oder Azure. |
| 05 | [Virtualisierung, Azure VMs und Containers](05-virtualisierung-azure-vms-und-container/) | 7,5 h | Skripte als Python-Modell im Container ausgeführt; nichts auf Windows, Active Directory oder Azure. |
| 06 | [On-Premises und Hybrid Networking Infrastructure](06-netzwerkinfrastruktur-lokal-und-hybrid/) | 7,5 h | Skripte als Python-Modell im Container ausgeführt; nichts auf Windows, Active Directory oder Azure. |
| 07 | [Storage and File Services Hybrid](07-speicher-und-dateidienste-hybrid/) | 7,5 h | Skripte als Python-Modell im Container ausgeführt; nichts auf Windows, Active Directory oder Azure. |
| 08 | [Secure Windows Server Infrastructures](08-sichere-windows-server-infrastruktur/) | 7,5 h | Skripte als Python-Modell im Container ausgeführt; nichts auf Windows, Active Directory oder Azure. |
| 09 | [High Availability für Windows Server](09-hochverfuegbarkeit-fuer-windows-server/) | 7,5 h | Skripte als Python-Modell im Container ausgeführt; nichts auf Windows, Active Directory oder Azure. |
| 10 | [Disaster Recovery und Backup](10-disaster-recovery-und-backup/) | 7,5 h | Skripte als Python-Modell im Container ausgeführt; nichts auf Windows, Active Directory oder Azure. |
| 11 | [Migration, Upgrade, Monitoring und Troubleshooting](11-migration-upgrade-und-monitoring/) | 7,5 h | Skripte als Python-Modell im Container ausgeführt; nichts auf Windows, Active Directory oder Azure. |
| 12 | [Windows Server Hybrid Administrator Exam Readiness](12-pruefungsvorbereitung-und-laufbahn/) (Priorität 3) | 6 h | Skripte als Python-Modell im Container ausgeführt; nichts auf Windows, Active Directory oder Azure. |

Summe 86,25 Stunden.

## Weitere Dateien

- [werkzeuge-einrichten.md](werkzeuge-einrichten.md): Ausstattung für das Modell-Labor und für ein Windows-Testlabor.
- [befehle-nicht-bestaetigt.md](befehle-nicht-bestaetigt.md) und [lehrplan-korrekturen.md](lehrplan-korrekturen.md).
- Seit dem 18.12.2026 hat jedes Modul „Hintergrund“ und „Schritt für Schritt“ mit der Kennzeichnung ausgeführt oder nicht ausgeführt je Aufgabe; Menüwege und Befehle von Windows und Azure sind ausdrücklich nicht ausgeführt.

## Aufbau eines Moduls

Ordner `NN-kurzname/` mit `README.md`, der Übung `NN.1-….md` (Lernziele, Voraussetzungen, Grundbegriffe, Aufgaben, Hinweise, Kontrollfragen, einklappbare Musterlösung, Erweiterungen, Quellen), den Skripten und Beispieldaten des Moduls und einem Ordner `beispiele/` mit den echten Ausgaben der Läufe. Die Skripte der Module liegen im jeweiligen Modulordner und binden `../lab.sh` ein. Benötigt: Bash und Python 3. Für den optionalen Teil: Windows Server (Testlizenz oder Evaluierungsversion, Lizenzbedingungen prüfen) und Hyper-V.

## Hinweise

- Alle Namen, Adressen, Server und Zahlen sind erfunden (Laborwerte).
- Die Skripte arbeiten unter `/tmp/ws04` und räumen am Ende auf.
- Die Ausgaben stammen aus dem Cloud-Container; Zahlen sind Beispielwerte.

## Lizenz

- Skripte: MIT, siehe [`LICENSE`](LICENSE)
- Texte: CC BY 4.0, siehe [`LICENSE-DOCS.md`](LICENSE-DOCS.md)

*Lizenz: Text CC BY 4.0, Skripte MIT, siehe `LICENSE-DOCS.md` und `LICENSE` im Kursordner. Alle Personen, Firmen, Zahlen und Termine sind frei erfunden. Microsoft, Windows, Windows Server, Active Directory, Azure und Hyper-V sind Marken der Microsoft-Unternehmensgruppe; weitere genannte Produkt- und Firmennamen sind Marken der jeweiligen Inhaber; dieses Dokument steht in keiner Verbindung zu diesen Herstellern und enthält keine Prüfungsfragen.*
