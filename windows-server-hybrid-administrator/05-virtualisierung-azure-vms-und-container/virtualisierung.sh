#!/usr/bin/env bash
# Modul 5: Virtualisierung, Azure-VMs und Container. Modelle mit Python 3 und erfundenen Daten: Hostkapazität, VM-Konfiguration, virtuelle Switches, Prüfpunkte, Azure-VM-Größen, Migrationsplan, Container-Schichten, Fehlersuche. Es läuft kein Hyper-V, kein Azure und kein Container; nichts davon ist auf Windows ausgeführt.
. "$(dirname "$0")/../lab.sh"
lab_up
step "1. Hyper-V-Grundlagen: Kapazität eines Hosts gegen die geplanten VMs (erfundene Zahlen)"
python3 - <<'PY'
host = dict(kerne=16, ram=128)
vms = [('dc1', 2, 4), ('file1', 4, 16), ('sql1', 8, 48), ('app1', 4, 16)]
ram = sum(v[2] for v in vms); vc = sum(v[1] for v in vms)
print('RAM %d von %d GB (Reserve %d GB), virtuelle Kerne %d auf %d echten Kernen (Verhältnis %.1f:1)' % (ram, host['ram'], host['ram'] - ram, vc, host['kerne'], vc / host['kerne']))
PY
echo "Die Überbuchung der Kerne ist üblich, die des Speichers heikel; der Host braucht eigene Reserve. Die Zahlen sind Beispiele."
step "2. VM-Konfiguration: Generation, Speichertyp, Startreihenfolge (Konfigurationsprüfung als Modell)"
python3 - <<'PY'
vms = [dict(n='dc1', gen=2, ram='statisch', start=1), dict(n='sql1', gen=2, ram='dynamisch', start=3), dict(n='alt1', gen=1, ram='statisch', start=4)]
for v in vms:
    hinw = []
    if v['n'].startswith('sql') and v['ram'] == 'dynamisch': hinw.append('Datenbank: statischen Speicher erwägen')
    if v['gen'] == 1: hinw.append('Generation 1: kein Secure Boot')
    print('%-6s Gen %d %-9s Start %d %s' % (v['n'], v['gen'], v['ram'], v['start'], '; '.join(hinw) or 'ok'))
PY
step "3. Virtuelle Switches: Typ und Erreichbarkeit (extern, intern, privat)"
python3 - <<'PY'
t = {'extern': ('VM-VM', 'VM-Host', 'VM-Netz außen'), 'intern': ('VM-VM', 'VM-Host'), 'privat': ('VM-VM',)}
for k, v in t.items(): print('%-8s erreichbar: %s' % (k, ', '.join(v)))
PY
echo "Das Laborziel (private Switches für Übungsnetze) entspricht dem Typ „privat“ oder „intern“. Die Typen sind Fachwissen."
step "4. Prüfpunkte und Wiederherstellung: Kette der Differenzfestplatten (Modell)"
python3 - <<'PY'
ketten = ['basis.vhdx', 'p1.avhdx', 'p2.avhdx', 'aktuell.avhdx']
print(' -> '.join(ketten)); print('Lesen läuft durch die ganze Kette, Schreiben nur in die letzte Datei. Länge:', len(ketten) - 1, 'Differenzen')
print('Prüfpunkte in Produktion nur kurz halten: lange Ketten kosten Leistung und Platz (Fachwissen).')
PY
step "5. Azure-VMs: Größe wählen nach Bedarf (erfundene Größenreihe)"
python3 - <<'PY'
g = [('klein', 2, 8, 70), ('mittel', 4, 16, 140), ('gross', 8, 32, 280)]
bedarf = dict(kerne=3, ram=12)
for n, c, r, p in g:
    if c >= bedarf['kerne'] and r >= bedarf['ram']: print('Passend:', n, '(%d Kerne, %d GB, Preis je Monat %d EUR - erfunden)' % (c, r, p)); break
PY
echo "Größen, Namen und Preise von Azure sind hier erfunden; die echten Reihen stehen in der Microsoft-Dokumentation."
step "6. VM-Migration: Reihenfolge und Abhängigkeiten (topologische Ordnung)"
python3 - <<'PY'
abh = {'dc1': [], 'sql1': ['dc1'], 'app1': ['sql1', 'dc1'], 'web1': ['app1']}
reihe = []; offen = dict(abh)
while offen:
    bereit = sorted(k for k, v in offen.items() if all(x in reihe for x in v)); reihe += bereit
    for k in bereit: del offen[k]
print('Migrationsreihenfolge:', ' -> '.join(reihe))
PY
step "7. Windows-Container: Schichten und Wiederverwendung (Modell der Abbild-Schichten, erfundene Größen)"
python3 - <<'PY'
s = [('Basis-Betriebssystem', 280), ('Laufzeit', 150), ('Anwendung', 20)]
print('Abbild gesamt:', sum(x for _, x in s), 'MB; zweites Abbild mit anderer Anwendung teilt', s[0][1] + s[1][1], 'MB.')
print('Die Version des Container-Basisabbilds muss zum Host passen (Fachwissen, nicht ausgeführt).')
PY
step "8. Fehlersuche Rechenleistung: Symptom zu Prüfschritt"
python3 - <<'PY'
for s, p in [('VM startet nicht', 'freier Speicher am Host, Pfad der virtuellen Festplatte, Protokoll'), ('VM ohne Netz', 'Switch-Zuordnung, VLAN-Kennung, Adapter in der VM'), ('VM langsam', 'Überbuchung, Speicherlatenz, Prüfpunkte')]: print('%-20s -> %s' % (s, p))
PY
