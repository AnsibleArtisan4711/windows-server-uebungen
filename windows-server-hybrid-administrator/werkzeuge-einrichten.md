# Ausstattung für das Labor Windows Server Hybrid Administrator

*Erstellt am 18.12.2026. Die Skripte wurden im Container als Python-Modelle geprüft, nicht auf Windows.*

## Was du brauchst

| Was | Wofür |
|---|---|
| ein Wegwerf-Linux-Rechner (Ubuntu 24.04 im Test) mit `bash` und `python3` | alle zwölf Skripte |
| nichts weiter (das Modul `ipaddress` gehört zu Python) | Modul 6 |
| optional: ein **Windows-Testlabor** (eigene VMs, z. B. unter Hyper-V, mit Evaluierungs-Software des Herstellers und eigenen Testdomänen) | Schritte „Auf einem Windows-Server im Testlabor“, im Kurs nicht ausgeführt |
| optional: ein **Azure-Test-Abonnement** mit Budgetwarnung | Azure-Arc- und Azure-Backup-Schritte, im Kurs nicht ausgeführt |

## Vorbereiten

1. Prüfe `python3 --version` und `bash --version`.
2. Alle Skripte nacheinander: `bash run_all.sh` im Kursordner. Die Skripte legen Dateien nur unter `/tmp/ws04` an und löschen sie am Ende.
3. **Änderungen nur im Testlabor erproben**, nie auf Produktivservern; Wiederherstellung von AD nur in einer abgeschotteten Testumgebung üben.

## Testdaten

Namen, Adressen, Server, Konten, Zahlen und Preise sind erfunden (Domäne `lab.example`, Adressen aus Dokumentationsbereichen). Onboarding-Skripte aus dem Azure-Portal enthalten Kennungen deines Abonnements; gib sie nicht weiter und lege sie nicht im Repository ab.

## Aufräumen

Prüfe nach den Läufen: `ls /tmp/ws04` (muss fehlen).
