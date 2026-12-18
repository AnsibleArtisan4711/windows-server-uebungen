# Lehrplan: Windows Server 2025

| Eigenschaft | Details |
| :--- | :--- |
| **Zielgruppe** | Systemadministratorinnen und -administratoren sowie Auszubildende, die Windows Server 2025 kennenlernen und planen wollen. |
| **Vorkenntnisse** | Grundkenntnisse in Windows, Netzwerken und PowerShell. |
| **Gesamtumfang** | 12 Module, 108 UE (zu 45 Minuten; 81 Stunden) |
| **Fokus-Technologien** | Planung, Betrieb und Absicherung von Windows Server 2025 mit Schwerpunkt auf den Neuerungen und der Betriebsplanung. |
| **Thematische Abgrenzung (Out of Scope)** | Keine vollständige Anleitung zu jeder Rolle: Active Directory, PKI, WSUS, Dateidienste und das Windows Admin Center haben eigene Kurse; Azure wird nur eingeordnet. |

## A. Kursübersicht & Metadaten

### 1. Tabellarische Gesamtübersicht (Master-Tabelle)

| Modul-Nr. | Modultitel | Priorität (1/2/3) | Stunden (UE) |
|---|---|---|---|
| 1 | Windows Server 2025 Grundlagen und Editionen | 1 | 9 |
| 2 | Installation, Upgrade und Lifecycle | 1 | 9 |
| 3 | Serververwaltung und Administration | 1 | 9 |
| 4 | Active Directory Domain Services und Identität | 1 | 9 |
| 5 | Security, Hardening und Compliance | 1 | 9 |
| 6 | Netzwerkdienste und Infrastruktur | 1 | 9 |
| 7 | Storage, Dateidienste und SMB | 1 | 9 |
| 8 | Hyper-V, Virtualisierung und Container | 1 | 9 |
| 9 | Failover Clustering und Hochverfügbarkeit | 1 | 9 |
| 10 | Azure Arc, Hybrid Cloud und Hotpatching | 2 | 9 |
| 11 | Monitoring, Troubleshooting und Betrieb | 1 | 9 |
| 12 | Migration, Kosten, Governance und BCDR | 3 | 9 |
| **Gesamt** | 12 Module | | **108** |

### 2. Quellen

