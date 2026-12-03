# Übung Modul 10: Backup, Restore und Disaster Recovery

| | |
|---|---|
| **Geschätzte Zeit** | 6 bis 8 Stunden (Schätzung, nur Übung) |
| **Umgebung** | Labor `corp.contoso.com`, siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf, nicht erprobt.** Nur in einer isolierten Testumgebung mit erfundenen Daten ausführen, nie in einer produktiven Domäne.

## Lernziele

- Einen System State sichern.
- Gelöschte Objekte mit dem Papierkorb und autoritativ wiederherstellen.
- Ein Wiederanlaufkonzept beschreiben.

## Voraussetzungen

`DC01`, `DC02`, auf `DC01` ein zweites Laufwerk `E:` für Sicherungen. DSRM-Kennwort aus Modul 02. Skript Modul 10.

## Hintergrund

Mehrere DCs schützen vor Hardwareausfall, nicht vor Fehlbedienung: Eine Löschung wird repliziert. Der AD-Papierkorb stellt Objekte mit Attributen wieder her. Bei der **nicht autoritativen** Wiederherstellung holt der DC nach dem Rückspielen den aktuellen Stand von den Partnern; bei der **autoritativen** werden ausgewählte Objekte so markiert, dass sie sich gegen die Partner durchsetzen.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **System State** | enthält u. a. die AD-Datenbank und SYSVOL |
| **Tombstone-Lebensdauer** | Frist, in der gelöschte Objekte und Sicherungen verwertbar sind |
| **RPO / RTO** | zulässiger Datenverlust / zulässige Ausfallzeit |

## Material

Testobjekte in `OU=Restore`.

## Aufgabe

### Aufgabe 1: Sicherung

Sichere den System State und prüfe die Version.

### Aufgabe 2: Papierkorb

Aktiviere ihn und stelle einen gelöschten Benutzer wieder her.

### Aufgabe 3: Autoritative Wiederherstellung

Lösche eine OU und stelle sie aus der Sicherung autoritativ wieder her.

### Aufgabe 4: Wiederanlaufplan

Beschreibe Reihenfolge, Verantwortliche und Prüfungen für den Ausfall aller DCs.

## Schritt für Schritt

*Erstellt am 03.12.2026, nicht ausgeführt. Mit „laut Microsoft Learn“ gekennzeichnete Wege wurden dort nachgelesen; alle übrigen Menünamen und Befehle sind nicht gegen eine Quelle geprüft.*

> [!WARNING]
> Nur im Wegwerf-Labor. Prüfpunkte **beider** DCs anlegen. Die Aktivierung des Papierkorbs ist unumkehrbar (laut Microsoft Learn).

### Aufgabe 1: Sicherung

Vorher Testobjekte anlegen:

```powershell
$basis = (Get-ADDomain).DistinguishedName
New-ADOrganizationalUnit -Name 'Restore' -Path $basis -ProtectedFromAccidentalDeletion $false
$kw = Read-Host -AsSecureString -Prompt 'Startkennwort'
New-ADUser -Name 'ue.rest' -SamAccountName 'ue.rest' -Path "OU=Restore,$basis" -AccountPassword $kw -Enabled $true
repadmin /syncall /AdeP
```

**Oberfläche:** *Windows Server-Sicherung* als Feature installieren, `wbadmin.msc` → *Einmalsicherung* → *Benutzerdefiniert* → *Systemstatus* → Ziel `E:`.

**Kommandozeile:**

```powershell
Install-WindowsFeature Windows-Server-Backup
wbadmin start systemstatebackup -backupTarget:E:
wbadmin get versions
```

*Kontrolle:* Versionskennung im Format `MM/TT/JJJJ-HH:MM` notieren.

### Aufgabe 2: Papierkorb

Oberfläche und Cmdlets laut Microsoft Learn.

```powershell
Enable-ADOptionalFeature 'Recycle Bin Feature' -Scope ForestOrConfigurationSet -Target 'corp.contoso.com'
repadmin /syncall /AdeP
Remove-ADUser ue.rest -Confirm:$false
Get-ADObject -Filter 'samAccountName -eq "ue.rest"' -IncludeDeletedObjects | Restore-ADObject
Get-ADUser ue.rest
```

