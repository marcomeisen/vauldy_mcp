# Vereinfachter Vauldy-MCP-Flow

Implementierungs- und Abnahmenotiz für `feature/vereinfachter-ux-flow`.
Dieses Dokument beschreibt den Code und die noch auszuführende manuelle Abnahme.
Die ausgeführten Prüfungen und ihre Grenzen stehen im [Prüfnachweis](quality/ux-flow-2026-12-07/summary.json)
und im [Entwicklungsstand](local-first-todo.md). Die vollständige Regression ist derzeit nicht bestanden.

## Ziel und Umfang

Die native Mac-App richtet Dokumentbestand, Freigaben und Verbindung ein.
Die Dokumentarbeit bleibt im vorhandenen Chatbot. Die Hauptnavigation zeigt **Übersicht** und **Dokumente**;
Verbindungen, Ordnerüberwachung und Diagnose sind weiterhin über **Einstellungen** erreichbar.
Die Gestaltung verwendet die gemeinsamen Farben und normalen Mac-Bedienelemente aus `SetupDesign`.

## Erster Einstieg

Der Assistent hat drei sichtbare Stationen: **Dokumente → Freigabe → ChatGPT**.
Bei einem anderen Assistenten heißt die letzte Station **Verbindung**.

| Ansicht | Hauptaktion und Verhalten |
| --- | --- |
| Installation | Software lokal installieren; anschließend zur Dokumentauswahl. Installation allein erteilt keine Freigabe. |
| Einstieg | „Dokumente auswählen“ öffnet den gemeinsamen Datei-/Ordner-Picker. „Mit Beispiel ausprobieren“ ist optional. |
| Dokumente | Hinzufügen und Verarbeitung sichtbar verfolgen. Dateiimporte behalten Kopien, Ordnerimporte Originalverweise. Weitere Unterlagen können hinzugefügt werden. |
| Freigabe | Dokumentauswahl und Prüfhinweise ansehen, danach die genaue Auswahl ausdrücklich bestätigen. „Nur lokal behalten“ beendet den ungespeicherten Entwurf. |
| Verbindung | ChatGPT ist vorbelegt. Browseranmeldung und gegebenenfalls Mac-Freigabe bleiben im selben Assistenten nachvollziehbar. |
| Erste Frage | Eine passende Frage kopieren und ChatGPT öffnen. Die Antwort entsteht im Chatbot; die native Oberfläche meldet keinen erfundenen Antworterfolg. |

„Ich nutze einen anderen Assistenten“ erhält Claude Desktop, selbst betriebene OAuth-Anschlüsse und manuelle Konfiguration.
Die Auswahl erfolgt vor der neuen Dokumentfreigabe; jeder Empfänger behält eine eigene Auswahl.

Die Freigabeansicht ist in den Assistenten eingebettet. Quellenabgleich, Qualitätsübersicht und endgültige
Zustimmung bleiben fachlich getrennt; das Schließen eines Zwischenfensters ist zum Fortfahren nicht erforderlich.
Neu hinzugefügte Dokumente ohne Prüfhinweise dürfen als Auswahl vorgeschlagen werden. Das setzt keine Zustimmung.
„Weiter“ erscheint nach erfolgreicher Speicherung und führt zur Verbindung, nicht zu einem zusätzlichen lokalen Protokolltest.

## Tägliche Nutzung

1. Im eingerichteten Chatbot Vauldy auswählen und eine Frage zu den freigegebenen Unterlagen stellen.
2. Dokumenttitel, Seitenbelege und genannte Einschränkungen in der Antwort prüfen.
3. Bei Bedarf das Original in der nativen Dokumentliste beziehungsweise Vorschau öffnen.
4. Neue Unterlagen über „Dokumente hinzufügen“ einlesen. Dies legt keine neue Chatbot-Verbindung an.
5. Den Hinweis auf neue Dokumente öffnen und die bestehende Freigabe gezielt erweitern oder Unterlagen lokal behalten.

Die Übersicht zeigt die nächste passende Handlung, zuletzt hinzugefügte Dokumente und konkreten Prüfbedarf.
Eine gespeicherte Anmeldung oder ein laufender lokaler Dienst beweist noch keine erfolgreiche Antwort im Zielchat.
Das bloße Öffnen der App startet keine zuvor angehaltene Ordnerüberwachung oder neue Texterkennung.

## Unterbrechungen und Wiederherstellung

| Zustand | Verhalten |
| --- | --- |
| Einrichtung geschlossen | Importierte Dokumente und bereits gespeicherte Freigaben bleiben erhalten. Nicht bestätigte Auswahl erteilt keinen Zugriff. |
| Bestehende Freigabe verlassen | Der Rückweg führt zur vorhandenen Verbindung. Er erzeugt keinen neuen Freigabeentwurf für ein zweites Profil. |
| Zugriff pausiert | Bewusstes Fortsetzen stellt nur die gespeicherte Auswahl wieder bereit. Neue Dokumente kommen nicht hinzu. |
| Schlüsselbundfreigabe nötig | Nur die ausdrückliche Aktion darf einen Systemdialog öffnen. Ablehnung löst keine automatische Dialogschleife aus. |
| Anmeldung abgelaufen oder Code verloren | Eine neue Anmeldung darf ausschließlich den exakt gebundenen, noch offenen Versuch ablösen. Bereits abgeschlossene oder andere Verbindungen bleiben erhalten. |
| Alter Verbindungsdienst | Fehlt die sichere Abbruchfunktion, wird ein Softwareupdate verlangt; kein Rückfall auf ungebundenes Löschen. |
| Dienst gestoppt oder Status unbekannt | Verbindung fortsetzen beziehungsweise Status erneut prüfen. Ein Fehler ist weder eine leere Dokumentliste noch ein bestätigter Erfolgszustand. |
| Original fehlt oder hat sich geändert | Zugriff beziehungsweise Quelle prüfen. Fehlende Originale werden nicht automatisch aus dem Bestand gelöscht. |
| Privater ChatGPT-Zugang fehlt | Verbindungshilfe zeigt die fehlende Bereitstellung. Das UI behauptet keine automatisch erfolgte Provisionierung. |

