# Befehle und Aussagen, die nicht bestätigt sind

Prüfliste für den ersten Durchlauf in einer eigenen Umgebung: Befund und Datum eintragen, danach den Hinweis in der Übung entfernen. Legende: **L** = im Labor (Cloud-Container) ausgeführt; **–** = nicht ausgeführt.

| Modul | Befehl oder Aussage | Status | Nächster Schritt |
|---|---|---|---|
| alle | PowerShell-Cmdlets, Parameter und Menüwege | – | in einer Test-VM nachvollziehen und gegen Microsoft Learn prüfen |
| 01 | Feature-Namen (`Web-Server`, `DNS`, `AD-Domain-Services`, `Hyper-V`), Registry-Wert `InstallationType` | – | mit `Get-WindowsFeature` auf dem Zielsystem prüfen |
| 02 | Hardware-Mindestwerte, Upgradepfade | – (aus Microsoft Learn, 18.12.2026, übernommen) | vor Einsatz erneut prüfen |
| 03 | OpenSSH-Capability `OpenSSH.Server~~~~0.0.1.0`, Remoting-Cmdlets | – | in Test-VM prüfen |
| 04 | `Install-ADDSForest`, FSMO-Abfragen, LAPS-Cmdlets | – | in Test-VM prüfen; DC nie im Produktivnetz testen |
| 05 | `Set-SmbServerConfiguration`-Parameter, `auditpol`, Baseline-Namen | – | gegen Dokumentation prüfen |
| 06 | DNS-/DHCP-Cmdlets, NPS-Feature `NPAS` | – | in Test-VM prüfen |
| 07 | `New-SmbShare`, `New-StoragePool`, `Test-SRTopology`, `New-FsrmQuota` | – | in Test-VM prüfen |
| 08 | `New-VM`, `New-VMSwitch`, `Move-VM`, Feature `Containers` | – | in Test-Hyper-V prüfen |
| 09 | `Test-Cluster`, `New-Cluster`, `Set-ClusterQuorum`, CAU-Cmdlets | – | in Test-Cluster prüfen |
| 10 | `azcmagent`-Parameter, Portal-Menüs, Kosten | – (Hotpatch-Voraussetzungen aus Microsoft Learn) | mit eigenem Abonnement prüfen |
| 11 | Ereignis-IDs, `Get-WinEvent`-Filter, DTrace | – | in Test-VM prüfen |
| 12 | `robocopy`-Optionen, `wbadmin`, Kosten und Roadmap | – | an Testkopie prüfen |
