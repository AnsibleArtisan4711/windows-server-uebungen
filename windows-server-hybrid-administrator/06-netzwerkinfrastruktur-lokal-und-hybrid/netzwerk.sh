#!/usr/bin/env bash
# Modul 6: Netzwerkinfrastruktur lokal und hybrid. Modelle mit Python 3 (ipaddress) und erfundenen Daten: Adressplan, DHCP-Bereiche, DNS-Auflösung, IPAM-Prüfung, Firewall-Regelprüfung, Hybrid-Anbindung, Remotezugriff, Fehlersuche. Es läuft kein Windows-DHCP, kein DNS-Server von Windows und kein Azure; nichts davon ist ausgeführt.
. "$(dirname "$0")/../lab.sh"
lab_up
step "1. IP-Adressierung und Routing: Zielnetz und nächster Hop bestimmen (längste Übereinstimmung)"
python3 - <<'PY'
import ipaddress as ip
r = [('10.0.0.0/8', 'Gateway A'), ('10.20.0.0/16', 'Gateway B'), ('0.0.0.0/0', 'Standard')]
def hop(d): return max((n for n in r if ip.ip_address(d) in ip.ip_network(n[0])), key=lambda n: ip.ip_network(n[0]).prefixlen)[1]
for d in ['10.20.5.9', '10.1.1.1', '8.8.8.8']: print('%-10s -> %s' % (d, hop(d)))
PY
step "2. DHCP: Bereich, Ausschlüsse und Reservierungen (Kapazitätsrechnung)"
python3 - <<'PY'
import ipaddress as ip
n = ip.ip_network('10.20.1.0/24'); hosts = list(n.hosts())
ausschluss = hosts[:10]; reserv = 5; frei = len(hosts) - len(ausschluss) - reserv
print('Nutzbare Adressen', len(hosts), '- Ausschluss', len(ausschluss), '- Reservierungen', reserv, '= im Bereich verteilbar', frei)
print('Bei 180 Geräten und 8 Tagen Leihdauer: Auslastung %.0f %%' % (180 / frei * 100))
PY
echo "Die Teilung der Adressbereiche zwischen zwei Servern (Failover) wurde nicht ausgeführt. Leihdauer und Auslastung sind Beispiele."
step "3. DNS: Auflösung mit Zonen und Weiterleitung (Modell)"
python3 - <<'PY'
zonen = {'lab.example': {'srv1': '10.20.1.10', 'dc1': '10.20.1.2'}}
def lies(n):
    for z, e in zonen.items():
        if n.endswith('.' + z): return e.get(n[:-len(z) - 1], 'NXDOMAIN')
    return 'Weiterleitung an externen Resolver'
for n in ['srv1.lab.example', 'xyz.lab.example', 'www.beispiel.test']: print('%-22s -> %s' % (n, lies(n)))
PY
step "4. IPAM: Adressräume auf Überschneidung prüfen (erfundene Liste)"
python3 - <<'PY'
import ipaddress as ip, itertools
n = {'Zentrale': '10.20.0.0/16', 'Filiale': '10.20.5.0/24', 'Azure-Netz': '10.30.0.0/16'}
for (a, x), (b, y) in itertools.combinations(n.items(), 2):
    if ip.ip_network(x).overlaps(ip.ip_network(y)): print('ÜBERSCHNEIDUNG:', a, x, 'und', b, y)
PY
step "5. Windows-Firewall: Regelwerk prüfen (Profile, Richtung, Aktion; Modell)"
python3 - <<'PY'
r = [('RDP', 'Eingehend', 'Zulassen', 'Domäne'), ('RDP', 'Eingehend', 'Zulassen', 'Öffentlich'), ('SMB', 'Eingehend', 'Zulassen', 'Domäne')]
for n, d, a, p in r: print('%-4s %-9s %-8s Profil %-10s %s' % (n, d, a, p, 'PRÜFEN: im öffentlichen Profil offen' if p == 'Öffentlich' else 'ok'))
PY
echo "Die drei Profile Domäne, Privat und Öffentlich sind Fachwissen; die Regeln sind erfunden."
step "6. Hybrid-Anbindung: Optionen gegenüberstellen (Fachwissen, Zahlen erfunden)"
python3 - <<'PY'
o = [('Site-to-Site-VPN', 'über das Internet', 'günstig', 'wechselnde Latenz'), ('Standleitung zur Cloud', 'private Leitung', 'teuer', 'planbare Latenz')]
for r in o: print('%-24s %-18s %-8s %s' % r)
PY
step "7. Remotezugriff (RRAS): Benutzer, Methode und Zielnetz (Berechtigungsmodell)"
python3 - <<'PY'
zug = {'anna': ['10.20.1.0/24'], 'ben': []}
for u in ['anna', 'ben']: print('%-5s Zielnetze: %s' % (u, zug[u] or 'kein Zugriff'))
PY
step "8. Fehlersuche Netzwerk: Prüfreihenfolge"
python3 - <<'PY'
for i, s in enumerate(['Adresse, Maske, Gateway des Clients', 'Ping auf das Gateway', 'Namensauflösung (Name gegen Adresse)', 'Route zum Ziel und zurück', 'Firewall am Ziel und auf dem Weg'], 1): print(i, s)
PY
