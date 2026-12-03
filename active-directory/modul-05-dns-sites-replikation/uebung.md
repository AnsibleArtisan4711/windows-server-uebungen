# Übung Modul 05: DNS, Sites, Subnetze und Replikation

| | |
|---|---|
| **Geschätzte Zeit** | 5 bis 7 Stunden (Schätzung, nur Übung) |
| **Umgebung** | Labor `corp.contoso.com`, siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf, nicht erprobt.** Nur in einer isolierten Testumgebung mit erfundenen Daten ausführen, nie in einer produktiven Domäne.

## Lernziele

- AD-integrierte Zonen anlegen und SRV-Einträge prüfen.
- Sites, Subnetze und Site Links einrichten.
- Replikation prüfen und einen eingebauten Fehler finden.

## Voraussetzungen

`DC01` und `DC02`. Skript Modul 05.

## Hintergrund

Domain Controller werden über SRV-Einträge im DNS gefunden. Sites und Subnetze sagen dem Verzeichnis, was nah beieinander liegt: Innerhalb einer Site wird rasch nach Änderungen repliziert, zwischen Sites nach Zeitplan und Kosten der Site Links. Der KCC baut daraus die Verbindungen.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **SRV-Eintrag** | Dienst, Port und Zielserver |
| **Site Link** | Verbindung zwischen Sites mit Kosten und Intervall |
| **KCC** | berechnet die Replikationstopologie |

## Material

Laborwerte: Site `Wien` 10.10.0.0/24, Site `Salzburg` 10.20.0.0/24.

## Aufgabe

### Aufgabe 1: Zonen

Lege die Zone `lab.contoso.com` und eine Reverse-Zone für 10.20.0.0/24 an, mit einem A- und PTR-Eintrag.

### Aufgabe 2: SRV-Einträge

Finde, welche DCs ein Client erfragen kann und welchen er gerade nutzt.

### Aufgabe 3: Sites und Site Link

Richte beide Sites ein und ordne `DC02` Salzburg zu.

### Aufgabe 4: Replikationsfehler suchen

Sperre im Labor die eingehende Replikation von `DC02`, erkenne den Fehler und hebe ihn auf.

## Schritt für Schritt

*Erstellt am 03.12.2026, nicht ausgeführt. Mit „laut Microsoft Learn“ gekennzeichnete Wege wurden dort nachgelesen; alle übrigen Menünamen und Befehle sind nicht gegen eine Quelle geprüft.*

> [!WARNING]
> Prüfpunkte beider DCs anlegen. Aufgabe 4 niemals außerhalb des Labors.

### Aufgabe 1: Zonen

**Oberfläche:**

1. `dnsmgmt.msc` → *Forward-Lookupzonen* → *Neue Zone*: primär, *Zone in Active Directory speichern*, Replikation an alle DNS-Server der Domäne, Name `lab.contoso.com`, nur sichere dynamische Updates.
2. Ebenso unter *Reverse-Lookupzonen* mit Netz-ID `10.20.0`.
3. In der Zone *Neuer Host (A)*: Name `test`, IP `10.20.0.50`, Haken beim PTR-Eintrag.

**PowerShell:**

```powershell
Add-DnsServerPrimaryZone -Name 'lab.contoso.com' -ReplicationScope Domain -DynamicUpdate Secure
Add-DnsServerPrimaryZone -NetworkId '10.20.0.0/24' -ReplicationScope Domain -DynamicUpdate Secure
Add-DnsServerResourceRecordA -ZoneName 'lab.contoso.com' -Name 'test' -IPv4Address 10.20.0.50 -CreatePtr
Resolve-DnsName test.lab.contoso.com
Resolve-DnsName 10.20.0.50
```

*Kontrolle:* beide Richtungen lösen auf, auch gegen `-Server DC02`.

### Aufgabe 2: SRV-Einträge

```powershell
Resolve-DnsName -Type SRV _ldap._tcp.dc._msdcs.corp.contoso.com
Resolve-DnsName -Type SRV _kerberos._tcp.corp.contoso.com
nltest /dsgetdc:corp.contoso.com
nltest /dsgetsite
```

