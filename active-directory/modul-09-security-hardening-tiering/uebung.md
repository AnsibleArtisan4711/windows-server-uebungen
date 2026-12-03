# Übung Modul 09: Security, Hardening und Tiering

| | |
|---|---|
| **Geschätzte Zeit** | 5 bis 7 Stunden (Schätzung, nur Übung) |
| **Umgebung** | Labor `corp.contoso.com`, siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf, nicht erprobt.** Nur in einer isolierten Testumgebung mit erfundenen Daten ausführen, nie in einer produktiven Domäne.

## Lernziele

- Privilegierte Gruppen und riskante Kontoeinstellungen prüfen.
- Ein Stufenmodell entwerfen.
- Windows LAPS und gezielte Überwachung einrichten.

## Voraussetzungen

`DC01`, `PC01`; für LAPS Windows-Versionen mit Windows LAPS. Skript Modul 09.

Falls `OU=Uebung` fehlt, zuerst die Struktur aus Modul 03, Aufgabe 2 (erster Block) anlegen.

## Hintergrund

Wer ein privilegiertes Konto auf einem unsicheren Rechner verwendet, gibt Angreifern einen Weg nach oben. Das Stufenmodell trennt: Stufe 0 (Identität, DCs), Stufe 1 (Server), Stufe 2 (Arbeitsplätze). Konten einer höheren Stufe melden sich nicht auf niedrigeren an. LAPS gibt jedem Rechner ein eigenes, wechselndes Kennwort des lokalen Administrators.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **Least Privilege** | nur die nötigen Rechte |
| **PAW** | eigener Verwaltungsarbeitsplatz |
| **LAPS** | Verwaltung lokaler Administratorkennwörter |
| **Protected Users** | Gruppe mit zusätzlichen Einschränkungen |

## Material

Erfundene Konten; keine echten Kennwörter notieren.

## Aufgabe

### Aufgabe 1: Bestandsprüfung

Liste privilegierte Mitgliedschaften und riskante Einstellungen, ohne etwas zu ändern.

### Aufgabe 2: Stufenmodell

Entwirf Gruppen, Konten und Anmeldeverbote für die Laborumgebung.

### Aufgabe 3: Windows LAPS

Richte LAPS für `PC01` in einer Übungs-OU ein und lies das Kennwort.

### Aufgabe 4: Überwachung

Weise nach, dass das Hinzufügen zu einer Sicherheitsgruppe protokolliert wird.

## Schritt für Schritt

*Erstellt am 03.12.2026, nicht ausgeführt. Mit „laut Microsoft Learn“ gekennzeichnete Wege wurden dort nachgelesen; alle übrigen Menünamen und Befehle sind nicht gegen eine Quelle geprüft.*

> [!WARNING]
> Die Schemaerweiterung für LAPS lässt sich nicht zurücknehmen. Nur im Wegwerf-Labor, vorher Prüfpunkte.

### Aufgabe 1: Bestandsprüfung

```powershell
foreach ($g in 'Domain Admins','Enterprise Admins','Schema Admins','Administrators') {
  "== $g"; Get-ADGroupMember $g -Recursive -ErrorAction SilentlyContinue | Select-Object -ExpandProperty SamAccountName
}
Get-ADUser -Filter 'ServicePrincipalName -like "*"' -Properties ServicePrincipalName, PasswordLastSet | Select-Object SamAccountName, PasswordLastSet
Get-ADUser -Filter 'DoesNotRequirePreAuth -eq $true'
Get-ADComputer -Filter 'TrustedForDelegation -eq $true'
Get-ADUser -Filter 'PasswordNeverExpires -eq $true -and Enabled -eq $true'
```

Gruppennamen auf deutschen Systemen anpassen. **Oberfläche:** `dsac.exe` → Gruppe → *Mitglieder*.

*Kontrolle:* Je Treffer eine Zeile *begründet / unklar / zu ändern*. DCs erscheinen bei der Delegierung erwartungsgemäß.

### Aufgabe 2: Stufenmodell

Vorgehensschritte:

