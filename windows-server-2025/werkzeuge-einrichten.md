# Werkzeuge einrichten (Windows Server 2025)

*Erstellt am 18.12.2026. Windows Server wurde nicht ausgeführt; die Rechenmodelle liefen im Ubuntu-Container (Python 3.13).*

## Was du brauchst

| Was | Wofür |
|---|---|
| Linux, macOS oder Windows mit Python 3.11 oder neuer | Rechenmodelle |
| `tar`, `sha256sum` | Sicherungsmodell (Modul 12) |
| Hyper-V-Host (Windows 11 Pro/Enterprise oder Windows Server) | optional: Testlabor |
| Testversion von Windows Server 2025 | optional: Windows-Schritte nachvollziehen |

Hardware für die Test-VM nach Microsoft Learn (Windows Server 2025): mindestens 2 GB RAM (empfohlen 4 GB bei Desktop Experience), 32 GB Platte; bei einer VM mindestens **1280 MB RAM** während der Installation, **Generation 2** für UEFI und Secure Boot.

## Regeln

Nur in einer isolierten Testumgebung üben. Keine Echtdaten, keine Produktionsserver. Preise und Zahlen in den Modellen sind erfunden und durch eigene zu ersetzen. Azure-Schritte (Modul 10) erst nach Klärung von Kosten und Datenschutz mit einem eigenen Abonnement.

## Aufräumen

Jede Übung löscht ihren Ordner `/tmp/ws-NN` am Ende. Test-VMs nach der Übung löschen.