Der Bestätigungscode bleibt nur im laufenden Modell und ist an die aktuelle Pairing-ID gebunden.
`setup-flow.json` speichert ausschließlich lokale UI-Zuordnungen zu Profil-IDs; es ersetzt keine Anmeldung oder Dokumentfreigabe.

## Beibehaltene Freigabegrenzen

- Import, Textverarbeitung und Dokumentfreigabe sind unterschiedliche Vorgänge. Auch spätere Importe bleiben zunächst unfreigegeben.
- Lokale Speicherung bedeutet keine ausschließlich lokale Chatbot-Verarbeitung. Angeforderte, aufbereitete Inhalte können den Chatbot und seinen Cloud-Anbieter erreichen.
- Originale bleiben unverändert. Zugriffe und Ausgaben durchlaufen weiterhin die vorhandenen Quellen-, Profil- und Privacy-Prüfungen.
- Zustimmung bezieht sich auf den konkreten Empfänger und die exakten Dokument-IDs; Prüfhinweise brauchen weiterhin die vorgesehene zusätzliche Bestätigung.
- Snapshot-/Revisionsbindung, native Originalprüfung und Freigabeprüfbelege werden durch die UI-Vereinfachung nicht ersetzt.
- „Nur lokal behalten“ verändert keine bereits bestehenden Freigaben. Es bestätigt keine neue Verbindung.
- Sichere Anmeldungswiederholung prüft Pairing-ID, Profil-ID und den noch offenen Zustand unter derselben Sperre wie der Pairingabschluss.

## ChatGPT-Antwort und Originalbeleg

Die Antwortansicht des visuellen Entwurfs ist **keine neu implementierte Chatoberfläche**.
Die native App übergibt eine kopierbare Frage und öffnet ChatGPT; sie sendet die Frage nicht automatisch ab.
MCP-Anweisungen verlangen nachvollziehbare Belege aus tatsächlich abgerufenen Werkzeugergebnissen.
Aus lokalen Dateipfaden, Dokument-Handles oder Seitennummern werden keine erfundenen klickbaren Quellenlinks erzeugt.
Die vorhandene native Originalvorschau bleibt ein gesonderter, lokal autorisierter Zugriff.
Ein künftiger direkter Chat-zu-Original-Link benötigt einen eigenen, geprüften Zugriffs- und Clientvertrag.

## Manuelle Abnahme auf macOS

Nur ein vollständig gebautes Testbundle und einen **neuen synthetischen** `--setup-root` verwenden.
Das Testpaket in einem eigenen Ausgabeordner nach `AGENTS.md` erstellen; vorhandene Pakete erhalten.
`scripts/mcp/run_ui.py` unterstützt den isolierten Start. Ein bereits gebautes Bundle kann so geöffnet werden:

```sh
ux_setup_root="$(mktemp -d /tmp/vauldy-ux.XXXXXX)"
open -n "/absoluter/Pfad/zum/Testpaket/Vauldy-UX-Preview.app" \
  --args --setup-root "$ux_setup_root"
```

| Prüffall | Erwartung |
| --- | --- |
| Leerer Testbestand | Einstieg führt zu Dateien/Ordnern; Beispiel ist erreichbar; kein Clientauswahl-Pflichtbildschirm. |
| Gemischte Auswahl | Einzeldatei und Ordner werden verarbeitet; Unterordnerwahl wirkt; Originale bleiben bytegleich. |
| Import und Schließen | Fortschritt und Abbruch sind verständlich; erfasste Dateien bleiben erhalten; kein zusätzlicher Zugriff entsteht. |
| Auswahl mit Prüfhinweisen | Nicht lesbare Dokumente bleiben ausgeschlossen; notwendige Hinweise und Zustimmungen lassen sich nicht überspringen. |
| Lokale Nutzung | „Nur lokal behalten“ legt kein neues Profil an und verändert keine vorhandene Freigabe. |
| Bestehende Freigabe | Abbrechen, Zurück und Weiter behalten die richtige Profil-ID; kein doppeltes Profil entsteht. |
| Wiederholter Import | „Dokumente hinzufügen“ verwendet die bestehende Umgebung; Freigabe erfolgt erst über die neue Auswahl. |
| Verschiedene Fenstergrößen | Hauptaktionen, Auswahlzähler und Hinweise bleiben erreichbar; lange Titel verdecken keine Bedienelemente. |
| Fehler und Wiederkehr | Fehlende Originale, unbekannter Dienststatus und abgelehnte Systemfreigaben erzeugen passende nächste Schritte. |

Browseranmeldung, Codeverlust, Ablauf und paralleler Pairingabschluss nur mit einem getrennten synthetischen Testanschluss prüfen.
Produktive Konten, Archive, Profile und bestehende Clientverbindungen sind keine Testdaten.
Einen echten Zielchat-Aufruf separat protokollieren: lokale UI, `MCPLocalProbe` und gespeichertes Pairing sind dafür kein Ersatz.
Bei jedem Durchlauf Paketversion, Buildkennung, Umgebung, ausgeführte Fälle, Ergebnis und offene Punkte festhalten.
