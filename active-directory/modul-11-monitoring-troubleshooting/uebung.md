# Übung Modul 11: Monitoring und Troubleshooting

| | |
|---|---|
| **Geschätzte Zeit** | 4 bis 6 Stunden (Schätzung, nur Übung) |
| **Umgebung** | Labor `corp.contoso.com`, siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf, nicht erprobt.** Nur in einer isolierten Testumgebung mit erfundenen Daten ausführen, nie in einer produktiven Domäne.

## Lernziele

- Den Zustand der Domäne mit Standardwerkzeugen prüfen.
- Eine Störung methodisch eingrenzen.
- Ein Runbook schreiben.

## Voraussetzungen

`DC01`, `DC02`, `PC01`. Skript Modul 11.

## Hintergrund

Regelmäßige Prüfungen (Replikation, DNS, Dienste, Zeit, SYSVOL, Ereignisse, Speicherplatz) zeigen Abweichungen, bevor Anwender sie bemerken. Bei Störungen hilft die feste Reihenfolge: Netz, Namensauflösung, Zeit, Dienste, Replikation, Anwendung.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **dcdiag** | Tests eines Domain Controllers |
| **repadmin** | Replikation untersuchen |
| **nltest** | DC-Suche und sicherer Kanal |
| **Runbook** | feste Anleitung für einen Fall |

## Material

Ein Prüfblatt `Prüfung | Soll | Ist | Zeitpunkt`.

## Aufgabe

### Aufgabe 1: Morgenprüfung

Führe eine Gesamtprüfung durch und fülle das Prüfblatt.

### Aufgabe 2: Prüfskript

Fasse die Prüfungen in einem Skript mit Ergebnisdatei zusammen.

### Aufgabe 3: Störung eingrenzen

Eine zweite Person baut einen Fehler ein (DNS-Server am Client falsch oder Netlogon auf `DC02` beendet); du findest ihn.

### Aufgabe 4: Runbook

Schreibe ein Runbook „Anmeldung an der Domäne schlägt fehl“.

## Schritt für Schritt

*Erstellt am 03.12.2026, nicht ausgeführt. Mit „laut Microsoft Learn“ gekennzeichnete Wege wurden dort nachgelesen; alle übrigen Menünamen und Befehle sind nicht gegen eine Quelle geprüft.*

### Aufgabe 1: Morgenprüfung

```powershell
dcdiag /q
dcdiag /test:dns /v /f:$env:TEMP\dns.txt
repadmin /replsummary
repadmin /queue
w32tm /monitor
Get-Service NTDS, DNS, Netlogon, KDC, W32Time -ComputerName DC01, DC02 | Format-Table MachineName, Name, Status
Get-WinEvent -FilterHashtable @{LogName='Directory Service'; Level=1,2; StartTime=(Get-Date).AddDays(-1)} -ErrorAction SilentlyContinue
```

`Get-Service -ComputerName` gibt es in Windows PowerShell 5.1.

**Oberfläche:** `eventvwr.msc` → *Anwendungs- und Dienstprotokolle* → *Directory Service*, *DNS Server*, *DFS Replication*.

### Aufgabe 2: Prüfskript

```powershell
$ziel = "$env:TEMP\ad-check-$(Get-Date -Format yyyyMMdd-HHmm).txt"
& {
  '== Replikation'; repadmin /replsummary
  '== dcdiag (nur Fehler)'; dcdiag /q
  '== Dienste'; Get-Service NTDS, DNS, Netlogon, KDC, W32Time | Format-Table Name, Status
  '== Laufwerke'; Get-Volume | Where-Object DriveLetter | Format-Table DriveLetter, SizeRemaining, Size
} *>&1 | Out-File $ziel
notepad $ziel
```

Die Ergebnisdatei enthält Servernamen; nicht veröffentlichen. Eine geplante Aufgabe erst nach manuellem Test einrichten.

### Aufgabe 3: Störung eingrenzen

> [!WARNING]
> Nur im Labor; die eingebaute Änderung notieren.

Fehler einbauen (zweite Person), eine Variante:

```powershell
Set-DnsClientServerAddress -InterfaceAlias 'Ethernet' -ServerAddresses 10.10.0.254
```

```powershell
Stop-Service Netlogon
```

Suche vom Client aus:

```powershell
ipconfig /all
Test-NetConnection 10.10.0.11 -Port 389
Resolve-DnsName -Type SRV _ldap._tcp.dc._msdcs.corp.contoso.com
nltest /dsgetdc:corp.contoso.com /force
nltest /sc_verify:corp.contoso.com
w32tm /stripchart /computer:DC01 /samples:3 /dataonly
```

Rücknahme: DNS-Server des Clients wieder auf `10.10.0.11,10.10.0.12` setzen bzw. `Start-Service Netlogon`. Mit nur einem gestoppten DC kann die Anmeldung weiter funktionieren; das ist ein Teil der Erkenntnis.

*Kontrolle:* `nltest /sc_verify` meldet Erfolg.

### Aufgabe 4: Runbook

1. Auslöser und Abgrenzung (ein Benutzer, ein Rechner, alle?).
2. Prüfschritte in fester Reihenfolge, je mit Befehl und erwartetem Ergebnis.
3. Behebung je Befund, mit Freigabe.
4. Eskalation und Dokumentation.
5. Von einer anderen Person durchspielen lassen.

## Hinweise

- Ein sauberer `dcdiag`-Lauf beweist nicht, dass jede Anwendung funktioniert.

## Kontrollfragen

1. Warum zuerst Namensauflösung und Zeit?
2. Was zeigt `repadmin /replsummary`?
3. Was gehört in ein Runbook?

## Musterlösung

<details>
<summary>Erst nach dem Versuch öffnen</summary>

1. Fast alles Weitere hängt davon ab.
2. Größtes Alter und Fehleranzahl der Replikation je DC.
3. Auslöser, Schritte, erwartete Ergebnisse, Freigaben, Eskalation.

</details>

## Erweiterungen

- Sammle Leistungswerte mit der Leistungsüberwachung (`perfmon.msc`, Objekt *NTDS*) und halte Normalwerte fest.

## Quellen

- Skript zu diesem Modul: [skript.md](skript.md), Quellen siehe [Quellenverzeichnis](../docs/skript-quellenverzeichnis.md).
