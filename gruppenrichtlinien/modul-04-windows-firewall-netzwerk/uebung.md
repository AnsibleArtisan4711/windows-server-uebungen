# Übung Modul 04: Windows Firewall und Netzwerk

| | |
|---|---|
| **Geschätzte Zeit** | 2 bis 3 Stunden (Schätzung) |
| **Umgebung** | Testdomäne mit Pilot-OU, siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf, nicht ausgeführt.** Nur in einer Testdomäne und auf Testclients (VM) ausführen, nie in einer produktiven Domäne. Firewall-Änderungen können die Verbindung zum Testclient unterbrechen. Halte die Konsole des Hypervisors bereit.

## Lernziele

- Vier Richtlinien des Moduls (Nr. 31, 32, 33, 34) in einem Testobjekt setzen und ihren Pfad im Gruppenrichtlinien-Editor finden.
- Die Wirkung am Client mit `gpresult` nachweisen.
- Das Testobjekt sauber wieder entfernen.

## Voraussetzungen

Testdomäne mit Domänencontroller und einem Windows-11-Client in einer Pilot-OU; Verwaltungswerkzeuge für Gruppenrichtlinien (RSAT). Skript Modul 04. Snapshot aller VMs vor dem Start.

## Hintergrund

Ein Client ist im Netzwerk ständig Angriffen ausgesetzt: Andere Rechner sprechen ihn an, Namensauflösungs-Protokolle aus den 1990er-Jahren verraten Anmeldedaten, und Fernwartungsdienste öffnen Türen. Dieses Modul behandelt die drei Schichten, mit denen man das beherrscht: die Host-Firewall (Abschnitte 31 bis 35), die Abschaltung unsicherer Legacy-Protokolle (36 bis 38) und die Absicherung der Authentifizierung (39 und 40).

Eine **Gruppenrichtlinie** (GPO) ist ein Satz von Einstellungen, der an eine Domäne, einen Standort oder eine **Organisationseinheit (OU)** verknüpft wird. Der Client wendet sie beim Start, bei der Anmeldung und in regelmäßigen Abständen an. Weil eine Einstellung viele Geräte gleichzeitig betrifft, setzt man sie zuerst an einer **Pilot-OU** mit wenigen Testgeräten und rollt erst danach gestaffelt aus.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **GPO** | Gruppenrichtlinienobjekt |
| **Verknüpfung** | Zuordnung eines GPO zu Domäne, Standort oder OU |
| **gpresult** | zeigt, welche Richtlinien auf einem Client wirken |
| **Pilot-OU** | OU mit wenigen Testgeräten |

## Material

Die Richtlinien und Werte stammen aus dem Skript (Steckbriefe). Welche Empfehlung im eigenen Betrieb gilt, entscheidest du nach dem Pilot.

## Aufgabe

### Aufgabe 1: Testobjekt anlegen

Lege das GPO `Uebung-M04` an und verknüpfe es mit der Pilot-OU.

### Aufgabe 2: Richtlinien setzen

Setze diese Richtlinien im Testobjekt (Werte laut Skript):

| Nr. | Richtlinie | Einstellung | Empfohlener Wert (laut Skript) |
|---:|---|---|---|
| 31 | Defender Firewall Domänenprofil aktivieren | Windows Defender Firewall: Domänenprofil | Aktiviert |
| 32 | Defender Firewall Privatprofil aktivieren | Windows Defender Firewall: Privates Profil | Aktiviert |
| 33 | Defender Firewall Öffentliches Profil aktivieren | Windows Defender Firewall: Öffentliches Profil | Aktiviert |
| 34 | Eingehende Verbindungen standardmäßig blockieren | Eingehende Verbindungen | Blockieren |

### Aufgabe 3: Wirkung nachweisen

Wende die Richtlinien am Testclient an und weise nach, dass das GPO wirkt.

### Aufgabe 4: Zurücknehmen

Entferne Verknüpfung und GPO und prüfe, dass der Client wieder im Ausgangszustand ist.

## Schritt für Schritt

*Erstellt am 14.12.2026, nicht ausgeführt. Pfade und Einstellungsnamen stammen aus den Steckbriefen des Skripts und sind nicht gegen eine laufende Umgebung geprüft; Menünamen können nach Windows-Version und ADMX-Stand abweichen.*

