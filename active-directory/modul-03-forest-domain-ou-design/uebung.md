# Übung Modul 03: Forest-, Domain- und OU-Design

| | |
|---|---|
| **Geschätzte Zeit** | 4 bis 6 Stunden (Schätzung, nur Übung) |
| **Umgebung** | Labor `corp.contoso.com`, siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf, nicht erprobt.** Nur in einer isolierten Testumgebung mit erfundenen Daten ausführen, nie in einer produktiven Domäne.

## Lernziele

- Ein Design begründen (Namen, Forest, Domain, OU).
- Eine OU-Struktur umsetzen und neue Computerkonten lenken.
- Ein begrenztes Recht delegieren und nachweisen.

## Voraussetzungen

`DC01`, möglichst `PC01`. Skript Modul 03.

## Hintergrund

Gutes Design beginnt mit den Anforderungen: Wer verwaltet was, welche Richtlinien gelten wo, welche Standorte gibt es? OUs bilden Verwaltung und Richtlinien ab, nicht das Organigramm. In den meisten Fällen reichen ein Forest und eine Domäne.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **UPN-Suffix** | Teil hinter dem `@` im Anmeldenamen |
| **Delegation** | begrenzte Rechte an eine Rolle |
| **ACE** | einzelner Eintrag einer Berechtigungsliste |

## Material

Fallbeschreibung: Fiktive Firma mit 120 Personen, Standorte Wien (Zentrale, IT) und Graz (15 Personen, keine IT), Abteilungen Verwaltung, Vertrieb, Technik; ein Helpdesk soll Kennwörter zurücksetzen, aber sonst nichts ändern.

## Aufgabe

### Aufgabe 1: Entwurf

Zeichne die OU-Struktur zur Fallbeschreibung (höchstens drei Ebenen) und begründe jede OU mit Delegation oder Richtlinie.

### Aufgabe 2: Umsetzen

Lege die Struktur unter `OU=Uebung` an und lenke neue Computerkonten in eine eigene OU.

### Aufgabe 3: Helpdesk delegieren

Erlaube der Gruppe `ROL-Helpdesk` das Zurücksetzen von Kennwörtern in der Benutzer-OU.

### Aufgabe 4: Prüfen und zurücknehmen

Weise nach, was der Helpdesk darf und was nicht, und entferne die Delegation.

## Schritt für Schritt

*Erstellt am 03.12.2026, nicht ausgeführt. Mit „laut Microsoft Learn“ gekennzeichnete Wege wurden dort nachgelesen; alle übrigen Menünamen und Befehle sind nicht gegen eine Quelle geprüft.*

### Aufgabe 1: Entwurf

Vorgehensschritte, keine Befehle:

1. Liste Verwaltungsaufgaben und Richtlinien je Personengruppe.
2. Lege eine OU nur dort an, wo sich eines davon unterscheidet.
3. Trenne Benutzer, Computer, Server, Gruppen und Admin-Konten.
4. Schreibe zu jeder OU eine Zeile Begründung.

### Aufgabe 2: Umsetzen

```powershell
$basis = (Get-ADDomain).DistinguishedName
New-ADOrganizationalUnit -Name 'Uebung' -Path $basis
$u = "OU=Uebung,$basis"
foreach ($n in 'Benutzer','Computer','Server','Gruppen','Admin') { New-ADOrganizationalUnit -Name $n -Path $u }
foreach ($n in 'Wien','Graz') { New-ADOrganizationalUnit -Name $n -Path "OU=Benutzer,$u" }
```

**Computer lenken** (ändert die Domäne, Ausgangswert notieren):

```powershell
(Get-ADDomain).ComputersContainer
redircmp "OU=Computer,$u"
(Get-ADDomain).ComputersContainer
```

Zurück: `redircmp "CN=Computers,$basis"`. **Unbedingt zurückstellen, bevor die Übungs-OU gelöscht wird.**

**Oberfläche:** Struktur in `dsa.msc` per *Neu* → *Organisationseinheit*; für `redircmp` gibt es keinen Menüweg in dieser Konsole.

### Aufgabe 3: Helpdesk delegieren

```powershell
New-ADGroup -Name 'ROL-Helpdesk' -GroupScope Global -Path "OU=Gruppen,$u"
$kw = Read-Host -AsSecureString -Prompt 'Startkennwort'
New-ADUser -Name 'ue.help' -SamAccountName 'ue.help' -Path "OU=Admin,$u" -AccountPassword $kw -Enabled $true
New-ADUser -Name 'ue.ziel' -SamAccountName 'ue.ziel' -Path "OU=Wien,OU=Benutzer,$u" -AccountPassword $kw -Enabled $true
Add-ADGroupMember 'ROL-Helpdesk' -Members ue.help
```

**Oberfläche:**

1. Rechtsklick auf `Benutzer` (unter `Uebung`) → *Objektverwaltung zuweisen*.
2. Gruppe `ROL-Helpdesk` hinzufügen.
3. Aufgabe *Setzt Benutzerkennwörter zurück und erzwingt Kennwortänderung bei der nächsten Anmeldung* wählen, abschließen.

**Kommandozeile (Alternative):**

```powershell
dsacls "OU=Benutzer,$u" /I:S /G "CORP\ROL-Helpdesk:CA;Reset Password;user"
dsacls "OU=Benutzer,$u" /I:S /G "CORP\ROL-Helpdesk:WP;pwdLastSet;user"
```

### Aufgabe 4: Prüfen und zurücknehmen

1. Auf einem Rechner mit RSAT als `CORP\ue.help` eine Konsole starten:

```powershell
runas /user:CORP\ue.help powershell.exe
```

2. Dort:

```powershell
$neu = Read-Host -AsSecureString -Prompt 'Neues Kennwort'
Set-ADAccountPassword ue.ziel -Reset -NewPassword $neu
Set-ADUser ue.ziel -Description 'Test'
```

Erwartung: Das erste gelingt, das zweite wird abgewiesen. Auf einem DC kann die Anmeldung normaler Benutzer verweigert sein; dann `PC01` oder `SRV01` verwenden.

3. Delegation entfernen und kontrollieren:

```powershell
dsacls "OU=Benutzer,$u" /R "CORP\ROL-Helpdesk"
dsacls "OU=Benutzer,$u" | Select-String 'Helpdesk'
```

## Hinweise

- Rechte immer an Gruppen, nie an Personen.

## Kontrollfragen

1. Wann ist eine zweite Domäne gerechtfertigt?
2. Warum keine OU je Abteilung ohne Anlass?
3. Wie findest du nicht geerbte Rechte?

## Musterlösung

<details>
<summary>Erst nach dem Versuch öffnen</summary>

1. Nur bei begründeten Anforderungen, die sich in einer Domäne nicht lösen lassen (etwa rechtliche oder technische Trennung der Replikation).
2. Jede OU erhöht den Pflegeaufwand; ohne eigene Delegation oder Richtlinie bringt sie nichts.
3. In den erweiterten Sicherheitseinstellungen der OU (Spalte *Geerbt von*) oder per `dsacls`.

</details>

## Erweiterungen

- Lege Namensregeln für Konten, Gruppen und Computer fest und prüfe vorhandene Objekte dagegen.

## Quellen

- Skript zu diesem Modul: [skript.md](skript.md), Quellen siehe [Quellenverzeichnis](../docs/skript-quellenverzeichnis.md).