**Oberfläche:** `dnsmgmt.msc` → `_msdcs.corp.contoso.com` → `dc` → `_tcp`. Einträge nicht von Hand ändern; sie registriert der Dienst *Netlogon*.

### Aufgabe 3: Sites und Site Link

**Oberfläche:**

1. `dssite.msc` → `Default-First-Site-Name` in `Wien` umbenennen.
2. Rechtsklick *Sites* → *Neuer Standort* `Salzburg`, Site Link `DEFAULTIPSITELINK` wählen.
3. *Subnets* → *Neues Subnetz* für beide Netze.
4. `DC02` unter `Wien\Servers` → *Verschieben* → `Salzburg`.
5. *Inter-Site Transports* → *IP* → neuer Site Link `Wien-Salzburg`, Eigenschaften: Kosten 100, Intervall 15.

**PowerShell:**

```powershell
Get-ADReplicationSite -Identity 'Default-First-Site-Name' | Rename-ADObject -NewName 'Wien'
New-ADReplicationSite -Name 'Salzburg'
New-ADReplicationSubnet -Name '10.10.0.0/24' -Site 'Wien'
New-ADReplicationSubnet -Name '10.20.0.0/24' -Site 'Salzburg'
New-ADReplicationSiteLink -Name 'Wien-Salzburg' -SitesIncluded Wien,Salzburg -Cost 100 -ReplicationFrequencyInMinutes 15
Move-ADDirectoryServer -Identity 'DC02' -Site 'Salzburg'
```

`DC02` behält im Labor seine Adresse 10.10.0.12; die Zuordnung dient der Übung und entspricht dann nicht dem Subnetz. Sites mit `Get-ADDomainController -Filter * | Select-Object Name, Site` kontrollieren.

### Aufgabe 4: Replikationsfehler suchen

1. Ausgangszustand: `repadmin /replsummary`.
2. Fehler einbauen:

```powershell
repadmin /options DC02 +DISABLE_INBOUND_REPL
```

3. Auf `DC01` ein Testobjekt anlegen und replizieren lassen:

```powershell
New-ADGroup -Name 'ue-repltest' -GroupScope Global
repadmin /syncall /AdeP
repadmin /showrepl DC02
Get-ADGroup ue-repltest -Server DC02
Get-WinEvent -FilterHashtable @{LogName='Directory Service'; Level=2,3} -MaxEvents 20 -ComputerName DC02
```

4. Meldung lesen, Ursache notieren, beheben:

```powershell
repadmin /options DC02 -DISABLE_INBOUND_REPL
repadmin /syncall /AdeP
Get-ADGroup ue-repltest -Server DC02
```

**Oberfläche:** In `dssite.msc` unter `NTDS Settings` Rechtsklick auf eine Verbindung → *Jetzt replizieren* zeigt die Fehlermeldung.

*Aufräumen:* `Remove-ADGroup ue-repltest`, Testzonen mit `Remove-DnsServerZone -Name <Zone> -Force`, `DC02` auf Wunsch zurück nach `Wien`.

## Hinweise

- Erst Namensauflösung und Erreichbarkeit prüfen, dann Replikation.

## Kontrollfragen

1. Warum zeigt ein DC nie auf einen öffentlichen DNS-Server?
2. Was bewirken Kosten eines Site Links?
3. Was ist die Gefahr eines lange getrennten DCs?

## Musterlösung

<details>
<summary>Erst nach dem Versuch öffnen</summary>

1. Die internen SRV-Einträge sind dort nicht bekannt.
2. Bei mehreren Wegen wird der mit der kleinsten Summe gewählt.
3. Nach Ablauf der Tombstone-Lebensdauer drohen veraltete Objekte (Lingering Objects).

</details>

## Erweiterungen

- Aktiviere Aging und Scavenging für die Testzone und erkläre die beiden Intervalle.

## Quellen

- Skript zu diesem Modul: [skript.md](skript.md), Quellen siehe [Quellenverzeichnis](../docs/skript-quellenverzeichnis.md).
