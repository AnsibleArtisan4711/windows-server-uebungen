# Nicht bestätigte Befehle und Wege

Stand 14.12.2026.

- **Nichts davon wurde in einem echten Active Directory ausgeführt.** Die Skripte liefen am Entwurfstag mit PowerShell 7.4.6 gegen ein simuliertes ActiveDirectory-Modul (Syntax und Ablauf), nicht gegen Windows Server.
- Gegen die Dokumentation von Microsoft Learn geprüft (Stand der Abfrage 06.11.2026): `New-ADUser`, `Search-ADAccount`, `Set-ADAccountPassword`, `Set-ADAccountExpiration`, `Set-ADDefaultDomainPasswordPolicy` und die weiteren im Abschnitt „Quellen“ der Übung genannten Seiten.
- In der Übung ausdrücklich als *nicht bestätigt* gekennzeichnet: die Beobachtung zu `PasswordLastSet` (Schritt 2), die Syntax von `dsacls` für das Recht zum Kennwortzurücksetzen (Schritt 8), das erwartete Scheitern des Entsperrens ohne zusätzliche Delegierung (Schritt 10), die Ausgabe der Liste inaktiver Konten in einer frischen Domäne (Schritt 13) und die Menüführung beim Deaktivieren der Vererbung (Schritt 17).
- Menütexte der deutschen Oberfläche (zum Beispiel *Objektverwaltung zuweisen*) und die Namen der Verwaltungswerkzeuge können je Version abweichen.
- Zeitangaben der Übung sind Schätzungen.
