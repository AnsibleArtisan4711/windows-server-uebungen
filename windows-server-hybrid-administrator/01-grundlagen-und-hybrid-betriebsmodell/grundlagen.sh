#!/usr/bin/env bash
# Modul 1: Windows Server Hybrid Administrator, Grundlagen. Modelle mit Python 3 und erfundenen Daten: Aufgabenlandkarte, Betriebsmodell-Entscheidung, Werkzeugwahl, Objekt-Pipeline, Anbindungs-Checkliste, Rechteprüfung, Fehlersuche. Es läuft kein Windows und kein Azure; nichts davon ist auf Windows ausgeführt.
. "$(dirname "$0")/../lab.sh"
lab_up
step "1. Aufgabenlandkarte: welche Aufgabe eines Hybrid-Administrators wird in welchem Modul dieses Kurses geübt (eigene Zuordnung, keine Prüfungsgewichte)"
python3 - <<'PY'
karte = {'Identität (AD DS, Hybrid Identity)': [2, 3], 'Verwaltung und Hybrid-Management': [1, 4], 'Virtualisierung und Container': [5],
         'Netzwerk (DHCP, DNS, Firewall, VPN)': [6], 'Speicher und Dateidienste': [7], 'Sicherheit und Härtung': [8],
         'Hochverfügbarkeit': [9], 'Sicherung und Wiederanlauf': [10], 'Migration und Betrieb': [11]}
for a, m in karte.items(): print('%-40s Modul %s' % (a, ', '.join(map(str, m))))
print('Aufgaben ohne Modul:', [a for a, m in karte.items() if not m] or 'keine')
PY
echo "Die Landkarte ist eine eigene Zuordnung zum Kurs. Die offiziellen Prüfungsziele und ihre Gewichte stehen bei Microsoft und können sich ändern; sie wurden nicht gelesen."
step "2. Hybrides Betriebsmodell: wohin gehört eine Last? (erfundene Regeln, erfundene Lasten)"
python3 - <<'PY'
lasten = [('Dateiserver Standort A', dict(latenz_kritisch=True, daten_lokal=True, schwankend=False)),
          ('Testumgebung Entwickler', dict(latenz_kritisch=False, daten_lokal=False, schwankend=True)),
          ('Fertigungssteuerung', dict(latenz_kritisch=True, daten_lokal=True, schwankend=False)),
          ('Berichtsportal', dict(latenz_kritisch=False, daten_lokal=False, schwankend=True))]
def ort(l):
    if l['latenz_kritisch'] or l['daten_lokal']: return 'lokal (mit Cloud-Verwaltung)'
    return 'Cloud-VM' if l['schwankend'] else 'lokal oder Cloud, nach Kosten'
for n, l in lasten: print('%-28s -> %s' % (n, ort(l)))
PY
echo "Die Regeln sind ein Gedankenmodell. Im Betrieb entscheiden Kosten, Verträge, Datenschutz und Lizenzen mit; sie wurden hier nicht bewertet."
step "3. Werkzeugwahl: Aufgabe zu Verwaltungswerkzeug (Fachwissen, nicht geprüft)"
python3 - <<'PY'
t = [('einmalige Einzelverwaltung eines Servers', 'Server Manager oder Windows Admin Center'), ('viele Server gleichartig ändern', 'PowerShell (Skript, Remoting)'),
     ('Benutzer und Gruppen im AD', 'Active Directory-Verwaltungscenter oder PowerShell'), ('Server in der Cloud sichtbar machen', 'Azure Arc'),
     ('Richtlinien für Arbeitsstationen und Server', 'Gruppenrichtlinien')]
for a, w in t: print('%-45s %s' % (a, w))
PY
echo "Die Zuordnung ist Fachwissen und nicht geprüft; Oberflächen und Namen der Werkzeuge ändern sich."
step "4. Objekt-Pipeline als Modell: Filtern, Sortieren, Auswählen auf Objekten (das Prinzip von PowerShell, hier in Python)"
python3 - <<'PY'
dienste = [dict(Name='Dnscache', Status='Running', Start='Automatic'), dict(Name='Spooler', Status='Stopped', Start='Automatic'),
           dict(Name='W32Time', Status='Running', Start='Manual'), dict(Name='BITS', Status='Stopped', Start='Manual')]
gefiltert = sorted([d for d in dienste if d['Status'] == 'Stopped' and d['Start'] == 'Automatic'], key=lambda d: d['Name'])
print('Automatisch gestartet, aber gestoppt:', [d['Name'] for d in gefiltert])
print('Eigenschaften je Objekt:', sorted(dienste[0]))
PY
echo "PowerShell reicht Objekte statt Text weiter (Verb-Substantiv-Befehle, Filtern mit Where-Object, Auswählen mit Select-Object). Das Beispiel zeigt nur das Prinzip; PowerShell war nicht installiert und nichts davon lief."
step "5. Azure-Anbindung: Voraussetzungen für ein lokales Gerät prüfen (Checkliste als Modell)"
python3 - <<'PY'
vor = {'Ausgehender HTTPS-Zugang zu den Azure-Diensten': True, 'Zeit synchron': True, 'Konto mit passender Rolle für die Registrierung': False, 'Namensauflösung nach außen': True}
for k, v in vor.items(): print('%-55s %s' % (k, 'ok' if v else 'FEHLT'))
print('Registrierung möglich:', all(vor.values()))
PY
echo "Die Voraussetzungen sind allgemeine Beispiele; die genauen Anforderungen (Ports, Adressen, Rollen) stehen in der Microsoft-Dokumentation und wurden nicht geprüft."
step "6. Sicherheitsdenken: Rollenvergabe auf Minimalprinzip prüfen (erfundene Zuweisungen)"
python3 - <<'PY'
z = [('anna', 'Domänen-Admins', 'dauerhaft'), ('ben', 'Server-Operatoren', 'dauerhaft'), ('cem', 'Domänen-Admins', 'befristet 8 h'), ('dora', 'Hilfe-Desk', 'dauerhaft')]
hoch = {'Domänen-Admins'}
for n, r, w in z: print('%-6s %-18s %-14s %s' % (n, r, w, 'PRÜFEN: hohe Rolle dauerhaft' if r in hoch and w == 'dauerhaft' else 'ok'))
PY
echo "Hohe Rechte nur befristet und nur für die Aufgabe: Das Prinzip kehrt in Modul 8 (JEA, LAPS) wieder. Die Rollennamen sind Beispiele."
step "7. Fehlersuche: Symptom zu erstem Prüfschritt (Prüfreihenfolge)"
python3 - <<'PY'
f = [('Anmeldung scheitert', 'Uhrzeit, Konto gesperrt, Namensauflösung'), ('Gerät erscheint nicht in der Cloud-Verwaltung', 'Registrierungsstatus, ausgehender Zugang'),
     ('Skript läuft nicht', 'Ausführungsrichtlinie, Rechte, Fehlermeldung vollständig lesen')]
for s, p in f: print('%-48s -> %s' % (s, p))
PY
echo "Immer zuerst die genaue Fehlermeldung lesen und die letzte Änderung benennen. Die Prüfpunkte sind Beispiele aus Fachwissen."