**Oberfläche:** `dsac.exe` → Domäne → *Deleted Objects* → Objekt wählen → *Wiederherstellen*.

### Aufgabe 3: Autoritative Wiederherstellung

1. OU samt Inhalt löschen und replizieren:

```powershell
Remove-ADOrganizationalUnit "OU=Restore,$basis" -Recursive -Confirm:$false
repadmin /syncall /AdeP
```

2. `DC01` in den Wiederherstellungsmodus neu starten (laut Microsoft Learn):

```cmd
bcdedit /set safeboot dsrepair
shutdown /r /t 0
```

3. Als `.\Administrator` mit dem DSRM-Kennwort anmelden und zurückspielen:

```cmd
wbadmin get versions
wbadmin start systemstaterecovery -version:<Version>
```

4. **Noch nicht normal neu starten.** Objekte markieren (DN anpassen):

```cmd
ntdsutil "activate instance ntds" "authoritative restore" "restore subtree OU=Restore,DC=corp,DC=contoso,DC=com" quit quit
```

5. Zurück in den Normalbetrieb:

```cmd
bcdedit /deletevalue safeboot
shutdown /r /t 0
```

6. Prüfen:

```powershell
repadmin /syncall /AdeP
Get-ADUser ue.rest -Server DC01
Get-ADUser ue.rest -Server DC02
```

*Kontrolle:* Das Konto ist auf beiden DCs vorhanden. Gruppenmitgliedschaften gesondert prüfen. `<Version>` ist ein Platzhalter.

*Aufräumen:* `Remove-ADOrganizationalUnit "OU=Restore,$basis" -Recursive` oder beide Prüfpunkte gemeinsam zurücksetzen.

### Aufgabe 4: Wiederanlaufplan

```powershell
$cfg = (Get-ADRootDSE).configurationNamingContext
Get-ADObject "CN=Directory Service,CN=Windows NT,CN=Services,$cfg" -Properties tombstoneLifetime, 'msDS-DeletedObjectLifetime'
netdom query fsmo
```

1. RPO und RTO festlegen.
2. Reihenfolge: isoliertes Netz, ersten DC je Domäne aus Sicherung, Rollen, DNS, Kennwörter privilegierter Konten und `krbtgt`, weitere DCs.
3. Je Schritt: Verantwortliche, Prüfkriterium, benötigte Unterlagen (auch offline verfügbar).
4. Planspiel durchführen und Lücken notieren. Maßgeblich ist die Microsoft-Anleitung zur Forest-Wiederherstellung.

## Hinweise

- Eine ungeprüfte Sicherung ist nur eine Hoffnung.

## Kontrollfragen

1. Warum hilft ein zweiter DC nicht gegen Löschen?
2. Was unterscheidet autoritativ von nicht autoritativ?
3. Warum muss die Sicherung jünger als die Tombstone-Lebensdauer sein?

## Musterlösung

<details>
<summary>Erst nach dem Versuch öffnen</summary>

1. Die Löschung wird repliziert.
2. Autoritativ markierte Objekte überschreiben den Stand der Partner.
3. Sonst können Objekte zurückkehren, deren Löschung nicht mehr bekannt ist.

</details>

## Erweiterungen

- Richte eine tägliche Sicherung als geplante Aufgabe ein (Skript 10.1) und prüfe ihr Alter.

## Quellen

- Skript zu diesem Modul: [skript.md](skript.md), Quellen siehe [Quellenverzeichnis](../docs/skript-quellenverzeichnis.md).
- <https://learn.microsoft.com/windows-server/identity/ad-ds/get-started/adac/active-directory-recycle-bin> (Suchausschnitte, gelesen am 03.12.2026)
- <https://learn.microsoft.com/troubleshoot/windows-server/active-directory/retore-deleted-accounts-and-groups-in-ad> (Suchausschnitte, gelesen am 03.12.2026)
- <https://learn.microsoft.com/azure/backup/backup-azure-restore-system-state> (Suchausschnitte, gelesen am 03.12.2026)
- <https://learn.microsoft.com/windows-server/administration/windows-commands/wbadmin-start-systemstaterecovery> (Suchausschnitte, gelesen am 03.12.2026)
