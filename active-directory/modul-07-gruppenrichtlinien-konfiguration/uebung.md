# Übung Modul 07: Gruppenrichtlinien-Konfiguration

| | |
|---|---|
| **Geschätzte Zeit** | 5 bis 7 Stunden (Schätzung, nur Übung) |
| **Umgebung** | Labor `corp.contoso.com`, siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf, nicht erprobt.** Nur in einer isolierten Testumgebung mit erfundenen Daten ausführen, nie in einer produktiven Domäne.

## Lernziele

- GPOs anlegen, verknüpfen, filtern und sichern.
- Rangfolge, Vererbung und Erzwingung vorhersagen.
- Die Wirkung mit `gpresult` nachweisen.

## Voraussetzungen

`DC01`, `PC01` in der Domäne. Skript Modul 07.

Falls `OU=Uebung` fehlt, zuerst die Struktur aus Modul 03, Aufgabe 2 (erster Block) anlegen.

## Hintergrund

Richtlinien wirken in der Reihenfolge lokal, Site, Domäne, OU (außen nach innen); bei Konflikt gewinnt in der Regel die spätere. *Erzwungen* setzt sich gegen tiefere Ebenen und gegen blockierte Vererbung durch. Sicherheits- und WMI-Filter bestimmen, für wen ein GPO gilt.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **GPO** | Sammlung von Einstellungen |
| **Verknüpfung** | Zuordnung eines GPOs zu Site, Domäne oder OU |
| **Loopback** | Benutzereinstellungen richten sich nach dem Computer |
| **RSoP** | tatsächlich wirkendes Ergebnis |

## Material

`OU=Uebung` mit `Benutzer` und `Computer`; Testkonto `ue.gpo`; `PC01` für die Übung in `OU=Computer` verschieben und danach zurück.

## Aufgabe

### Aufgabe 1: GPO anlegen und verknüpfen

Setze für Benutzer der Übungs-OU eine Wartezeit des Bildschirmschoners von 600 Sekunden.

### Aufgabe 2: Rangfolge

Baue zwei widersprüchliche GPOs und sage das Ergebnis vorher.

### Aufgabe 3: Sicherheitsfilter

Beschränke ein GPO auf eine Gruppe.

### Aufgabe 4: Nachweis und Sicherung

Erzeuge einen Bericht, sichere die GPOs und räume auf.

## Schritt für Schritt

*Erstellt am 03.12.2026, nicht ausgeführt. Mit „laut Microsoft Learn“ gekennzeichnete Wege wurden dort nachgelesen; alle übrigen Menünamen und Befehle sind nicht gegen eine Quelle geprüft.*

> [!WARNING]
> Nur an die Übungs-OU verknüpfen, nie an die Domäne.

Vorbereitung:

```powershell
$basis = (Get-ADDomain).DistinguishedName
$u = "OU=Uebung,$basis"
$kw = Read-Host -AsSecureString -Prompt 'Startkennwort'
New-ADUser -Name 'ue.gpo' -SamAccountName 'ue.gpo' -Path "OU=Benutzer,$u" -AccountPassword $kw -Enabled $true
```

### Aufgabe 1: GPO anlegen und verknüpfen

**Oberfläche:**

1. `gpmc.msc` → Rechtsklick auf `Uebung\Benutzer` → *Gruppenrichtlinienobjekt hier erstellen und verknüpfen*, Name `UE-Schoner`.
2. Rechtsklick → *Bearbeiten* → *Benutzerkonfiguration* → *Richtlinien* → *Administrative Vorlagen* → *Systemsteuerung* → *Anpassung* → Zeitlimit für Bildschirmschoner: aktiviert, 600.

**PowerShell:**

```powershell
New-GPO -Name 'UE-Schoner' | New-GPLink -Target "OU=Benutzer,$u"
Set-GPRegistryValue -Name 'UE-Schoner' -Key 'HKCU\Software\Policies\Microsoft\Windows\Control Panel\Desktop' -ValueName 'ScreenSaveTimeOut' -Type String -Value '600'
```

