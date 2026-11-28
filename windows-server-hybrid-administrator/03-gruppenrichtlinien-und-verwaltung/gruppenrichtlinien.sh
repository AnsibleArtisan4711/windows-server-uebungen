#!/usr/bin/env bash
# Modul 3: Gruppenrichtlinien, Sicherheitsprinzipale und Verwaltung. Modelle mit Python 3 und erfundenen Daten: Gruppenverschachtelung, Dienstkonten, Delegierung, Verarbeitungsreihenfolge (Standort, Domäne, OE), Einstellungen, Baselines, Massenänderung, Fehlersuche. Es läuft kein Active Directory und kein Windows; nichts davon ist auf Windows ausgeführt.
. "$(dirname "$0")/../lab.sh"
lab_up
step "1. Benutzer und Gruppen: verschachtelte Gruppen auflösen (A-G-DL-P-Muster als Modell)"
python3 - <<'PY'
gruppen = {'GG_Vertrieb': ['anna', 'ben'], 'DL_Freigabe_Vertrieb_Aendern': ['GG_Vertrieb']}
def aufloesen(g):
    r = set()
    for m in gruppen.get(g, []): r |= aufloesen(m) if m in gruppen else {m}
    return r
print('Mitglieder (effektiv) von DL_Freigabe_Vertrieb_Aendern:', sorted(aufloesen('DL_Freigabe_Vertrieb_Aendern')))
PY
echo "Konten in globale Gruppen, globale in domänenlokale, Rechte an die domänenlokalen: ein verbreitetes Muster (Fachwissen)."
step "2. Dienstkonten: Kennwortalter und Interaktivanmeldung prüfen (erfundene Konten)"
python3 - <<'PY'
k = [('svc-sql', 400, False, False), ('svc-backup', 20, True, True), ('svc-web', 100, False, False)]
for n, alter, interaktiv, verwaltet in k:
    probleme = []
    if alter > 365 and not verwaltet: probleme.append('Kennwort älter als 1 Jahr')
    if interaktiv: probleme.append('Dienstkonto mit interaktiver Anmeldung')
    print('%-12s %s' % (n, '; '.join(probleme) or 'ok'))
PY
echo "Verwaltete Dienstkonten wechseln ihr Kennwort selbst; das ist der Grund, sie vorzuziehen (Fachwissen, nicht ausgeführt)."
step "3. Organisationseinheiten und Delegierung: wer darf in welcher OE was (Modell)"
python3 - <<'PY'
d = {'OU=Filiale1': {'helpdesk1': ['Kennwort zurücksetzen']}, 'OU=Filiale2': {'helpdesk2': ['Kennwort zurücksetzen']}}
def darf(wer, ou, was): return was in d.get(ou, {}).get(wer, [])
for t in [('helpdesk1', 'OU=Filiale1', 'Kennwort zurücksetzen'), ('helpdesk1', 'OU=Filiale2', 'Kennwort zurücksetzen')]: print(t, '->', darf(*t))
PY
step "4. Verarbeitungsreihenfolge von Gruppenrichtlinien: Standort, Domäne, Organisationseinheit (spätere gewinnen), Erzwingen, Vererbung blockieren"
python3 - <<'PY'
ebenen = [('Standort', {'Hintergrund': 'blau'}, False), ('Domäne', {'Hintergrund': 'grau', 'Bildschirmschoner': '10 min'}, False), ('OE Vertrieb', {'Hintergrund': 'weiß'}, False), ('OE Vertrieb (erzwungen)', {'Bildschirmschoner': '5 min'}, True)]
def ergebnis(ebenen):
    r = {}
    for n, e, erzw in ebenen:
        if not erzw: r.update(e)
    for n, e, erzw in ebenen:
        if erzw: r.update(e)
    return r
print('Ergebnis:', ergebnis(ebenen))
print('Ohne die erzwungene Einstellung:', ergebnis(ebenen[:3]))
PY
echo "Die Reihenfolge Standort, Domäne, OE (LSDOU) und die Wirkung von „Erzwingen“ folgen meinem Fachwissen; das Modell ersetzt keinen Ergebnissatz-Bericht am echten System."
step "5. Preferences gegen Policies: Einstellungen, die der Benutzer wieder ändern darf (Modell)"
python3 - <<'PY'
e = [('Laufwerk H: verbinden', 'Preference', True), ('Bildschirmsperre nach 10 Minuten', 'Policy', False)]
for n, a, aenderbar in e: print('%-36s %-10s Benutzer kann ändern: %s' % (n, a, 'ja' if aenderbar else 'nein'))
PY
step "6. Sicherheits-Baselines: Ist-Werte gegen Soll-Werte prüfen (erfundene Werte)"
python3 - <<'PY'
soll = {'Kennwortlänge': 14, 'Sperrschwelle': 5, 'Gast-Konto': 'deaktiviert'}; ist = {'Kennwortlänge': 8, 'Sperrschwelle': 5, 'Gast-Konto': 'deaktiviert'}
for k in soll: print('%-16s soll %-12s ist %-12s %s' % (k, soll[k], ist[k], 'ok' if soll[k] == ist[k] else 'ABWEICHUNG'))
PY
echo "Die Werte sind Beispiele; Microsoft veröffentlicht eigene Baselines, die hier nicht gelesen wurden."
step "7. Verwaltung mit Skript: Massenänderung zuerst als Trockenlauf (Modell mit CSV)"
cat > neu.csv <<'C'
name,abteilung
anna,Vertrieb
ben,Einkauf
dora,Vertrieb
C
python3 - <<'PY'
import csv
for z in csv.DictReader(open('neu.csv')): print('WÜRDE ANLEGEN:', z['name'], 'in OE', z['abteilung'])
print('Trockenlauf: nichts geändert.')
PY
echo "Massenänderungen immer erst als Trockenlauf anzeigen (in PowerShell der Schalter -WhatIf, nach meinem Fachwissen)."
step "8. Fehlersuche Gruppenrichtlinie: Wirkt die Einstellung? Prüfreihenfolge"
python3 - <<'PY'
for i, s in enumerate(['Ist die Richtlinie mit der richtigen OE verknüpft und aktiv?', 'Ist das Objekt (Benutzer/Computer) in dieser OE?', 'Filterung nach Sicherheitsgruppe oder WMI?', 'Wurde die Replikation abgeschlossen (Domänencontroller, Ordner SYSVOL)?', 'Ergebnisbericht am Client lesen, welche Richtlinie die Einstellung setzt'], 1): print(i, s)
PY
