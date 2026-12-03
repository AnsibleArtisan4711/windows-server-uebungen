# Übung Modul 02: Installation und Domain Controller Deployment

| | |
|---|---|
| **Geschätzte Zeit** | 5 bis 7 Stunden (Schätzung, nur Übung) |
| **Umgebung** | Labor `corp.contoso.com`, siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf, nicht erprobt.** Nur in einer isolierten Testumgebung mit erfundenen Daten ausführen, nie in einer produktiven Domäne.

## Lernziele

- Einen Server für die Heraufstufung vorbereiten und prüfen.
- Den ersten und einen zweiten Domain Controller installieren (GUI und PowerShell).
- Die Installation abnehmen.

## Voraussetzungen

Zwei frisch installierte Windows-Server-VMs in einem isolierten Netz (`DC01` 10.10.0.11, `DC02` 10.10.0.12). Wer `DC01` schon hat, liest Aufgabe 2 nur mit. Skript Modul 02.

## Hintergrund

Die Installation hat zwei Schritte: Rolle installieren (Dateien) und Server heraufstufen (Verzeichnis anlegen oder einer Domäne beitreten). Vorher müssen Name, feste IP-Adresse, DNS und Uhrzeit stimmen, weil sich Domain Controller über DNS finden und Kerberos von der Zeit abhängt.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **Promotion** | Heraufstufen zum Domain Controller |
| **DSRM** | Wiederherstellungsmodus mit eigenem Kennwort |
| **SYSVOL** | replizierte Freigabe für Richtlinien und Skripte |
| **RODC** | Domain Controller mit nur lesbarer Datenbank |

## Material

Zwei VMs, Windows-Server-Installationsmedium (Testversion), Notizblatt für Kennwörter außerhalb des Repositorys.

## Aufgabe

### Aufgabe 1: Server vorbereiten

Setze Name, feste Adresse und DNS-Server auf beiden VMs und prüfe die Werte.

### Aufgabe 2: Neuen Forest anlegen

Installiere auf `DC01` den Forest `corp.contoso.com` mit NetBIOS-Name `CORP`.

### Aufgabe 3: Zweiten Domain Controller hinzufügen

Stufe `DC02` als zusätzlichen DC mit DNS und globalem Katalog herauf.

### Aufgabe 4: Abnahme

Prüfe Dienste, Freigaben, DNS-Einträge und Replikation und halte das Ergebnis fest.

## Schritt für Schritt

*Erstellt am 03.12.2026, nicht ausgeführt. Mit „laut Microsoft Learn“ gekennzeichnete Wege wurden dort nachgelesen; alle übrigen Menünamen und Befehle sind nicht gegen eine Quelle geprüft.*

> [!WARNING]
> Vor jeder Aufgabe einen Prüfpunkt der VMs anlegen. Die Heraufstufung startet den Server neu.

### Aufgabe 1: Server vorbereiten

**Oberfläche:**

1. *Server-Manager* → *Lokaler Server* → Computername anklicken → *Ändern*, Name `DC01`, neu starten.
2. `ncpa.cpl` → Adapter → *Eigenschaften* → *Internetprotokoll, Version 4*: Adresse `10.10.0.11`, Maske `255.255.255.0`, DNS `10.10.0.11`.
3. Für `DC02` Adresse `10.10.0.12`, DNS **`10.10.0.11`**.

**PowerShell:**

```powershell
Get-NetAdapter
New-NetIPAddress -InterfaceAlias 'Ethernet' -IPAddress 10.10.0.11 -PrefixLength 24
Set-DnsClientServerAddress -InterfaceAlias 'Ethernet' -ServerAddresses 10.10.0.11
Rename-Computer -NewName 'DC01' -Restart
```

Den Adapternamen aus `Get-NetAdapter` übernehmen.

*Kontrolle:* `hostname`, `Get-NetIPConfiguration`.

### Aufgabe 2: Neuen Forest anlegen

**Oberfläche (laut Microsoft Learn):**

1. *Server-Manager* → *Verwalten* → *Rollen und Features hinzufügen*, Rolle *Active Directory-Domänendienste* installieren.
2. Auf der Ergebnisseite *Server zu einem Domänencontroller heraufstufen*.
3. *Neue Gesamtstruktur hinzufügen*, Stammdomäne `corp.contoso.com`.
4. DNS-Server ausgewählt lassen, DSRM-Kennwort eingeben.
5. NetBIOS-Name `CORP` bestätigen, Pfade belassen.
6. Auf *Optionen prüfen* mit *Skript anzeigen* das PowerShell-Äquivalent ansehen.
7. Voraussetzungsprüfung lesen, dann *Installieren*.

