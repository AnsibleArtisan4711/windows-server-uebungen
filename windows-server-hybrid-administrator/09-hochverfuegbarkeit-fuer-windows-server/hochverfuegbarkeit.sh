#!/usr/bin/env bash
# Modul 9: Hochverfügbarkeit für Windows Server. Modelle mit Python 3 und erfundenen Daten: Cluster-Ausfalltoleranz, Validierungsprüfliste, Quorum-Rechnung, Rollenverteilung, Update-Wellen, Speicher-Direkt-Kapazität, Replikation, Fehlersuche. Es läuft kein Failover-Cluster und kein Windows; nichts davon ist ausgeführt.
. "$(dirname "$0")/../lab.sh"
lab_up
step "1. Failover-Cluster: Last nach Ausfall eines Knotens (Reserve-Rechnung, erfundene Zahlen)"
python3 - <<'PY'
knoten = 3; last_je_knoten = 60
gesamt = knoten * last_je_knoten
print('Last je Knoten %d %%; nach Ausfall eines Knotens je Restknoten %.0f %%' % (last_je_knoten, gesamt / (knoten - 1)))
print('N+1: bei Knotenlast über %.0f %% reicht die Reserve nicht.' % (100 * (knoten - 1) / knoten))
PY
step "2. Cluster-Validierung: Prüfliste mit Ergebnis je Bereich (Modell)"
python3 - <<'PY'
p = {'Netzwerk: zwei unabhängige Pfade': 'bestanden', 'Speicher: alle Knoten sehen die Datenträger': 'bestanden', 'Systemkonfiguration: gleiche Updates': 'Warnung', 'Inventar: gleiche Treiber': 'bestanden'}
for k, v in p.items(): print('%-48s %s' % (k, v))
print('Cluster erstellen sinnvoll:', all(v != 'fehlgeschlagen' for v in p.values()), '(Warnungen prüfen)')
PY
step "3. Quorum und Zeuge: überlebt der Cluster den Ausfall? (Mehrheitsrechnung)"
python3 - <<'PY'
def ueberlebt(knoten, zeuge, ausfall_k, ausfall_z=False):
    stimmen = knoten + (1 if zeuge else 0); da = knoten - ausfall_k + (1 if zeuge and not ausfall_z else 0)
    return da > stimmen / 2
for k, z, a, az in [(2, False, 1, False), (2, True, 1, False), (3, False, 1, False), (4, True, 2, False), (4, False, 2, False)]:
    print('%d Knoten, Zeuge %-5s, Ausfall von %d Knoten -> %s' % (k, z, a, 'läuft' if ueberlebt(k, z, a, az) else 'verliert Quorum'))
PY
echo "Die Mehrheitsregel ist vereinfacht (dynamisches Quorum und Zeugentypen wurden nicht modelliert); sie zeigt, warum zwei Knoten einen Zeugen brauchen."
step "4. Geclusterte Rollen: Verteilung nach Besitzer und bevorzugtem Knoten (Modell)"
python3 - <<'PY'
rollen = {'SQL': 'k1', 'Datei': 'k2', 'Web': 'k3'}; aus = 'k2'
neu = {r: ('k1' if k == aus else k) for r, k in rollen.items()}; print('Vorher', rollen); print('Nach Ausfall von', aus, neu)
PY
step "5. Clusterfähiges Aktualisieren: Knoten nacheinander, immer genug Knoten online (Planungsmodell)"
python3 - <<'PY'
k = ['k1', 'k2', 'k3']
for i, x in enumerate(k, 1): print('Lauf %d: %s entleeren, aktualisieren, neu starten, zurück; online: %s' % (i, x, ', '.join(y for y in k if y != x)))
PY
step "6. Direkte Speicherplätze: nutzbare Kapazität bei Spiegelung über mehrere Knoten (Rechnung)"
python3 - <<'PY'
knoten = 4; tb = 8
roh = knoten * tb; print('Roh', roh, 'TB; dreifach gespiegelt nutzbar etwa', round(roh / 3, 1), 'TB; abzüglich Reserve für Reparatur ein Laufwerk je Knoten:', round((roh - knoten * 1) / 3, 1), 'TB')
PY
echo "Die Reserve und die Spiegelungsart sind Annahmen; Mindestzahl von Knoten und Datenträgern wurde nicht geprüft."
step "7. Speicherreplikation: RPO bei synchroner und asynchroner Kopie (Rechnung)"
python3 - <<'PY'
for art, rpo in [('synchron', '0 (kein Datenverlust, Latenz zählt)'), ('asynchron', 'Verzögerung der Kopie, hier 30 s im Beispiel')]: print('%-10s RPO %s' % (art, rpo))
PY
step "8. Fehlersuche Hochverfügbarkeit: Prüfreihenfolge"
python3 - <<'PY'
for s, p in [('Rolle bleibt „Offline“', 'abhängige Ressourcen, Datenträger, Netzwerkname'), ('Cluster verliert Quorum', 'Knotenanzahl, Zeuge, Netzwerk zwischen den Knoten'), ('Knoten wird aus dem Cluster entfernt', 'Heartbeat-Netz, Zeitüberschreitungen, Treiber')]: print('%-36s -> %s' % (s, p))
PY