1. Je Stufe: Systeme, Verwaltungsgruppe, Kontenschema (z. B. `t0.name`).
2. Anmeldeverbote als Tabelle `Gruppe | darf nicht anmelden auf`.
3. Umsetzungsort notieren: GPO → *Computerkonfiguration* → *Windows-Einstellungen* → *Sicherheitseinstellungen* → *Lokale Richtlinien* → *Zuweisen von Benutzerrechten* → die Rechte *… verweigern*.
4. Notfallkonto und seine Aufbewahrung beschreiben.

Erst an einer Test-OU erproben; ein falsches Verbot kann alle aussperren.

### Aufgabe 3: Windows LAPS

PowerShell und GPO-Pfad laut Microsoft Learn.

```powershell
$basis = (Get-ADDomain).DistinguishedName
$ou = "OU=Computer,OU=Uebung,$basis"
Update-LapsADSchema -Verbose
Set-LapsADComputerSelfPermission -Identity $ou
Move-ADObject -Identity (Get-ADComputer PC01).ObjectGUID -TargetPath $ou
New-GPO -Name 'UE-LAPS' | New-GPLink -Target $ou
```

**Oberfläche:** `gpmc.msc` → `UE-LAPS` bearbeiten → *Computerkonfiguration* → *Richtlinien* → *Administrative Vorlagen* → *System* → *LAPS*: Sicherungsverzeichnis auf Active Directory setzen und die Kennworteinstellungen festlegen.

Auf `PC01`:

```powershell
gpupdate /force
Invoke-LapsPolicyProcessing
```

Auf `DC01`:

```powershell
Get-LapsADPassword -Identity PC01 -AsPlainText
```

*Kontrolle:* Ereignis 10018 im LAPS-Protokoll auf `PC01`. Das angezeigte Kennwort nicht in Notizen oder Bildschirmfotos übernehmen.

*Rückweg:* GPO-Verknüpfung entfernen, `PC01` zurückverschieben. Das Schema bleibt erweitert.

### Aufgabe 4: Überwachung

```powershell
auditpol /get /subcategory:"Security Group Management"
New-ADGroup -Name 'ue-audit' -GroupScope Global
Add-ADGroupMember 'ue-audit' -Members Administrator
Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4728; StartTime=(Get-Date).AddMinutes(-10)} | Format-List TimeCreated, Message
```

Die Namen der Unterkategorien sind sprachabhängig (`auditpol /list /subcategory:*`). Fehlt das Ereignis, die Richtlinie in der *Default Domain Controllers Policy* bzw. in einem eigenen GPO unter *Erweiterte Überwachungsrichtlinienkonfiguration* prüfen. Das Ereignis entsteht auf dem DC, der die Änderung angenommen hat.

*Aufräumen:* `Remove-ADGroup ue-audit -Confirm:$false`.

## Hinweise

- Prüfe zuerst, ändere dann gezielt und einzeln.

## Kontrollfragen

1. Warum kein Domain Admin am Arbeitsplatz?
2. Welches Risiko mindert LAPS?
3. Warum ist ein Konto mit SPN und altem Kennwort riskant?

## Musterlösung

<details>
<summary>Erst nach dem Versuch öffnen</summary>

1. Anmeldedaten können dort abgegriffen und für die ganze Domäne verwendet werden.
2. Das Weiterspringen mit einem überall gleichen lokalen Kennwort.
3. Das Dienstticket lässt sich offline auf das Kennwort angreifen.

</details>

## Erweiterungen

- Nimm ein Testkonto in *Protected Users* auf und beobachte, welche Anmeldewege nicht mehr funktionieren.

## Quellen

- Skript zu diesem Modul: [skript.md](skript.md), Quellen siehe [Quellenverzeichnis](../docs/skript-quellenverzeichnis.md).
- <https://learn.microsoft.com/windows-server/identity/laps/laps-scenarios-windows-server-active-directory> (Suchausschnitte, gelesen am 03.12.2026)
- <https://learn.microsoft.com/windows-server/identity/laps/laps-management-policy-settings> (Suchausschnitte, gelesen am 03.12.2026)
