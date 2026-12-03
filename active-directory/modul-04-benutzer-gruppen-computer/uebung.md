# Übung Modul 04: Benutzer, Gruppen, Computer und Objektverwaltung

| | |
|---|---|
| **Geschätzte Zeit** | 5 bis 7 Stunden (Schätzung, nur Übung) |
| **Umgebung** | Labor `corp.contoso.com`, siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf, nicht erprobt.** Nur in einer isolierten Testumgebung mit erfundenen Daten ausführen, nie in einer produktiven Domäne.

## Lernziele

- Benutzer einzeln und aus CSV anlegen.
- Berechtigungen nach AGDLP aufbauen.
- Ein gruppenverwaltetes Dienstkonto einrichten und ein Offboarding durchführen.

## Voraussetzungen

`DC01`, `SRV01` als Mitgliedsserver. Skript Modul 04.

## Hintergrund

Bei AGDLP kommen Konten (A) in globale Gruppen (G), diese in domänenlokale Gruppen (DL), und nur die erhalten Berechtigungen (P). So ändert sich beim Personalwechsel nur die Mitgliedschaft. Ein gMSA ist ein Dienstkonto, dessen Kennwort das Verzeichnis selbst wechselt.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **Sicherheitsgruppe** | kann Berechtigungen erhalten |
| **Verteilergruppe** | nur für E-Mail |
| **gMSA** | gruppenverwaltetes Dienstkonto |
| **Offboarding** | geordnetes Stilllegen eines Kontos |

## Material

Erfundene Personen; CSV mit den Spalten `Vorname;Nachname;Abteilung`.

## Aufgabe

### Aufgabe 1: Benutzer aus CSV

Lege fünf Konten aus einer CSV an, zuerst als Probelauf.

### Aufgabe 2: AGDLP

Gib der Gruppe Einkauf Änderungsrechte auf eine Testfreigabe auf `SRV01`.

### Aufgabe 3: gMSA

Lege `gmsa-ueb` an und installiere es auf `SRV01`.

### Aufgabe 4: Offboarding

Stelle eines der Konten geordnet still.

## Schritt für Schritt

*Erstellt am 03.12.2026, nicht ausgeführt. Mit „laut Microsoft Learn“ gekennzeichnete Wege wurden dort nachgelesen; alle übrigen Menünamen und Befehle sind nicht gegen eine Quelle geprüft.*

Falls `OU=Uebung` fehlt, die Struktur aus Modul 03, Aufgabe 2 (erster Block) anlegen.

### Aufgabe 1: Benutzer aus CSV

```powershell
$basis = (Get-ADDomain).DistinguishedName
$u = "OU=Uebung,$basis"
@"
Vorname;Nachname;Abteilung
Berta;Beispiel;Einkauf
Carl;Muster;Einkauf
Dora;Probe;Vertrieb
Emil;Test;Technik
Frida;Demo;Vertrieb
"@ | Set-Content "$env:TEMP\ue.csv" -Encoding UTF8
$kw = Read-Host -AsSecureString -Prompt 'Startkennwort'
Import-Csv "$env:TEMP\ue.csv" -Delimiter ';' | ForEach-Object {
  $sam = "ue.$($_.Nachname.ToLower())"
  New-ADUser -Name "$($_.Vorname) $($_.Nachname)" -GivenName $_.Vorname -Surname $_.Nachname -SamAccountName $sam -UserPrincipalName "$sam@corp.contoso.com" -Department $_.Abteilung -Path "OU=Benutzer,$u" -AccountPassword $kw -Enabled $true -ChangePasswordAtLogon $true -WhatIf
}
```

Ausgabe prüfen, dann `-WhatIf` entfernen und erneut ausführen.

**Oberfläche:** Einzeln in `dsa.msc` per *Neu* → *Benutzer*; einen CSV-Import hat die Konsole nicht.

*Kontrolle:* `Get-ADUser -Filter * -SearchBase "OU=Benutzer,$u" -Properties Department | Format-Table Name, Department`.

### Aufgabe 2: AGDLP

```powershell
New-ADGroup -Name 'GG-Einkauf' -GroupScope Global -Path "OU=Gruppen,$u"
New-ADGroup -Name 'DL-FS-Einkauf-AE' -GroupScope DomainLocal -Path "OU=Gruppen,$u"
Add-ADGroupMember 'GG-Einkauf' -Members ue.beispiel, ue.muster
Add-ADGroupMember 'DL-FS-Einkauf-AE' -Members 'GG-Einkauf'
```