Excel-Lehrplan „Lehrplan - Windows Server 2025.xlsx“; Microsoft Learn (Hardware requirements, Plan your Windows Server upgrade, Enable Hotpatch for Azure Arc-enabled servers, What's new in Windows Server 2025), abgerufen am 18.12.2026; Allgemeinwissen.

### 3. Labor-Setup & Rahmenbedingungen

Hyper-V-Labor mit Testversion von Windows Server 2025 (nicht ausgeführt); für die Rechenmodelle Linux mit Python 3.

## B. Detaillierter Modulaufbau

### Modul 1: Windows Server 2025 Grundlagen und Editionen
* **Priorität:** 1
* **Zeitaufwand:** 9 UE
* **Überprüfbare Lernziele:**
  * Nach Abschluss dieses Moduls kann der Lernende: editionen und Installationsoptionen unterscheiden.
  * Nach Abschluss dieses Moduls kann der Lernende: rollen und Features abfragen und installieren (Befehle kennen).
  * Nach Abschluss dieses Moduls kann der Lernende: die Kernlizenzierung berechnen.
  * Nach Abschluss dieses Moduls kann der Lernende: standard und Datacenter wirtschaftlich vergleichen.
* **Voraussetzungen:** Grundkenntnisse in Windows und Netzwerken; ein Hyper-V-Labor für die nicht ausgeführten Schritte.

#### Tabelle „Lerneinheiten laut Lehrplan“
| Einheit | Inhalt | Stunden (UE) |
| :--- | :--- | :--- |
| 1.1 | Einordnung Windows Server 2025 | 1 |
| 1.2 | LTSC-Modell | 1 |
| 1.3 | Editionen | 1.5 |
| 1.4 | Server Core | 1 |
| 1.5 | Desktop Experience | 1 |
| 1.6 | Rollen und Features | 1.5 |
| 1.7 | Workload-Szenarien | 1 |
| 1.8 | Lizenzierungsgrundlagen | 1 |

*Summe der Einheiten: 9 UE.*

#### Praxisaufgaben (Hands-on Lab)

1. **Edition und Installationsoption feststellen:** Frage Edition und Installationsoption ab.
2. **Rollen und Features abfragen:** Liste und installiere eine Rolle.
3. **Kernlizenzen berechnen:** Berechne die Zahl der Kernlizenzen eines Hosts.
4. **Standard oder Datacenter:** Finde die Schwelle, ab der Datacenter günstiger ist.
5. **Einsatzszenarien zuordnen:** Ordne Workloads der Installationsoption zu.

Die ausgearbeitete Übung mit Schritten steht in `01-windows-server-2025-grundlagen-und-editionen/01.1-windows-server-2025-grundlagen-und-editionen.md`.

#### Kontrollfragen
1. Was bedeutet LTSC?
2. Wie viele Kernlizenzen braucht ein Server mit einem 6-Kern-Prozessor?
3. Wann lohnt sich Datacenter statt Standard?
4. Wann ist Desktop Experience sinnvoll?

---

### Modul 2: Installation, Upgrade und Lifecycle
* **Priorität:** 1
* **Zeitaufwand:** 9 UE
* **Überprüfbare Lernziele:**
  * Nach Abschluss dieses Moduls kann der Lernende: hardwareanforderungen prüfen.
  * Nach Abschluss dieses Moduls kann der Lernende: zulässige In-place-Upgradepfade bestimmen.
  * Nach Abschluss dieses Moduls kann der Lernende: entscheiden, wann Migration statt Upgrade sinnvoll ist.
  * Nach Abschluss dieses Moduls kann der Lernende: aktivierung und Servicing einordnen.
* **Voraussetzungen:** Modul 01.

#### Tabelle „Lerneinheiten laut Lehrplan“
| Einheit | Inhalt | Stunden (UE) |
| :--- | :--- | :--- |
| 2.1 | Hardwareanforderungen | 1 |
| 2.2 | Neuinstallation | 1 |
| 2.3 | In-place-Upgrade | 1.5 |
| 2.4 | Migration statt Upgrade | 1 |
| 2.5 | Aktivierung | 1 |
| 2.6 | Treiber und Firmware | 1.5 |
| 2.7 | Servicing | 1 |
| 2.8 | Installationsreview | 1 |

*Summe der Einheiten: 9 UE.*

#### Praxisaufgaben (Hands-on Lab)

1. **Hardware prüfen:** Prüfe Serverdaten gegen die Mindestwerte.
2. **Neuinstallation:** Beschreibe den Installationsablauf (nicht ausgeführt).
3. **Upgradepfad:** Prüfe, ob ein Upgrade zulässig ist.
4. **Upgrade oder Migration:** Entscheide nach Rolle.
5. **Aktivierung und Servicing:** Prüfe Aktivierungsstatus (nicht ausgeführt) und Updatestand.

Die ausgearbeitete Übung mit Schritten steht in `02-installation-upgrade-und-lifecycle/02.1-installation-upgrade-und-lifecycle.md`.

#### Kontrollfragen
1. Welche Mindestwerte nennt Microsoft für RAM und Platte?
2. Von welchen Versionen kann man direkt auf 2025 aktualisieren?
3. Warum rät man bei Domänencontrollern zur Migration?
4. Warum braucht ein Upgrade eine Lizenz?

---

### Modul 3: Serververwaltung und Administration
* **Priorität:** 1
* **Zeitaufwand:** 9 UE
* **Überprüfbare Lernziele:**
  * Nach Abschluss dieses Moduls kann der Lernende: werkzeuge der Serververwaltung einordnen.
  * Nach Abschluss dieses Moduls kann der Lernende: remoteverwaltung per PowerShell und OpenSSH aufbauen (Befehle kennen).
  * Nach Abschluss dieses Moduls kann der Lernende: eine Serverliste auswerten.
  * Nach Abschluss dieses Moduls kann der Lernende: delegierte Administration planen.
* **Voraussetzungen:** Modul 01 und 02.

#### Tabelle „Lerneinheiten laut Lehrplan“
| Einheit | Inhalt | Stunden (UE) |
| :--- | :--- | :--- |
| 3.1 | Server-Manager | 1 |
| 3.2 | Windows Admin Center | 1 |
| 3.3 | PowerShell | 1.5 |
| 3.4 | Windows Terminal | 1 |
| 3.5 | OpenSSH | 1 |
| 3.6 | RSAT | 1.5 |
| 3.7 | Rolleninstallation | 1 |
| 3.8 | Delegierte Administration | 1 |

*Summe der Einheiten: 9 UE.*

#### Praxisaufgaben (Hands-on Lab)

1. **Server Manager und Admin Center:** Ordne Aufgaben dem Werkzeug zu.
2. **PowerShell-Remoting:** Verbinde dich mit einem Server (nicht ausgeführt).
3. **OpenSSH:** Aktiviere SSH für die Verwaltung (nicht ausgeführt).
4. **Serverliste auswerten:** Erzeuge einen Sammelbericht.
5. **Delegierte Administration:** Prüfe eine Rechtematrix.

Die ausgearbeitete Übung mit Schritten steht in `03-serververwaltung-und-administration/03.1-serververwaltung-und-administration.md`.

#### Kontrollfragen
1. Wann nutzt du Server-Manager, wann PowerShell?
2. Wozu dient RSAT?
3. Warum SSH-Schlüssel statt Kennwort?
4. Was ist Least Privilege bei der Delegierung?

---

### Modul 4: Active Directory Domain Services und Identität
* **Priorität:** 1
* **Zeitaufwand:** 9 UE
* **Überprüfbare Lernziele:**
  * Nach Abschluss dieses Moduls kann der Lernende: domänencontroller, FSMO-Rollen und Replikation erklären.
  * Nach Abschluss dieses Moduls kann der Lernende: domänenfunktionen prüfen (nicht ausgeführt).
  * Nach Abschluss dieses Moduls kann der Lernende: gruppenrichtlinien nach Verarbeitungsreihenfolge bewerten.
  * Nach Abschluss dieses Moduls kann der Lernende: lAPS und Hybrid Identity einordnen.
* **Voraussetzungen:** Module 01 bis 03.

#### Tabelle „Lerneinheiten laut Lehrplan“
| Einheit | Inhalt | Stunden (UE) |
| :--- | :--- | :--- |
| 4.1 | AD-DS-Rolle | 1 |
| 4.2 | Domänencontroller | 1 |
| 4.3 | AD-integriertes DNS | 1.5 |
| 4.4 | Sites und Subnetze | 1 |
| 4.5 | Replikation | 1 |
| 4.6 | FSMO-Rollen | 1.5 |
| 4.7 | Gruppenrichtlinien | 1 |
| 4.8 | LAPS und Hybrid Identity | 1 |

*Summe der Einheiten: 9 UE.*

#### Praxisaufgaben (Hands-on Lab)

1. **Gesamtstruktur anlegen:** Beschreibe den Aufbau einer Testgesamtstruktur (nicht ausgeführt).
2. **FSMO-Rollen prüfen:** Frage die Rollen ab und werte sie aus.
3. **Replikation:** Berechne die Replikationswege.
4. **Gruppenrichtlinien:** Bestimme die wirksame Einstellung.
5. **LAPS:** Prüfe das Alter lokaler Kennwörter.

Die ausgearbeitete Übung mit Schritten steht in `04-active-directory-domain-services-und-identitaet/04.1-active-directory-domain-services-und-identitaet.md`.

#### Kontrollfragen
1. Welche FSMO-Rollen gelten je Gesamtstruktur, welche je Domäne?
2. Wozu dienen Sites?
3. In welcher Reihenfolge werden GPO verarbeitet?
4. Wozu dient LAPS?

---

### Modul 5: Security, Hardening und Compliance
* **Priorität:** 1
* **Zeitaufwand:** 9 UE
* **Überprüfbare Lernziele:**
  * Nach Abschluss dieses Moduls kann der Lernende: härtungsmaßnahmen (Secured-core, Credential Guard, Firewall, SMB, Audit) einordnen.
  * Nach Abschluss dieses Moduls kann der Lernende: einstellungen gegen eine Baseline prüfen.
  * Nach Abschluss dieses Moduls kann der Lernende: sMB-Härtung bewerten.
  * Nach Abschluss dieses Moduls kann der Lernende: auditrichtlinien auf Lücken prüfen.
* **Voraussetzungen:** Module 01 bis 04.

#### Tabelle „Lerneinheiten laut Lehrplan“
| Einheit | Inhalt | Stunden (UE) |
| :--- | :--- | :--- |
| 5.1 | Secured-core | 1 |
| 5.2 | Credential Guard | 1 |
| 5.3 | Defender | 1.5 |
| 5.4 | Firewall | 1 |
| 5.5 | TLS und Zertifikate | 1 |
| 5.6 | SMB-Härtung | 1.5 |
| 5.7 | Security Baselines | 1 |
| 5.8 | Audit-Richtlinie | 1 |

*Summe der Einheiten: 9 UE.*

#### Praxisaufgaben (Hands-on Lab)

1. **VBS und Credential Guard prüfen:** Frage den Status ab (nicht ausgeführt).
2. **Firewall-Regeln:** Prüfe Regeln auf zu weite Freigaben.
3. **SMB-Härtung:** Bewerte SMB-Einstellungen.
4. **Baseline-Vergleich:** Vergleiche Ist- und Sollwerte.
5. **Audit-Richtlinie:** Finde fehlende Auditkategorien.

Die ausgearbeitete Übung mit Schritten steht in `05-security-hardening-und-compliance/05.1-security-hardening-und-compliance.md`.

#### Kontrollfragen
1. Was ändert sich bei Credential Guard in Windows Server 2025?
2. Warum prüft man Firewall-Regeln mit beliebiger Quelle?
3. Was bewirkt SMB-Signierung?
4. Wozu dient eine Baseline?

---

### Modul 6: Netzwerkdienste und Infrastruktur
* **Priorität:** 1
* **Zeitaufwand:** 9 UE
* **Überprüfbare Lernziele:**
  * Nach Abschluss dieses Moduls kann der Lernende: dNS-Zonen und DHCP-Bereiche planen.
  * Nach Abschluss dieses Moduls kann der Lernende: bereichsgrößen und Überschneidungen berechnen.
  * Nach Abschluss dieses Moduls kann der Lernende: nPS und VPN einordnen.
  * Nach Abschluss dieses Moduls kann der Lernende: netzwerkfehler systematisch eingrenzen.
* **Voraussetzungen:** Module 01 bis 05.

#### Tabelle „Lerneinheiten laut Lehrplan“
| Einheit | Inhalt | Stunden (UE) |
| :--- | :--- | :--- |
| 6.1 | DNS-Server | 1 |
| 6.2 | DHCP-Server | 1 |
| 6.3 | IPAM | 1.5 |
| 6.4 | NPS | 1 |
| 6.5 | Routing und Remotezugriff | 1 |
| 6.6 | VPN | 1.5 |
| 6.7 | SDN und Firewallregeln | 1 |
| 6.8 | Netzwerk-Fehlersuche | 1 |

*Summe der Einheiten: 9 UE.*

#### Praxisaufgaben (Hands-on Lab)

1. **DNS-Zone anlegen:** Lege eine Zone und Einträge an (nicht ausgeführt).
2. **DHCP-Bereich:** Berechne die nutzbaren Adressen.
3. **Überschneidungen:** Finde überlappende Bereiche.
4. **NPS und VPN:** Ordne Zugriffsrichtlinien zu.
5. **Netzwerkfehler eingrenzen:** Setze die Reihenfolge der Prüfungen um.

Die ausgearbeitete Übung mit Schritten steht in `06-netzwerkdienste-und-infrastruktur/06.1-netzwerkdienste-und-infrastruktur.md`.

#### Kontrollfragen
1. Wozu dient Scavenging?
2. Wie viele nutzbare Adressen hat ein /24-Netz?
3. Wofür steht RADIUS?
4. In welcher Reihenfolge prüfst du Netzwerkfehler?

---

### Modul 7: Storage, Dateidienste und SMB
* **Priorität:** 1
* **Zeitaufwand:** 9 UE
* **Überprüfbare Lernziele:**
  * Nach Abschluss dieses Moduls kann der Lernende: nTFS und ReFS einordnen.
  * Nach Abschluss dieses Moduls kann der Lernende: freigaben mit Berechtigungen planen.
  * Nach Abschluss dieses Moduls kann der Lernende: storage-Spaces-Kapazität berechnen.
  * Nach Abschluss dieses Moduls kann der Lernende: storage Replica und Quotas bewerten.
* **Voraussetzungen:** Module 01 bis 06.

#### Tabelle „Lerneinheiten laut Lehrplan“
| Einheit | Inhalt | Stunden (UE) |
| :--- | :--- | :--- |
| 7.1 | NTFS und ReFS | 1 |
| 7.2 | SMB-Freigaben | 1 |
| 7.3 | DFS Namespace | 1.5 |
| 7.4 | DFS-Replikation | 1 |
| 7.5 | Storage Spaces | 1 |
| 7.6 | Storage Replica | 1.5 |
| 7.7 | FSRM | 1 |
| 7.8 | Backup-Integration | 1 |

*Summe der Einheiten: 9 UE.*

#### Praxisaufgaben (Hands-on Lab)

1. **Freigabe anlegen:** Lege eine Freigabe mit Berechtigungen an (nicht ausgeführt).
2. **Wirksame Berechtigung:** Bestimme die wirksame Berechtigung.
3. **Storage-Spaces-Kapazität:** Berechne die nutzbare Kapazität.
4. **Storage Replica:** Rechne Datenmenge, Bandbreite und RPO.
5. **Quotas:** Werte Quotas aus.

Die ausgearbeitete Übung mit Schritten steht in `07-storage-dateidienste-und-smb/07.1-storage-dateidienste-und-smb.md`.

#### Kontrollfragen
1. Welche Berechtigung gilt bei Freigabe und NTFS?
2. Wie viel Kapazität bleibt bei Zweifach-Spiegelung?
3. Wozu dient Storage Replica?
4. Wann warnt FSRM?

---

### Modul 8: Hyper-V, Virtualisierung und Container
* **Priorität:** 1
* **Zeitaufwand:** 9 UE
* **Überprüfbare Lernziele:**
  * Nach Abschluss dieses Moduls kann der Lernende: hyper-V-Konzepte (Generationen, Switches, VHDX) einordnen.
  * Nach Abschluss dieses Moduls kann der Lernende: eine VM planen und anlegen (Befehle kennen).
  * Nach Abschluss dieses Moduls kann der Lernende: ressourcen und Überbuchung berechnen.
  * Nach Abschluss dieses Moduls kann der Lernende: live Migration und Container einordnen.
* **Voraussetzungen:** Module 01 bis 07.

#### Tabelle „Lerneinheiten laut Lehrplan“
| Einheit | Inhalt | Stunden (UE) |
| :--- | :--- | :--- |
| 8.1 | Hyper-V-Rolle | 1 |
| 8.2 | VM-Generationen | 1 |
| 8.3 | Virtuelle Switches | 1.5 |
| 8.4 | VHDX | 1 |
| 8.5 | Live Migration | 1 |
| 8.6 | Shielded VMs | 1.5 |
| 8.7 | Windows-Container | 1 |
| 8.8 | Leistung | 1 |

*Summe der Einheiten: 9 UE.*

#### Praxisaufgaben (Hands-on Lab)

1. **VM anlegen:** Lege eine Generation-2-VM an (nicht ausgeführt).
2. **Virtuelle Switches:** Plane die Netzwerke.
3. **Ressourcenplanung:** Berechne CPU- und RAM-Überbuchung.
4. **Live Migration:** Prüfe die Voraussetzungen.
5. **Container einordnen:** Ordne Workloads zu.

Die ausgearbeitete Übung mit Schritten steht in `08-hyper-v-virtualisierung-und-container/08.1-hyper-v-virtualisierung-und-container.md`.

#### Kontrollfragen
1. Was bietet Generation 2?
2. Wozu dient ein privater Switch?
3. Wie berechnest du die CPU-Überbuchung?
4. Wann ist ein Container besser als eine VM?

---

### Modul 9: Failover Clustering und Hochverfügbarkeit
* **Priorität:** 1
* **Zeitaufwand:** 9 UE
* **Überprüfbare Lernziele:**
  * Nach Abschluss dieses Moduls kann der Lernende: aufbau und Validierung eines Failover-Clusters beschreiben.
  * Nach Abschluss dieses Moduls kann der Lernende: quorum und Ausfalltoleranz berechnen.
  * Nach Abschluss dieses Moduls kann der Lernende: kapazität für Ausfälle (N+1) prüfen.
  * Nach Abschluss dieses Moduls kann der Lernende: rollierende Wartung planen.
* **Voraussetzungen:** Module 01 bis 08.

#### Tabelle „Lerneinheiten laut Lehrplan“
| Einheit | Inhalt | Stunden (UE) |
| :--- | :--- | :--- |
| 9.1 | Failover Clustering | 1 |
| 9.2 | Cluster Validation | 1 |
| 9.3 | Quorum | 1.5 |
| 9.4 | Cluster Shared Volumes | 1 |
| 9.5 | Cluster-Aware Updating | 1 |
| 9.6 | Rollen im Cluster | 1.5 |
| 9.7 | Storage Replica im Cluster | 1 |
| 9.8 | Failover-Tests | 1 |

*Summe der Einheiten: 9 UE.*

#### Praxisaufgaben (Hands-on Lab)

1. **Cluster validieren und erstellen:** Beschreibe den Ablauf (nicht ausgeführt).
2. **Quorum berechnen:** Bestimme die Ausfalltoleranz.
3. **Kapazität prüfen:** Prüfe N+1.
4. **Wartung planen:** Plane rollierendes Patchen.
5. **Failover-Test:** Werte einen Test gegen das Ziel aus.

Die ausgearbeitete Übung mit Schritten steht in `09-failover-clustering-und-hochverfuegbarkeit/09.1-failover-clustering-und-hochverfuegbarkeit.md`.

#### Kontrollfragen
1. Was passiert, wenn das Quorum verloren geht?
2. Warum braucht ein Zwei-Knoten-Cluster einen Zeugen?
3. Was bedeutet N+1?
4. Wie läuft CAU ab?

---

### Modul 10: Azure Arc, Hybrid Cloud und Hotpatching
* **Priorität:** 2
* **Zeitaufwand:** 9 UE
* **Überprüfbare Lernziele:**
  * Nach Abschluss dieses Moduls kann der Lernende: azure Arc und Hotpatching einordnen.
  * Nach Abschluss dieses Moduls kann der Lernende: die Hotpatch-Voraussetzungen prüfen.
  * Nach Abschluss dieses Moduls kann der Lernende: neustarts mit und ohne Hotpatch vergleichen.
  * Nach Abschluss dieses Moduls kann der Lernende: backup- und Wiederherstellungsziele einordnen.
* **Voraussetzungen:** Module 01 bis 09; für die echten Schritte ein Azure-Abonnement (hier nicht verwendet).

#### Tabelle „Lerneinheiten laut Lehrplan“
| Einheit | Inhalt | Stunden (UE) |
| :--- | :--- | :--- |
| 10.1 | Azure Arc | 1 |
| 10.2 | Hotpatching | 1 |
| 10.3 | Azure Site Recovery | 1.5 |
| 10.4 | Azure Backup | 1 |
| 10.5 | Azure Monitor | 1 |
| 10.6 | Hybrid-Governance | 1.5 |
| 10.7 | Richtlinien und Konformität | 1 |
| 10.8 | Konnektivität | 1 |

*Summe der Einheiten: 9 UE.*

#### Praxisaufgaben (Hands-on Lab)

1. **Server bei Azure Arc anmelden:** Beschreibe den Ablauf (nicht ausgeführt).
2. **Hotpatch-Voraussetzungen prüfen:** Prüfe Serverdaten gegen die Voraussetzungen.
3. **Neustarts vergleichen:** Zähle Neustarts pro Jahr.
4. **RTO und RPO:** Bewerte Backup- und Site-Recovery-Ziele.
5. **Hybrid-Governance:** Prüfe Konformität einer Serverliste.

Die ausgearbeitete Übung mit Schritten steht in `10-azure-arc-hybrid-cloud-und-hotpatching/10.1-azure-arc-hybrid-cloud-und-hotpatching.md`.

#### Kontrollfragen
1. Welche Voraussetzungen hat Hotpatch?
2. Wann ist trotz Hotpatch ein Neustart nötig?
3. Welche Edition braucht keine Arc-Anbindung für Hotpatch?
4. Was unterscheidet RPO und RTO?

---

### Modul 11: Monitoring, Troubleshooting und Betrieb
* **Priorität:** 1
* **Zeitaufwand:** 9 UE
* **Überprüfbare Lernziele:**
  * Nach Abschluss dieses Moduls kann der Lernende: ereignisprotokolle auswerten.
  * Nach Abschluss dieses Moduls kann der Lernende: leistungswerte gegen Schwellen prüfen.
  * Nach Abschluss dieses Moduls kann der Lernende: aD-Gesundheitsprüfungen auswerten.
  * Nach Abschluss dieses Moduls kann der Lernende: einen Runbook-Ablauf strukturieren.
* **Voraussetzungen:** Module 01 bis 10.

#### Tabelle „Lerneinheiten laut Lehrplan“
| Einheit | Inhalt | Stunden (UE) |
| :--- | :--- | :--- |
| 11.1 | Event Viewer | 1 |
| 11.2 | Performance Monitor | 1 |
| 11.3 | DTrace | 1.5 |
| 11.4 | Reliability Monitor | 1 |
| 11.5 | Update-Fehlersuche | 1 |
| 11.6 | AD-Health-Checks | 1.5 |
| 11.7 | Storage- und Netzwerkfehler | 1 |
| 11.8 | Runbooks | 1 |

*Summe der Einheiten: 9 UE.*

#### Praxisaufgaben (Hands-on Lab)

1. **Ereignisse auswerten:** Zähle Ereignis-IDs eines Exports.
2. **Leistungsschwellen:** Prüfe Messwerte gegen Schwellen.
3. **AD-Health-Checks:** Werte Diagnoseausgaben aus.
4. **Updatefehler:** Gehe einen Entscheidungsbaum durch.
5. **Runbook:** Ordne Schritte eines Runbooks.

Die ausgearbeitete Übung mit Schritten steht in `11-monitoring-troubleshooting-und-betrieb/11.1-monitoring-troubleshooting-und-betrieb.md`.

#### Kontrollfragen
1. Wofür stehen die IDs 4624 und 4625?
2. Wie erkennst du einen Fehler im AD?
3. Wie gehst du bei Updatefehlern vor?
4. Was gehört in ein Runbook?

---

### Modul 12: Migration, Kosten, Governance und BCDR
* **Priorität:** 3
* **Zeitaufwand:** 9 UE
* **Überprüfbare Lernziele:**
  * Nach Abschluss dieses Moduls kann der Lernende: eine Migrationsreihenfolge aus Abhängigkeiten ableiten.
  * Nach Abschluss dieses Moduls kann der Lernende: kosten und Rightsizing abschätzen.
  * Nach Abschluss dieses Moduls kann der Lernende: backup und Wiederherstellung testen.
  * Nach Abschluss dieses Moduls kann der Lernende: eine Betriebsroadmap formulieren.
* **Voraussetzungen:** Module 01 bis 11.

#### Tabelle „Lerneinheiten laut Lehrplan“
| Einheit | Inhalt | Stunden (UE) |
| :--- | :--- | :--- |
| 12.1 | Servermigration | 1 |
| 12.2 | Rollenmigration | 1 |
| 12.3 | Anwendungskompatibilität | 1.5 |
| 12.4 | FinOps | 1 |
| 12.5 | Asset-Inventar | 1 |
| 12.6 | Backup und Restore | 1.5 |
| 12.7 | Disaster Recovery | 1 |
| 12.8 | BCDR-Tests und Roadmap | 1 |

*Summe der Einheiten: 9 UE.*

#### Praxisaufgaben (Hands-on Lab)

1. **Abhängigkeiten ordnen:** Bestimme die Migrationsreihenfolge.
2. **Rollenmigration planen:** Plane Rollen und Rückfall (nicht ausgeführt).
3. **Kosten rechnen:** Vergleiche Alt und Neu.
4. **Sicherung und Wiederherstellung:** Sichere, lösche, stelle her.
5. **Roadmap:** Fasse Maßnahmen zusammen.

Die ausgearbeitete Übung mit Schritten steht in `12-migration-kosten-governance-und-bcdr/12.1-migration-kosten-governance-und-bcdr.md`.

#### Kontrollfragen
1. Warum beginnt Migration mit Abhängigkeiten?
2. Was macht `robocopy /MIR` riskant?
3. Wie belegst du Wiederherstellbarkeit?
4. Wozu dient eine Roadmap?

---
