# Graphit und verständliche Dokumenttitel · 0.15.1

Umsetzung auf `feature/vereinfachter-ux-flow`, 08.12.2026.

## Erscheinungsbild

Die gewählte Graphit-Palette ersetzt die bisherigen grünen Akzente und getönten
Flächen. Light Mode verwendet Weiß, Porzellan und Anthrazit; Dark Mode verwendet
dunkle Graphitflächen und einen hellen Hauptbutton. Systemfokus, Tastaturbedienung
und verständliche Warnungen bleiben erhalten.

Das reduzierte Logo zeigt ein weißes V auf Graphit mit einer einzelnen
abgeschrägten Ecke als Dokumentbezug. Dieselbe Bildquelle erscheint in Einstieg,
Seitenleiste, Finder und Dock. Der Paketierer leitet die ICNS-Größen nativ aus
der aktuellen PNG-Quelle ab und signiert danach die vollständigen Bundles.

## Ursachen der bisherigen Titelanzeige

1. Text- und Layoutgenerator hängten das fehlende optionale Ausstellerfeld aktiv
   als „Aussteller unbekannt“ an. Künftig werden nur vorhandene Titelbestandteile
   zusammengesetzt. Ein nicht belegter Aussteller wird nicht erfunden.
2. Der Layoutpfad erkannte die belegten Betreffbezeichnungen `Gegenstand:` und
   `Leistung:` nicht konsistent mit der Textanalyse. Die Unterstützung verwendet
   weiterhin dieselben Konfidenz-, Tabellen- und Mehrdeutigkeitsgrenzen.
3. Alte Titel wie `Scan_001.pdf` konnten bei fehlender Titelprovenienz irrtümlich
   zu manuellen Titeln werden, weil nur der Dateiname ohne Endung erkannt wurde.
   Beide exakten Dateinamenvarianten gelten nun als alte automatische Fallbacks.
4. Erneutes Öffnen oder der Import identischer Bytes bestimmt einen gespeicherten
   Titel nicht neu. Die native Anzeige verwendet jetzt eine gemeinsame,
   schreibgeschützte Namensauflösung und vorhandene gültige Analysebelege.

## Verhalten für vorhandene Dokumente

- Automatische alte Titel verlieren den fehlenden Ausstellerzusatz in der Anzeige.
- Bei neutralen automatischen Titeln oder ursprünglichen Dateinamen wird zuerst
  geprüft, ob eine aktuelle, quellgebundene gespeicherte Analyse einen Titel belegt.
- Ohne geeignete Belege bleibt der Dateiname als solcher gekennzeichnet. Leere,
  veraltete oder nicht lesbare Inhalte erhalten keine erfundene Überschrift.
- Eigene Bezeichnungen behalten Vorrang. „Titel neu bestimmen“ aktualisiert nur
  den automatischen Vorschlag. „Automatischen Titel verwenden“ ersetzt die eigene
  Bezeichnung erst nach dieser ausdrücklichen Aktion.
- Dokumentliste, Details, Suche und Freigabeauswahl verwenden dieselbe lokale
  Namensdarstellung. Der verwerfbare Freigabeübersichtscache hat eine neue Version.
- Die Anzeige startet weder OCR noch eine Bestandsmigration und verändert keine
  Originale, Dokument-IDs oder Freigaben. Externe MCP-Ausgaben bleiben an ihre
  eigene Privacy-Grenze gebunden; ein lokaler Dateiname wird nicht als Beleg ausgegeben.

## Prüfung

Die neue branchgebundene Prüfung liegt in
`.github/workflows/macos-graphit-preview.yml`: gezielte Titel-, Layout-, Anzeige-,
Freigabe- und Privacy-Tests, frischer Paketbau, reale stdio-Kommunikation,
Titelpflege über CLI/MCP, isolierter nativer Startup-Smoke und Paketnachweise.
Ausgeführte Ergebnisse und Buildkennung werden im Entwicklungsstand ergänzt.
Ein erfolgreiches Vorschaupaket ersetzt keine vollständige Release-Abnahme.

Der direkte Zugriff auf die konkrete Kundeninstallation war bei der Untersuchung
nicht verbunden. Die Ursachen wurden am Code und an synthetischen Fällen untersucht;
eine Zuordnung zu einzelnen realen Dokumenten ist damit nicht behauptet.