**PowerShell:**

```powershell
Install-WindowsFeature AD-Domain-Services -IncludeManagementTools
$dsrm = Read-Host -AsSecureString -Prompt 'DSRM-Kennwort'
Test-ADDSForestInstallation -DomainName 'corp.contoso.com' -DomainNetbiosName 'CORP' -InstallDns -SafeModeAdministratorPassword $dsrm
Install-ADDSForest -DomainName 'corp.contoso.com' -DomainNetbiosName 'CORP' -InstallDns -SafeModeAdministratorPassword $dsrm
```

Die letzte Zeile nur nach fehlerfreier Prüfung. Warnungen zur DNS-Delegierung sind im abgeschotteten Labor zu erwarten.

### Aufgabe 3: Zweiten Domain Controller hinzufügen

**Oberfläche:** Rolle wie oben installieren, dann *Domänencontroller zu einer vorhandenen Domäne hinzufügen*, Domäne `corp.contoso.com`, Anmeldedaten `CORP\Administrator`, DNS und GC ausgewählt, Site wählen, DSRM-Kennwort, installieren.

**PowerShell (auf DC02):**

```powershell
Resolve-DnsName corp.contoso.com
Install-WindowsFeature AD-Domain-Services -IncludeManagementTools
$cred = Get-Credential 'CORP\Administrator'
$dsrm = Read-Host -AsSecureString -Prompt 'DSRM-Kennwort'
Test-ADDSDomainControllerInstallation -DomainName 'corp.contoso.com' -Credential $cred -InstallDns -SafeModeAdministratorPassword $dsrm
Install-ADDSDomainController -DomainName 'corp.contoso.com' -Credential $cred -InstallDns -SafeModeAdministratorPassword $dsrm
```

Danach auf beiden DCs den jeweils anderen als ersten und sich selbst als zweiten DNS-Server eintragen.

### Aufgabe 4: Abnahme

```powershell
Get-Service NTDS, DNS, Netlogon, KDC, W32Time
Get-SmbShare SYSVOL, NETLOGON
Resolve-DnsName -Type SRV _ldap._tcp.dc._msdcs.corp.contoso.com
repadmin /replsummary
dcdiag /q
```

**Oberfläche:** `dnsmgmt.msc` (Zonen `corp.contoso.com` und `_msdcs`), `dsa.msc` (Container *Domain Controllers*).

*Kontrolle:* Zwei SRV-Antworten, keine Replikationsfehler. `dcdiag /q` zeigt nur Fehler; kurz nach der Installation können alte Ereignisse gemeldet werden, Meldungen lesen statt ignorieren.

*Rückweg:* Prüfpunkt zurücksetzen (bei zwei DCs beide gemeinsam) oder `Uninstall-ADDSDomainController` auf `DC02`.

## Hinweise

- Eine kopierte VM eines DCs ist kein zweiter Domain Controller.

## Kontrollfragen

1. Worauf zeigt der DNS-Eintrag von `DC02` vor der Heraufstufung?
2. Wofür brauchst du das DSRM-Kennwort?
3. Was prüft `Test-ADDSForestInstallation`?

## Musterlösung

<details>
<summary>Erst nach dem Versuch öffnen</summary>

1. Auf `DC01`, sonst wird die Domäne nicht gefunden.
2. Zum Anmelden im Wiederherstellungsmodus, wenn das Verzeichnis nicht läuft.
3. Die Voraussetzungen der Installation, ohne sie durchzuführen.

</details>

## Erweiterungen

- Bereite ein RODC-Konto vor (Skript 2.6), ohne den Server anzuschließen, und lösche es wieder.
- Wiederhole die Installation auf Server Core mit Fernverwaltung.

## Quellen

- Skript zu diesem Modul: [skript.md](skript.md), Quellen siehe [Quellenverzeichnis](../docs/skript-quellenverzeichnis.md).
- <https://learn.microsoft.com/windows-server/identity/ad-ds/deploy/install-active-directory-domain-services--level-100-> (Suchausschnitte, gelesen am 03.12.2026)