### Aufgabe 1: Testobjekt anlegen

Auf dem Verwaltungsrechner oder Domänencontroller (PowerShell als Domänenadministrator der Testdomäne):

```powershell
Import-Module GroupPolicy
$ou = 'OU=Pilot,DC=corp,DC=example,DC=internal'   # an die Testdomäne anpassen
New-GPO -Name 'Uebung-M04' -Comment 'Pilotuebung, nach Test loeschen'
New-GPLink -Name 'Uebung-M04' -Target $ou
Get-GPInheritance -Target $ou | Select-Object -ExpandProperty GpoLinks | Select-Object DisplayName, Enabled
```

Erwartet: Das GPO erscheint in der Liste der verknüpften Objekte der Pilot-OU und ist aktiviert. Oberfläche: *Gruppenrichtlinienverwaltung → Gruppenrichtlinienobjekte → Rechtsklick → Neu*, danach das GPO auf die OU ziehen (Menünamen nicht bestätigt).

### Aufgabe 2: Richtlinien setzen

Öffne das GPO im Editor (*Gruppenrichtlinienverwaltung → Rechtsklick auf `Uebung-M04` → Bearbeiten*). Je Richtlinie:

**Richtlinie 31: Defender Firewall Domänenprofil aktivieren** (Skript, Abschnitt 1)

1. Öffne den Pfad: `Computerkonfiguration > Windows-Einstellungen > Sicherheitseinstellungen > Windows Defender Firewall mit erweiterter Sicherheit`
2. Wähle die Einstellung `Windows Defender Firewall: Domänenprofil`.
3. Setze den Wert: Aktiviert.
4. Notiere Pfad, Einstellung, Wert und Uhrzeit.

**Richtlinie 32: Defender Firewall Privatprofil aktivieren** (Skript, Abschnitt 2)

1. Öffne den Pfad: `Computerkonfiguration > Windows-Einstellungen > Sicherheitseinstellungen > Windows Defender Firewall mit erweiterter Sicherheit`
2. Wähle die Einstellung `Windows Defender Firewall: Privates Profil`.
3. Setze den Wert: Aktiviert.
4. Notiere Pfad, Einstellung, Wert und Uhrzeit.

**Richtlinie 33: Defender Firewall Öffentliches Profil aktivieren** (Skript, Abschnitt 3)

1. Öffne den Pfad: `Computerkonfiguration > Windows-Einstellungen > Sicherheitseinstellungen > Windows Defender Firewall mit erweiterter Sicherheit`
2. Wähle die Einstellung `Windows Defender Firewall: Öffentliches Profil`.
3. Setze den Wert: Aktiviert.
4. Notiere Pfad, Einstellung, Wert und Uhrzeit.

**Richtlinie 34: Eingehende Verbindungen standardmäßig blockieren** (Skript, Abschnitt 4)

1. Öffne den Pfad: `Computerkonfiguration > Windows Defender Firewall mit erweiterter Sicherheit`
2. Wähle die Einstellung `Eingehende Verbindungen`.
3. Setze den Wert: Blockieren.
4. Notiere Pfad, Einstellung, Wert und Uhrzeit.

Ist die Empfehlung kein konkreter Wert (zum Beispiel „Nach Ringkonzept“ oder „Nach Governance“), nimm den Wert aus dem Beispiel bei der Richtlinie im Skript oder wähle einen Testwert und notiere ihn. Hinweise zu Sonderfällen (zum Beispiel Parameter, die erst nach dem Aktivieren erscheinen) stehen im Skript bei der jeweiligen Richtlinie. Folge dort dem Wortlaut, nicht dem Gedächtnis.

### Aufgabe 3: Wirkung nachweisen

Auf dem Testclient, in einer PowerShell als Administrator:

```powershell
gpupdate /force
gpresult /scope computer /r
gpresult /scope computer /h "$env:TEMP\gpresult-M04.html" /f
```

Erwartet: Im Abschnitt „Angewendete Gruppenrichtlinienobjekte“ steht `Uebung-M04`. Öffne den HTML-Bericht und suche die gesetzten Richtlinien mit Pfad und Wert. Einige Einstellungen wirken erst nach einem Neustart oder einer neuen Anmeldung; starte den Client dann neu und wiederhole `gpresult`.

Für Einstellungen unter *Sicherheitseinstellungen* kannst du den wirksamen Stand zusätzlich exportieren:

