# Befehle und Aussagen, die nicht bestätigt sind

Prüfliste für den ersten Durchlauf in den Hyper-V-VMs: Befund und Datum eintragen, danach den Hinweis in der Übung entfernen. Legende: **Q** = gegen Quelle gelesen; **L** = im Labor (Container) ausgeführt; **–** = weder noch.

| Modul | Befehl oder Aussage | Status | Nächster Schritt |
|---|---|---|---|
| alle | Aufbau eines **Windows-Server-Labors** (Domänencontroller, Mitgliedsserver, Hyper-V-Host, Azure-Testzugang, Azure Arc, Azure Backup) | – | nach Wunsch aufbauen; die Skripte brauchen es nicht |
| alle | Alle **Windows-, PowerShell- und Azure-Befehle, Funktionsnamen, Versionen und Grenzwerte** in Aufgaben und Texten (z. B. Get-Service, Get-ADUser, New-GPO, Install-WindowsFeature, Kerberos-Zeittoleranz, FSMO-Rollen, Quorum-Regeln) | **nicht ausgeführt, nicht bestätigt**; Fachwissen | in der aktuellen Microsoft-Dokumentation und in einer Testumgebung prüfen |
| 01 bis 12 | `bash`, `python3` (Modelle mit erfundenen Daten) | **echt** ausgeführt (Ubuntu 24.04.5, Container); die Skripte **modellieren** Rechnungen, Entscheidungsregeln und Prüflisten, sie **führen kein Windows aus** | Prinzipien am echten Windows-Server-Labor nachvollziehen |
| 02 | Wald, Domäne, FSMO, RODC, Standorte, Vertrauensstellungen, Hybrid-Synchronisation | **Modell**/Fachwissen; kein Active Directory, keine Synchronisation | im Testlabor prüfen |
| 04 | Windows Admin Center, Remoting, Azure Arc, Azure Policy, Update-Verwaltung, Log Analytics, Defender for Cloud | **Modell**/Fachwissen; kein Azure-Zugang | in einem Azure-Testabonnement prüfen |
| 09, 10 | Failover-Cluster, Quorum, Direkte Speicherplätze, Storage Replica, Backup, Replikat, Site Recovery | **Modell**/Fachwissen; Mehrheitsregel vereinfacht | Cluster-Validierung und Wiederherstellung im Testlabor üben |
| 12 | Lernplanung (Fahrplan, Lückenanalyse, Wiederholung) | **Modell** mit erfundenen Zahlen; **keine Prüfungsfragen** | offizielle Prüfungsbeschreibung selbst lesen |
