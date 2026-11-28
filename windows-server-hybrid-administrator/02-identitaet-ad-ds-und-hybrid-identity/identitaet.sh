#!/usr/bin/env bash
# Modul 2: Identitätsinfrastruktur mit AD DS und Hybrid Identity. Modelle mit Python 3 und erfundenen Daten: Verzeichnisstruktur, Voraussetzungen für einen neuen Domänencontroller, FSMO-Rollen, Standorte und Replikation, Vertrauensstellungen, Hybrid-Synchronisation. Es läuft kein Active Directory; nichts davon ist auf Windows ausgeführt.
. "$(dirname "$0")/../lab.sh"
lab_up
step "1. AD-DS-Architektur: Wald, Domänen, Standorte als Baum (erfundene Namen)"
python3 - <<'PY'
wald = {'lab.example': {'eu.lab.example': {}, 'us.lab.example': {}}}
def zeige(b, e=0):
    for k, v in b.items(): print('  ' * e + k); zeige(v, e + 1)
zeige(wald)
print('Domänen im Wald:', 3, '- Schema und Konfiguration gelten für den ganzen Wald, Benutzer und Computer je Domäne.')
PY
step "2. Domänencontroller bereitstellen: Voraussetzungen vor der Heraufstufung prüfen (Checkliste als Modell)"
python3 - <<'PY'
v = {'Statische IP-Adresse': True, 'DNS-Server zeigt auf einen vorhandenen DNS der Domäne': True, 'Zeit der Quelle abweichend < 5 Minuten': False, 'Konto mit passender Berechtigung': True, 'Namensauflösung der Domäne': True}
for k, a in v.items(): print('%-58s %s' % (k, 'ok' if a else 'FEHLT'))
print('Heraufstufung sinnvoll:', all(v.values()))
PY
echo "Die Liste fasst bekannte Voraussetzungen als Beispiel zusammen; die Toleranz (5 Minuten) entspricht der Standardeinstellung von Kerberos nach meinem Fachwissen und wurde nicht geprüft."
step "3. FSMO-Rollen und Globaler Katalog: wer hält welche Rolle, was fällt bei Ausfall aus?"
python3 - <<'PY'
rollen = {'Schemamaster': ('Wald', 'dc1'), 'Domänennamenmaster': ('Wald', 'dc1'), 'PDC-Emulator': ('Domäne', 'dc2'), 'RID-Master': ('Domäne', 'dc2'), 'Infrastrukturmaster': ('Domäne', 'dc3')}
for r, (s, h) in rollen.items(): print('%-20s Gültigkeit %-8s Halter %s' % (r, s, h))
ausfall = 'dc2'
print('Bei Ausfall von', ausfall, 'betroffen:', [r for r, (s, h) in rollen.items() if h == ausfall])
PY
echo "Fünf FSMO-Rollen (zwei je Wald, drei je Domäne) sind Fachwissen. Das Übertragen und Übernehmen der Rollen wurde nicht ausgeführt."
step "4. RODC: was darf ein schreibgeschützter Controller zwischenspeichern? (Kennwortrichtlinie als Modell)"
python3 - <<'PY'
erlaubt = {'filiale-user-01', 'filiale-user-02'}; abgelehnt = {'dom-admin', 'filiale-admin'}
for u in ['filiale-user-01', 'dom-admin', 'filiale-admin', 'zentrale-user-07']:
    print('%-18s %s' % (u, 'darf zwischenspeichern' if u in erlaubt else ('abgelehnt (Schutz)' if u in abgelehnt else 'nicht auf der Liste')))
PY
step "5. Standorte und Replikation: Kosten und Weg einer Änderung (kürzester Weg über Standortverknüpfungen)"
python3 - <<'PY'
import heapq
v = {'Zentrale': {'Filiale1': 100, 'Filiale2': 200}, 'Filiale1': {'Zentrale': 100, 'Filiale2': 50}, 'Filiale2': {'Zentrale': 200, 'Filiale1': 50}}
def weg(a, b):
    d = {a: 0}; vor = {}; q = [(0, a)]
    while q:
        c, n = heapq.heappop(q)
        for m, k in v[n].items():
            if c + k < d.get(m, 1e9): d[m] = c + k; vor[m] = n; heapq.heappush(q, (c + k, m))
    p = [b]
    while p[-1] != a: p.append(vor[p[-1]])
    return d[b], p[::-1]
print('Zentrale -> Filiale2: Kosten %d über %s' % weg('Zentrale', 'Filiale2'))
PY
echo "Die Kosten der Standortverknüpfungen sind erfunden. Das Modell zeigt nur die Wegewahl; die Replikationstopologie von AD DS wird von einem eigenen Dienst berechnet."
step "6. Vertrauensstellungen: Richtung und Transitivität (wer darf auf wen zugreifen)"
python3 - <<'PY'
t = [('lab.example', 'eu.lab.example', 'Eltern-Kind, transitiv'), ('lab.example', 'partner.example', 'Forest-Trust, einseitig, transitiv im Wald')]
for a, b, art in t: print('%-14s vertraut/wird vertraut %-18s %s' % (a, b, art))
print('Einseitig: Benutzer des vertrauten Waldes können auf Ressourcen des vertrauenden zugreifen, nicht umgekehrt (Fachwissen).')
PY
step "7. Hybrid Identity: Synchronisation lokales Verzeichnis zu Cloud-Verzeichnis, Filter nach Organisationseinheit (Modell)"
python3 - <<'PY'
objekte = [('anna', 'OU=Mitarbeiter'), ('ben', 'OU=Mitarbeiter'), ('svc-backup', 'OU=Dienste'), ('test01', 'OU=Test')]
sync = {'OU=Mitarbeiter'}
for n, ou in objekte: print('%-12s %-16s %s' % (n, ou, 'wird synchronisiert' if ou in sync else 'bleibt lokal'))
PY
echo "Welche Objekte in die Cloud gehen, steuert man mit Filtern; Dienstkonten und Testkonten oft nicht. Verfahren zur Anmeldung (Kennworthash, Passthrough, Föderation) sind Fachwissen und wurden nicht ausgeführt."
step "8. Fehlersuche Identität: Symptom zu Prüfschritt"
python3 - <<'PY'
f = [('Replikation hängt', 'Zeit, DNS-Einträge, Standortverknüpfung, Firewall zwischen den Controllern'), ('Anmeldung am Standort langsam', 'Zuordnung der Subnetze zu Standorten'), ('Synchronisation fehlt für ein Objekt', 'Filter, Attribute, Fehlerbericht des Synchronisierungsdienstes')]
for s, p in f: print('%-36s -> %s' % (s, p))
PY
