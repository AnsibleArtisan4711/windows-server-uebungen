# Labor einrichten

*Erstellt am 03.12.2026, nicht ausgeführt.*

## Rechner

| Name | Rolle | Adresse |
|---|---|---|
| `DC01` | erster Domain Controller, DNS | 10.10.0.11/24 |
| `DC02` | zweiter Domain Controller, DNS | 10.10.0.12/24 |
| `SRV01` | Mitgliedsserver (ab Modul 04) | frei, z. B. 10.10.0.21/24 |
| `PC01` | Client (ab Modul 03) | frei, z. B. 10.10.0.101/24 |

Domäne `corp.contoso.com`, NetBIOS `CORP`. Alle Namen sind erfunden.

## Vorgehen

1. Virtuellen Switch ohne Verbindung ins Firmennetz oder Internet anlegen (z. B. Hyper-V: *Manager für virtuelle Switches* → *Intern* oder *Privat*).
2. VMs mit Windows-Server-Testversion bzw. Windows-Client (Edition mit Domänenbeitritt) installieren.
3. `DC01` und `DC02` nach [Modul 02](modul-02-ad-ds-installation-deployment/uebung.md) einrichten.
4. `SRV01` und `PC01`: DNS auf 10.10.0.11 und 10.10.0.12, dann Domänenbeitritt:

```powershell
Add-Computer -DomainName 'corp.contoso.com' -Credential (Get-Credential 'CORP\Administrator') -Restart
```

5. Auf dem Verwaltungsrechner die Verwaltungswerkzeuge (RSAT) installieren; auf Servern z. B.:

```powershell
Install-WindowsFeature RSAT-AD-Tools, GPMC, RSAT-DNS-Server
```

## Testdaten

Übungsobjekte liegen unter `OU=Uebung` (Modul 10: `OU=Restore`) und beginnen meist mit `ue.` oder `UE-`. Kennwörter werden beim Ausführen abgefragt und stehen in keiner Datei.

## Aufräumen

Prüfpunkte vor jedem Modul; bei mehreren DCs immer alle DCs gemeinsam zurücksetzen. Die Aktivierung des AD-Papierkorbs und Schemaerweiterungen lassen sich nur durch Zurücksetzen der Umgebung rückgängig machen.
