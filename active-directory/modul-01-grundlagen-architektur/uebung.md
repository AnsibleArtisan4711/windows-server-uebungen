# Übung Modul 01: Grundlagen und Architektur

| | |
|---|---|
| **Geschätzte Zeit** | 3 bis 4 Stunden (Schätzung, nur Übung) |
| **Umgebung** | Labor `corp.contoso.com`, siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf, nicht erprobt.** Nur in einer isolierten Testumgebung mit erfundenen Daten ausführen, nie in einer produktiven Domäne.

## Lernziele

- Forest, Domain, OU, Site und Domain Controller unterscheiden und in der eigenen Umgebung finden.
- Objekte über Namen (DN), GUID und SID ansprechen.
- Eine erste OU-Struktur mit Testobjekten anlegen und wieder entfernen.

## Voraussetzungen

Laborumgebung mit mindestens `DC01` (siehe `werkzeuge-einrichten.md`), Anmeldung als Domänenadministrator. Skript Modul 01.

## Hintergrund

Active Directory Domain Services speichert Konten, Gruppen, Computer und Richtlinien in einem verteilten Verzeichnis. Die logische Struktur (Forest, Domain, OU) ist unabhängig von der physischen (Sites, Subnetze, Domain Controller).

| Ebene | Wofür | Grenze für |
|---|---|---|
| Forest | gemeinsames Schema und gemeinsame Konfiguration | Sicherheit |
| Domain | Konten, Replikationseinheit, Domänenrichtlinien | Verwaltung, nicht Sicherheit |
| OU | Ordnung, Delegation, Verknüpfung von GPOs | keine |
| Site | gut verbundene Netze | Replikation und DC-Auswahl |

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **DN** | eindeutiger Pfad eines Objekts, ändert sich beim Verschieben |
| **GUID** | unveränderliche Kennung des Objekts |
| **SID** | Kennung eines Sicherheitsprinzipals, steht in Berechtigungen |
| **Schema** | Definition aller Objektklassen und Attribute |

## Material

`DC01`, PowerShell mit Modul `ActiveDirectory`, Konsolen `dsa.msc`, `domain.msc`, `dssite.msc`.

## Aufgabe

### Aufgabe 1: Umgebung erkunden

Ermittle Forest-Name, Domänenname, Funktionsebenen, alle Domain Controller mit Site und die Standard-Kennwortrichtlinie. Halte das Ergebnis als Steckbrief fest.

### Aufgabe 2: Struktur und Testobjekte

Lege `OU=Uebung` mit den Unter-OUs `Benutzer`, `Gruppen` und `Computer` an und darin den Benutzer `ue.anna`.

### Aufgabe 3: Bezeichner beobachten

Notiere DN, GUID und SID von `ue.anna`, verschiebe das Konto nach `Uebung` und vergleiche.

### Aufgabe 4: Schutz und Löschen

Versuche, eine geschützte OU zu löschen, und räume danach kontrolliert auf (erst am Ende des Moduls).

## Schritt für Schritt

*Erstellt am 03.12.2026, nicht ausgeführt. Mit „laut Microsoft Learn“ gekennzeichnete Wege wurden dort nachgelesen; alle übrigen Menünamen und Befehle sind nicht gegen eine Quelle geprüft.*

### Aufgabe 1: Umgebung erkunden

**Oberfläche:**

1. `Win`+`R`, `domain.msc`: Domänenbaum ansehen; Rechtsklick auf die Domäne, *Eigenschaften*, Funktionsebenen ablesen.
2. `dssite.msc`: *Sites* aufklappen, unter jeder Site *Servers* öffnen.
3. Fenster ohne Änderung schließen.

**PowerShell (nur lesend):**

```powershell
Get-ADForest | Select-Object Name, ForestMode, RootDomain, SchemaMaster, GlobalCatalogs
Get-ADDomain | Select-Object DNSRoot, NetBIOSName, DomainMode, PDCEmulator
Get-ADDomainController -Filter * | Select-Object HostName, Site, IPv4Address, IsGlobalCatalog
Get-ADDefaultDomainPasswordPolicy
```

