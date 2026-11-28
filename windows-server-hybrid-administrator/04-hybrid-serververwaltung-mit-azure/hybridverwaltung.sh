#!/usr/bin/env bash
# Modul 4: Hybrid-Serververwaltung mit Azure-Diensten. Modelle mit Python 3 und erfundenen Daten: Verwaltungsweg, Remoting, Arc-Inventar, Richtlinienprüfung, Update-Wellen, Protokollabfrage, Sicherheitsempfehlungen, Fehlersuche. Es läuft kein Windows, kein Azure und kein Arc; nichts davon ist ausgeführt.
. "$(dirname "$0")/../lab.sh"
lab_up
step "1. Verwaltungsweg: Server, Ziel und Zugang für das Verwaltungswerkzeug (Modell)"
python3 - <<'PY'
s = [('srv-dc1', 'lokal', 'Verwaltungsnetz'), ('srv-file1', 'lokal', 'Verwaltungsnetz'), ('vm-az-web1', 'Azure', 'Azure-Verbindung')]
for n, ort, weg in s: print('%-12s %-7s Zugang über %s' % (n, ort, weg))
PY
echo "Windows Admin Center ist ein Webwerkzeug für die Verwaltung; die Einrichtung und die Anbindung an Azure wurden nicht ausgeführt."
step "2. PowerShell-Remoting als Modell: ein Auftrag an viele Server, Ergebnis je Server sammeln"
python3 - <<'PY'
from concurrent.futures import ThreadPoolExecutor
server = ['srv1', 'srv2', 'srv3', 'srv4']
def auftrag(s): return (s, 'Fehler: nicht erreichbar' if s == 'srv3' else 'ok: Dienst läuft')
with ThreadPoolExecutor(4) as ex:
    for s, r in sorted(ex.map(auftrag, server)): print('%-6s %s' % (s, r))
PY
echo "Beim Remoting zählen Erreichbarkeit, Authentifizierung und Berechtigung; ein Fehler eines Servers bricht die anderen nicht ab, wenn der Auftrag das so vorsieht (Fachwissen)."
step "3. Azure Arc: Inventar lokaler Server mit Zustand der Verbindung (erfundene Server)"
python3 - <<'PY'
inv = [('srv-file1', 'Windows Server 2022', 'verbunden', 3), ('srv-app2', 'Windows Server 2019', 'getrennt', 45), ('srv-sql1', 'Windows Server 2022', 'verbunden', 1)]
print('%-10s %-22s %-10s %s' % ('Server', 'System', 'Status', 'Tage seit letztem Kontakt'))
for r in inv: print('%-10s %-22s %-10s %d' % r)
print('Server ohne Kontakt seit mehr als 7 Tagen:', [r[0] for r in inv if r[3] > 7])
PY
step "4. Richtlinien für Gastkonfiguration: Soll gegen Ist je Server (Modell, erfundene Regel)"
python3 - <<'PY'
regel = 'Zeitdienst läuft'; ist = {'srv-file1': True, 'srv-app2': False, 'srv-sql1': True}
for s, ok in ist.items(): print('%-10s %-18s %s' % (s, regel, 'konform' if ok else 'NICHT KONFORM'))
print('Konformität: %d von %d' % (sum(ist.values()), len(ist)))
PY
echo "Azure Policy mit Gastkonfiguration prüft Einstellungen im Betriebssystem; der Auswertungsweg (Prüfen, Melden, Korrigieren) wurde nicht ausgeführt."
step "5. Update-Verwaltung: Wellen mit Wartungsfenster und Neustartbedarf (Planungsmodell)"
python3 - <<'PY'
wellen = [('Test', ['srv-test1'], 'Di 20:00'), ('Standard', ['srv-file1', 'srv-app2'], 'Sa 22:00'), ('Kritisch', ['srv-sql1'], 'So 02:00')]
for n, s, f in wellen: print('%-9s %-24s Fenster %s' % (n, ', '.join(s), f))
print('Reihenfolge: erst Test, dann Standard, zuletzt kritische Server; nach jeder Welle prüfen.')
PY
step "6. Protokolle abfragen: Ereignisse nach Schweregrad zählen (Modell mit erfundenen Zeilen)"
python3 - <<'PY'
import collections
z = ['Fehler dc1', 'Warnung srv2', 'Fehler srv2', 'Info dc1', 'Fehler srv2']
c = collections.Counter(x.split()[0] for x in z); print(dict(c))
c2 = collections.Counter(x.split()[1] for x in z if x.startswith('Fehler')); print('Fehler je Server:', dict(c2))
PY
echo "Die Abfragesprache für Log Analytics (KQL) und die Anbindung wurden nicht ausgeführt; das Modell zeigt nur Zählen und Gruppieren."
step "7. Defender for Cloud: Empfehlungen nach Schweregrad ordnen (erfundene Liste)"
python3 - <<'PY'
e = [('Endpoint-Schutz fehlt', 'hoch', 'srv-app2'), ('Updates fehlen', 'mittel', 'srv-app2'), ('Port 3389 offen', 'hoch', 'vm-az-web1')]
for a, s, w in sorted(e, key=lambda x: x[1] != 'hoch'): print('%-26s %-8s %s' % (a, s, w))
PY
step "8. Fehlersuche Hybridverwaltung: Symptom zu Prüfschritt"
python3 - <<'PY'
for s, p in [('Server erscheint nicht in der Cloud-Ansicht', 'Agent läuft, ausgehender Zugang, Registrierungsfehler im Protokoll'), ('Richtlinie meldet nie', 'Erweiterung installiert, Identität des Servers, Zeit'), ('Updates werden nicht angeboten', 'Zuweisung zum Wartungsplan, Scanzeitpunkt')]: print('%-45s -> %s' % (s, p))
PY
