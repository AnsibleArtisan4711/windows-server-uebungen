# Windows Server 2025

Zwölf Module zu Windows Server 2025: Grundlagen und Editionen, Installation und Upgrade, Verwaltung, Active Directory, Sicherheit und Härtung, Netzwerkdienste, Speicher und SMB, Hyper-V, Failover-Cluster, Azure Arc und Hotpatching, Monitoring sowie Migration und BCDR. **Windows Server wurde nicht ausgeführt.** Jede Aufgabe beschreibt den Weg in der Oberfläche und in PowerShell (als *nicht ausgeführt* gekennzeichnet) und enthält ein kleines **Python-Rechenmodell mit erfundenen Daten**, das im Container ausgeführt wurde (Lizenz- und Kapazitätsrechnung, Pfadprüfung, Quorum, Kostenmodell).

> **Prüfstand, ehrlich:** **Windows Server 2025, PowerShell-Cmdlets und Menüwege wurden nicht ausgeführt.** Sie stammen aus dem Allgemeinwissen und sind als *nicht bestätigt* gekennzeichnet; einzelne Aussagen (Mindest-Hardware, Upgradepfade, Hotpatch-Voraussetzungen, Credential Guard, 32k-AD-Datenbank, Kernlizenzierung) wurden bei Microsoft Learn nachgelesen (18.12.2026) und sind in den Übungen mit der Quelle vermerkt. **Ausgeführt wurden nur Python-Rechenmodelle** im Ubuntu-Container (Python 3.13, `tar`, `sha256sum`) mit erfundenen Daten. Lizenzaussagen sind keine Rechtsberatung. Die Übungen wurden mit keinem Lernenden erprobt und nicht von einer Fachperson durchgesehen. Offene Punkte: [befehle-nicht-bestaetigt.md](befehle-nicht-bestaetigt.md) und [lehrplan-korrekturen.md](lehrplan-korrekturen.md).

## Umgebung

Zum Nachbauen: ein Hyper-V-Labor oder eine Testversion von Windows Server 2025 in einer VM (mindestens 2 GB RAM, besser 4 GB; Generation 2). Für die Rechenmodelle genügt Linux/WSL mit Python 3. Einrichtung: [werkzeuge-einrichten.md](werkzeuge-einrichten.md).

## Module

| Nr. | Thema | Dauer | Prio | Prüfstand |
|---|---|---|---|---|
| [01](01-windows-server-2025-grundlagen-und-editionen/) | Windows Server 2025 Grundlagen und Editionen | 6,75 h (9 UE) | 1 | Rechenmodell im Container; Windows nicht ausgeführt |
| [02](02-installation-upgrade-und-lifecycle/) | Installation, Upgrade und Lifecycle | 6,75 h (9 UE) | 1 | Hardware- und Pfadprüfung modelliert; Quelle Microsoft Learn |
| [03](03-serververwaltung-und-administration/) | Serververwaltung und Administration | 6,75 h (9 UE) | 1 | Rechenmodell im Container; Windows nicht ausgeführt |
| [04](04-active-directory-domain-services-und-identitaet/) | Active Directory Domain Services und Identität | 6,75 h (9 UE) | 1 | Rechenmodell im Container; Windows nicht ausgeführt |
| [05](05-security-hardening-und-compliance/) | Security, Hardening und Compliance | 6,75 h (9 UE) | 1 | Modelle; Cmdlets nicht bestätigt |
| [06](06-netzwerkdienste-und-infrastruktur/) | Netzwerkdienste und Infrastruktur | 6,75 h (9 UE) | 1 | Rechenmodell im Container; Windows nicht ausgeführt |
| [07](07-storage-dateidienste-und-smb/) | Storage, Dateidienste und SMB | 6,75 h (9 UE) | 1 | Rechenmodell im Container; Windows nicht ausgeführt |
| [08](08-hyper-v-virtualisierung-und-container/) | Hyper-V, Virtualisierung und Container | 6,75 h (9 UE) | 1 | Rechenmodell im Container; Windows nicht ausgeführt |
| [09](09-failover-clustering-und-hochverfuegbarkeit/) | Failover Clustering und Hochverfügbarkeit | 6,75 h (9 UE) | 1 | Quorum- und Kapazitätsmodell; kein Cluster |
| [10](10-azure-arc-hybrid-cloud-und-hotpatching/) | Azure Arc, Hybrid Cloud und Hotpatching | 6,75 h (9 UE) | 2 | Voraussetzungsprüfung nach Microsoft Learn; kein Azure |
| [11](11-monitoring-troubleshooting-und-betrieb/) | Monitoring, Troubleshooting und Betrieb | 6,75 h (9 UE) | 1 | Rechenmodell im Container; Windows nicht ausgeführt |
| [12](12-migration-kosten-governance-und-bcdr/) | Migration, Kosten, Governance und BCDR | 6,75 h (9 UE) | 3 | Modelle und Dateisicherung im Container |

Summe: 108 Unterrichtseinheiten zu 45 Minuten (81 Stunden). Priorität 1 = Pflicht, 2 = Vertiefung, 3 = bei Zeit. 

## Weitere Dateien

- [lehrplan.md](lehrplan.md): der überarbeitete Lehrplan mit zwölf Modulen.
- [werkzeuge-einrichten.md](werkzeuge-einrichten.md): Labor und Rechenmodelle.
- [befehle-nicht-bestaetigt.md](befehle-nicht-bestaetigt.md) und [lehrplan-korrekturen.md](lehrplan-korrekturen.md).

## Aufbau eines Moduls

Ordner `NN-kurzname/` mit `README.md` und der Übung `NN.1-kurzname.md` (Hintergrund, Grundbegriffe, Aufgaben, Schritt für Schritt, Hinweise, Kontrollfragen, Musterlösung eingeklappt, Erweiterungen, Quellen).

## Hinweise

- Alle Server, Adressen, Preise und Zahlen sind erfunden (Dokumentationsbereiche, `.internal`).
- Es wurde kein Windows Server ausgeführt; PowerShell-Befehle und Menüwege sind nicht bestätigt, solange nichts anderes steht.
- Lizenzaussagen sind keine Rechtsberatung; verbindlich sind die Produktbedingungen von Microsoft.
- Zugangsdaten und Schlüssel gehören nie in Skripte; Platzhalter in spitzen Klammern sind keine echten Werte.

## Lizenz

- **Code** (Beispieldateien und Skripte): [MIT-Lizenz](LICENSE)
- **Texte**: [CC BY 4.0](LICENSE-DOCS.md)
- Microsoft, Windows, Windows Server, Hyper-V, Azure und Azure Arc sind Marken der Microsoft Corporation. Dieses Repository steht in keiner Verbindung zu Microsoft.

Autor: AnsibleArtisan4711
