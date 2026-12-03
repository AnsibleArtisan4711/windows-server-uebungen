# Übung Modul 06: FSMO-Rollen, Global Catalog und DC-Betrieb

| | |
|---|---|
| **Geschätzte Zeit** | 4 bis 6 Stunden (Schätzung, nur Übung) |
| **Umgebung** | Labor `corp.contoso.com`, siehe [werkzeuge-einrichten.md](../werkzeuge-einrichten.md) |

> [!WARNING]
> **Entwurf, nicht erprobt.** Nur in einer isolierten Testumgebung mit erfundenen Daten ausführen, nie in einer produktiven Domäne.

## Lernziele

- Rolleninhaber finden und Rollen geordnet übertragen.
- Global Catalog, SYSVOL-Replikation und Zeitdienst prüfen.
- Einen DC geplant warten.

## Voraussetzungen

`DC01` und `DC02`. Skript Modul 06.

## Hintergrund

Die meisten Änderungen kann jeder DC annehmen. Fünf Aufgaben hat immer nur einer (FSMO): zwei je Forest (Schema Master, Domain Naming Master), drei je Domäne (PDC-Emulator, RID Master, Infrastructure Master). **Übertragen** setzt einen erreichbaren Inhaber voraus; **übernehmen** (Seize) ist nur bei dauerhaftem Ausfall erlaubt, und der alte DC darf danach nicht mehr ins Netz.

## Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| **PDC-Emulator** | u. a. Zeitquelle der Domäne und Ziel für Kennwortprüfungen |
| **RID Master** | vergibt Nummernblöcke für neue SIDs |
| **GC** | Teilkopie aller Domänen des Forests |
| **DFSR** | repliziert SYSVOL |

## Material

Wartungsfall: `DC01` soll für ein Wochenende abgeschaltet werden.

## Aufgabe

### Aufgabe 1: Bestandsaufnahme

Dokumentiere Rolleninhaber und globale Kataloge.

### Aufgabe 2: Rollen übertragen

Übertrage alle fünf Rollen nach `DC02` und zurück.

### Aufgabe 3: Zeit und SYSVOL

Prüfe die Zeithierarchie und den Stand von SYSVOL.

### Aufgabe 4: Wartungsplan

Schreibe und teste den Ablauf für die Abschaltung von `DC01`.

## Schritt für Schritt

*Erstellt am 03.12.2026, nicht ausgeführt. Mit „laut Microsoft Learn“ gekennzeichnete Wege wurden dort nachgelesen; alle übrigen Menünamen und Befehle sind nicht gegen eine Quelle geprüft.*

> [!WARNING]
> Kein Seize in dieser Übung.

### Aufgabe 1: Bestandsaufnahme

```powershell
netdom query fsmo
Get-ADDomainController -Filter * | Select-Object Name, IsGlobalCatalog, OperationMasterRoles
```

**Oberfläche:** `dsa.msc` → Rechtsklick Domäne → *Betriebsmaster* (RID, PDC, Infrastruktur); `domain.msc` → Rechtsklick auf den obersten Knoten → *Betriebsmaster* (Domänennamen); für den Schema Master zuerst `regsvr32 schmmgmt.dll`, dann `mmc` mit dem Snap-In *Active Directory-Schema*.

### Aufgabe 2: Rollen übertragen

```powershell
repadmin /replsummary
Move-ADDirectoryServerOperationMasterRole -Identity DC02 -OperationMasterRole PDCEmulator, RIDMaster, InfrastructureMaster, SchemaMaster, DomainNamingMaster
netdom query fsmo
```

Das Konto braucht dafür auch die Rechte für Schema- und Organisationsebene. Zurück mit `-Identity DC01`.

**Oberfläche:** In den Dialogen aus Aufgabe 1 zuvor auf den Ziel-DC wechseln (Rechtsklick → *Domänencontroller ändern*), dann *Ändern*.

*Kontrolle:* `netdom query fsmo` nennt den neuen Inhaber, auch auf dem anderen DC.

### Aufgabe 3: Zeit und SYSVOL

```powershell
w32tm /query /source
w32tm /query /status
w32tm /monitor
Get-SmbShare SYSVOL, NETLOGON
dfsrmig /getmigrationstate
Get-WinEvent -FilterHashtable @{LogName='DFS Replication'; Level=2,3} -MaxEvents 20
dcdiag /test:sysvolcheck /test:advertising
```

SYSVOL-Test: Eine Textdatei in `\\DC01\NETLOGON` anlegen, nach kurzer Zeit `\\DC02\NETLOGON` prüfen, dann löschen.

**Oberfläche (GC):** `dssite.msc` → Site → *Servers* → DC → Rechtsklick *NTDS Settings* → *Eigenschaften* → *Globaler Katalog* (nur ansehen).

### Aufgabe 4: Wartungsplan

1. Plan schreiben: Prüfungen vorher, Rollenübertragung, DNS-Einträge der Clients, Abschalten, Prüfungen währenddessen, Rückweg.
2. Testen: Rollen nach `DC02`, `DC01` herunterfahren.
3. Auf einem Client:

```powershell
ipconfig /all
nltest /dsgetdc:corp.contoso.com /force
gpupdate /force
```

4. `DC01` starten, `repadmin /replsummary`, Rollen zurück.

*Kontrolle:* Anmeldung und Richtlinien funktionieren ohne `DC01`. Wenn nicht: DNS-Server des Clients prüfen.

## Hinweise

- Rollenübertragung ist keine Datensicherung.

## Kontrollfragen

1. Wann ist Seize zulässig?
2. Welcher DC braucht eine externe Zeitquelle?
3. Was merkst du zuerst, wenn der RID Master lange fehlt?

## Musterlösung

<details>
<summary>Erst nach dem Versuch öffnen</summary>

1. Wenn der Inhaber dauerhaft verloren ist.
2. Der PDC-Emulator der Stammdomäne.
3. Erst wenn ein DC seinen Nummernblock verbraucht hat, lassen sich dort keine Objekte mit SID mehr anlegen.

</details>

## Erweiterungen

- Richte im Labor die Zeitquelle des PDC-Emulators nach Skript 6.9 ein und prüfe die Wirkung.

## Quellen

- Skript zu diesem Modul: [skript.md](skript.md), Quellen siehe [Quellenverzeichnis](../docs/skript-quellenverzeichnis.md).
