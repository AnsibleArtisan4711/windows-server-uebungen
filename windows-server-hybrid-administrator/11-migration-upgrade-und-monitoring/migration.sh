#!/usr/bin/env bash
# Modul 11: Migration, Upgrade, Monitoring und Fehlersuche. Modelle mit Python 3 und erfundenen Daten: Bestandsbewertung, Wellenplanung, Upgradepfad, AD-Migrationsplan, Anwendungsprüfung, Überwachungsregeln, Fehlersuche nach Methode. Es läuft kein Windows und kein Azure; nichts davon ist ausgeführt.
. "$(dirname "$0")/../lab.sh"
lab_up
step "1. Bestandsbewertung: Server nach Bereitschaft für die Cloud oder Aktualisierung (erfundene Daten)"
python3 - <<'PY'
s = [('srv-file1', 'Windows Server 2012 R2', 'Datei'), ('srv-app2', 'Windows Server 2019', 'Anwendung'), ('srv-old3', 'Windows Server 2008 R2', 'Altanwendung')]
ende = {'Windows Server 2008 R2', 'Windows Server 2012 R2'}
for n, os_, rolle in s: print('%-10s %-24s %-14s %s' % (n, os_, rolle, 'Support abgelaufen/ausgelaufen: Priorität hoch' if os_ in ende else 'ok'))
PY
echo "Welche Versionen unterstützt sind, ändert sich; prüfe die Lebenszyklus-Seite von Microsoft (hier nicht gelesen)."
step "2. Azure Migrate: Wellenplanung nach Abhängigkeit und Größe (Modell)"
python3 - <<'PY'
w = [('Welle 1', ['Test', 'Datei']), ('Welle 2', ['App2']), ('Welle 3', ['Datenbank', 'App1'])]
for n, s in w: print(n, s)
print('Regel: Systeme mit gegenseitiger Abhängigkeit in dieselbe Welle; Datenbank und zugehörige Anwendung zusammen.')
PY
step "3. Windows-Server-Upgrade: direktes Upgrade oder Neuaufbau mit Datenübernahme (Entscheidungsmodell)"
python3 - <<'PY'
def weg(v_alt, v_neu, rolle):
    if rolle == 'Domänencontroller': return 'Neuen Controller aufbauen, heraufstufen, alten herabstufen'
    return 'Neuaufbau und Migration' if v_neu - v_alt > 2 else 'direktes Upgrade (Sicherung vorher)'
for v in [(2016, 2019, 'Datei'), (2012, 2022, 'Datei'), (2016, 2022, 'Domänencontroller')]: print(v, '->', weg(*v))
PY
echo "Die Regel „mehr als zwei Versionen = Neuaufbau“ ist hier ein Beispiel und nicht die offizielle Upgrade-Matrix."
step "4. AD-DS-Migration: Schritte in der richtigen Reihenfolge prüfen"
python3 - <<'PY'
soll = ['Neuen Controller aufbauen', 'Zum Verzeichnis hinzufügen', 'Rollen übertragen', 'Replikation prüfen', 'Alten Controller herabstufen']; ist = ['Neuen Controller aufbauen', 'Rollen übertragen', 'Zum Verzeichnis hinzufügen']
for i, s in enumerate(ist):
    print('%-32s %s' % (s, 'ok' if soll.index(s) == i else 'FALSCHE REIHENFOLGE (Soll Platz %d)' % (soll.index(s) + 1)))
PY
step "5. IIS und Anwendungsmigration: Abhängigkeiten zusammentragen (Modell)"
python3 - <<'PY'
a = {'Intranet': dict(rolle='IIS', db='SQL01', konto='svc-web', zertifikat='intranet.lab.example')}
for n, d in a.items(): print(n, '->', d)
print('Vor der Migration prüfen: Bindungen, Anwendungspools, Verbindungszeichenfolgen, Zertifikate, Konten.')
PY
step "6. Überwachung: Schwellen und Dauer für Alarme (Modell mit Messreihe)"
python3 - <<'PY'
cpu = [40, 55, 92, 95, 96, 50, 91, 93, 94, 95]
lauf = 0
for i, v in enumerate(cpu, 1):
    lauf = lauf + 1 if v > 90 else 0
    if lauf == 3: print('ALARM nach Messung', i, ': CPU über 90 % seit 3 Messungen')
PY
echo "Ein Alarm mit Dauer vermeidet Meldungen bei kurzen Spitzen; Schwellen und Messreihe sind erfunden."
step "7. Methodik der Fehlersuche: Hypothese, Test, Ergebnis dokumentieren"
python3 - <<'PY'
for h, t, e in [('DNS-Eintrag falsch', 'Auflösung gegen den Server prüfen', 'Eintrag war korrekt'), ('Firewall blockt', 'Verbindung vom Nachbarn testen', 'blockiert Port 445')]: print('Hypothese: %-20s Test: %-34s Ergebnis: %s' % (h, t, e))
PY
step "8. Fehlersuche Migration und Betrieb: Symptom zu Prüfschritt"
python3 - <<'PY'
for s, p in [('Anwendung nach Umzug langsam', 'Entfernung zur Datenbank, Netz, Größe der VM'), ('Anmeldung nach Umzug fehlerhaft', 'Konto, Namensauflösung, Zeit'), ('Messwerte fehlen', 'Agent, Verbindung, Filterregeln')]: print('%-36s -> %s' % (s, p))
PY
