# Labor und Werkzeuge einrichten

*Erstellt am 14.12.2026, nicht ausgeführt.*

## Rechner und Netz

| Name | Rolle | Adresse |
|---|---|---|
| Host | Windows mit Hyper-V (Annahme: genug RAM für vier VMs) | beliebig |
| `DC1` | Windows Server 2022 Evaluation, AD DS und DNS, Domäne `corp.example.internal` (NetBIOS `CORP`) | 192.168.10.10/24 |
| `FS1` | Windows Server 2022 Evaluation, Dateiserver und Druckserver | 192.168.10.20/24 |
| `FS2` | Windows Server 2022 Evaluation, zweiter Dateiserver, ab Modul 06 | 192.168.10.21/24 |
| `CL1` | Windows 11 Enterprise Evaluation, Testclient | 192.168.10.50/24 |

Switch: privat, `vSwitch-File-Privat`, Netz `192.168.10.0/24`, ohne Gateway und ohne DHCP. Alle Namen und Adressen sind erfunden.

## Vorbereiten

1. Hyper-V auf dem Host aktivieren, ISO-Dateien der Evaluationsversionen bereitlegen (Version und Laufzeit nicht geprüft; notiere, was du verwendest).
2. `DC1` einrichten: AD DS, DNS, Domäne `corp.example.internal`. Aufbau von Active Directory gehört zu den Kursen der Gruppe Windows Server.
3. `FS1`, `CL1` (und ab Modul 06 `FS2`) mit statischer Adresse in die Domäne aufnehmen.
4. Checkpoint `m00-labor-fertig` auf allen VMs, danach nach jedem Modul `mNN-ende`.
5. Die Übungen nehmen die **deutsche Oberfläche** an (`Domänen-Benutzer`, `Jeder`). Bei englischer Oberfläche ersetzt du die Namen; die Stellen sind im Text vermerkt.

## Testdaten

Konten (`Test_User`, `Sales_User`, `IT_Admin`), Gruppen und Ordner sind erfunden. Kennwörter vergibst du selbst und trägst sie nur am Prompt ein (`Read-Host -AsSecureString`); sie stehen in keiner Übung. Die Druckeradresse in Modul 09 ist fiktiv.

## Aufräumen

Checkpoints von `DC1`, `FS1`, `FS2` und `CL1` immer **gemeinsam** zurücksetzen, weil Active Directory, DFS-Konfiguration und Replikationsstand sonst nicht zusammenpassen. Ein Checkpoint ist keine Datensicherung. Die Module 11 und 12 verlangen zusätzlich die Checkpoints `m11-start` und `m12-start`.
