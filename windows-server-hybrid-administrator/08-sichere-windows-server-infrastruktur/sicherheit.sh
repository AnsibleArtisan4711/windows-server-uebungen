#!/usr/bin/env bash
# Modul 8: Sichere Windows-Server-Infrastruktur. Modelle mit Python 3 und erfundenen Daten: Härtungsprüfung, Schutzstatus, AD-Sicherheitsprüfung, Erkennung auffälliger Anmeldemuster, Zertifikatsablauf, SMB-Einstellungen, Rechtevergabe (JEA, LAPS), Fehlersuche. Es läuft kein Windows und kein Defender; nichts davon ist ausgeführt.
. "$(dirname "$0")/../lab.sh"
lab_up
step "1. Betriebssystem-Härtung: Ist gegen Soll (erfundene Baseline und Ist-Werte)"
python3 - <<'PY'
soll = {'SMB1': 'aus', 'RDP-Netzwerkauthentifizierung': 'an', 'Dienst Druckwarteschlange auf DC': 'aus', 'Gastkonto': 'aus'}
ist = {'SMB1': 'aus', 'RDP-Netzwerkauthentifizierung': 'an', 'Dienst Druckwarteschlange auf DC': 'an', 'Gastkonto': 'aus'}
for k in soll: print('%-36s soll %-4s ist %-4s %s' % (k, soll[k], ist[k], 'ok' if soll[k] == ist[k] else 'ABWEICHUNG'))
PY
step "2. Schutz für Server: Dienste, Signaturalter, Manipulationsschutz (Statusliste als Modell)"
python3 - <<'PY'
s = [('srv-file1', True, 1, True), ('srv-app2', True, 12, False), ('srv-sql1', False, 90, False)]
for n, aktiv, alter, mschutz in s:
    p = [t for t, c in [('Schutz aus', not aktiv), ('Signaturen älter als 3 Tage', alter > 3), ('Manipulationsschutz aus', not mschutz)] if c]
    print('%-10s %s' % (n, '; '.join(p) or 'ok'))
PY
step "3. AD-DS-Sicherheit: Konten mit auffälligen Eigenschaften (erfundene Konten)"
python3 - <<'PY'
k = [('anna', dict(neverexp=False, delegiert=False, spn=False, alt=10)), ('svc-old', dict(neverexp=True, delegiert=True, spn=True, alt=900)), ('ben', dict(neverexp=True, delegiert=False, spn=False, alt=30))]
for n, a in k:
    p = [t for t, c in [('Kennwort läuft nie ab', a['neverexp']), ('uneingeschränkte Delegierung', a['delegiert']), ('Dienstprinzipalname (angreifbar)', a['spn']), ('Kennwort sehr alt', a['alt'] > 365)] if c]
    print('%-8s %s' % (n, '; '.join(p) or 'ok'))
PY
step "4. Identitätsschutz: auffällige Anmeldefolgen erkennen (Modell: viele Fehlversuche, dann Erfolg)"
python3 - <<'PY'
ereignisse = [('anna', 'fehl')] * 9 + [('anna', 'ok')] + [('ben', 'ok'), ('ben', 'fehl')]
from collections import defaultdict
f = defaultdict(int)
for u, e in ereignisse:
    if e == 'fehl': f[u] += 1
    elif f[u] >= 5: print('ALARM:', u, 'Erfolg nach', f[u], 'Fehlversuchen')
PY
echo "Der echte Dienst (Defender for Identity) wertet Sensoren an den Domänencontrollern aus; hier ist nur die Grundidee eines Musters gezeigt."
step "5. PKI und TLS: Zertifikate nach Restlaufzeit ordnen (erfundene Zertifikate, Stichtag 2026-11-28)"
python3 - <<'PY'
import datetime as d
heute = d.date(2026, 11, 28)
z = [('web.lab.example', d.date(2026, 12, 10)), ('ldap.lab.example', d.date(2027, 6, 1)), ('alt.lab.example', d.date(2026, 10, 1))]
for n, ende in sorted(z, key=lambda x: x[1]):
    t = (ende - heute).days; print('%-18s %4d Tage %s' % (n, t, 'ABGELAUFEN' if t < 0 else ('bald erneuern' if t < 30 else 'ok')))
PY
step "6. SMB- und IPsec-Sicherheit: Einstellungen je Server vergleichen (Modell)"
python3 - <<'PY'
e = {'srv-file1': dict(signatur=True, verschluesselung=True), 'srv-app2': dict(signatur=False, verschluesselung=False)}
for s, w in e.items(): print('%-10s Signatur %-5s Verschlüsselung %-5s' % (s, w['signatur'], w['verschluesselung']))
PY
echo "Welche Einstellung wann sinnvoll ist, hängt von Geräten und Leistung ab; das ist Fachwissen und wurde nicht ausgeführt."
step "7. JEA und LAPS: eingeschränkte Verwaltung und wechselnde lokale Kennwörter (Modell)"
python3 - <<'PY'
erlaubt = {'helpdesk': ['Restart-Service', 'Get-Service']}
for r, c in [('helpdesk', 'Restart-Service'), ('helpdesk', 'Remove-Item')]: print('%-9s %-16s -> %s' % (r, c, 'erlaubt' if c in erlaubt[r] else 'abgelehnt'))
import secrets, string
print('Beispiel eines zufälligen lokalen Kennworts (nur Länge, kein Wert gespeichert):', len(''.join(secrets.choice(string.ascii_letters + string.digits) for _ in range(20))), 'Zeichen')
PY
echo "Eine Sitzungskonfiguration mit eingeschränkten Befehlen (JEA) und wechselnde lokale Kennwörter (LAPS) sind Fachwissen; die Befehlsliste ist ein Beispiel."
step "8. Fehlersuche Sicherheit: Prüfreihenfolge"
python3 - <<'PY'
for s, p in [('Server meldet „nicht konform“', 'welche Einstellung, Ursache (Richtlinie gegen lokale Änderung)'), ('Zertifikatsfehler beim Verbinden', 'Name, Laufzeit, Kette, vertrauenswürdige Stelle'), ('Alarm zu Anmeldungen', 'Quelle, Konto, Zeitraum, Sperre und Kennwort-Wechsel')]: print('%-36s -> %s' % (s, p))
PY