Auf `SRV01`:

```powershell
New-Item -ItemType Directory C:\Uebung\Einkauf
New-SmbShare -Name 'Einkauf' -Path C:\Uebung\Einkauf -FullAccess 'CORP\Domain Admins' -ChangeAccess 'CORP\DL-FS-Einkauf-AE'
icacls C:\Uebung\Einkauf /grant "CORP\DL-FS-Einkauf-AE:(OI)(CI)M"
```

Auf deutschsprachigen Systemen heißt die Gruppe `Domänen-Admins`.

**Oberfläche:** Ordner → *Eigenschaften* → *Freigabe* → *Erweiterte Freigabe*, danach Register *Sicherheit*.

*Kontrolle:* Als `ue.beispiel` an `PC01` `\\SRV01\Einkauf` öffnen und eine Datei anlegen; `ue.probe` wird abgewiesen. Vorher neu anmelden, damit die Gruppen im Token stehen.

### Aufgabe 3: gMSA

```powershell
Get-KdsRootKey
Add-KdsRootKey -EffectiveTime ((Get-Date).AddHours(-10))
New-ADGroup -Name 'GG-gMSA-Hosts' -GroupScope Global -Path "OU=Gruppen,$u"
Add-ADGroupMember 'GG-gMSA-Hosts' -Members (Get-ADComputer SRV01)
New-ADServiceAccount -Name 'gmsa-ueb' -DNSHostName 'gmsa-ueb.corp.contoso.com' -PrincipalsAllowedToRetrieveManagedPassword 'GG-gMSA-Hosts'
```

Die zweite Zeile nur, wenn die erste nichts liefert, und das Zurückdatieren nur im Labor. Danach `SRV01` neu starten und dort:

```powershell
Install-WindowsFeature RSAT-AD-PowerShell
Install-ADServiceAccount gmsa-ueb
Test-ADServiceAccount gmsa-ueb
```

*Kontrolle:* `True`. Für gMSA gibt es in den Standardkonsolen keinen Assistenten.

### Aufgabe 4: Offboarding

```powershell
$k = Get-ADUser ue.demo -Properties MemberOf
$k.MemberOf | Set-Content "$env:TEMP\ue.demo.gruppen.txt"
Disable-ADAccount $k
$k.MemberOf | ForEach-Object { Remove-ADGroupMember -Identity $_ -Members $k -Confirm:$false }
New-ADOrganizationalUnit -Name 'Deaktiviert' -Path $u
Set-ADUser $k -Description "Deaktiviert $(Get-Date -Format yyyy-MM-dd)"
Move-ADObject -Identity $k.ObjectGUID -TargetPath "OU=Deaktiviert,$u"
```

**Oberfläche:** Rechtsklick → *Konto deaktivieren*, Register *Mitglied von* bereinigen, *Verschieben*.

*Aufräumen:* Freigabe (`Remove-SmbShare Einkauf`), Ordner, `Remove-ADServiceAccount gmsa-ueb`, Übungs-OU wie in Modul 01.

## Hinweise

- Kennwörter gehören nicht in die CSV.

## Kontrollfragen

1. Warum erhalten Personen keine Berechtigungen direkt?
2. Was passiert mit Rechten, wenn eine Sicherheitsgruppe in eine Verteilergruppe umgewandelt wird?
3. Welchen Vorteil hat ein gMSA?

## Musterlösung

<details>
<summary>Erst nach dem Versuch öffnen</summary>

1. Änderungen bleiben sonst in vielen Berechtigungslisten verstreut und sind nicht prüfbar.
2. Die Gruppe wirkt nicht mehr in Zugriffstoken; Berechtigungen greifen nicht mehr.
3. Kennwort automatisch, nicht bekannt, nicht von Menschen zu pflegen.

</details>

## Erweiterungen

- Schreibe einen Bericht über Konten ohne Anmeldung seit 90 Tagen (nur lesen).

## Quellen

- Skript zu diesem Modul: [skript.md](skript.md), Quellen siehe [Quellenverzeichnis](../docs/skript-quellenverzeichnis.md).
