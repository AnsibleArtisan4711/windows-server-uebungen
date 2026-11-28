#!/usr/bin/env bash
# Modul 7: Speicher und Dateidienste, hybrid. Modelle mit Python 3 und erfundenen Daten: Berechtigungen, Freigaben, DFS-Namespace, Replikation, Speicherpools, Migrationsplan, Cloud-Dateisynchronisation, Fehlersuche. Es läuft kein Windows-Dateiserver, kein DFS und kein Azure; nichts davon ist ausgeführt.
. "$(dirname "$0")/../lab.sh"
lab_up
step "1. Dateisystem-Grundlagen: NTFS-Rechte und Vererbung (effektive Rechte, Modell)"
python3 - <<'PY'
ordner = {'D:/Daten': {'GG_Alle': 'Lesen'}, 'D:/Daten/Vertrieb': {'GG_Vertrieb': 'Ändern', 'GG_Alle': 'Lesen'}}
def rechte(pfad, grp):
    r = [ordner[p][g] for p in ordner for g in ordner[p] if pfad.startswith(p) and g in grp]
    return 'Ändern' if 'Ändern' in r else ('Lesen' if r else 'keine')
print('anna (GG_Vertrieb) auf D:/Daten/Vertrieb:', rechte('D:/Daten/Vertrieb', ['GG_Vertrieb', 'GG_Alle']))
print('ben (GG_Alle) auf D:/Daten/Vertrieb:', rechte('D:/Daten/Vertrieb', ['GG_Alle']))
PY
echo "Die vereinfachte Rechnung kennt keine Verweigern-Einträge; NTFS wertet Verweigern vor Zulassen aus (Fachwissen)."
step "2. SMB-Freigaben: Freigaberecht und NTFS-Recht, es gilt das strengere (Modell)"
python3 - <<'PY'
rang = {'keine': 0, 'Lesen': 1, 'Ändern': 2, 'Vollzugriff': 3}
for f, n in [('Vollzugriff', 'Lesen'), ('Lesen', 'Ändern'), ('Ändern', 'Ändern')]: print('Freigabe %-11s NTFS %-8s -> wirksam %s' % (f, n, min(f, n, key=rang.get)))
PY
step "3. DFS-Namespace: logischer Pfad zu Zielen (Modell mit Ordnerzielen)"
python3 - <<'PY'
ns = {'\\\\lab.example\\Daten\\Vertrieb': ['\\\\srv1\\Vertrieb', '\\\\srv2\\Vertrieb']}
for p, z in ns.items(): print(p, '->', z[0], '(Ersatz:', z[1] + ')')
PY
step "4. DFS-Replikation: Änderungen abgleichen, Konflikt: letzter Schreiber gewinnt (Modell)"
python3 - <<'PY'
a = {'plan.docx': (5, 'anna')}; b = {'plan.docx': (7, 'ben')}
for f in a:
    w = max(a[f], b[f]); print(f, '-> gewinnt Version', w[0], 'von', w[1], '; die andere landet im Konfliktordner')
PY
echo "Der Konfliktordner und die Einstellungen der Replikation sind Fachwissen; die Verhaltensweise wurde nicht ausgeführt."
step "5. Speicherplätze: Spiegelung und Parität, nutzbare Kapazität (Rechnung, erfundene Laufwerke)"
python3 - <<'PY'
n = 6; gb = 1000
print('Einfache Spiegelung: nutzbar %d GB' % (n * gb / 2)); print('Dreifache Spiegelung: nutzbar %d GB' % (n * gb / 3)); print('Parität (1 Laufwerk Paritätsanteil, grob): nutzbar %d GB' % ((n - 1) * gb))
PY
echo "Die Rechnung ist grob (ohne Reserve und Metadaten); das Verhalten echter Pools wurde nicht geprüft."
step "6. Storage Migration Service: Inventar, Übertragung, Umschalten der Identität (Ablaufplan)"
python3 - <<'PY'
for i, s in enumerate(['Quellserver inventarisieren (Freigaben, Daten, Konten)', 'Zielserver vorbereiten', 'Daten übertragen (mehrfach)', 'Umschalten (Name und Adresse)', 'Quelle abschalten nach Prüfung'], 1): print(i, s)
PY
step "7. Azure File Sync: Cloud-Ebenen, Dateien nach Alter auslagern (Modell)"
python3 - <<'PY'
d = [('a.pdf', 400, 10), ('b.docx', 30, 2), ('c.zip', 700, 900)]
for n, tage, mb in d: print('%-7s zuletzt genutzt vor %3d Tagen %4d MB -> %s' % (n, tage, mb, 'in die Cloud ausgelagert (Platzhalter)' if tage > 180 else 'bleibt lokal'))
PY
echo "Schwelle und Verhalten (180 Tage) sind ein Beispiel; Einstellungen und Preise wurden nicht geprüft."
step "8. Fehlersuche Speicher: Prüfreihenfolge"
python3 - <<'PY'
for s, p in [('Zugriff verweigert', 'Freigaberecht, NTFS-Recht, Gruppenmitgliedschaft (neue Anmeldung nötig)'), ('Dateien fehlen am zweiten Standort', 'Replikationsstatus, Rückstand, Konflikte'), ('Pool im Fehlerzustand', 'Laufwerkszustand, Reparatur, freier Platz')]: print('%-36s -> %s' % (s, p))
PY
