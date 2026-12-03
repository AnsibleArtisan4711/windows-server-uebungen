# Übung Modul 12: Hybrid Identity, Migration und Governance

| | |
|---|---|
| **Geschätzte Zeit** | 5 bis 7 Stunden (Schätzung, nur Übung) |
| **Umgebung** | Labor `corp.contoso.com`, siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf, nicht erprobt.** Nur in einer isolierten Testumgebung mit erfundenen Daten ausführen, nie in einer produktiven Domäne.

## Lernziele

- Das Verzeichnis auf eine Synchronisierung vorbereiten.
- Anmeldeverfahren und Synchronisierungswerkzeuge vergleichen.
- Regeln für Betrieb und Überprüfung festlegen.

## Voraussetzungen

`DC01`. Ein Cloud-Mandant wird **nicht** benötigt. Skript Modul 12.

## Hintergrund

Bei Hybrid Identity werden Konten aus dem lokalen Verzeichnis nach Microsoft Entra ID synchronisiert (mit Entra Connect Sync oder Cloud Sync). Die Anmeldung erfolgt z. B. mit Password Hash Sync, Pass-through Authentication oder Verbund. Vor der Synchronisierung müssen Anmeldenamen eindeutig und geeignet sein.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **UPN** | Anmeldename in der Form `name@domäne` |
| **PHS / PTA** | Kennwort-Hash-Synchronisierung / Pass-through-Authentifizierung |
| **Hybrid Join** | Gerät in lokaler Domäne und in Entra ID registriert |
| **Rezertifizierung** | regelmäßige Bestätigung von Berechtigungen |

## Material

> [!WARNING]
> Eine Laborumgebung **nie** mit einem produktiv genutzten Mandanten synchronisieren. Diese Übung bereitet nur vor und installiert keine Synchronisierung.

Beispieldomäne `example.com` als erfundenes öffentliches Suffix.

## Aufgabe

### Aufgabe 1: UPN-Suffix

Füge ein zusätzliches Suffix hinzu und stelle ein Testkonto um.

### Aufgabe 2: Datenqualität

Finde doppelte oder fehlende Werte, die eine Synchronisierung stören würden.

### Aufgabe 3: Entscheidungsvorlage

Vergleiche Anmeldeverfahren und Werkzeuge und empfehle eine Variante für die Fallfirma aus Modul 03.

### Aufgabe 4: Governance

Erstelle einen Bericht zur Rezertifizierung und eine Jahresroadmap.

## Schritt für Schritt

*Erstellt am 03.12.2026, nicht ausgeführt. Mit „laut Microsoft Learn“ gekennzeichnete Wege wurden dort nachgelesen; alle übrigen Menünamen und Befehle sind nicht gegen eine Quelle geprüft.*

### Aufgabe 1: UPN-Suffix

**Oberfläche:** `domain.msc` → Rechtsklick auf den obersten Knoten → *Eigenschaften* → Suffix `example.com` hinzufügen; danach beim Testkonto im Register *Konto* auswählen.

**PowerShell:**

```powershell
$basis = (Get-ADDomain).DistinguishedName
Get-ADForest | Select-Object -ExpandProperty UPNSuffixes
Set-ADForest -Identity (Get-ADForest) -UPNSuffixes @{Add='example.com'}
$kw = Read-Host -AsSecureString -Prompt 'Startkennwort'
New-ADUser -Name 'ue.hybrid' -SamAccountName 'ue.hybrid' -UserPrincipalName 'ue.hybrid@corp.contoso.com' -AccountPassword $kw -Enabled $true
Set-ADUser ue.hybrid -UserPrincipalName 'ue.hybrid@example.com'
Get-ADUser ue.hybrid | Select-Object UserPrincipalName, SamAccountName
```

### Aufgabe 2: Datenqualität

```powershell
$alle = Get-ADUser -Filter * -Properties mail, proxyAddresses
$alle | Where-Object { -not $_.UserPrincipalName } | Select-Object SamAccountName
$alle | Group-Object UserPrincipalName | Where-Object { $_.Name -and $_.Count -gt 1 }
$alle | Where-Object mail | Group-Object mail | Where-Object Count -gt 1
$alle | Where-Object { $_.UserPrincipalName -like '*.local' } | Select-Object UserPrincipalName
```

1. Je Befund Korrektur und Verantwortliche notieren.
2. Auf `PC01` den Gerätestatus ansehen (ohne Registrierung wird nichts verbunden sein):

```cmd
dsregcmd /status
```

Microsoft stellt für diese Prüfung eigene Werkzeuge bereit; den aktuellen Stand vor einem echten Projekt nachlesen.

### Aufgabe 3: Entscheidungsvorlage

Vorgehensschritte:

1. Tabelle `Kriterium | PHS | PTA | Verbund`: Abhängigkeit vom eigenen Rechenzentrum, Infrastrukturaufwand, Anforderungen an Richtlinien, Verhalten bei Ausfall.
2. Zweite Tabelle `Connect Sync | Cloud Sync`; unterstützte Funktionen in der aktuellen Microsoft-Dokumentation nachschlagen und mit Abrufdatum angeben.
3. Empfehlung mit zwei Gründen, einem Risiko und einem Rückweg.

### Aufgabe 4: Governance

```powershell
Get-ADGroup -Filter 'GroupCategory -eq "Security"' -Properties ManagedBy, Description |
  Select-Object Name, ManagedBy, Description, @{n='Mitglieder';e={ @(Get-ADGroupMember $_.DistinguishedName -ErrorAction SilentlyContinue).Count }} |
  Export-Csv "$env:TEMP\gruppen-review.csv" -NoTypeInformation -Delimiter ';' -Encoding UTF8
```

1. Gruppen ohne Verantwortliche markieren.
2. Rhythmus und Entscheidung (behalten, ändern, entfernen) festlegen.
3. Roadmap mit vier Quartalen, je Ziel und Prüfkriterium.

*Aufräumen:*

```powershell
Remove-ADUser ue.hybrid -Confirm:$false
Set-ADForest -Identity (Get-ADForest) -UPNSuffixes @{Remove='example.com'}
```

## Hinweise

- Synchronisierung verteilt auch Fehler: erst Daten bereinigen.

## Kontrollfragen

1. Warum ist ein `.local`-Suffix problematisch?
2. Was passiert bei PTA, wenn kein Agent erreichbar ist?
3. Wozu braucht eine Gruppe eine verantwortliche Person?

## Musterlösung

<details>
<summary>Erst nach dem Versuch öffnen</summary>

1. Es lässt sich nicht als eigene Domäne in der Cloud bestätigen.
2. Die Anmeldung gegen das lokale Verzeichnis ist nicht möglich, sofern kein anderes Verfahren als Ausweichweg eingerichtet wurde.
3. Jemand muss entscheiden, ob Mitgliedschaften noch berechtigt sind.

</details>

## Erweiterungen

- Entwirf einen Migrationsplan für zwei Domänen in eine: Bestand, Reihenfolge, Test, Rückweg.

## Quellen

- Skript zu diesem Modul: [skript.md](skript.md), Quellen siehe [Quellenverzeichnis](../docs/skript-quellenverzeichnis.md).