```powershell
secedit /export /cfg "$env:TEMP\ist-M04.inf" /areas SECURITYPOLICY
Select-String -Path "$env:TEMP\ist-M04.inf" -Pattern 'Guest|PasswordComplexity|Lockout' | Select-Object -First 5
```

Das Muster passt nur auf einen Teil der Einstellungen; passe es an die gesetzte Richtlinie an.

Auf dem Verwaltungsrechner lässt sich der Stand des GPO selbst ausgeben:

```powershell
Get-GPOReport -Name 'Uebung-M04' -ReportType Html -Path "$env:TEMP\gpo-M04.html"
```

### Aufgabe 4: Zurücknehmen

```powershell
Backup-GPO -Name 'Uebung-M04' -Path "$env:TEMP"   # optional: Sicherung zum Nachlesen
Remove-GPLink -Name 'Uebung-M04' -Target $ou
Remove-GPO -Name 'Uebung-M04'
```

Am Client: `gpupdate /force`, danach `gpresult /scope computer /r`; das Testobjekt darf nicht mehr erscheinen. Manche Einstellungen werden nach dem Entfernen **nicht** automatisch zurückgesetzt (sie bleiben „tätowiert“, wenn die Richtlinie keinen Rückweg hat). Nutze im Zweifel den Snapshot, um den Client sicher zurückzusetzen.

## Hinweise

- Eine Richtlinie wirkt nur, wenn Zielbereich (Computer oder Benutzer) und Verknüpfung zusammenpassen.
- Mehrere GPOs mit derselben Einstellung: Das GPO mit der höheren Priorität (näher am Objekt, weiter oben in der Liste) gewinnt.
- Nicht gesetzte Einstellungen ändern nichts; „Deaktiviert“ ist ein Wert, der etwas bewirkt.
- Jede Änderung mit Datum, Wert und Ziel notieren; das ist die Grundlage für einen Rollback.

## Kontrollfragen

1. Unter welchem Pfad liegt die Einstellung `Windows Defender Firewall: Domänenprofil` (Richtlinie 31)?
2. Unter welchem Pfad liegt die Einstellung `Windows Defender Firewall: Privates Profil` (Richtlinie 32)?
3. Unter welchem Pfad liegt die Einstellung `Windows Defender Firewall: Öffentliches Profil` (Richtlinie 33)?
4. Welchen Wert empfiehlt das Skript für `Windows Defender Firewall: Domänenprofil`, und welches Ziel hat die Richtlinie?
5. Warum setzt man neue Richtlinien zuerst an einer Pilot-OU?

## Musterlösung

<details>
<summary>Musterlösung anzeigen</summary>

1. `Computerkonfiguration > Windows-Einstellungen > Sicherheitseinstellungen > Windows Defender Firewall mit erweiterter Sicherheit`
2. `Computerkonfiguration > Windows-Einstellungen > Sicherheitseinstellungen > Windows Defender Firewall mit erweiterter Sicherheit`
3. `Computerkonfiguration > Windows-Einstellungen > Sicherheitseinstellungen > Windows Defender Firewall mit erweiterter Sicherheit`
4. Aktiviert; Ziel: Schützt Clients im Unternehmensnetz.
5. Weil eine Einstellung viele Geräte betrifft und ein Fehler sofort alle trifft; im Pilot fallen Nebenwirkungen auf Fachanwendungen, Hardware und Netz auf, bevor es produktiv wird.

**Aufgaben 1 bis 4:** Das Testobjekt ist an die Pilot-OU verknüpft, `gpresult` nennt es unter den angewendeten GPOs, die Einstellungen stehen mit Pfad und Wert im Bericht, und nach dem Zurücknehmen erscheint das Objekt nicht mehr.

</details>

## Erweiterungen

- Setze die übrigen Richtlinien des Moduls (auch Priorität 2) im selben Testobjekt und vergleiche die Berichte.
- Lies die Übungsaufgaben am Ende des Skriptkapitels und bearbeite eine davon im Labor.

## Quellen

- Skript: [skript.md](skript.md), Kapitel zu Modul 04 (Steckbriefe mit Pfad, Einstellung und Empfehlung).
- Maßgeblich ist die aktuelle Dokumentation von Microsoft zu den jeweiligen Richtlinien.
