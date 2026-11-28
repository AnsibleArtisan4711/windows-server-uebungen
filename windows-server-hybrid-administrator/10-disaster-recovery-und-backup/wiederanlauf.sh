#!/usr/bin/env bash
# Modul 10: Disaster Recovery und Backup. Modelle mit Python 3 und erfundenen Daten: Business-Impact-Tabelle, Sicherungsplan und Aufbewahrung, AD-Wiederherstellung (maßgeblich/nicht maßgeblich), Replikationsintervalle, Cloud-Sicherung, Failover-Plan, Sicherungsschutz, Fehlersuche. Es läuft kein Windows, kein Azure und keine Sicherungssoftware; nichts davon ist ausgeführt.
. "$(dirname "$0")/../lab.sh"
lab_up
step "1. DR-Planung: Dienste nach Wiederanlaufzeit (RTO) und tolerierbarem Datenverlust (RPO) ordnen (erfundene Werte)"
python3 - <<'PY'
d = [('AD DS', 1, 0.25), ('Dateiserver', 8, 24), ('Datenbank', 2, 0.5), ('Testsystem', 72, 168)]
print('%-12s %-8s %-8s' % ('Dienst', 'RTO (h)', 'RPO (h)'))
for n, rto, rpo in sorted(d, key=lambda x: x[1]): print('%-12s %-8s %-8s' % (n, rto, rpo))
PY
step "2. Windows Server Backup: Plan und Aufbewahrung (Speicherbedarf grob)"
python3 - <<'PY'
voll = 500; taeglich_aend = 5; tage = 14
print('Platz bei 1 Vollsicherung + %d Tagesinkrementen: %d GB' % (tage, voll + tage * taeglich_aend))
print('Bei wöchentlicher Vollsicherung über 4 Wochen:', 4 * voll + 4 * 6 * taeglich_aend, 'GB')
PY
echo "Die Größen sind Beispiele; Komprimierung und Deduplizierung wurden nicht berücksichtigt."
step "3. Systemstatus und AD-Wiederherstellung: maßgeblich oder nicht maßgeblich (Entscheidung als Modell)"
python3 - <<'PY'
fall = [('ein Domänencontroller ausgefallen, andere intakt', 'Neu aufbauen oder nicht maßgeblich wiederherstellen (Replikation holt den Stand)'), ('Objekt versehentlich gelöscht', 'Papierkorb oder maßgebliche Wiederherstellung dieses Objekts'), ('alle Controller zerstört', 'ersten Controller aus Sicherung wiederherstellen, übrige neu aufbauen')]
for s, a in fall: print('%-50s -> %s' % (s, a))
PY
echo "Die Fallunterscheidung ist Fachwissen; ein Wiederherstellungsversuch wurde nicht ausgeführt und sollte nur in einer Testumgebung geübt werden."
step "4. Hyper-V-Replikat: Zeit seit der letzten Replikation gegen das Ziel (Modell)"
python3 - <<'PY'
for vm, alter in [('dc1', 4), ('sql1', 20), ('app1', 7)]: print('%-6s letzte Replikation vor %2d min %s' % (vm, alter, 'ÜBER dem Ziel (15 min)' if alter > 15 else 'ok'))
PY
step "5. Azure Backup: Aufbewahrungsrichtlinie als Beispiel (täglich, wöchentlich, monatlich)"
python3 - <<'PY'
r = dict(taeglich=14, woechentlich=8, monatlich=12); punkte = r['taeglich'] + r['woechentlich'] + r['monatlich']
print('Wiederherstellungspunkte gleichzeitig (grob):', punkte, r)
PY
echo "Aufbewahrung und Kosten sind Beispiele; die Preisberechnung von Azure wurde nicht nachgebildet."
step "6. Azure Site Recovery: Failover-Plan mit Reihenfolge und Wartezeiten (Planmodell)"
python3 - <<'PY'
for i, (g, w) in enumerate([('Gruppe 1: AD DS und DNS', 5), ('Gruppe 2: Datenbank', 10), ('Gruppe 3: Anwendung und Web', 5)], 1): print('Schritt %d: %-28s Wartezeit %d min' % (i, g, w))
print('Gesamtdauer des Plans (nur Wartezeiten):', 5 + 10 + 5, 'min')
PY
step "7. Sicherungsschutz: Sicherungen selbst absichern (Prüfliste)"
python3 - <<'PY'
p = {'Sicherung getrennt vom Produktionskonto': True, 'unveränderbare Kopie vorhanden': False, 'Wiederherstellung geübt in den letzten 6 Monaten': False, 'Verschlüsselung': True}
for k, v in p.items(): print('%-52s %s' % (k, 'ok' if v else 'LÜCKE'))
PY
step "8. Fehlersuche Wiederanlauf: Prüfreihenfolge"
python3 - <<'PY'
for s, p in [('Sicherung schlägt fehl', 'Platz, Berechtigung, Schattenkopien, Protokoll des Auftrags'), ('Wiederherstellung startet nicht', 'Medium lesbar, Version des Programms, Schlüssel'), ('Failover-Test lief, Anwendung antwortet nicht', 'Namensauflösung, Adressen im Zielnetz, Reihenfolge')]: print('%-48s -> %s' % (s, p))
PY