*Kontrolle:* Domäne `corp.contoso.com`, `DC01` erscheint mit Site.

### Aufgabe 2: Struktur und Testobjekte

**Oberfläche:**

1. `dsa.msc` öffnen, Menü *Ansicht* → *Erweiterte Features* aktivieren.
2. Rechtsklick auf die Domäne → *Neu* → *Organisationseinheit*, Name `Uebung`, Haken *Container vor zufälligem Löschen schützen* gesetzt lassen.
3. Darunter ebenso die drei Unter-OUs.
4. Rechtsklick auf `Benutzer` → *Neu* → *Benutzer*: Anmeldename `ue.anna`, Kennwort eingeben, *Benutzer muss Kennwort bei der nächsten Anmeldung ändern* gesetzt lassen.

**PowerShell (Alternative, nicht zusätzlich ausführen):**

```powershell
$basis = (Get-ADDomain).DistinguishedName
New-ADOrganizationalUnit -Name 'Uebung' -Path $basis
foreach ($n in 'Benutzer','Gruppen','Computer') {
  New-ADOrganizationalUnit -Name $n -Path "OU=Uebung,$basis"
}
$kw = Read-Host -AsSecureString -Prompt 'Startkennwort'
New-ADUser -Name 'ue.anna' -SamAccountName 'ue.anna' -Path "OU=Benutzer,OU=Uebung,$basis" -AccountPassword $kw -Enabled $true -ChangePasswordAtLogon $true
```

*Kontrolle:* `Get-ADOrganizationalUnit -Filter * -SearchBase "OU=Uebung,$basis"` zeigt vier OUs.

### Aufgabe 3: Bezeichner beobachten

```powershell
$u = Get-ADUser ue.anna
$u | Select-Object DistinguishedName, ObjectGUID, SID
Move-ADObject -Identity $u.ObjectGUID -TargetPath "OU=Uebung,$basis"
Get-ADUser ue.anna | Select-Object DistinguishedName, ObjectGUID, SID
```

**Oberfläche:** Konto in `dsa.msc` per Rechtsklick → *Verschieben*; die Werte stehen im Register *Attribut-Editor*.

*Kontrolle:* DN verändert, GUID und SID gleich.

### Aufgabe 4: Schutz und Löschen

> [!WARNING]
> Nur die Übungs-OU. Vor dem Löschen den angezeigten DN lesen.

1. In `dsa.msc` `Uebung` löschen versuchen: Der Versuch wird abgewiesen.
2. Aufräumen am Modulende:

```powershell
$ou = "OU=Uebung,$basis"
Get-ADOrganizationalUnit -Filter * -SearchBase $ou |
  Set-ADOrganizationalUnit -ProtectedFromAccidentalDeletion $false
Remove-ADOrganizationalUnit -Identity $ou -Recursive -WhatIf
```

3. Ausgabe prüfen, dann dieselbe Zeile ohne `-WhatIf` ausführen.

Die Module 03 bis 09 legen die Übungs-OU bei Bedarf neu an.

## Hinweise

- `Get-ADUser` liefert ohne `-Properties` nur eine kleine Auswahl von Attributen.

## Kontrollfragen

1. Warum ist die Domäne keine Sicherheitsgrenze?
2. Welcher Bezeichner bleibt beim Verschieben gleich?
3. Wozu dienen Sites?

## Musterlösung

<details>
<summary>Erst nach dem Versuch öffnen</summary>

1. Administratoren einer Domäne des Forests können sich mit Mitteln, die forestweit wirken, Zugriff auf andere Domänen verschaffen; getrennt wird erst durch einen eigenen Forest.
2. GUID und SID (die SID ändert sich beim Wechsel in eine andere Domäne).
3. Sie steuern, welchen DC ein Client bevorzugt und wie repliziert wird.

</details>

## Erweiterungen

- Lege per PowerShell die Site `Linz` mit Subnetz an (Skript 1.8) und entferne sie wieder.

## Quellen

- Skript zu diesem Modul: [skript.md](skript.md), Quellen siehe [Quellenverzeichnis](../docs/skript-quellenverzeichnis.md).
