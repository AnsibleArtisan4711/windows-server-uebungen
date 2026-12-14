# Nicht bestätigte Befehle und Wege

Stand 14.12.2026.

- **Nichts wurde ausgeführt.** Die Pfade, Einstellungsnamen und Werte stammen aus den Steckbriefen des Skripts und wurden nicht gegen ein laufendes Windows 11 geprüft. Das Skript beruht laut Quellenverzeichnis nur auf Suchausschnitten der Microsoft-Dokumentation.
- **Nicht bestätigt:** Menütexte des Gruppenrichtlinien-Editors und der Gruppenrichtlinienverwaltung, Verfügbarkeit der Einstellungen je Windows-Version und ADMX-Stand, Ausgaben von `gpresult` und `secedit`, das Verhalten beim Entfernen (Einstellungen mit und ohne Rückweg).
- Die Cmdlets `New-GPO`, `New-GPLink`, `Get-GPInheritance`, `Get-GPOReport`, `Backup-GPO`, `Remove-GPLink`, `Remove-GPO` gehören zum Modul `GroupPolicy` (RSAT); ihr Verhalten in der Testdomäne ist nicht beobachtet.
- Zeitangaben der Übungen sind Schätzungen.
