#!/usr/bin/env bash
# Modul 12: Prüfungsvorbereitung und Laufbahn (Priorität 3). Eigene Lernwerkzeuge mit Python 3 und erfundenen Daten: Lernplan, Lückenanalyse nach Selbsteinschätzung, Wiederholungsplan, Szenarien-Checkliste, Befehlsübersicht als Lernkarten, Zeitplan, Laufbahnplan. Es gibt keine Prüfungsfragen und keine Auszüge aus Prüfungen; nichts davon ist auf Windows ausgeführt.
. "$(dirname "$0")/../lab.sh"
lab_up
step "1. Zertifizierungsfahrplan: Wochenplan aus Themen und verfügbarer Zeit (erfundene Zeiten)"
python3 - <<'PY'
themen = [('Identität', 8), ('Verwaltung', 6), ('Netzwerk', 6), ('Speicher', 6), ('Sicherheit', 8), ('Hochverfügbarkeit', 6), ('Sicherung', 6), ('Migration', 6)]
std = 6; woche = 1; frei = std
for t, h in themen:
    rest = h
    while rest > 0:
        n = min(rest, frei); print('Woche %d: %-18s %d h' % (woche, t, n)); rest -= n; frei -= n
        if frei == 0: woche += 1; frei = std
print('Gesamt: %d Stunden in %d Wochen bei %d h pro Woche' % (sum(h for _, h in themen), woche if frei < std else woche - 1, std))
PY
step "2. Lückenanalyse: eigene Einschätzung 1 bis 5 je Thema, Lernreihenfolge nach Lücke (keine Prüfungsfragen)"
python3 - <<'PY'
e = {'Identität': 4, 'Verwaltung': 3, 'Netzwerk': 2, 'Speicher': 3, 'Sicherheit': 2, 'Hochverfügbarkeit': 1, 'Sicherung': 3, 'Migration': 4}
for t, w in sorted(e.items(), key=lambda x: x[1]): print('%-18s Einschätzung %d  Lücke %d' % (t, w, 5 - w))
PY
echo "Die Einschätzung trägst du selbst ein; sie ersetzt keinen Test. Prüfungsfragen oder Auszüge daraus gehören nicht in dieses Material."
step "3. Wiederholungsplan: Abstände nach 1, 3, 7, 14 Tagen (Modell der verteilten Wiederholung)"
python3 - <<'PY'
import datetime as d
start = d.date(2026, 12, 1)
for thema in ['Quorum', 'Gruppenrichtlinien']: print(thema, [str(start + d.timedelta(days=x)) for x in (0, 1, 3, 7, 14)])
PY
step "4. Szenarien-Checkliste: Aufgaben, die du ohne Hilfe lösen können solltest (eigene Liste)"
python3 - <<'PY'
for a in ['Domänencontroller in einer Testumgebung heraufstufen und herabstufen', 'Gruppenrichtlinie anlegen, verknüpfen, Ergebnis prüfen', 'Server mit Azure Arc verbinden und eine Richtlinie zuweisen', 'Failover-Cluster planen: Knoten, Zeuge, Netzwerk', 'Sicherung wiederherstellen und Ergebnis prüfen']: print('[ ]', a)
PY
echo "Die Checkliste ist eine eigene Auswahl aus dem Kurs, keine Wiedergabe von Prüfungsinhalten."
step "5. PowerShell-Übung: Lernkarten Verb-Substantiv zu Aufgabe (Fachwissen, nicht ausgeführt)"
python3 - <<'PY'
k = [('Dienst anzeigen', 'Get-Service'), ('Benutzer im AD suchen', 'Get-ADUser'), ('Gruppenrichtlinie anlegen', 'New-GPO'), ('Rolle installieren', 'Install-WindowsFeature')]
for a, c in k: print('%-28s %s' % (a, c))
PY
echo "Die Cmdlet-Namen sind aus meinem Fachwissen und nicht geprüft; prüfe sie in der Hilfe der jeweiligen Version (Get-Help)."
step "6. Fehlersuche-Übung: Symptom aufschreiben, Hypothesen sortieren, Test wählen"
python3 - <<'PY'
for i, s in enumerate(['Symptom in einem Satz beschreiben', 'Letzte Änderung benennen', 'Hypothesen nach Wahrscheinlichkeit und Aufwand sortieren', 'Den billigsten Test zuerst', 'Ergebnis notieren, weitermachen oder Hypothese streichen'], 1): print(i, s)
PY
step "7. Prüfungsstrategie: Zeit je Aufgabe aus Gesamtzeit und Anzahl (Rechnung, erfundene Zahlen)"
python3 - <<'PY'
gesamt = 120; n = 50; reserve = 15
print('Zeit je Aufgabe etwa %.1f Minuten bei %d Minuten Reserve für Markiertes' % ((gesamt - reserve) / n, reserve))
PY
echo "Die Zahlen sind erfunden; Dauer und Format einer echten Prüfung stehen in der offiziellen Beschreibung (hier nicht gelesen)."
step "8. Laufbahnplan: Fähigkeiten, Nachweise und nächste Schritte (Vorlage zum Ausfüllen)"
python3 - <<'PY'
for z, n, f in [('6 Monate', 'Testumgebung mit AD, Arc und Backup aufbauen', 'Dokumentation im Repository'), ('12 Monate', 'Zertifizierungsprüfung ablegen (optional)', 'Prüfungstermin und Ergebnis'), ('24 Monate', 'Verantwortung für ein Migrationsprojekt', 'Projektbericht')]: print('%-10s %-48s Nachweis: %s' % (z, n, f))
PY