*Kontrolle:* Auf `PC01` als `ue.gpo`: `gpupdate /force`, dann `gpresult /r /scope user`.

### Aufgabe 2: Rangfolge

```powershell
New-GPO -Name 'UE-Oben' | New-GPLink -Target $u
Set-GPRegistryValue -Name 'UE-Oben' -Key 'HKCU\Software\Policies\Microsoft\Windows\Control Panel\Desktop' -ValueName 'ScreenSaveTimeOut' -Type String -Value '300'
Get-GPInheritance -Target "OU=Benutzer,$u"
```

1. Vorhersage notieren, anwenden, Wert prüfen:

```powershell
reg query "HKCU\Software\Policies\Microsoft\Windows\Control Panel\Desktop" /v ScreenSaveTimeOut
```

2. Obere Verknüpfung erzwingen und wiederholen:

```powershell
Set-GPLink -Name 'UE-Oben' -Target $u -Enforced Yes
```

3. Vererbung unten blockieren und wiederholen:

```powershell
Set-GPInheritance -Target "OU=Benutzer,$u" -IsBlocked Yes
```

**Oberfläche:** Rechtsklick auf die Verknüpfung → *Erzwungen*; Rechtsklick auf die OU → *Vererbung deaktivieren*.

### Aufgabe 3: Sicherheitsfilter

```powershell
New-ADGroup -Name 'GG-UE-Schoner' -GroupScope Global -Path "OU=Gruppen,$u"
Set-GPPermission -Name 'UE-Schoner' -TargetName 'GG-UE-Schoner' -TargetType Group -PermissionLevel GpoApply
Set-GPPermission -Name 'UE-Schoner' -TargetName 'Authenticated Users' -TargetType Group -PermissionLevel GpoRead -Replace
```

`Authenticated Users` behält **Lesen**, sonst wird das GPO nicht verarbeitet. Auf deutschen Systemen heißt die Gruppe `Authentifizierte Benutzer`.

**Oberfläche:** GPO → Register *Bereich* → *Sicherheitsfilterung*; Leserecht über Register *Delegierung*.

*Kontrolle:* Ohne Mitgliedschaft erscheint das GPO in `gpresult /r` unter den herausgefilterten; nach Aufnahme und Neuanmeldung wirkt es.

### Aufgabe 4: Nachweis und Sicherung

```powershell
gpresult /h "$env:TEMP\rsop.html" /f
New-Item -ItemType Directory C:\GPOBackup -Force
Backup-GPO -Name 'UE-Schoner' -Path C:\GPOBackup
Backup-GPO -Name 'UE-Oben' -Path C:\GPOBackup
```

Aufräumen:

```powershell
Set-GPInheritance -Target "OU=Benutzer,$u" -IsBlocked No
Remove-GPO -Name 'UE-Schoner'
Remove-GPO -Name 'UE-Oben'
```

## Hinweise

- Ändere nicht die beiden Standard-GPOs für Übungszwecke.

## Kontrollfragen

1. Was gewinnt: erzwungenes GPO oben oder normales unten?
2. Warum braucht es das Leserecht trotz Sicherheitsfilter?
3. Wo liegt der zentrale Speicher für Vorlagen?

## Musterlösung

<details>
<summary>Erst nach dem Versuch öffnen</summary>

1. Das erzwungene.
2. Die Richtlinie wird im Kontext des Computers gelesen; ohne Leserecht wird sie nicht verarbeitet.
3. Unter `SYSVOL\<Domäne>\Policies\PolicyDefinitions`.

</details>

## Erweiterungen

- Erstelle einen WMI-Filter für Arbeitsstationen (`SELECT * FROM Win32_OperatingSystem WHERE ProductType = 1`) und teste die Abfrage vorher mit `Get-CimInstance -Query`.

## Quellen

- Skript zu diesem Modul: [skript.md](skript.md), Quellen siehe [Quellenverzeichnis](../docs/skript-quellenverzeichnis.md).
