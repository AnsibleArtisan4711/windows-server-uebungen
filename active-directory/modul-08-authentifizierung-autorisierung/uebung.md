# Übung Modul 08: Authentifizierung und Autorisierung

| | |
|---|---|
| **Geschätzte Zeit** | 5 bis 7 Stunden (Schätzung, nur Übung) |
| **Umgebung** | Labor `corp.contoso.com`, siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf, nicht erprobt.** Nur in einer isolierten Testumgebung mit erfundenen Daten ausführen, nie in einer produktiven Domäne.

## Lernziele

- Kerberos-Tickets und SPNs prüfen.
- Kennwortrichtlinien einschließlich feinabgestimmter Richtlinien anwenden.
- Kontosperrungen untersuchen.

## Voraussetzungen

`DC01`, `PC01`. Skript Modul 08.

Falls `OU=Uebung` fehlt, zuerst die Struktur aus Modul 03, Aufgabe 2 (erster Block) anlegen.

## Hintergrund

Kerberos ist das Standardverfahren: Der Benutzer erhält ein Ticket-Granting Ticket und damit Diensttickets für einzelne Dienste, erkannt am SPN. NTLM bleibt als Rückfall und sollte beobachtet werden. Je Domäne gibt es eine Standard-Kennwortrichtlinie; abweichende Regeln für Gruppen liefern Password Settings Objects (PSO).

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **TGT** | Ticket zum Anfordern weiterer Tickets |
| **SPN** | eindeutiger Name eines Dienstes |
| **PSO** | feinabgestimmte Kennwortrichtlinie |
| **LDAPS** | LDAP über TLS, Port 636 |

## Material

Testkonto `ue.login`, Gruppe `GG-UE-PSO`.

## Aufgabe

### Aufgabe 1: Tickets und SPNs

Zeige deine Tickets an und suche doppelte SPNs.

### Aufgabe 2: PSO

Gib einer Testgruppe eine strengere Richtlinie mit Sperre nach drei Fehlversuchen.

### Aufgabe 3: Sperre untersuchen

Sperre das Testkonto absichtlich, finde die Quelle und entsperre es.

### Aufgabe 4: LDAP und LDAPS

Prüfe, welche Ports antworten und ob ein Zertifikat angeboten wird.

## Schritt für Schritt

*Erstellt am 03.12.2026, nicht ausgeführt. Mit „laut Microsoft Learn“ gekennzeichnete Wege wurden dort nachgelesen; alle übrigen Menünamen und Befehle sind nicht gegen eine Quelle geprüft.*

> [!WARNING]
> Sperrversuche nur mit dem Testkonto.

### Aufgabe 1: Tickets und SPNs

```powershell
klist
klist purge
Get-ChildItem \\DC01\SYSVOL
klist
setspn -L DC01
setspn -X -F
```

*Kontrolle:* Nach dem Zugriff erscheint ein Dienstticket für `cifs/DC01…`. Eine Oberfläche dafür bringt Windows nicht mit.

### Aufgabe 2: PSO

```powershell
$basis = (Get-ADDomain).DistinguishedName
$u = "OU=Uebung,$basis"
$kw = Read-Host -AsSecureString -Prompt 'Kennwort (mindestens 14 Zeichen)'
New-ADUser -Name 'ue.login' -SamAccountName 'ue.login' -Path "OU=Benutzer,$u" -AccountPassword $kw -Enabled $true
New-ADGroup -Name 'GG-UE-PSO' -GroupScope Global -Path "OU=Gruppen,$u"
Add-ADGroupMember 'GG-UE-PSO' -Members ue.login
New-ADFineGrainedPasswordPolicy -Name 'UE-PSO' -Precedence 50 -MinPasswordLength 14 -ComplexityEnabled $true -LockoutThreshold 3 -LockoutDuration '00:15:00' -LockoutObservationWindow '00:15:00'
Add-ADFineGrainedPasswordPolicySubject -Identity 'UE-PSO' -Subjects 'GG-UE-PSO'
Get-ADUserResultantPasswordPolicy -Identity ue.login
```

**Oberfläche:** `dsac.exe` → Domäne → *System* → *Password Settings Container* → *Neu* → *Kennworteinstellungen*; unten *Direkt anwendbar auf* die Gruppe eintragen.

*Kontrolle:* Das Ergebnis nennt `UE-PSO`.

### Aufgabe 3: Sperre untersuchen

1. Auf `PC01` dreimal oder öfter mit falschem Kennwort:

```powershell
runas /user:CORP\ue.login cmd
```

2. Untersuchen:

```powershell
Search-ADAccount -LockedOut
$pdc = (Get-ADDomain).PDCEmulator
Get-WinEvent -ComputerName $pdc -FilterHashtable @{LogName='Security'; Id=4740} -MaxEvents 5 | Format-List TimeCreated, Message
```

3. Quellcomputer in der Meldung ablesen, erst dann:

```powershell
Unlock-ADAccount ue.login
```

**Oberfläche:** `eventvwr.msc` auf dem PDC-Emulator, Protokoll *Sicherheit*, Ereignis-ID 4740; Entsperren im Register *Konto* des Benutzers. Fehlt das Ereignis, ist die Überwachung der Kontenverwaltung zu prüfen (Modul 09).

### Aufgabe 4: LDAP und LDAPS

```powershell
Test-NetConnection DC01 -Port 389
Test-NetConnection DC01 -Port 636
```

**Oberfläche:** `ldp.exe` → *Verbindung* → *Verbinden*, Server `DC01.corp.contoso.com`, Port 636, Haken *SSL*.

Ohne passendes Serverzertifikat scheitert die TLS-Verbindung, auch wenn der Port antwortet. Zertifikate: Kurs Zertifikatsdienste und PKI.

*Aufräumen:*

```powershell
Remove-ADFineGrainedPasswordPolicy 'UE-PSO' -Confirm:$false
Remove-ADUser ue.login -Confirm:$false
Remove-ADGroup GG-UE-PSO -Confirm:$false
```

## Hinweise

- Entsperren ohne Ursachensuche führt oft zur nächsten Sperre.

## Kontrollfragen

1. Warum sind doppelte SPNs ein Problem?
2. Auf welche Objekte lässt sich ein PSO anwenden?
3. Wo findest du die Quelle einer Sperre?

## Musterlösung

<details>
<summary>Erst nach dem Versuch öffnen</summary>

1. Das Ticket kann nicht eindeutig ausgestellt werden; die Anmeldung am Dienst scheitert oder fällt auf NTLM zurück.
2. Benutzer und globale Sicherheitsgruppen, nicht OUs.
3. Ereignis 4740, am zuverlässigsten auf dem PDC-Emulator.

</details>

## Erweiterungen

- Werte NTLM-Anmeldungen nach Skript 8.2 aus und nenne die Verursacher im Labor.

## Quellen

- Skript zu diesem Modul: [skript.md](skript.md), Quellen siehe [Quellenverzeichnis](../docs/skript-quellenverzeichnis.md).
