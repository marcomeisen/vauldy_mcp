# Vauldy Local-First · Entwicklungsstand

## ChatGPT-Verbindung sichtbar wiederherstellen · 10.12.2026 · 0.15.3

- Geprüfter Programmstand `70e8a64e7a4f546c4c487fc508aa4f9676111b98` auf
  `feature/vereinfachter-ux-flow`. Die native Verbindungshilfe zeigt eine
  hervorgehobene nächste Aktion und drei verständliche Schritte bis zur Frage im Chat.
- Reproduzierbare Ursache: Die gespeicherte Geräteanmeldung konnte auf eine
  widerrufene lokale Freigabe zeigen. Der alte Bearbeiten-Button fand das Profil
  nicht und reagierte nicht; der Start lieferte nur den allgemeinen Zugriffsfehler.
- Nicht verfügbare Freigaben öffnen einen Wiederherstellungsdialog. Vorhandene,
  lediglich geänderte Freigaben bleiben über den genauen Auswahlprozess bearbeitbar.
  Nach ausdrücklich bestätigter Trennung wird eine Ersatzfreigabe bewusst gewählt;
  kein erneuter Dateiimport ist für eine weiterhin gültige gespeicherte Auswahl nötig.
- Gezieltes Trennen prüft die bestätigte Profil-ID und die gesamte beobachtete
  Geräteidentität vor Stopp, Remote-Widerruf und abschließendem lokalen Commit.
  Eine zwischenzeitlich entstandene Anmeldung wird nicht entfernt. Ältere Agenten
  müssen vor dieser Wiederherstellung über „Software aktualisieren“ ersetzt werden.
- Erfolgreiche neue Status- und Grant-Antworten ersetzen alte Verbindungsfehler,
  einschließlich der gleichlautenden allgemeinen Warnung. Unabhängige Fehlermeldungen
  bleiben sichtbar. Normales Entfernen bereinigt nach lokalem Widerruf auch die
  passende Geräteanmeldung; ein unvollständiger Remote-Widerruf wird benannt.
- [Gezielter nativer Lauf](https://github.com/marcomeisen/vauldy_mcp/actions/runs/48487244631):
  **177 Tests in 18 Suites bestanden**, 12,450 s. Beide neuen Recovery-Suiten sowie
  alle vorhandenen Relay-, Schlüsselbund-, Anmelde-, Inventar-, Titel- und Privacy-Prüfungen
  im Filter bestehen. Frischer Release-Build aller sechs Programme, reale stdio,
  Titelpflege, isolierter App-Start und Paketnachweise bestehen ebenfalls.
- [Gesamtsuite](https://github.com/marcomeisen/vauldy_mcp/actions/runs/48487244648):
  **481 Tests in 70 Suites, 207 Issues in 11 Suites**, 981,942 s. Beide neuen
  Recovery-Suiten bestehen. Die fehlgeschlagenen Suite-Namen und jeweiligen Issue-Zahlen
  entsprechen exakt 0.15.2; keine vollständige Ursachenklärung und kein grünes Release-Gate.
- Tatsächlich geprüftes Paket **0.15.3**, Build `macho.19c0e535d6a33f7aa6fa5fdf39c3b091`,
  Apple Silicon ab macOS 14, 22.724.812 Bytes. ZIP SHA-256:
  `745bddbd982abf167b5f51c05d0b2a6591c286ee4ab54b0cad8c367522527675`.
  Heruntergeladenes Artefakt, beide ZIP-CRCs, inneres Manifest, alle sechs Programm-Hashes
  und das Logo erneut verifiziert. Ad-hoc signierte Entwicklungsvorschau.
- Der Nutzer führt den Test auf seinem Mac später durch. Keine produktive Installation,
  Kopplung oder Änderung von Kundendokumenten durch den Agenten; der tatsächliche
  Zugriff aus dem Zielchat ist noch nicht bestätigt.
- [Umsetzung und Bedienweg](chatgpt-connection-recovery.md) ·
  [Prüfnachweis](quality/chatgpt-connection-2026-12-10/summary.json).

## Blockierte Dokumentfreigabe wieder aufnehmen · 09.12.2026 · 0.15.2

- Geprüfter Programmstand `36447d93482739c34ee4c01068498499f687aa47` auf
  `feature/vereinfachter-ux-flow`. Die Änderung enthält Graphit, V-Logo und die
  Titelkorrekturen aus 0.15.1; der Produktname bleibt Vauldy.
- Ursache: Nach einer fehlgeschlagenen abschließenden Originalprüfung blieb der
  alte Übersichtsbericht sichtbar. „Erneut prüfen“ konnte denselben ungeprüften
  Cache laden. Ein einziges nicht freigabefähiges Dokument blockierte damit die
  vollständige Auswahl ohne einen konkreten, nutzbaren Fehlerhinweis.
- Aktuelle Prüfbefunde werden in die vollständige Anzeige übernommen. Betroffene
  Dokumente, fehlender Zugriff und veränderte Originale werden konkret benannt.
  Zustimmung wird zurückgesetzt; die Auswahl bleibt erhalten. Originalzugriff
  kann repariert oder die blockierte Teilmenge ausdrücklich abgewählt werden.
- Explizites erneutes Prüfen verifiziert ausgewählte neue Originale und bekannte
  negative Befunde. Reparierte, bereits abgewählte Dokumente werden wieder
  auswählbar, ohne automatisch ausgewählt oder freigegeben zu werden. Die eigentliche
  Bestätigung verwendet weiter nur den frischen Bericht für exakt neu bestätigte IDs.
  Runtime-Validierungsregeln, bestehende Freigaben und Originalbytes bleiben erhalten.
- [Gezielter nativer Lauf](https://github.com/marcomeisen/vauldy_mcp/actions/runs/48246895771):
  **121 Tests in 12 Suites bestanden**, darunter sechs neue Recovery-Testfunktionen
  mit beiden Originalfehlerfällen. Frischer Release-Build aller sechs Programme,
  reale paketierte stdio, Titelpflege, isolierter Startup-Smoke und Paketnachweise
  bestanden. macOS 15.8.2 ARM64, Xcode 26.3, Apple Swift 6.2.4.
- [Gesamtsuite](https://github.com/marcomeisen/vauldy_mcp/actions/runs/48246895720):
  **460 Tests in 68 Suites, 207 Issues in 11 Suites**, 948,670 s. Die Recovery-Suite
  besteht auch dort. Fehlgeschlagene Suiten und jeweilige Issue-Zahlen entsprechen
  dem vorigen 0.15.1-Lauf; kein vollständiger Ursachenbeweis und kein grüner Release-Gate.
- Tatsächlich geprüftes Paket **0.15.2**, Build `macho.2dd26d1fcb5e3e6ab21b33f11b951487`;
  ZIP SHA-256 `526d3f57083835e620faf1d7d6c94a2a9da7057230eb2b893c24ab19925fe623`,
  22.658.239 Bytes. Heruntergeladenes Artefakt, enthaltenes Installations-ZIP,
  Manifest und alle sechs Programme gegen die CI-Prüfnachweise verifiziert.
  Ad-hoc signierte Entwicklungsvorschau für Apple Silicon ab macOS 14.
- Der ausdrücklich benannte hiesige Arbeitsordner ist bereinigt: zwei alte ZIPs
  und drei temporäre Arbeitsdateien entfernt, zusammen 67.829.229 Bytes. Aktuelles
  Paket und Projektquellen bleiben erhalten.
- [Umsetzung](grant-recovery-fix.md) und
  [maschinenlesbarer Prüfnachweis](quality/grant-recovery-2026-12-09/summary.json).
  Reale Kundendokumente wurden nicht inspiziert; der Mac war beim Statusabruf
  nicht verbunden. Keine produktive Installation, Profiländerung oder Veröffentlichung
  durch den Agenten. Native Sichtprüfung und tatsächliche Zielchat-Nutzung stehen aus.

## Graphit, reduziertes Logo und Dokumenttitel · 08.12.2026 · 0.15.1

- Umsetzung auf `feature/vereinfachter-ux-flow`, geprüfter Programmstand
  `a34200aab86490de3a08d12377430685ab82004b`. Graphit ersetzt grüne Akzente;
  ein reduziertes V-Zeichen erscheint in Einrichtung, Finder und Dock.
- Automatische Titel lassen fehlende Aussteller aus. Die native Anzeige bereinigt
  alte Platzhalter und nutzt aktuelle gespeicherte Analysebelege. Originaldateinamen
  mit und ohne Endung sind als alte automatische Fallbacks erkennbar. Eigene Titel
  bleiben vorrangig; ohne Beleg bleibt ein ausdrücklich gekennzeichneter Dateiname.
- [Gezielter nativer Lauf](https://github.com/marcomeisen/vauldy_mcp/actions/runs/48171630000):
  115 Tests in 11 Suites bestanden; frischer Release-Build aller sechs Programme,
  paketierte stdio, Titelpflege über CLI/MCP, isolierter Startup-Smoke sowie
  Paket-/Icon-Herkunft bestanden. macOS 15.8.2 ARM64, Xcode 26.3, Apple Swift 6.2.4.
- Geprüftes ad-hoc Paket **0.15.1**, Build `macho.9c55d56496c73ff883d6ab3bfd04c31e`;
  ZIP SHA-256 `24340df55d864bc87351001628278bad003c96b605d48fcdfd4537c2f5635849`.
- [Gesamtsuite](https://github.com/marcomeisen/vauldy_mcp/actions/runs/48171629612):
  454 Tests in 67 Suites, 207 Issues in 11 Suites. Dieselben fehlgeschlagenen
  Suiten und jeweiligen Issue-Zahlen wie im vorherigen UX-Lauf; kein vollständiger
  Ursachenbeweis. Vor Veröffentlichung bleibt die vollständige Regression offen.
- Details: [Graphit und Titelursachen](graphit-title-fix.md). Der reale Vauldy-Mac
  war nicht verbunden; einzelne Kundendokumente wurden nicht inspiziert. Native
  Sichtprüfung und echter synthetischer Zielchat-Nachweis stehen weiter aus.

## Vereinfachter Begleiter und Einrichtung · 07.12.2026 · 0.15.0

- Umsetzung auf `feature/vereinfachter-ux-flow` aus `3328872292de6ea82f46e5feb5f12ede41254cae`.
  Die Referenzperson steht für einfache Bedienung; vorhandene Tastatur-, Fokus-, Kontrast-
  und VoiceOver-Unterstützung bleibt erhalten. Der native Begleiter bleibt bei Übersicht
  und Dokumenten; Verbindungen, Freigaben, Ordner und Diagnose sind über Einstellungen erreichbar.
- Ein zusammenhängender Ablauf führt durch Dokumente, genaue Freigabe und ChatGPT-Anmeldung.
  Datei- und einmaliger Ordnerimport teilen sich einen Auswahldialog. Einzeldateien bleiben
  verwaltete Kopien, Ordnerdateien schreibgeschützte Originalverweise. Überwachung bleibt
  eine eigene bewusste Aktion. Ausdrücklich importierte geeignete Dokumente werden als
  Auswahl vorgeschlagen; dadurch entsteht keine Freigabe. Qualitätsprüfung, genaue IDs,
  Originalnachweis, Profilrevision und Cloud-Zustimmung bleiben verbindlich.
- Der erste Nutzen ist eine konkrete Frage im vorhandenen Chatbot. Die App besitzt keinen
  eigenen Chat. Verbindungseinstellung, laufender Dienst und lokale Diagnose werden nicht
  als erfolgreiche Antwort im Zielchat bezeichnet. Die MCP-Anleitung fordert verständliche
  Antworten mit belegten Titeln und physischen Seiten, ohne erfundene Original-Links.
- Tagesnutzung: neue Dokumente hinzufügen, wiederfinden, Original öffnen und bestehende
  Freigabe bearbeiten. Technische Kennungen und optionale Analysedetails sind eingeklappt.
  Neue Importe erzeugen weder weitere Profile noch automatische Freigabeerweiterungen.
- Wiederaufnahme verwendet die gespeicherte Profil-ID. Ein neuer nativer UI-Eintrag merkt
  die ausdrücklich gewählte ChatGPT-Verbindungsart unabhängig vom frei wählbaren Namen;
  er ist keine Autorisierung. Ein abgelaufener Anmeldeversuch wird nur bei unveränderter,
  noch nicht abgeschlossener Pairing-ID atomar verworfen. Ein inzwischen erfolgreicher
  Login und andere Versuche bleiben erhalten. Bestätigungscodes bleiben im Arbeitsspeicher
  an den jeweiligen Versuch gebunden.
- Neue Tests decken Zustandsableitung, Pause, Diagnosegrenzen, isolierte Importe ohne
  Freigabeänderung, native UI-Zuordnung und konkurrierende Anmeldeabschlüsse ab.
  Alle vier neuen Suites sowie bestehende Tests für Freigaben, MCP-Zugriffsgrenzen und
  ausdrückliche Schlüsselbundautorisierung sind im nativen Gesamtlauf bestanden.
  Lokaler `git diff --check` ist ohne Befund.
- [Vollständiger nativer Lauf](https://github.com/marcomeisen/vauldy_mcp/actions/runs/47771857660)
  auf macOS 15.8.2/ARM64, Xcode 26.3, Swift 6.2.4 gegen `1a39e869`:
  alle Produkte kompiliert; 437 Tests in 67 Suites vollständig ausgeführt, insgesamt
  **207 Issues in 11 bestehenden OCR-, Basisanalyse- und Privacy-Suites**. Der Lauf ist
  fehlgeschlagen und bleibt ein offener Release-Gate. Issues sind einzelne gemeldete
  Abweichungen, keine Anzahl fehlgeschlagener Tests. Keine Erwartungen oder Schwellen
  wurden abgesenkt. Die nötigen Compilerkorrekturen beschränken sich auf unveränderte
  `@main`-Dateien unter neuen Dateinamen und zwei gleichwertig aufgeteilte Ausdrücke.
- Der [getrennte Baselinevergleich](https://github.com/marcomeisen/vauldy_mcp/actions/runs/47775624738)
  reproduziert **22 Issues in 9 Tests / 3 Suites** am Ausgangsstand `3328872292` auf
  derselben Toolchain: `IdentifierPrivacyCompletionTests`, `PrivacyOutputGoldenTests`
  und `OCRSourcePunctuationTests`. Teststellen, Häufigkeiten und die jeweiligen
  Fehlermeldungszeilen stimmen mit dem Volltest überein. Dafür wurden ausschließlich
  die beschriebenen Compileranpassungen angewendet; die Erwartungen blieben unverändert.
  Dies ist kein vollständiger Vergleich der übrigen 185 Issues und kein bestandener Release-Gate.
- [Ad-hoc Vorschaupaket](https://github.com/marcomeisen/vauldy_mcp/actions/runs/47775624738/artifacts/16040757292)
  aus frischem Release-Build `9bc26a574a` vollständig erstellt und geprüft: Version
  **0.15.0**, ARM64, mindestens macOS 14, Build `macho.26d38e7e1cd631fbae54a081ef1a392f`.
  Alle sechs Paketprogramme enthalten denselben Produktstand. Paketierer, reale stdio-
  Kommunikation, isolierter nativer Startup-Smoke und Herkunftsprüfung bestanden.
  Beim Start blieben Snapshot, Konfiguration und Original unverändert; kein angehaltener
  Importworker wurde gestartet. Diese Prüfung ist keine visuelle Abnahme.
- ZIP `Vauldy-UX-Preview.zip`, 22.248.823 Bytes, SHA-256
  `ad63e9e78b29c55420e50fdc0eef48cfe21216298dc26a7ed8aa0b9e8b13fb73`.
  Prüfsummen des heruntergeladenen Artefakts und des enthaltenen Pakets sind verifiziert.
  Downloadartefakt bis 14.12.2026 verfügbar; Manifest und `verification.json` benennen den
  offenen Vollregressionsstatus ausdrücklich. Keine produktive Installation,
  Relay-Veröffentlichung oder Änderung bestehender Dokumente/Freigaben.
- Vollständige Kennungen, Ergebnisse und Grenzen: [Prüfnachweis](quality/ux-flow-2026-12-07/summary.json).
- Offen bis zur Abnahme: native Sichtprüfung aller Screens auf dem Mac und reale erste
  Frage über einen gesonderten synthetischen Zielchat. Ein CI-Build ersetzt diese Nachweise
  nicht; das Testpaket ist keine notarisiert freigegebene Kundenversion.

## Dokumentfreigabe, Claude und Ordnerzugriff · 21.11.2026

- Die neue Bestätigung bindet Originalnachweise an die Versionen der neu gewählten Dokumente. Lokale Verbindungen und Relay prüfen die Auswahl beim Speichern. Bestehende Profilrevisionen und ausdrückliche Zustimmung bleiben Teil der Prüfung.
- Erstellen und Aktualisieren verwenden dieselbe Auswahlentscheidung. Ein Widerruf und seine lokale Kennzeichnung werden im selben Profil gespeichert. Bestehende lokale Präferenzen bleiben lesbar.
- SQLite hält eine lokale, verwerfbare Freigabeübersicht vor. Änderungen werden anhand der gespeicherten Datensatzversion erkannt. Nur fehlende oder geänderte Zeilen müssen neu aufgebaut werden. Ältere JSON-Archive werden weiterhin unterstützt.
- Die Aktion „Das kann der Chatbot lesen“ zeigt lokal bereinigte Zusammenfassung, Analysefelder und Quelltext. Claude Desktop und Claude über HTTPS sind im Einrichtungsassistenten direkt sichtbar.
- Beim Auswählen eines Überwachungsordners erzeugt der Importhelfer den Leseverweis selbst. Das ermöglicht demselben Helfer, ihn beim späteren Scan aufzulösen.

## Fehlende Dokumente in der Freigabeauswahl · 20.11.2026

- [x] Schreibgeschützte Prüfung des lokalen Bestands und der gespeicherten Freigabeentscheidungen: 387 eindeutige Dokumente, zum Prüfzeitpunkt 141 im Profil ausgewählt, 134 weitere nach gespeichertem Zustand lesbar und auswählbar, 112 derzeit nicht neu auswählbar. Alle 134 waren durch den bisherigen Freigabeablauf automatisch als „Nur lokal behalten“ gespeichert worden. Dadurch fehlten sie im Filter für offene Entscheidungen; zusätzlich schloss die bisherige Sammelauswahl ihre Prüfhinweise aus. Der Bestand kann sich durch laufende Verarbeitung ändern. Keine produktiven Inhalte, Profile oder Freigaben geändert.
- [x] Die Freigabeansicht zeigt Gesamtbestand, bereits freigegebene, neu auswählbare und derzeit nicht auswählbare Dokumente getrennt. Der Filter „Nur noch nicht freigegebene Dokumente“ umfasst auch bisher lokal gehaltene Dokumente. Neu auswählbare Zeilen stehen vor blockierten und bereits freigegebenen. Ein eigener Sammelknopf wählt angezeigte lesbare Dokumente mit Prüfhinweisen nach einem Hinweisdialog; dabei wird auch die Zahl bisher lokal gehaltener Dokumente genannt. Nicht auswählbare Zeilen bleiben ausgeschlossen. Die finale gesonderte Hinweis- und Cloud-Zustimmung sowie die Originalprüfung bleiben erforderlich.
- [x] Neu importierte, nicht ausgewählte Dokumente werden bei einer Freigabe nicht mehr automatisch als „Nur lokal behalten“ markiert. Nur ausdrücklich aus einer bestehenden Freigabe entfernte Dokumente erhalten weiterhin diese Entscheidung.
- [x] `InventoryWorkflowTests` in temporärer Quellkopie mit macOS-Dateizugriff: 26 Tests in zwei Suites bestanden. Die Tests decken Sammelauswahl mit Prüfhinweisen, bisher lokal gehaltene Dokumente, nicht erreichbare Originale und den Unterschied zwischen entfernten und nie freigegebenen Dokumenten ab. Der frühere `git diff --check` war ohne Befund; bei der abschließenden Wiederholung meldete Git ein beschädigtes Packfile (`pack-9628b75a73f79dde9e01ad9ca7676dc60e3788d6.pack`) und konnte den Diff nicht mehr lesen. Der Checkout muss für weitere Git-Arbeit repariert oder frisch geklont werden.
- [x] Neues ad-hoc signiertes Testpaket `dist/mcp/grant-selection-local-choice-20261120/Vauldy MCP Freigabe Korrektur Test.zip` gebaut und nach Entpacken geprüft. Version 0.14.20, Server-Build `macho.8b8c87a1f32a3481b979b7db3221da05`, Setup-SHA-256 `ae3d98213e70ec07b972e464b749a6eaf607fea46ba7611a25899dffd86d7736`, ZIP-SHA-256 `654e2b70bc1061b9cbc88bfad11536eb882bfdd151681cf95593c1628e55f23c`. `setup_startup_smoke_test.py` bestand mit synthetischem Bestand: kein neuer Worker, Snapshot, Konfiguration und Original unverändert.
- [ ] Native Sichtprüfung der korrigierten Freigabeliste mit synthetischem Profil, vollständige Releasegates und Zielchat-Abnahme stehen vor einem produktiven Rollout aus. Das Testpaket ist weder installiert noch notarisiert.

## Schnellere Dokumentfreigabe · 18.11.2026

- [x] Die Dokumentauswahl lädt ohne vollständige Originalprüfung. Gespeicherte Originalzustände dienen nur als Vorschau; daraus entsteht kein Freigabenachweis. Bei der endgültigen Bestätigung werden ausschließlich neu freizugebende Originale vollständig gelesen und gegen ihren Hash geprüft. Bestehende Freigaben bleiben erhalten; Snapshot, Profilrevision und Relay-Prüfung bleiben verbindlich.
- [x] Während der Bestätigung sind die aktuell geprüfte Datei und ihre laufende Prüfzeit sichtbar. Der gleiche verzögerte Prüfpfad gilt für lokale Bestände und ältere Archivansichten.
- [x] `InventoryWorkflowTests` im temporären, quellgleichen Build mit macOS-Dateizugriff bestanden: 26 Tests in zwei Suites. Neuer Test: schnelle Vorschau ohne Nachweis, gezielte Prüfung der Auswahl, nicht ausgewähltes geändertes Original und Ablehnung eines geänderten ausgewählten Originals. `git diff --check` ohne Befund.
- [x] Ad-hoc signiertes Testpaket `dist/mcp/grant-speed-20261118/Vauldy MCP Freigabe Schnell Test.zip` mit allen sechs Programmen gebaut und vom Paketierer nach Entpacken geprüft. Version 0.14.20, Build `macho.8b8c87a1f32a3481b979b7db3221da05`, ZIP-SHA-256 `6d3dbbf7c2a593fa473785bb55388b4051bc49bca85f9043afd52cf63002fd4a`. `setup_startup_smoke_test.py` bestand mit synthetischem Bestand; beim Öffnen wurde kein Worker gestartet und Snapshot, Konfiguration und Original blieben unverändert.
- [ ] Native Sichtprüfung des neuen Freigabeablaufs mit synthetischem Profil sowie produktive Installation und Zielchat-Abnahme stehen aus. Das Testpaket ist weder installiert noch notarisiert.

## MCP-Oberfläche auf aktuellem Stand 0.14.20 · 18.11.2026

- [x] Prüfzustand der Dokumentfreigabe mit eigener kompakter Ansicht umgesetzt: Zweck und Empfänger stehen direkt sichtbar; ein numerischer Fortschritt erscheint nur bei tatsächlich gemeldeten Prüfwerten, sonst ein unbestimmter Indikator. Abbruch oder Fehler führen zu einer klaren Wiederholungsoption, ohne eine Freigabe zu erweitern.
- [x] Dokumentauswahl verdichtet: Titel und Status in einer Zeile, seltene Aktionen im Zeilenmenü, Prüfdetails bei Hinweisen aufklappbar. Auswahlzähler und „Auswahl überprüfen“ bleiben im festen unteren Bereich sichtbar.
- [x] Finale Freigabe verdichtet: Zahl der freigegebenen, neuen und entfernten Dokumente sowie die ersten Änderungen direkt sichtbar; vollständige Auswahl und weitere Änderungen aufklappbar. Zustimmung und endgültige Aktion bleiben getrennt, die Aktion unten sichtbar. Bestehende Freigabe-, Revisions- und Snapshotprüfungen bleiben erhalten.
- [x] Debug-Build der Setup-App und `InventoryWorkflowTests` mit synthetischen Beständen bestanden: 25 Tests in zwei Suites. Der erste Testlauf wurde durch macOS-Sandbox-Erweiterungen blockiert; derselbe Lauf mit Testdateirechten bestand vollständig.
- [x] Neues ad-hoc signiertes Testpaket `dist/mcp/freigabe-flow-20261118-0.14.20/Vauldy MCP Freigabe 01420 Test.zip` erstellt und vom Paketierer nach Entpacken geprüft. Produktversion 0.14.20, MCP-Build `macho.799e20cc707b33aea419ef1fbe8ffaad`, ZIP-SHA-256 `c0273019ae0f695944f3e74c71915ab35b2c0e84365f63811a88ad31340a3d3b`, Setup-Binär-SHA-256 `daefcdc474f499d17ef1cac3666b7b64201af41767fedab851bc8bc2f903b34a`. Nicht installiert oder notarisiert.
- [x] `setup_startup_smoke_test.py` gegen das neue Paket bestanden: synthetischer gestoppter Beobachtungsordner wurde beim UI-Start nicht fortgesetzt; Snapshot, Konfiguration und Original blieben unverändert. Der erste Kaltlauf erreichte wegen des 90-Sekunden-Importlimits die UI nicht, die Wiederholung bestand.
- [ ] Native Sichtprüfung des neuen Prüf- und Bestätigungsdialogs mit synthetischem Profil nachholen. Ein produktiver Rollout benötigt weiterhin die Releasegates aus `AGENTS.md`.

- [x] Versionsabgleich: `/Applications/Vauldy MCP Einrichtung.app` und der enthaltene `vauldy-mcp` melden 0.14.20, Build `macho.6b92064aabcb38d0bb62a26b6fc4221a`. Remote-`main` steht auf `c5a4a52` und deklariert ebenfalls 0.14.20. Der zuvor benutzte synchronisierte Checkout `vauldy_mcp` blieb auf 0.14.6 und hat ein beschädigtes Git-Pack; er wurde nicht als aktueller Quellstand weiterverwendet.
- [x] Frischen Checkout `vauldy_mcp_current` von Remote-`main` erstellt. Die UI-Anpassungen gezielt in die aktuellen SwiftUI-Ansichten übernommen: direkte Freigabenavigation, Datei- und Ordner-Einstieg, blaugrüner Akzent, Sammelauswahl für sichtbare freigabefähige Dokumente ohne Prüfhinweise, Rücknahme neuer Auswahl und vollständige Prüfliste vor Bestätigung. Aktuelle OAuth- und Titeländerungen des Basisstands erhalten.
- [x] Debug-Build der Setup-App und `InventoryWorkflowTests` auf 0.14.20 bestanden: 25 Tests in zwei Suites. Der neue Test prüft die Sammelauswahl, den Ausschluss von Prüfhinweisen und den Erhalt bestehender Freigaben.
- [x] Vollständiges ad-hoc signiertes Testpaket `dist/mcp/ui-konzept-20261118-0.14.20/Vauldy MCP UI 01420 Test.zip` frisch gebaut und vom Paketierer nach Entpacken geprüft. Produktversion 0.14.20, Build `macho.799e20cc707b33aea419ef1fbe8ffaad`, SHA-256 `2491dfaf1dfd612d36539ab6046087cd4ad686d5acbeccfc676d33addfd8e340`. Das Paket ist nicht notarisiert und nicht installiert.
- [x] `setup_startup_smoke_test.py` gegen das neue Bundle bestanden: synthetischer gestoppter Beobachtungsordner wurde beim UI-Start nicht fortgesetzt; Snapshot, Konfiguration und Original blieben unverändert.
- [ ] Manuelle visuelle Prüfung der neuen Ansichten mit synthetischem `--setup-root` nachholen. Ein produktiver Rollout benötigt zusätzlich die in `AGENTS.md` genannten Releasegates und einen Nachweis im Zielchat.

Nächster Schritt: Visuelle Prüfung mit synthetischem Bestand; danach über eine spätere Installation oder Veröffentlichung getrennt entscheiden.

Integrationsstand `main` (zuvor Arbeitsbranch `codex/local-first-product-readiness`). Jede Verbindung nutzt den MCP auf dem Mac des jeweiligen Kunden. Auf ausdrücklichen Nutzerauftrag ist der bestehende lokale Bestand auf SQLite als führenden Speicher umgestellt; JSON bleibt als verifiziertes Backup erhalten. Bestehende andere JSON-Bestände werden nicht automatisch migriert. Die Kundenabnahme folgt auf die intern geprüfte lokale Architektur.

Die Weiterentwicklung konzentriert sich auf den eigenständigen Vauldy MCP. Der Chatbot ist die einzige Oberfläche für die Dokumentarbeit. Die Vauldy-Hauptapp ist aus dem Entwicklungsumfang ausgeschieden. Der vorhandene MCP-Einrichtungsassistent ist ein technischer Installations- und Verbindungsweg. Die künftige Einrichtung und Freigabeverwaltung werden separat vom Chatbetrieb festgelegt.

Nach jeder Iteration werden die betreffenden Aufgaben abgehakt und der tatsächliche Prüfnachweis, offene Punkte und der nächste Schritt unten ergänzt. Die Reihenfolge in den offenen Abschnitten gilt als Arbeitsreihenfolge.

## Neutrale Titel nach erneutem Öffnen · 16.11.2026

- [x] Die drei vom Screenshot erkennbaren Importzeitpunkte schreibgeschützt und nur anhand von Titel-/Zustandsmetadaten geprüft: Der neutrale Titel ist bereits gespeichert, nicht durch eine UI-Aktualisierung erfunden. Der abgeschlossene Einseiter hat OCR-Text, aber weder belegten Dokumenttyp noch Aussteller in der Basisanalyse; die aktuelle lokale Titelvorschau bleibt ebenfalls neutral. Keine Originale, OCR-Inhalte, Profile oder Freigaben verändert.
- [x] Die Dokumentliste zeigt bei neutralem automatischem Titel künftig den Originaldateinamen ohne Erweiterung und kennzeichnet ihn ausdrücklich als Dateinamen. Bestätigte automatische und manuelle Titel bleiben unverändert. Zwei gezielte Swift-Tests bestanden; vollständiger OCR-Lauf für diese reine Anzeigeänderung nicht wiederholt.
- [x] Neues Paket 0.14.20 in `dist/mcp/title-display-2026-11-16-0.14.20/Vauldy-MCP-macOS.zip` erstellt und geprüft; Build `macho.6b92064aabcb38d0bb62a26b6fc4221a`, SHA-256 `5e3a3e22e050b1eb17f16df7741fd1deb5bc70d913fdbc1efc9b0348c631d633`. ZIP-CRC, Relay-Parität und reale stdio-Antworten bestanden.
- [ ] Eine spezifische automatisch erzeugte Überschrift für den betroffenen Beleg erfordert belegbaren Quelltext. Die frühere kurz sichtbare Beschriftung ist nicht getrennt gespeichert und lässt sich ohne Beispiel nicht zuverlässig rekonstruieren. Version 0.14.20 ist noch nicht in der laufenden App installiert.

## Titel bei neuem Import und erneutem OCR · 16.11.2026

- [x] Import- und beide UI-Wiederholungswege geprüft: `fresh: true` erreicht den Worker; OCR und Basisanalyse werden vor dem atomaren Speichern des automatisch erzeugten Titels ausgeführt.
- [x] Legacy-Migration korrigiert: Exakt `Ohne Titel` und `Dokument – Aussteller unbekannt` ohne gespeicherte Titelherkunft werden beim nächsten OCR-Lauf nicht mehr als manuelle Bezeichnung festgeschrieben. Eindeutige manuelle Bezeichnungen bleiben erhalten.
- [x] 24 gezielte Titel-/Layouttests mit neuem Import, erneutem OCR, Legacy-Platzhaltern und manuellem Titel bestanden. Vier native Vektor-OCR-Tests mit synthetischen PDFs außerhalb der Dateisandbox bestanden; der identische Lauf in der Dateisandbox lieferte leeren Vision-Text. Reale MCP-stdio-Antworten und Relay-Discovery-Parität bestanden.
- [x] Paket 0.14.19 aus frischem Release-Build in `dist/mcp/title-fix-2026-11-16-0.14.19/Vauldy-MCP-macOS.zip` erstellt und vom Paketierer geprüft; ZIP-CRC vollständig, Build `macho.b09f784d63be3500b9748e848fb968eb`, SHA-256 `3f2bc1bf365782e78790da13b99376620c236c26efd3767cf8cc82083d22f654`.
- [ ] Neue Version ist nicht im laufenden Produkt installiert. Der gezeigte abgeschlossene Beleg bleibt ohne eindeutige, quellbelegte Überschrift neutral; für eine gezielte Regel wird eine anonymisierte erste Seite oder der relevante OCR-Ausschnitt benötigt.

Eine erneute OCR berechnet den automatischen Titel aus dem neu gespeicherten Text; sie kann ohne belegte Überschrift keinen spezifischen Titel garantieren. Der laufende OCR-Auftrag zeigt bis zum Commit weiterhin den neutralen Zwischentitel.

## Produktive Titelprüfung und Angebotsüberschriften · 16.11.2026

- [x] Laufende App anhand des tatsächlich geöffneten Bundles als 0.14.6 verifiziert. Die ebenfalls vorhandene ältere `/Applications/Vauldy.app` ist nicht die vom Nutzer gezeigte App.
- [x] Produktive Titelvorschau gegen 141 lokale Dokumente gelesen: neun bereits durch 0.14.6 belegbar verbesserte Titel waren noch nicht gespeichert. Diese neun mit `retitle` übernommen; genau neun Datensätze geändert, Profil bytegleich.
- [x] Die zwei im Screenshot gezeigten Angebote anhand von Seite 1 geprüft: Angebotsnummer, betroffener Bereich und REMO GmbH sind im gespeicherten OCR belegt. Die lokalen Titel gezielt auf „Angebot Nr. A059-21-PR – Terrasse – REMO GmbH“ und „Angebot Nr. A058-21-PR – KG – REMO GmbH“ gesetzt. Genau zwei weitere Datensätze geändert; beide Titel in der laufenden 0.14.6-Dokumentansicht sichtbar. Freigabe weiterhin 140.
- [x] Enge automatische Regel für gedruckte Angebote mit eindeutigem Angebotsbeleg, Bereich und bestätigtem Aussteller in `OpeningPageTitle` ergänzt. Sie verwirft einen bloßen Rechtsform-Zusatz ohne belegten Firmennamen. 7 `OpeningPageTitleTests` und 8 benachbarte `LayoutDocumentTitleTests` bestanden. Die nur lesende Vorschau des neu gebauten Programms liefert für beide echten Angebote exakt die gespeicherten Titel.
- [x] Frisches Release-Build aller sechs Paketprogramme erstellt. Separates lokales Prüf-ZIP `dist/mcp/title-offer-20261116/Vauldy Titelpruefung.zip` (20.122.268 Bytes, SHA-256 `7db03a9658d0848c557a17cd54db82be2fe1a94a8940483c5aa945d0509b891b`, Build `macho.b29b784ab36e36139209815e4c83ba29`) nach dem Entpacken tief geprüft, ad hoc signiert. Der Paketierer verwendete `--skip-build`, nachdem die sechs Release-Binärdateien aus dem aktuellen Quellstand frisch gebaut und an seinen erwarteten Binärpfad kopiert wurden; deshalb lautet der Paketmarker `buildMode=reused` und `sourceCommit=null`.
- [x] Für den Push ein endgültig benanntes lokales Installations-ZIP `dist/mcp/title-offer-release-20261116/Vauldy MCP Einrichtung.zip` erstellt (20.122.613 Bytes, SHA-256 `1db3bcf5cd62bff8fc952b6a560b39c54786992ffac5890e18df39fa59b1ba11`, gleicher Build `macho.b29b784ab36e36139209815e4c83ba29`). Die fünf eingebetteten Dienstprogramme sind bytegleich zum geprüften Paket; die Setup-Binärsignatur unterscheidet sich durch den Bundle-Namen. Paketierer prüfte Signatur und entpacktes ZIP.
- [x] Reale stdio-Antworten des paketierten MCP für Initialisierung, Werkzeuge, Privacy, Widerruf und beide Antwortkanäle bestanden. Der vollständige Swift-Lauf mit 384 Tests in 61 Suites meldete 27 Probleme: 24 in zwei nativen OCR-Golden-Suites und drei durch feste `.build/debug`-Pfade im isolierten Build. Die drei Pfadfälle bestanden bei gezielter Wiederholung mit temporären Debug-Links (32 Tests in drei Suites); Links danach entfernt. Der Titel-Wiretest stoppte beim synthetischen Importstatus `partial`; das unveränderte installierte 0.14.6-Programm liefert für dieselbe Vorlage ebenfalls `partial`. Keine dieser Abweichungen ist als bestandener Release-Gate gewertet.
- [ ] Die automatische Regel ist noch nicht produktiv installiert. Vor einem Rollout vollständige Releasegates einschließlich nativer OCR, stdio-Wiretests und Paket-/Zielclientprüfung ausführen. Die zwei manuell gesetzten produktiven Titel bleiben unabhängig davon erhalten.

Die Titelvorschau zeigte weiterhin zahlreiche allgemeine Titel, für die der aktuelle Algorithmus keine eindeutige Überschrift belegt. Eine erneute OCR allein startet keine pauschale Titelneubestimmung; unklare Fälle benötigen eigene Quellprüfung statt Dateinamenraten.

## Produktive Freigabe nach Importen · 16.11.2026

- [x] Ursache geprüft: Der lokale SQLite-Bestand enthält 141 Dokumente, das bestehende ChatGPT-Profil hatte weiterhin die frühere explizite Auswahl von 96 IDs. Die MCP-Statusabfrage bestätigte 96/96; es lag kein Pagination- oder Anzeigeproblem vor.
- [x] Über den nativen Qualitäts- und Freigabeablauf nach ausdrücklicher Bestätigung 44 weitere lesbare Dokumente ausgewählt. Keine alte Freigabe entfernt. Der produktive MCP-Status bestätigt anschließend 140 freigegebene und 140 durchsuchbare Dokumente; die vorhandene ChatGPT-Verbindung blieb erhalten.
- [ ] Ein fünfseitiges Fotodokument bleibt außerhalb der Freigabe. Es enthält auf keiner Seite lesbaren OCR-Text (`noReadableText`); der native Qualitätsbericht stuft es deshalb als nicht neu freigebbar ein. Ein gezielter OCR-Wiederholungslauf und der einmalige Bestandsabgleich machten es nicht lesbar. Nächster Schritt: Originalverweis und Bild-/OCR-Pipeline dieses Dokuments gezielt prüfen und erst nach belastbarem Text eine neue explizite Freigabe bestätigen.

Prüfung: Produktiver `get_vault_status` vor/nach der Auswahl (96 → 140), nativer Qualitätsbericht (141 lokal, 140 lesbar, 1 nicht neu freigebbar), schreibgeschützte SQLite-Zählung (141). Keine Codeänderung, kein Build und keine synthetischen Tests in dieser Betriebsiteration.

## Direkter E-Mail-Import und lokaler Bestand 0.14.6 · 15.11.2026

- [x] EML aus beobachteten Ordnern, Einzeldateiauswahl und Ordnerimport. Betreff,
  Absender, Datum und Nachrichtentext aus MIME vor Ort übernehmen. PDF- und
  unterstützte Bildanhänge als eigene Dokumente speichern und erkennen.
- [x] Neue lokale Einträge direkt anzeigen. Neu hinzugefügte und vorhandene
  Dokumente sowie erneut gelesenen Text im Bericht getrennt zählen. Bestandszahl
  getrennt von der Chatbot-Auswahl. Textwartung eingeklappt, optionale Basisangaben
  in der Dokumentansicht. Angehaltene Überwachung und nicht erreichbare Ordner
  mit sichtbaren Schritten zum Fortsetzen und zur erneuten Ordnerauswahl.
- [x] Test run with 383 tests in 61 suites passed after 220.976 seconds. Zwei optionale Tests übersprungen.
  Native Oberfläche, beobachtete Ordner, EML-Deduplikation und Freigaben, Stdio,
  Titelpflege, Werkzeugparität und isoliertes Update/Rollback am Paket geprüft.
- [ ] Gesonderte Formate und direkte Postfachanbindung sind offen. Das lokale Paket
  ist ad hoc signiert. Die installierte App und der tatsächliche Bestand wurden
  in dieser Iteration nicht aktualisiert.

[Prüfnachweis und Paketkennung](quality/release-0.14.6-2026-11-15/summary.json).

## Betreff, Titelbausteine und Hinweise für Chatfragen 0.14.5 · 14.11.2026

- [x] Betreffzeilen auf Seite 1 und gleichseitig belegte Bausteine für Aussteller,
  Bezugsjahr und Zeitraum. Konkurrierende Aussteller auslassen. Erste Seite
  vor abweichenden Dokumentarten in Anlagen bevorzugen.
- [x] Schreibgeschützte Durchsicht der 18 neuesten Dateien. 14 aktuelle
  Änderungsvorschläge und vier getrennt gekennzeichnete historische Vorschläge.
  Bei allen 18 stimmt der erwartete Dokumentanlass. Archiv und Freigaben wurden
  per Bytevergleich geprüft. Keine neue OCR im persönlichen Bestand.
- [x] Leseumfang und mögliche Folgen für Chatfragen sichtbar. Fehlender
  Seitentext, erkannte Unsicherheit und frühere Originalfassung sind unterscheidbar.
  Drei Zustände in einem isolierten synthetischen macOS-Testbestand geprüft.
- [x] Test run with 378 tests in 60 suites passed after 201.970 seconds. Zwei optionale Tests übersprungen.
  Titelpflege, Stdio, Werkzeugparität und isoliertes Update/Rollback am Paket geprüft.
- [ ] Weitere Vorlagen für Betreff und Absender auf einem unabhängigen Korpus prüfen.
  Installationsprüfung auf einem frischen Offline-Mac bleibt offen.

[Prüfnachweis und Paketkennung](quality/release-0.14.5-2026-11-14/summary.json).

## Layoutbasierte Titel 0.14.4 · 14.11.2026

- [x] Automatische Titel aus überprüften Zeilenpositionen, Zeilenhöhe und Abstand
  bestimmen. Layoutentscheidungen bleiben auf den Titel begrenzt.
- [x] Titel für Import und explizite Neubestimmung aus denselben Regeln ableiten.
  Bestehende eigene Titel und der Originaldateiname werden getrennt erhalten.
- [x] Schreibgeschützte Vorschau aller Titel mit `vauldy-local title-preview`.
  Im persönlichen Bestand bleiben die Vorschläge zunächst zur Durchsicht.
- [x] 22 Titeltests inklusive 8 Layouttests bestanden. Stdio, Titelpflege,
  Werkzeugparität und isoliertes Update/Rollback am Paket geprüft.
- [x] Vorschau mit 18 Vorschlägen für 101 Dokumente erstellt. Drei manuelle Titel,
  alle gespeicherten Datensätze und Freigaben blieben beim Vergleich unverändert.
- [x] Nativer Wiederholungslauf mit 371 Tests in 59 Suiten erfolgreich, zwei
  optionale Tests übersprungen. Ein synthetischer PDF-Import ergab in 0.14.3 und
  0.14.4 denselben OCR-Text. Die erste volle Suite zeigte vorübergehende OCR-Fehler.
- Der zusätzliche Wiretest für gleichzeitige Importaufrufe schlug mit beiden
  Paketen fehl. Nächster Prüfschritt ist ein isolierter Vergleich des Worker-Starts.
- [ ] Schwierige Layouts ohne belastbare Überschrift behalten einen neutralen Titel.
  Rotierte oder nicht überprüfbare Geometrie wird mit Textregeln ausgewertet.

[Prüfnachweis und Paketkennung](quality/release-0.14.4-2026-11-14/summary.json).

## Titel, optionale Basisangaben und OCR-Integration 0.14.3 · 14.11.2026

- [x] Satzfragmente als automatische Titel abweisen; echte Überschriften und belegte
  Aussteller bevorzugen, Unsicherheit neutral benennen. Originaldateiname, generierter
  Titel und manuelle Überschreibung getrennt speichern. Titelpflege ohne Reimport/OCR;
  bestehende Analyse, Belegzeilen und Freigaben bleiben erhalten.
- [x] Optionale Basisangaben neutral und getrennt von Text-/Originalhinweisen anzeigen.
  Fehlende Basisangaben erhöhen die Textprüfzahl nicht. Bestehende Freigaberegeln bleiben
  erhalten; die Bestätigung benennt Text, Original und optionale Basisangaben ausdrücklich.
- [x] Vorhandene OCR-Änderungen für Zeilen, Felder, Tabellen, Einheiten, Zahlen und
  Policenkennungen geprüft und integriert. Kein Anbieterwechsel und keine Solltext-Ersetzung.
- [x] 363 Swift-Tests in 58 Suiten bestanden, zwei optionale Tests übersprungen.
  Zusätzliche Privacy-Regressionsfälle schützen Policen-/Versicherungsscheinnummern
  in Suche, Liste, Text und Metadaten. Zehn Prüfungen der Qualitätsgates bestanden.
- [x] Elf Prüfungen am entpackten finalen Paket bestanden: Titelpflege, MCP, Import,
  Originalverweise, Raster/Zeilen/Vektoren, v18-Policennachlese, v16-Zahlen-/Tabellennachlese
  (7 PDFs, 18 Seiten, zweimal frisch), Softwareupdate/Rollback und Werkzeugparität.
- [x] Native Oberfläche mit zwei synthetischen Fällen geprüft: OCR-Hinweis bleibt sichtbar,
  fehlende Basisangaben ohne OCR-Hinweis bleiben neutral. 204 Build-Eingaben bytegleich
  zum Repository verifiziert. Frisches Paket 0.14.3, Apple Silicon ab macOS 14, lokal Ad-hoc
  signiert; keine Developer-ID-/Notarisierungsabnahme.
- [ ] 24 sehr blasse Feldvorkommen im 79-Felder-Bilderkorpus bleiben offen. Aktuell 55/79,
  keine Verluste zuvor richtiger Felder, keine unmarkierten Fehler; frühere Belege erhalten.
  Titel bleiben textbasierte Heuristiken; unklare kurze OCR-Überschriften benötigen
  gegebenenfalls eine bewusste manuelle Überschreibung.

[Aktuelle Nachweise](quality/release-0.14.3-2026-11-14/summary.json).
Die älteren Zahlen in den folgenden Abschnitten dokumentieren frühere Iterationen.
Nächster Schritt: die zurückgestellten blassen OCR-Fälle separat mit unveränderten Originalen
prüfen; eine vollständige Abnahme auf einem frischen Offline-Mac ist weiterhin offen.

## Policennummer und Installationspaket 0.14.2 · 13.11.2026

- [x] Die Policennummer im eingefrorenen Testbild wird als `IO0O-171` gelesen.
  Apple Vision bestätigt die einzelnen Zeichen in zwei vergrößerten Ausschnitten.
  Die Korrektur verlangt zusätzlich unterscheidbare Zeichenbreiten auf derselben
  Zeile. Die gedruckte numerische Gegenprobe `1000-171` bleibt korrekt.
- [x] 35 unveränderte Bilder mit 55/79 korrekten Feldern (vorher 54/79).
  Alle 31 PDF-Seitentexte bleiben identisch. 133/133 Dokumentfelder und
  345/345 Tabelleninhalte bleiben erhalten.
- [x] Frühere Lesung und Prüfstatus bleiben lokal erhalten. Der MCP-Schutz
  erfasst Policennummern und Versicherungsscheinnummern in der Textausgabe.
  Cachekennung `ocr-v19-policy-identifier-`.
- [x] Swift meldet 346 Tests in 57 Suiten ohne Fehler, davon zwei optionale
  Tests übersprungen. Alle 48 Stufen der Release-Regression bestanden.
  Signaturprüfung nach dem Entpacken und isoliertes Update 0.14.1 → 0.14.2 bestanden.
- [ ] Die 24 blassen Textzeilen bleiben auf Wunsch zurückgestellt.

Das lokal Ad-hoc-signierte [Installationspaket](../dist/mcp/vauldy-0.14.2-20261113/Vauldy.zip)
ist für Apple Silicon ab macOS 14 gebaut. Der
[Prüfnachweis](quality/ocr-policy-2026-11-13/summary.json) enthält den Korpusvergleich
und die Prüfsumme des ZIPs.

## OCR Bildrestfehler · Teilabschluss · 13.11.2026

- [x] Dezimalkomma im unveränderten `tilted-9-right.png` durch zwei übereinstimmende
  native Lesungen unverzerrter Originalausschnitte korrigiert. Interner Quellenbeleg,
  bisherige Lesung und Review-Zustand bleiben erhalten; keine Locale-Ersetzung.
- [x] Bilderkorpus 53/79 → 54/79: nur ein Seitentext verändert, alle bisherigen
  richtigen Felder und wörtlichen Belege erhalten, auch bei frischer Nachlese.
- [x] Unveränderte 15 PDFs / 31 Seiten weiterhin 133/133 Felder und 345/345
  Tabelleninhalte. Sämtliche PDF-Texte wortgleich zu v17; Originalhashes geprüft.
- [x] Fünf absichtlich eingebrachte Verluste/Verfälschungen vom Qualitätsgate
  abgewiesen. Zusätzliche Punkt-/Komma-/Vorzeichenkontrollen gegen den echten
  unveränderten v17-Build geprüft und separat als Regression eingefroren.
- [x] Cachekennung `ocr-v18-source-punctuation-`; unveränderte native
  Konfidenzgrenze und Arbeitsbudgets. Keine Produktivinstallation.
- [x] Nativer Abschlusslauf: 119 Tests in 27 Suites bestanden, ein optionaler
  Anbieter-Korpustest übersprungen. Sechs reale Integrationstests bestanden:
  v17- und v14-Worker → jeweils zweimalige frische Nachlese, Raster, Zeilen,
  Import und Originalverweise. Historie, Freigaben, MCP-Ausgabe und Widerruf geprüft.
- [ ] Policennummer `IO0O-171` weiterhin als `1000-171` gelesen.
- [ ] Zwei blasse Textzeilen in zwölf Varianten weiterhin offen: 24 Feldvorkommen.
  Native Zeichen-, Kontext-, Kontrast- und Entrauschungsvarianten sowie der lokal
  vorhandene Tesseract liefern keine belastbare vollständige Korrektur.

Der Auftrag ist damit nicht vollständig erledigt. Im bisherigen Bilderkorpus
bleiben 25 Fälle offen. Drei zusätzlich erzeugte 9-Punkt-Kontrollen zeigen
ebenfalls bereits unter v17 vorhandene Fehler; sie zählen nicht zu den 79 Feldern.
[Nachweis, Diagnose und Grenzen](ocr-source-punctuation-2026-11-13.md),
[Messwerte und Protokolle](quality/ocr-source-punctuation-2026-11-13/summary.json).
Nächster Schritt: eine zusätzliche Erkennungsstrategie für die offenen Fälle
an denselben Originalen unabhängig validieren, einschließlich neuer Fehlalarme.

## OCR Zahlentrennzeichen, m³ und Formate · 13.11.2026

- [x] Die fünf verbliebenen Zahlen-/Einheitenfehler und 24 Formatabweichungen
  behoben: ungültige Trennzeichen und gemessene Hochstellungen durch zwei native
  Lesungen bestätigt; reine Leerzeichenkorrekturen erhalten Zeichen und Konfidenz.
- [x] Unveränderte 15 PDFs / 31 Seiten: weiterhin 133/133 Dokumentfelder,
  Tabelleninhalte 316/345 → 345/345. Keine Verluste vorher richtiger Felder,
  Tabelleninhalte, Wortvorkommen oder lokaler Belege, auch bei frischer Nachlese.
- [x] Separater 35-Bilder-Korpus unverändert 53/79; alle 35 Texte wortgleich.
  Originale und Sollwerte über die bisherigen Hashreferenzen verifiziert.
- [x] Nativer Abschlusslauf: 117 Tests in 26 Suites ohne Fehler, ein optionaler
  Anbieter-Korpustest übersprungen. Gegenproben für andere Exponenten, gültige
  Zahlenformate, Vorzeichen, Ziffern und unveränderte Unsicherheit bestanden.
- [x] Echter v16-Worker → zweimalige frische v17-Nachlese von sieben PDFs:
  Korrekturen, Originalidentität, Freigaben, persistierte Belege, geschützte
  MCP-Ausgabe und Widerruf geprüft.
- [x] Cachekennung `ocr-v17-numeric-cell-evidence-`; native Konfidenzgrenzen
  und feste Arbeitsbudgets unverändert.
- [x] Bestehende Raster-, Zeilen-, Import-, Originalverweis- und frühere
  Wortkorrektur-Wiretests mit dem neuen Build bestanden.

[Ergebnis und Prüfbefehle](ocr-numeric-recovery-2026-11-13.md),
[Messwerte und Protokolle](quality/ocr-numeric-2026-11-13/summary.json).
Offen bleiben 26 schwierige Felder des separaten Bilderkorpus; die hier adressierten
29 PDF-Abweichungen sind geschlossen. Keine Produktivinstallation durchgeführt.
Nächster Schritt bei gewünschter Auslieferung: vollständiges Releasegate für den
zusammengeführten Entwicklungsstand.

## Gezielte OCR Feldkorrekturen · 13.11.2026

- [x] Alle sieben gezeigten Fehler an Fahrgestellnummer, Schlüsselzahlen und
  Einheiten im nativen PDF-Pfad korrigiert: zwei übereinstimmende lokale Lesungen,
  geometrische Zellzuordnung und gemessene Hochstellung, ohne Solltexte im Produktpfad.
- [x] Unveränderte 15 PDFs / 31 Seiten geprüft: 132/133 → 133/133 Felder,
  311/345 → 316/345 Tabelleninhalte als Text. Kein Verlust vorher richtiger Felder,
  Tabelleninhalte oder Wortvorkommen; nur drei Seitentexte ändern sich.
- [x] Separater 35-Bilder-Korpus bleibt bei 53/79; alle Texte wortgleich.
  V15-Referenz schützt die 53 bereits richtigen Felder zusätzlich dauerhaft.
- [x] Echter v15-Worker → zweimalige frische v16-Nachlese der drei betroffenen PDFs:
  Originale, Identität, Freigaben und lokale Historie erhalten; geschützte MCP-Ausgabe
  und Widerruf geprüft. Die drei korrigierten Seiten bleiben zur Kontrolle markiert.
- [x] Nativer Abschlusslauf: 113 Tests in 25 Suites ohne Fehler; ein optionaler
  Anbieter-Korpustest übersprungen. Zusätzliche Gegenproben für andere Exponenten,
  ASCII-Einheiten und leere Zellen. Bestehende Raster-, Zeilen-, Import-,
  Originalverweis- und frühere Wortkorrektur-Wiretests ebenfalls bestanden.
- [x] OCR-Checkpoint auf `ocr-v16-source-cell-context-` angehoben; feste Arbeitsbudgets,
  unveränderte Konfidenzgrenzen und lokale Aufbewahrung früherer Lesungen.

[Ergebnis, Grenzen und Prüfbefehle](ocr-field-recovery-2026-11-13.md),
[Messwerte und Protokolle](quality/ocr-fields-2026-11-13/summary.json).
Nächster Schritt bei gewünschter Auslieferung: den zusammengeführten OCR-Stand als
neues Paket mit vollständigem Releasegate prüfen. Die installierte Produktversion
wurde in dieser Entwicklungsiteration nicht verändert.

## Visuelle UX-Abnahme und Korrekturen 0.14.1 · 11.11.2026

- [x] Die am Vortag blockierte visuelle Prüfung nach Entsperren nachgeholt: Installation,
  Beispieleinlese, Ersteinrichtung, gemeinsame Freigabeansicht, ausdrückliche Zustimmung,
  Pausieren/Fortsetzen und spätere Freigabebearbeitung in einem isolierten Testbestand.
- [x] Zwei Empfänger geprüft: Freigabe für A und „Nur lokal behalten“ für B bleiben getrennt.
  Die lokale Entscheidung bleibt nach erneutem Öffnen erhalten und wird im Filter für
  offene Entscheidungen nicht erneut angeboten.
- [x] Nicht erreichbares künstliches Original bleibt ausgewählt und zeigt den getrennten
  Wiederherstellungsweg. Nach Wiederherstellen derselben Bytes bleibt die Freigabe erhalten.
- [x] Gefundene Texthindernisse korrigiert und erneut nativ geprüft: „Verbindung einrichten“
  beim ersten Anschluss, Dokumentauswahl statt Fortsetzen bei leerer Freigabe, passender
  Abschluss nach Entfernen aller Freigaben sowie einheitliche Einzahl-/Mehrzahltexte.
- [x] Installations- und Ablaufanleitung auf die sichtbaren Schaltflächen aktualisiert.
  Die verlinkte `inventory-workflow.md` wird nun ebenfalls im Installationspaket mitgeliefert.
- [x] 328 Swift-Tests in 52 Suites und alle 44 Regressionstufen erneut bestanden.
  Am endgültigen ZIP: Prüfsumme, Integrität, tiefe strikte Signatur, MCP-/Privacy-Aufrufe,
  Client-Anbindung, Verwaltung, Update/Rollback und unverändernder nativer Start bestanden.

`dist/mcp/vauldy-0.14.1-20261111/Vauldy.zip`: 17.290.823 Bytes,
Apple Silicon ab macOS 14.0; SHA-256:
`f9f8796c2bf99379335609a93c113b1358b9d8c59c0624eb01d143e03ba15a09`.
MCP-Build: `macho.88696f4a804c3b81beda661fa3c2bbb6`, Kompatibilitätsepoche 2.
116 Produkt-/Paketdateien der Buildkopie gegen `17b5812` plus die fünf eigenen geänderten
Swift-Dateien geprüft. Parallele OCR-Implementierungsänderungen sind nicht in diesem
Paket oder Commit enthalten. Die letzte Textpräzisierung zum Originalzugriff wurde nach
dem Gesamttest-Build separat kompiliert und im finalen nativen Ablauf geprüft.

Die UI-Testkopie erhielt eine eigene Bundlekennung zur eindeutigen Steuerung. Die
Installationsprüfungen verwendeten das unveränderte endgültige ZIP. Eigene Testprozesse
wurden beendet; Produktionsprofile und Clientkonfigurationen wurden nicht verändert.
[Prüfnachweis](quality/ux-guidance-0.14.1-2026-11-11.json).
Ad-hoc-signiert, nicht notarisiert; Developer ID, frischer Offline-Mac und tatsächliche
Zielchat-Nutzung bleiben separate Abnahmen. Keine allgemeine OCR-Qualitätszusage.

## Konsistente Nutzerführung und Installationspaket 0.14.0 · 10.11.2026

- [x] Vier Bereiche: Übersicht, Dokumente, Verbindungen und Einstellungen. Die Übersicht
  zeigt den nächsten nötigen Schritt für die ausgewählte Verbindung. Bewusste Pausen,
  ausstehende Dokumententscheidungen und fehlende Originale erhalten eigene Aktionen.
- [x] Gemeinsame Freigabeansicht für Ersteinrichtung, Dokumentliste, Verbindungen und
  Menüleiste: Empfänger bleibt fest, Auswahl wird geprüft und einmal ausdrücklich bestätigt.
  Originalzugriff wiederherstellen bleibt von einer neuen Dokumentfreigabe getrennt.
- [x] „Nur lokal behalten“ wird je Verbindung und Inhaltsfassung gespeichert. Bereits
  freigegebene, nicht erreichbare Originale werden nicht stillschweigend abgewählt.
  Prüfhinweise bleiben sichtbar; unveränderte Freigaben benötigen keine erneute Zustimmung.
- [x] 328 Swift-Tests in 52 Suites und alle 44 Stufen der synthetischen Gesamtregression
  bestanden. Veraltete Testannahmen zu Releaseversion, Werkzeugzahl und bestehender
  OCR-Konfiguration korrigiert; fehlgeschlagene Stufen erneut erfolgreich ausgeführt.
  Nach den letzten UI-Korrekturen zusätzlich 22 gezielte Tests in drei Suites bestanden.
- [x] Finales ZIP erneut entpackt: Prüfsumme, Integrität, tiefe strikte Codesignatur,
  echte MCP-Aufrufe, Client-Installation, Verwaltung und Update/Rollback bestanden.
  Nativer Start mit aktivem synthetischem Watch-Ordner startet keinen gestoppten Worker;
  Bestand, Ordnerkonfiguration und Original bleiben unverändert.
- [ ] Visuelle Klick-Abnahme offen: Der Mac war gesperrt. Die isolierte App wurde über
  `run_ui.py --setup-root` gestartet, konnte aber nicht visuell bedient werden. Der Nutzer
  wurde um Entsperren gebeten; der eigene Testprozess wurde anschließend beendet.

Paket: `dist/mcp/vauldy-0.14.0-20261110/Vauldy.zip`, 17.283.894 Bytes,
Apple Silicon ab macOS 14.0. SHA-256:
`01a1edf7d1d902844a6b8a617303409d4d9a1a5839a3129f270a11bad929cc94`.
MCP-Build: `macho.6f3b00191a9936a6a48f947d3c782d43`, Kompatibilitätsepoche 2.
260 Dateien der isolierten Quellkopie sind bytegleich zum geprüften Arbeitsstand;
die sieben Abhängigkeiten entsprechen `Package.resolved`. Das separat frisch gebaute
Release wurde mit `package.py --skip-build --name Vauldy --archive-only` gebündelt;
daher stehen im Manifest `buildMode=reused` und `sourceCommit=null`.

[Maschineller Prüfnachweis](quality/ux-guidance-0.14.0-2026-11-10.json).
Ad-hoc-signiertes lokales Paket; Developer-ID-Signatur, Notarisierung, frischer
Offline-Mac und echter Zielchat bleiben eigenständige offene Abnahmen.
Die synthetischen Funktionstests begründen keine vollständige OCR-Qualitätszusage.

## OCR-Korrekturen mit Belegerhalt · 11.11.2026

- [x] Tatsächliche Schrifthöhe schräger Zeilen messen, begrenzte Zeilenausschnitte
  entzerren und nur zweifach bestätigte, eingeschränkte Wortkorrekturen zulassen.
  Zahlen- und Kennungsabweichungen bleiben geschützt und prüfpflichtig.
- [x] Frühere Wortlesungen lokal und quellgebunden erhalten, bei weiterer Nachlese
  mitführen und im nativen Qualitätsdialog zum Vergleich anzeigen. `fresh` kann
  damit eine nachgewiesene Korrektur übernehmen; alte v14-Checkpoints ausschließen.
- [x] Unveränderte 35 Bilder / 79 Sollfelder: **52 → 53**, kein Verlust eines
  zuvor richtigen Feldes; frische Nachlese ebenfalls 53. Unmarkierte fehlerhafte
  Fälle **1 → 0**. Prüfhinweise **13 → 17**, darunter drei zusätzliche Hinweise
  bei vollständig richtigen Vorlagen. Kein Solltextaustausch oder abgesenkter
  Konfidenzgrenzwert. Qualitätsgate und fünf neue Gate-Policytests bestanden.
- [x] Unveränderte 15 deutschen PDFs / 31 Seiten erneut vor/nachher gemessen:
  **132/133** Felder und **311/345** Tabelleninhalte erhalten; sämtliche Texte
  wortgleich, null verlorene richtige Wortvorkommen, keine Leerbild-Halluzination.
- [x] 108 native Swift-Tests / 24 Suites, echter alter → neuer Worker mit zwei
  frischen Nachlesungen, Raster-/Zeilen-MCP, Import/Queue und Originalverweise
  bestanden. Lokale Historie bleibt aus MCP-Ausgaben ausgeschlossen; Originale,
  Identität, Freigaben und Widerruf geprüft. Native Vergleichsanzeige angesehen.
- [x] GitHub-/OCR-Alternativen unter Einbezug früherer GLM-, Paddle-, Docling- und
  Tesseract-Messungen geprüft. Neuer Apple-Dokumenterkennungsversuch: 52/79,
  kein Textgewinn; V2-PNG-Tabellen nur 3/19 exakt. Kein Anbieterwechsel und keine
  Modelldownloads. Kontrast-/Rauschfilter ohne Gewinn verworfen.
- [ ] Extrem blasse Raster weiterhin **0/24**, vollständige Tabellenzuordnung
  und unabhängiger zurückgehaltener Testbestand offen. Nächster Schritt:
  zusätzliche räumlich belegte Kandidaten-/Tabellenlesung mit denselben
  Negativ- und Verlustkontrollen; keine automatische Gesamtfreigabe ableiten.

[Bericht, Quellen und Prüfbefehle](ocr-quality-improvements-2026-11-11.md),
[maschineller Nachweis](quality/ocr-improvements-2026-11-11.json).
Keine Produktivinstallation oder Archivmigration. Diese Änderungen sind nicht
im parallel erstellten Releasepaket 0.14.1 enthalten. Frühere Berichte bleiben
historische Messstände; ihr damaliges NO-GO wird nicht nachträglich umgeschrieben.

## OCR-Qualitätsprüfung · 10.11.2026

Prüfung des Ausgangsstands `0630053` in einer isolierten, für 248 Dateien
bytegeprüften Kopie. Die parallel entstandenen Setup-/Verwaltungsänderungen sind
nicht mit abgenommen; der OCR-Kern blieb während des Laufs unverändert.

- [x] Native Swift-Regression: 93 Tests in 21 Suites laut Zusammenfassung
  bestanden (125,511 s); optionaler externer Anbietervergleich übersprungen.
- [x] Zwei echte Worker-/stdio-Läufe: drei Raster-PDFs mit 12/12 Sollfeldern
  und drei Zeilenbilder mit 6/6 nativen Feldern. Seiten, Privacy, Freigaben,
  Cache/frische Nachlese, gespeicherte Prüfgründe und Widerrufe bestanden.
- [x] Schwierigen eingefrorenen Korpus erneut gemessen: **52/79** Sollfelder,
  darunter **0/24** in zwölf sehr blassen/kleinen/verrauschten Bildern.
  Ein Fall hat **1/3** richtige Felder bei Konfidenz **1,0** ohne Prüfhinweis.
  Separates Verbesserungs-Gate weiterhin **NO-GO** (52 → 52); fünf Tests
  seiner Gate-Logik bestanden.
- [ ] Qualitätsabnahme offen: tatsächlicher Gewinn ohne Verlust richtiger
  Belege, unmarkierte Fehler kritischer Felder, Tabellenzuordnung und
  unabhängiger zurückgehaltener Testbestand. Frische Nachlese schützt alte
  Belege, ersetzt aber noch keinen nachvollziehbaren Korrekturworkflow.

[Bericht mit Befunden und Prüfbefehlen](ocr-quality-audit-2026-11-10.md),
[maschineller Nachweis](quality/ocr-path-audit-2026-11-10.json).
Produktionscode, Archive, Modelle und Freigaben durch diese Prüfung unverändert.
Nächster Schritt: die nachgewiesenen Erkennungslücken und unmarkierten Fehler
an denselben unveränderten Fällen beheben; grüne Funktionstests allein sind
keine Freigabe vollständiger OCR-Qualität.

## Lokales Installationspaket · 10.11.2026

`dist/mcp/vauldy-0.13.1-20261110/Vauldy.zip` enthält Vauldy 0.13.1 für Apple Silicon
ab macOS 14.0. Das ZIP ist 17.212.159 Bytes groß. Die SHA-256-Prüfsumme lautet
`3f0fa82fa6b307039c97c8f2760c1af03bd0595d840c4ee5b469f4dcf88cb0d8`.

Alle sechs Programme wurden aus `1d09e67` in einer isolierten Kopie neu gebaut.
417 Dateien wurden vor und nach dem Build gegen den Git-Index geprüft. Die sieben
Abhängigkeiten stimmen mit `Package.resolved` überein. Der Release-Build lief mit
`swift build --build-system native -c release --disable-sandbox --disable-automatic-resolution --jobs 4 -debug-info-format none -Xswiftc -parse-as-library`.
`package.py --skip-build --name Vauldy --archive-only` bündelte die frisch gebauten
Programme. Das Manifest weist deshalb `buildMode=reused` und `sourceCommit=null` aus.
Der MCP-Build trägt die Kennung `macho.e89251e6f8a234628ed7236ef65cc56d`.

Bestanden sind `shasum -a 256 -c SHA256SUMS`, `unzip -tq`, die strikte tiefe
Signaturprüfung des entpackten Bundles und die Manifestprüfung für Version,
Architektur, Mindestversion und Softwarekompatibilitätsepoche 2. `smoke_test.py`,
`client_install_smoke_test.py` und `software_update_smoke_test.py` liefen mit den
entpackten Programmen erfolgreich. Der Managementtest bestand mit auf 0.13.1
aktualisierten Versionserwartungen in einer temporären Testkopie.
`setup_startup_smoke_test.py` bestand außerhalb der Codex-Sandbox mit nativem
Vision-Import und synthetischem Bestand. Die Sandbox hatte zuvor die Erstellung
des Ordner-Bookmarks blockiert. Beim Start blieb der gestoppte Worker inaktiv.

Das Paket ist ad hoc signiert. Developer-ID-Signatur, Notarisierung und die Abnahme
auf einem frischen Offline-Mac bleiben für eine Kundenfreigabe offen.

## SQLite als führender Bestand · 08.11.2026

Ausdrücklicher Nutzerauftrag: vorhandenen Datenbestand migrieren und SQLite ab sofort führen.
Die Aktivierung erfolgt erst nach unabhängiger Sicherung und verlustlosem Vergleich.

- Format 4 kennzeichnet die ausdrücklich aktivierte primäre SQLite. Bestehende logische
  `documents.json`-Freigabepfade werden ausschließlich bei diesem Marker auf
  `sqlite/records.sqlite` aufgelöst. Profilbytes, Revision, Dokumentauswahl und
  Gerätebindung bleiben erhalten. Fehlende SQLite führt niemals zum JSON-Fallback.
- Aktivierung hält Worker-/OCR-/Writer-Sperren, prüft den aktuellen Vorschautoken,
  das Backupmanifest, alle Dokumentfelder und Originalkopien. SQLite wird mittels
  Online-Backup kopiert; JSON-Haupt- und Backupdatei bleiben im privaten Migrationsarchiv.
- Persistiertes `SQLITE_ACTIVATION_PENDING` sperrt neue Leser und Writer bis zum
  Abschluss. Fehler werden unter Sperren zurückgerollt. Nach Prozessverlust ist
  Wiederherstellung ausdrücklich möglich; unerwartete spätere SQL-Änderungen werden
  dabei nicht überschrieben.
- Version 0.13.1, Softwarekompatibilitätsepoche 2: geprüfte Epoche-1-Installation darf
  aktualisiert werden, aber nicht als inkompatibler Rollback gestartet werden.
  Ältere Writer verweigern Format 4. Neue Importe/OCR schreiben im aktivierten
  Bestand direkt in SQLite. Keine neue Freigabe und keine Modellintegration.

Abgeschlossen: Der ausdrücklich beauftragte Bestand ist auf Format 4 aktiviert;
SQLite ist dort führend. **96 eindeutige Dokumente** stimmen in allen gespeicherten
Feldern mit der unabhängigen Sicherung überein. Zeilendigest und `integrity_check`
bestanden. **88 Originalkopien und acht Originalverweise** erhalten; bestehende
Profil-, Clientkonfigurations- und Watchdateien bytegleich. OCR-Zustände unverändert:
83 teilweise gelesen, 13 abgeschlossen. Keine neue OCR durch die Migration.

Prüfung: **88 Tests in elf Suites bestanden** (17,708 s), darunter native OCR,
Speichermigration, SQLite-Integration, Bestandsabgleich, Privacy und Relay.
Zusätzlich **fünf Builddiagnosetests** (5,052 s). Tatsächliche Paketprogramme prüften
Vision-Import vor/nach Aktivierung, alle Recordfelder, unveränderten logischen
Freigabepfad, abgewiesenen Altwriter, Epoche-1-Upgrade und gesperrten inkompatiblen
Rollback. stdio mit beiden Ausgabeformaten, Datenschutz/Widerruf, Paketmetadaten,
Update-/Crash-/Rollbackprüfung und nativer Start ohne Importfortsetzung bestanden.

Version **0.13.1** ist lokal installiert, auch `/Applications/Vauldy.app` aktualisiert;
die alte App wurde bytegleich separat gesichert. Neues Paket:
`dist/mcp/sqlite-primary-20261108/Vauldy.zip`, 19.426.729 Bytes, SHA-256
`fd3f0330a630806bcfc531aac4e6032056991ecc4b3f6b1395589f2a6d7fc0a7`.
Ad hoc signiert, arm64, macOS ab 14.0, nicht notarisiert. Alle sechs Programme neu
gebaut; 112 Produktions-Swiftdateien plus Manifeste gegen den Checkout bytegeprüft.
Paketierung mit `--skip-build` deshalb ausdrücklich `buildMode=reused`;
`sourceCommit=null`, Basis `f0669ab` mit den hier dokumentierten Änderungen.
Tatsächlich ausgeliefertes ZIP erneut entpackt und tief/strikt geprüft.

Lokale, inhaltsfreie MCP-Diagnose gegen die unveränderte produktive Freigabe:
Version 0.13.1, Build verifiziert, Zugriff auf 96 freigegebene Dokumente bestätigt.
Die neue Agentensignatur benötigt eine erneute native Schlüsselbundbestätigung.
Der alte Dienst wurde kontrolliert beendet; Kopplung/Credentials nicht widerrufen.
Die neue App ist zur Bestätigung geöffnet. Keine Schlüsselbund-ACL erweitert;
die externe ChatGPT-Verfügbarkeit bleibt bis Bestätigung/Neustart offen.

Synthetische Nachweise: `docs/quality/sqlite-primary-2026-11-08.json` und zugehöriges
Protokollverzeichnis. Reale Sicherungen, Dokumente, Profile und operative Belege
bleiben ausschließlich privat unter der lokalen Installation. Kein vollständiger
Release-Regressionslauf, keine frische Offline-Mac-/Zielchat-Abnahme.
Nächster Schritt: native Schlüsselbundbestätigung und Neustart des bestehenden
ChatGPT-Dienstes, anschließend eine reguläre Anfrage im Zielchat.

## Konkrete Qualitätsgründe und lokale Fundstellen · 08.11.2026

Auf Nutzerauftrag die technische Dokumentliste, den Bestands-Qualitätsbericht und
die lokale Prüfansicht um dieselbe abgeleitete `LocalDocumentQuality` ergänzt.
Die zuvor gestoppte GLM-/Docling-Integration bleibt gestoppt.

- [x] Verarbeitung, Originalzugriff, unsichere OCR, Dokumentart, nicht belegte
  Basisangaben und Analysezustand getrennt. Keine Qualitätsprozentzahl und kein
  Status „modellvalidiert“. Der MCP-Analysescope benennt regelbasierte Extraktion
  ohne unabhängige Inhaltsprüfung; fehlende Modellprüfung ist kein eigener Warnstatus.
- [x] Konkrete Gründe für unlesbare/nicht zugeordnete Seiten, unbestätigte Zeilen,
  Kennungen, Lesekonflikte, begrenzte Nachlese, visuelle Abdeckung und Feldbelege.
  Optionale nicht belegte Angaben werden nicht als fehlende Pflichtangaben ausgegeben.
  Tabellenprüfung und abschließende manuelle Prüfung bleiben ohne Nachweis offen.
- [x] Fundstellen öffnen die physische Quellseite. Aktuelle Bildregionen werden
  markiert und vergrößert, Basisangaben öffnen den wörtlichen Beleg. Ohne genaue
  Koordinaten wird ausdrücklich die ganze Seite angezeigt. Fremde Archivansichten
  erhalten keine Schaltfläche auf den eigenen lokalen Originalspeicher.
- [x] PDF-Vorschau skaliert Crop-/Rotationstransformation explizit. Der sichtbare
  Test fand die frühere versetzte Darstellung; neue Pixeltests prüfen einen
  versetzten Crop-Ursprung und 0/90/180/270 Grad gegen tatsächliche Originalpixel.
- [x] Finaler nativer Lauf: **41 Tests in fünf Suites**, 68,950 s, bestanden:
  `LocalDocumentQualityTests`, `LocalDocumentReviewTests`, `SetupDocumentGuidanceTests`,
  `InventoryWorkflowTests`, `OCRLayoutTests`. Zusätzlich echter stdio-Smoke-Test
  mit beiden Antwortkanälen, Freigabe, Privacy und Widerruf bestanden.
- [x] Vollständiges ad hoc signiertes Testbundle über `scripts/mcp/run_ui.py`, eigener
  `--setup-root` und eigene Bundlekennung. Sichtbar geprüft: unklare Dokumentart,
  Seitenzugriff, markierte Bildregion, korrekter vergrößerter Ausschnitt und
  wörtlicher Datumsbeleg. UI-Testhinweise waren synthetisch injiziert und sind
  kein Qualitätsnachweis des OCR-Detektors. Vier geschützte Snapshot-/Originaldateien
  nach UI-Lesen bytegleich; eigener Testprozess anschließend beendet.

Prüfbefehl: `swift test --disable-sandbox --disable-automatic-resolution --jobs 4
--no-parallel --filter '(LocalDocumentQualityTests|LocalDocumentReviewTests|SetupDocumentGuidanceTests|InventoryWorkflowTests|OCRLayoutTests)'`.
Isolierte, gegen Git-Blobs geprüfte Buildkopie:
`/private/var/folders/jm/g1jk_46x6gz9gpmvnwrg087r0000gn/T/vauldy-quality-ui-8hgfegu8`.
Ein erster Lauf ohne reguläre macOS-Rechte wurde wegen Sandbox-Verweigerungen
nicht als gültiger Qualitätslauf gewertet. Die vorhandene fremde reine
Whitespace-Änderung im alten `faint-line-corpus.json` bleibt unangetastet.

Fortschritt: Anzeige und Fundstellen umgesetzt, nativ geprüft und auf zusätzlichen
Nutzerauftrag als Installationspaket bereitgestellt:
`dist/mcp/quality-review-20261108/Vauldy.zip`, 19.315.984 Bytes, SHA-256
`7cc565481dedfdc9db1d0e3c27a9de0e44e3e0208d663a4f1c25b06c571afd29`.

- Version 0.13.0, arm64, macOS ab 14.0, Serverbuild
  `macho.62591573d7d73ae8a27e738feeddc892`. Alle 112 Swift-Quelldateien der isolierten
  Buildkopie gegen den aktuellen Checkout und sieben Abhängigkeiten gegen ihre Pins
  geprüft. Alle sechs Programme in dieser Iteration neu gebaut; ihre UUIDs und beide
  Icondateien stimmen auch im tatsächlich ausgelieferten ZIP überein.
- Paketierung der aktuellen bereits gebauten Programme mit `--skip-build --name Vauldy
  --archive-only`; daher ehrlich `buildMode=reused`, `sourceCommit=null`. Es handelt sich
  um den aktuellen lokalen Arbeitsstand auf Basis von `f4abac1`, keinen sauberen
  bereits veröffentlichten main-Release. Lokal ad hoc signiert, nicht notarisiert.
- Tatsächliches bereitgestelltes ZIP erneut entpackt: CRC, tiefe/strikte Signaturen,
  Versionen, Buildidentitäten und Icons geprüft. stdio gegen genau dessen Server,
  Paketmetadaten, Update-/Rollback einschließlich Fehler-/Crashfällen sowie nativer
  Setup-Start mit synthetischem aktivem Watch-Ordner bestanden.
- Maschinenlesbarer Nachweis: `docs/quality/quality-review-ui-2026-11-08.json`;
  Protokolle im gleichnamigen Verzeichnis. Paketnachweis und Prüfsumme liegen beim ZIP.

Produktivinstallation, Archive und Freigaben unverändert; kein Push oder Relay-Rollout.
Eine spätere öffentliche Distribution benötigt weiterhin Developer-ID-Signierung und
Notarisierung. Die gestoppte Modellintegration ist kein Bestandteil dieses Pakets.

## Deutscher Mehrseitenkorpus und OCR-/IDP-Vergleich V2 · 08.11.2026

Auf Nutzerauftrag den Test gegenüber dem früheren Zeilenkorpus verbreitert und
Apple Vision, Docling Python, docling.rs, GLM-OCR sowie MiniCPM-Jev vollständig lokal
wiederholt. [Bericht](german-document-comparison-v2.md), eingefrorenes Manifest und
vollständige Auswertung unter `docs/quality/german-document-*-v2-2026-11-08.json`.

- [x] 15 synthetische Raster-PDFs, 31 physische Seiten, zwölf Dokumentarten,
  133 unterschiedliche wörtliche Label-Wert-Ziele, 19 Tabellen/345 befüllte Zellen.
  Umlaute/ß/€, mehrere Schriftfamilien, Dezimalkommas, Mehrseiten-Scans und drei
  Leer-/Rauschkontrollen. Keine versteckte Textebene; PDF-/PNG-Pixel identisch.
  Alle Seiten gerendert und visuell geprüft; vor OCR eingefrorenes Manifest
  `e8d6d5a7bb874081381eacdd541b686acb0643d1249bd36cc4785fb5ace947c0`.
- [x] Alle vier OCR-Pfade erfolgreich auf allen 31 Seiten: Apple 132/133,
  Python-Docling 130/133, Rust 125/133, GLM 133/133. Zeichenfehlerraten einschließlich
  Lesereihenfolge 10,20/4,48/7,50/0,48 %. Keine sichtbaren Leerbild-Ausgaben.
  GLM erfüllt das V2-Feldgate; die andersartigen V1-Regressionen bleiben gültig.
- [x] Median Dokumentzeit je Inhaltsseite 0,61/2,43/4,40/25,65 s; Prozess-RSS
  1,25/2,61/2,17/1,31 GiB. Apple-Ausreißer und separater identischer Nachlauf
  dokumentiert. MLX-Peak 3,41 GiB separat, nicht auf RSS addiert.
- [x] Beide Docling-Pfade rekonstruieren 15/19 Tabellen vollständig. Getrennter
  GLM-Tabellenprompt mit vorgegebenen Regionen: 243/345 strenge Positionszellen,
  4/19 Raster; Formatabweichungen und materielle Dezimalkommafehler getrennt belegt.
- [x] Jev: offizieller v8.5-Renderer, drei Kalibrierfälle bestanden, 124 tatsächliche
  OCR-Ausgaben und 112 Fehler-/Referenzkontrollen vollständig geprüft. Einheitlich
  max. 1024 Bildtokens/Bild; unbeschränkter Pilot separat. Scoreauswahl 133/133,
  CER 0,79 %; kein Feldgewinn gegenüber GLM. 24/28 Absatz-Auslassungen bei Schwelle
  0,5 akzeptiert, daher kein Status „modellvalidiert“ gerechtfertigt.
- [x] 42 unveränderte Modell-/Downloadartefakte, 40 native Swift-Quelldateien,
  63 Rendererdateien und 20 KaTeX-Fonts gegen eingefrorene Herkunft geprüft.
  Bestehenden Modell-/Lizenzaudit übernommen; neue Renderabhängigkeiten und Notices
  ergänzt. Keine pauschale Vertriebsfreigabe eines neuen Fremdmodell-Bundles.
- [x] Vollständige Auswertung mit `--require-jev`, acht Prüfungen der Auswertung und
  Integrität sowie `git diff --check` bestanden. Zwei aus den fertigen Archiven
  per CRC/Eintragshash geprüfte ZIPs mit Korpus bzw. Rohdaten-/Reproduktionsbelegen.

Fortschritt: Vergleich abgeschlossen. Das breitere synthetische Design ersetzt
keinen unabhängig annotierten echten Kundenbestand. Produktionsquellen, Archive,
Prüfstatus und App-Pakete unverändert. Nächster fachlicher Schritt: getrennten
GLM-Zweitlauf und Docling-Tabellen an einem echten zurückgehaltenen Bestand bewerten;
Jev nicht als automatische Vollständigkeitsfreigabe verwenden.

## Historischer IDP-/OCR-Zeilenvergleich V1 · 08.11.2026

Auf Nutzerauftrag Docling, docling.rs, GLM-OCR und MiniCPM-Jev tatsächlich lokal
und sequenziell am eingefrorenen deutschen Korpus geprüft. Bericht:
[local-idp-comparison.md](local-idp-comparison.md), Rohtexte, Zeiten, Speicher und
Modellhashes in `docs/quality/local-idp-comparison-2026-11-08.json`.

- [x] Apple zweimal cachefrei: jeweils 52/79, alle 35 Texte identisch. Python-Docling
  31/79, Rust 46/79, GLM 51/79; jede Alternative verliert bestehende exakte Felder.
- [x] Jev F16/Metal: drei offizielle Kalibrierfälle bestanden, 140 tatsächliche
  OCR-Kandidaten und zwölf Fehlerkontrollen bewertet. Scoreauswahl 54/79, aber ein
  Apple-Feld verloren; Vollständigkeits-AUROC 0,587. Kein Modellvalidierungsnachweis.
- [x] Separate Umlaut-/ß-/€- und Leerbildkontrollen: GLM erzeugt auf drei leeren
  Bildern `www.ibm.com`; Apple und beide Docling-Pfade bleiben leer.
- [x] Initialisierung, erster Aufruf, Folgebilder und RSS getrennt dokumentiert;
  GPU-/Apple-Service-Grenzen ausdrücklich benannt. Keine MPS-/CoreML-Abnahme.
- [x] Konkrete Gewichts-/Code-Lizenzen, 107/75/21 installierte Python-Distributionen
  und 691 Rust-Lockfile-Einträge geprüft. LGPL-/MPL-Notices, GCC-Ausnahme und
  optionalen GPL-v3-Browser-Codegenerator getrennt ausgewiesen.
- [x] Eingaben/Artefakte per Hash, vollständige Fallzahlen und Score-Text-Bindung
  durch `python3 scripts/mcp/local_idp_comparison.py --root … --output …` validiert.
- [x] Zwei Integritätstests gegen geänderte Bildbytes und fremde Score-Texthashes
  bestanden; `local_idp_comparison_test.py TESTROOT` und `git diff --check` sauber.

Fortschritt: Vergleich abgeschlossen; alle Austausch-/Auswahlvarianten verfehlen
das unveränderte Feldgate. Keine produktive Integration, Archivänderung oder
Veröffentlichung. Neue Benchmarks ändern die bisherige App/ZIP nicht.
Nächster Schritt: Apple beibehalten; unabhängigen deutschen Dokumentkorpus mit
Tabellen und expliziten Auslassungslabels ergänzen, bevor GLM/Jev weiter bewertet
oder mit einer binärspezifischen Lizenzfreigabe paketiert werden.

## Frischer main-Build mit versioniertem App-Icon · 08.11.2026

Auf Nutzerauftrag aus dem sauberen und mit `origin/main` abgeglichenen Commit
`f4abac14747be0d4b26fe334b96e5236ccc946c6` alle sechs Paketprogramme frisch gebaut.
Sieben lokale Abhängigkeits-Checkouts gegen `Package.resolved` geprüft. Paketierung:
`python3 scripts/mcp/package.py --name Vauldy --archive-only --output …`.

- ZIP: `dist/mcp/main-f4abac1-20261108/Vauldy.zip`, 19.112.777 Bytes.
- SHA-256: `3218752ce4777d88b1028a39c6a909344976df0ec1efecc93d0828af9f9c4598`.
- Version 0.13.0, arm64, macOS ab 14.0; Manifest bestätigt den obigen Quellcommit
  und `buildMode=release`. Serverbuild `macho.1ae5a530326f3e4a824d2ee2cfac3dd9`.
- Neues Icon in Haupt- und Status-App enthalten: beide Plist-Verweise und sämtliche
  ICNS-Bytes gegen das versionierte Asset geprüft. Tatsächliche ZIP erneut entpackt,
  CRC sowie tiefe/strikte Signaturen geprüft.
- Paketmetadatenprüfung, echter stdio-Smoke-Test, exakte Relay-Werkzeugparität,
  Update/Rollback und nativer Setup-Start mit synthetischem Watch-Ordner bestanden.
  Alle sechs Programmversionen, neun Werkzeuge und Serverbuild mit dem Manifest abgeglichen.
- Swift-Sources und Tests haben dieselben Git-Bäume wie beim vorangegangenen erfolgreichen
  nativen Lauf mit 24 Tests in vier Suites. Diesen Nachweis über die identischen Quellen
  übernommen; keine erneuten Swift-Testzahlen oder OCR-Qualitätsmessungen behauptet.

Build- und Prüfprotokolle sowie `package-verification.json` liegen neben dem ZIP.
Temporäre Buildkopie nach Prüfung entfernt. Lokal ad hoc signiert und nicht notarisiert;
keine Produktivinstallation oder Änderung der bestehenden Verbindung durchgeführt.
Nächster Distributionsschritt bleibt Developer-ID-Signierung und Notarisierung. Der
vollständige Regressionsrunner, physische Offline-Kundenmac und Zielchat-Abnahme bleiben separat.

## App-Icon und Paket mit Icon · 08.11.2026

Ein passendes Icon mit dem integrierten ImageGen-Werkzeug erstellt: gefaltetes weißes
Dokument als V, türkisfarbener Archivordner und dunkelblaue macOS-Kachel. PNG-Master
mit 1024 Pixeln, vollständiges ICNS, Erstellprompt und Herkunft unter `assets/app-icon/`.
PNG-Alpha und die zehn Standardgrößen geprüft; kleine 64-Pixel-Ansicht visuell geprüft.
`iconutil` benötigte den regulären macOS-Laufzeitkontext; der Sandbox-Versuch zählte nicht
als bestanden.

Icon-Assets, Erstellprompt, Paketierung und die Paketnachweise werden im anschließenden
Git-Abschluss auf Nutzerauftrag nach `main` übernommen. Der Bytevergleich bestätigt
das bereits in der geprüften ZIP enthaltene ICNS. Die vorhandene ZIP behält ihre
korrekte Kennzeichnung als Paket mit wiederverwendeten Programmen.

`package.py` übernimmt das Icon künftig vor der Signierung in Haupt- und Status-App
und setzt `CFBundleIconFile`. Für die sofort nutzbare ZIP die gerade geprüften Programme
aus `main` (`d905ea4`) wiederverwendet und die App mit dem Icon neu ad hoc signiert.

- Neues Paket: `dist/mcp/main-d905ea4-icon-20261108/Vauldy.zip`, 19.112.592 Bytes.
- SHA-256: `c120cf9c4443d5f1c98ccec1d555f15273f525e308e59092ec770119706db87f`.
- Alle sechs Mach-O-UUIDs und Programmversionen erhalten, Serverbuild und neun Werkzeuge
  identisch. Manifest korrekt `buildMode=reused`, `sourceCommit=null`; das neue Asset
  ist noch kein versionierter sauberer Release. Binärherkunft separat im Nachweis erhalten.
- Tatsächliches ZIP erneut entpackt: tiefe/strikte Signaturprüfung und beide Iconverweise
  samt ICNS-Bytes bestanden. Paketmetadaten-, stdio-, Werkzeugparitäts- und Update-/Rollback-
  Prüfungen bestanden. Keine erneuten Swift-/OCR-Tests für die reine Bild-/Paketänderung.

Keine Produktivinstallation oder bestehende Verbindung verändert. Voriges ZIP erhalten.
Nachweis und Prüfprotokolle liegen neben dem neuen ZIP. Nächster Distributionsschritt bleibt
ein versionierter Source-Release mit verfügbarer Developer-ID-Signierung und Notarisierung.

## Aktuelle Vauldy.zip aus main · 08.11.2026

Auf Nutzerauftrag ein neues Paket aus dem sauberen, mit `origin/main` abgeglichenen
Commit `d905ea4dfb747da81c6ca93d15f24a4a6b7b2b68` erstellt. Alle sechs Paketprogramme
in einer isolierten lokalen Git-Kopie frisch gebaut; keine kompilierten Artefakte übernommen.
Sieben vorhandene Abhängigkeits-Checkouts vorab gegen `Package.resolved` geprüft.

- ZIP: `dist/mcp/main-d905ea4-20261108/Vauldy.zip`, 15.795.191 Bytes.
- SHA-256: `4a053aec3d8790113f26cf814d4b1ebe0f75778c3c5ba61df18bafa0fa887e4d`.
- Version 0.13.0, arm64, macOS ab 14.0, neun MCP-Werkzeuge;
  Serverbuild `macho.57094ddeb9de3ba7b37f54cb01088bb6`.
- Manifest bestätigt `buildMode=release` und den obigen Quellcommit.
  Paket mit `package.py --name Vauldy --archive-only --output …` erstellt.
  Lokal ad hoc signiert, nicht Developer-ID-signiert und nicht notarisiert.
- 24 native Tests in vier Suites neu bestanden (9,120 s):
  `MCPDocumentInventoryTests|SetupDocumentGuidanceTests|LocalImportTests|EvidencePreservingOCRTests`.
- ZIP erneut entpackt und tief/strikt signaturgeprüft. Paketmetadatenprüfung,
  echter stdio-Smoke-Test, Relay-Werkzeugparität, Update/Rollback und synthetischer
  nativer Setup-Start bestanden. Inventar-Wiretest mit JSON, SQLite, Altprojektion
  sowie 20.000 Dokumenten über 200 Seiten bestanden. Der erste Inventaraufruf
  verwendete einen relativen Fixturepfad und brach ab; Wiederholung mit absoluten
  Pfaden erfolgreich. Keine Produktcodeänderung dafür erforderlich.
- 22 während der Synchronisation erschienene, bytegleiche unversionierte
  Dateiduplikate nach Vergleich mit den kanonischen Dateien entfernt.

Buildprotokoll, Testprotokolle, Inventarbericht und `package-verification.json` liegen
neben dem ZIP. Temporäre Buildkopie nach Prüfung entfernt. Keine Produktivinstallation
oder Änderung der bestehenden Verbindung durchgeführt. Der gesamte Regressionsrunner,
ein physischer Offline-Kundenmac und eine fachliche Zielchat-Abnahme bleiben separate
Prüfungen; Developer-ID-Signierung und Notarisierung bleiben der nächste Distributionsschritt.

## Git-Integration und temporäre Dateien · 08.11.2026

Auf Nutzerauftrag alle vorhandenen Branchänderungen für `main` zusammengeführt: 15 bereits
vorhandene Commits sowie der anschließend versionierte Arbeitsstand. Generiertes `.build/`,
Python-Caches und Finder-Metadaten im MCP-Checkout entfernt. Installationspakete unter `dist/`
und die versionierten fachlichen Prüfnachweise erhalten.

Aktuelle Prüfungen mit synthetischen Beständen:

- 228 Quell-, Test-, Manifest- und Skriptdateien mit der lokalen Buildkopie byteverglichen;
  alle Abhängigkeits-Commits entsprechen `Package.resolved`.
- `swift test -c release --disable-sandbox --disable-automatic-resolution --jobs 4 --no-parallel`:
  308 Tests in 49 Suites ausgeführt. Ein Test scheiterte am fehlenden fest codierten
  `.build/debug/vauldy-local`-Pfad der temporären Release-Buildkopie. Dort den Debug-Pfad
  auf die aktuellen Release-Programme verlinkt und `--filter InventoryWorkflowTests`
  wiederholt: alle 18 Tests bestanden (60,560 s). Keine Swift-Quelländerung dafür erforderlich.
- Echte stdio-Prüfung (`smoke_test.py`), Relay-Werkzeugparität (`export_relay_tools.py --check`),
  Feldauslese, Fassungsvergleich und Fristenübersicht bestanden.
- Alle zehn Relay-Worker-Tests sowie fünf Faint-OCR-Gate-, drei lokale OCR-Konvertierungs-
  und vier Paddle-Konvertierungstests bestanden. Letztere mit vorhandenem Python 3.11/Pillow;
  keine Modelle oder Pakete installiert.
- 57 Python-Skripte syntaktisch und 50 JSON-Prüfberichte auf gültiges JSON geprüft.
  `git diff --cached --check` bestanden; zwei zusätzliche Leerzeilen am Dateiende entfernt.

Die erste Swift-Ausführung im synchronisierten Checkout scheiterte am gesperrten Modulcache;
ein weiterer Versuch hing bei der Git-Prüfung einer synchronisierten Abhängigkeit. Diese
Versuche zählen nicht als bestanden. Die erfolgreichen nativen Prüfungen liefen in der
bytegeprüften lokalen Buildkopie mit getrennten Modulcaches. Der gesamte Paket-/UI-Regressionsrunner
und eine neue Zielchat-Abnahme wurden für diesen Git-Abschluss nicht ausgeführt.

Nächster fachlicher Schritt bleibt die nachfolgend beschriebene Paket-/Discovery-Aktualisierung
für das Dokumentinventar und die getrennte synthetische Zielchat-Abnahme.

## Dokument-ID, Importzeitpunkt und Inhalts-Hash · 08.11.2026

Fortschritt: **im MCP-Branch implementiert und mit synthetischen Beständen bis
20.000 Dokumente geprüft.** 56 native Tests / zehn Suites neu bestanden (18,778 s).
Fünf neueste Importe: ein lokaler MCP-Aufruf, 737 ms erstmals / Median 287 ms warm.
Paket, lokale Installation und bestehende ChatGPT-Verbindung nicht verändert.

- [x] Dokument-ID und ursprüngliches Importdatum im Core unveränderlich machen;
  gleiche importierte Bytes behalten beide Werte. Geänderte Bytes erzeugen einen
  neuen Datensatz und erhalten den alten samt Belegen.
- [x] Importdatum und Uhrzeit pro Dokument im Setup anzeigen. Lokale Zeitzone,
  Sommer-/Winterzeit und unbekannte Altzeitpunkte prüfen; keine Ersatzdaten erfinden.
- [x] Neuntes MCP-Werkzeug `get_document_inventory` mit stabiler pseudonymer
  Dokumentreferenz, UTC-Importzeit und vorhandenem Original-SHA-256 ergänzen.
  Aktuelle Lesehandles bleiben getrennt und widerrufbar. Vier v1-Verträge erhalten.
- [x] Global vor Pagination nach Importdatum sortieren; unbekannte Zeitpunkte
  zuletzt, vollständige Cursorfolgen sowie veränderte/entzogene Freigaben testen.
- [x] JSON, SQLite und alte SQLite-Projektionen ausschließlich lesend prüfen.
  20.000 Vollfreigaben: erste fünf Importe in einem echten lokalen MCP-Aufruf;
  vollständiges Inventar über 200 Seiten ohne Quell-/Profiländerung.
- [x] Native OCR-/Belegerhalt-Regressionen, bestehenden stdio-Smoke-Test, lokale
  Relay-Tests und exakte Discovery-Parität neu ausführen. Kein Cloud-Deployment.
- [x] Skill und Regressionsrunner um Inventarvertrag ergänzen. Den gesamten Runner
  und das feste 79-Sollfelder-OCR-Gate in dieser Iteration nicht neu ausführen.
- [ ] **Als Nächstes P1:** Paket/Installation und private Discovery gezielt auf neun
  Werkzeuge aktualisieren; bestehenden Bestand und Kopplung unverändert nachweisen.
  Aktuelle produktive Installation hat diese neue Funktion noch nicht.
- [ ] **Danach P1:** reguläre ChatGPT-Abnahme am synthetischen Testanschluss:
  letzte Importe korrekt benennen; Aufrufe und Zeit bis zur sichtbaren Antwort messen.
- [ ] **P2:** logische Dokumentfamilien, Änderungsjournal und Löschmarkierungen mit
  expliziter Abgrenzung zu Widerruf entwerfen. Fehlende Zeilen dürfen nicht als
  gelöschte Originale gelten; bestehende Versionen/Belege bleiben erhalten.

[Vertrag, Dateien, Befehle und Grenzen](document-inventory.md),
[tatsächlicher Prüfnachweis](quality/document-inventory-2026-11-08.json).

## UI-Paket und lokale Aktualisierung · 08.11.2026

Fortschritt: **Vauldy.zip erstellt, lokale Installation aktualisiert, neun Dokumente
und die bestehende ChatGPT-Verbindung erhalten.** 30 Swift-Tests / fünf Suites neu
bestanden (5,942 s); paketierte Signatur-, Update-/Rollback-, stdio-, OCR-Worker- und
Setup-Startprüfungen bestanden. **Ad hoc signiert; Developer ID in Xcode blockiert.**

- [x] Aktuellen MCP-Arbeitsbaum über 221 Dateien bytevergleichen und alle Programme
  bauen. Neues Paket mit Bestandskennzeichnung und direktem Textvergleich erstellen.
- [x] ZIP neu entpacken und tief/strikt signaturprüfen. Synthetisches Update/Rollback
  mit Absturz und Wiederanlauf sowie nativen Setup-Start ohne Importworker prüfen.
- [x] Vollständige private Sicherung vor Update; neun ganze Dokumentdatensätze,
  neun Originale, 26 geschützte Dateien und eine Clientkonfiguration unverändert bestätigen.
- [x] Aktualisierte App und lokalen Programmplatz aktivieren. Paketübereinstimmung,
  Signaturen und neuen lokalen Start-/Discoverytest mit neun Freigaben bestätigen.
- [x] Bestehenden Schlüsselbundzugriff nach Nutzerbestätigung frisch im Hintergrund
  prüfen. Neuen Relay ohne Neukopplung starten. Tatsächlicher Anschluss danach erreichbar:
  **9/9 freigegeben/durchsuchbar**, Profil/Kopplung/Ablaufdatum erhalten.
- [x] Xcode Apple Accounts → Team → Manage Certificates → Developer ID Application
  tatsächlich versuchen. Apple verweigert: **Account Holder erforderlich**, aktuelle
  Rolle Admin. Bestehende Zertifikate nicht widerrufen; keine Zugangswerte exportieren.
- [ ] **Signierung extern blockiert:** Account Holder erstellt die lokale Developer-ID-
  Application-Identität. Danach sauberer Releasecommit, Developer-ID-Build und Notarisierung.
  Aktuelles ZIP ist kein signierter/notarisierter Kundenkandidat dieser Kategorie.
- [ ] Physischer Offline-Kundenmac und reguläre fachliche ChatGPT-Fragenabnahme bleiben
  offen. Statusabruf bestätigt die Verbindung und ersetzt keine fachliche Antwortprüfung.

Paket: `dist/mcp/vauldy-ui-package-onjunyd_/Vauldy.zip`.
[Installation, Erhalt, Xcode-Schritte und Befehle](ui-package-update.md),
[Messnachweis](quality/ui-package-update-2026-11-08.json).

## UI: Vorhandene Dokumente nicht erneut importieren · 08.11.2026

Fortschritt: **umgesetzt und nativ mit acht synthetischen Dokumenten geprüft.**
18 Swift-Tests / zwei Suites neu bestanden (1,725 s), finaler UI-Release-Build bestanden.

- [x] „Im Bestand“, Textzustand und Basisanalyse getrennt anzeigen. Prüfhinweise
  erklären, ohne daraus einen fehlenden Import oder eine automatische OCR-Empfehlung abzuleiten.
- [x] „Kein Text für Basisanalyse“ bei nicht verfügbarer Analyse korrigieren;
  fehlende Basisangaben allein empfehlen weder Neuimport noch erneute Texterkennung.
- [x] Direkten Textvergleich aus der Dokumentenliste anbieten. Der Vergleich startet
  keine OCR. Erneutes Lesen bleibt eine ausdrückliche optionale Aktion, auch für Mehrfachauswahl.
- [x] Gespeicherte Dokumente mit offener/fehlgeschlagener OCR im Bericht von nicht
  bestätigten Importen unterscheiden; bekannte ID bei Fehlern eines Text-Retrys erhalten.
- [x] Duplikatregression bestätigen: gleiche Datei behält ID, erzeugt keinen zweiten
  Datensatz und startet keine weitere OCR. Core-/OCR-/MCP-Verträge bleiben unverändert.
- [x] Vollständiges Testbundle mit isoliertem `--setup-root` visuell prüfen: Original
  und gespeicherter Text sichtbar; alle 22 vorhandenen Testbestandsdateien bytegleich,
  kein OCR-Worker gestartet. Produktive neun Dokumente und Freigaben unberührt.
- [x] Neues Paket mit diesen UI-Änderungen bauen und lokal aktualisieren.
  Nachfolgende Paketiteration oben dokumentiert; Developer-ID-Abnahme bleibt offen.
- [ ] Reguläre ChatGPT-Fragenabnahme und die offenen OCR-Verbesserungsgates bleiben
  separat offen; historische Messwerte nicht als neue Prüfungen verwenden.

[Änderungen, Dateien und Befehle](import-guidance-ui.md),
[Prüfnachweis](quality/import-guidance-ui-2026-11-08.json).

## Produktnahe lokale Fragenabnahme · 08.11.2026

Fortschritt: **11/11 feste Fragen über den echten lokalen MCP bestanden**, mit
quellengebundenen extraktiven Referenzantworten. **47 native Tests / zehn Suites
neu bestanden (36,523 s)**. Fünf neue Python-Prüfungen einschließlich **20 abgelehnter
falscher Antwortvarianten** bestanden. Reguläres ChatGPT-Gespräch weiterhin offen.

- [x] Acht synthetische Originale / zehn Seiten nativ importieren und OCR/Basisanalyse
  ausführen; keine Sollwerte in OCR oder Analyse eintragen. Ein Dokument gesperrt lassen.
  Einen zusätzlichen Teilscan-Snapshot ausdrücklich als kontrollierte Fixture ausweisen.
- [x] Elf typische Fragen prüfen: Themeninventar, Monats-/Jahresbetrag, Schlussrate
  und Gesamtkosten trennen, Kündigung/Zahlungsfrist, Ausschluss/Bedingung, fehlendes Feld,
  widersprüchliche Raten sowie unvollständige Quelle. Zitat und physische Seite binden.
- [x] Vollständige Pagination, Belegprüfung über unabhängigen Textabruf, Privacy und
  Widerruf für Lesen/Felder/Fristen testen. Bestehende produktive neun Dokumente,
  Freigaben, ChatGPT-Verbindung, Schlüsselbund und Installation unberührt lassen.
- [x] Tatsächliche lokale Aufrufe und Zeiten dokumentieren: **1–3 MCP-Aufrufe / Frage,
  25–91 ms** für diesen kleinen Bestand. Versicherungsunterlagen: ein Aufruf, **82 ms**,
  vier Kandidaten; aktive Verträge nicht behaupten. Zusätzliche Belegprüfaufrufe separat.
  Keine ChatGPT-, Relay- oder Zeit-bis-zur-sichtbaren-Tabelle-Messung daraus ableiten.
- [x] Raster-, Zeilen- und 4-/5-Punkt-Worker-/MCP-Regressionen samt Belegschutz und
  Widerruf neu bestehen. Fester Korpus weiterhin **52/79**, kein Verlust. Separates
  Verbesserungs-Gate bleibt **NO-GO / Exitcode 1**, zwölf extreme Vorlagen ungelöst.
  108 produktive Swift-Dateien und alle vorhandenen 48 Swift-Testdateien bytegleich.
- [x] Produktfragen, native Fixtures, strukturierten Antwortprüfer und Gegenproben in
  den Regressionsrunner aufnehmen. Gesamten Runner in dieser Iteration nicht ausgeführt.
- [ ] **Als Nächstes P1:** reguläre ChatGPT-Abnahme mit ausschließlich synthetischem
  Testanschluss; tatsächliche Formulierung, Quellen, Konflikte/Negationen, Werkzeugrunden
  und sichtbare Zeit messen. Der extraktive Test ist kein Nachweis einer LLM-Antwort.
- [ ] **Danach P1:** pauschale `FIELD_EXTRACTION_INCOMPLETE`-Warnungen für benachbarte
  Kostenrollen präzisieren. Zwei Fälle benötigen derzeit sicheres Quellnachlesen;
  echte Klauselfortsetzungen, Quelllücken und Konflikte dürfen nicht verschwinden.
- [ ] **Danach P1:** unabhängige deutsche Produktvorlagen und schwere OCR-Quellen ergänzen.
  Korrekte kritische Werte oder ausdrücklich unbekannt; keine unbelegten Chat-Aussagen.
  Bestehende Literal-/Belegerhalt-Gates zusätzlich weiterführen.

[Verfahren, Ergebnisse, Dateiliste und Befehle](product-question-acceptance.md),
[alle erhaltenen Referenzantworten](product-question-reference-answers.md),
[Messnachweis](quality/product-question-acceptance-2026-11-08.json).

## PaddleOCR PP-OCRv6 medium auf Deutsch · 08.11.2026

Fortschritt: vollständiger lokaler Vergleich abgeschlossen. **Rohwerte 49/79, 54/79,
53/79 gegenüber Apple Vision 52/79.** Unter dem unveränderten Belegschutz **52/79**;
belegschützendes Austauschgate **NO-GO (Exitcode 1)**. Produktive OCR unverändert.

- [x] Laufzeit 3.7.0 / Paddle 3.3.1 und offizielle medium-Modelle isoliert bereitstellen,
  Revisionen und alle Modelldateien pinnen/verifizieren; deutsche Zuordnung `de` prüfen.
- [x] Apple neu cachefrei messen; alle 35 unveränderten Bilder in drei festen Varianten
  durch PaddleOCR lesen: 105 Seitenaufrufe mit gesperrtem Netzwerk und Benutzerordner.
  Keine Solltexte oder Auswahl der besten Variante je Dokument in der OCR.
- [x] Rohgewinn +2 Literal-Sollfelder netto belegen: drei neue korrekte Felder und ein
  Literal-Verlust. Der Betrag enthält eine reine Kommakorrektur, der Verlust betrifft
  ein Leerzeichen nach `Beginn:`. Das ist kein Nachweis dreier neuer Vertragsfakten.
- [x] Alle bisherigen 52 Sollfelder und Belegzeilen erhalten; tatsächliche Paddle-Ausgaben
  durch den bestehenden Belegschutz prüfen. Seitenrückfälle verhindern die sichere
  Übernahme der Korrekturen; Kontrast erzeugt zusätzlich zehn unerwartete Zeilen.
- [x] **13 Swift-Tests / 4 Suites neu bestanden (15.658 s)**;
  Tesseract-Testadapter rückwärtskompatibel neu geprüft. Vier Python-Tests, Syntax-
  und echter Worker-/MCP-Test mit Privacy, unveränderten Freigaben und Widerruf bestanden.
- [x] Ressourcen messen: M1 Pro / 16 GiB, zwei CPU-Threads, bis
  **4.272 GiB Peak-RSS**, vergrößert etwa zwölf Sekunden/Bild.
  Keine pauschale Vergrößerung oder Paket-/Kundenabnahme daraus ableiten.
- [ ] **Nächster Schritt:** gezielte, quellengebundene zweite OCR-Fassung mit überprüfbaren
  Zeilenkorrekturen und erhaltenen alten Zitaten entwerfen/testen. Zahlen-/Kennungs-
  konflikte markieren; Ganzseitenrückfall nicht einfach lockern. Noch keine produktive
  PaddleOCR-Integration. Erst nach eigenem Gate und unabhängigen deutschen Vorlagen.
- [ ] Zwölf sehr blasse/verrauschte Vorlagen bleiben bei **0/24**. Originalauflösung,
  Lesbarkeit und gezieltes lokales Nachlesen weiter prüfen; diese Teilgruppe nicht
  als durch den Rohgewinn gelöst darstellen. Neun reale Dokumente/Freigaben unberührt.

[Vergleich, konkrete Beispiele, Dateien und Befehle](ocr-paddle-v6.md),
[vollständiger Mess- und Prüfnachweis](quality/ocr-paddle-v6-2026-11-08.json).

## Alternative lokale OCR auf Deutsch · 08.11.2026

Fortschritt: Vergleich abgeschlossen. **Apple Vision 52/79, deutsche Tesseract-OCR
höchstens 39/79; nach bestehendem Belegschutz 52/79. Kein abgesicherter Gewinn, NO-GO.**
Der produktive OCR-Pfad und die lokale Installation bleiben unverändert.

- [x] Tesseract 5.5.4 mit offiziellem `tessdata_best`-Modell **`deu`** isoliert
  bereitstellen; Commit/Git-Blob/SHA-256 pinnen. Kein englischer Vergleich als deutscher
  Nachweis, keine globale Modellinstallation oder automatische Anbieterumschaltung.
- [x] Apple Vision neu cachefrei am unveränderten 35-Bilder-/79-Felder-Korpus messen.
  Acht feste Tesseract-Varianten über sämtliche Bilder, 280 seriell ausgeführte
  OCR-Prozesse mit gesperrtem Netzwerk. Skalierung und Kontrast nur an Testkopien.
- [x] Rohqualität und Schutz bestehender Belege getrennt messen: beste Rohvarianten
  39/79 mit 13 bzw. 14 verlorenen bisherigen Feldern. Der einzelne neue korrekte
  Treffer ist kein sicherer Gesamtgewinn. Keine Auswahl anhand der Sollwahrheit.
- [x] Tatsächliche Tesseract-Ausgaben durch `EvidencePreservingLocalOCR` prüfen:
  alle 52 alten Sollfelder und Belegzeilen erhalten. Geschütztes Ergebnis weiterhin
  52/79; eine Variante erzeugt zudem einen unerwarteten Zusatz. Gate: Exitcode 1.
- [x] 13 native Swift-Tests / vier Suites neu bestanden (15,825 s), einschließlich
  echtem Alternativtext, Belegschutz, festem Korpus und Retry-/Cachegrenzen.
  Drei Konvertierungstests, Syntaxprüfung und echter Worker-/MCP-Zeilentest mit
  Belegerhalt, Privacy und drei Widerrufen bestanden. Keine alte Gesamttestzahl
  als neue Abnahme verwenden; Paket-/UI-/Relay-Gesamtabnahme nicht ausgeführt.
- [x] PaddleOCR PP-OCRv6 medium mit Deutsch (`de`) inzwischen tatsächlich am gleichen
  Korpus geprüft; Ergebnis und neue offene Punkte stehen in der Folgeiteration oben.
  Die produktive Tesseract-Integration bleibt durch ihren Vergleich nicht begründet.
- [ ] Nach einem nachgewiesenen Gewinn unabhängige deutsche Umlaut-/Scan-Holdouts
  und anschließend separat beauftragte reale Nachprüfung. Neun Dokumente, bestehende
  Freigaben, ChatGPT-Verbindung und alle produktiven Swift-Quellen hier unverändert.

[Deutscher Vergleich, Dateien und exakte Befehle](ocr-local-alternative.md),
[Messwerte, Schutzprüfungen und NO-GO](quality/ocr-local-alternative-2026-11-08.json).

## Sehr blasse Rasterzeilen: feste Qualitätsprüfung · 08.11.2026

Fortschritt: Untersuchung und reproduzierbarer Testaufbau abgeschlossen; das gewünschte
OCR-Qualitätsziel ist **nicht erreicht / NO-GO**. Erneut **52/79** vollständige Sollfelder,
kein Gewinn; die zwölf sehr blassen Fälle bleiben bei **0/24**. Kein neuer Filter aktiviert.

- [x] Bestehenden Korpus vor den Versuchen einfrieren: 35 Bilder / 79 wörtliche Sollfelder,
  SHA-256 je PNG; identische Bildbytes bei jeder Regeneration erzwingen.
- [x] Pixelbasierte blasse Zeilenbänder und mehrere lokale Aufbereitungen prüfen.
  Kandidat findet 18 unbedeckte Bänder in zehn der zwölf schwierigen Bilder; keine
  neue Zeile besteht die unveränderten Annahmegates. Mehr Detektion ist kein Textgewinn.
- [x] Fehlkorrekturen prüfen: selbst ein falsches „Schatz“ statt „Schutz“ erreichte in
  einer synthetischen Ausschnittsprobe in beiden Lesungen Konfidenz 1,0. Keine erwarteten
  Wörter einsetzen, keine Konfidenzgrenzen lockern, keine Anbieter umschalten.
- [x] Erfolglosen Prototyp aus dem Produktpfad entfernen. Filter und Versuchsadapter
  ausschließlich im Testziel; produktive native OCR und v14-Cachekennung bytegenau
  auf den Stand vor dieser Iteration zurückgesetzt. Originale, Belege und Freigaben erhalten.
- [x] **111 Swift-Tests / 20 Suites bestanden (49,713 s)**; fünf Tests der strikten
  Gatepolitik bestanden. Vier echte synthetische Worker-/MCP-Prüfungen bestanden:
  Zeilen, dichte Seite, markierte Regionen und Raster; frischer Retry, Belegerhalt,
  Privacy und Widerruf. Keine Paket-/UI-/Relay-Gesamtabnahme behaupten.
- [x] Separates Qualitätsgate wirklich ausführen: **Exitcode 1 / NO-GO**, weiterhin
  mindestens 53/79 nötig; null verlorene Sollfelder, alle bisherigen Belegzeilen
  erhalten, keine unerwarteten Zusätze. Grüne Regression ist keine OCR-Qualitätsfreigabe.
- [ ] **Nächster OCR-Punkt:** tatsächlichen Gewinn auf exakt diesem Korpus erreichen,
  bevor ein neuer Pfad produktiv aktiviert oder die Cacheversion geändert wird.
  Ggf. separaten Vergleich eines weiteren lokalen OCR-Verfahrens bewusst entscheiden;
  keine automatische Modellinstallation, Anbieterumschaltung oder Cloud-Verarbeitung.
- [ ] Danach neue unabhängige Holdouts mit anderen Inhalten und anschließend gesondert
  beauftragte reale Nachprüfung. Die neun produktiven Dokumente und die ChatGPT-Verbindung
  wurden in dieser Iteration nicht verarbeitet oder verändert.

[Versuch, Grenzen, Dateiliste und exakte Befehle](ocr-faint-raster.md),
[echter Prüfnachweis einschließlich gescheitertem Qualitätsgate](quality/ocr-faint-raster-2026-11-08.json).

## Unsichere Einzelzeilen und Prüfgründe · 08.11.2026

Fortschritt: Statuslogik, gezielte Zeilenansteuerung und lokale Diagnose umgesetzt;
108 Swift-Tests und vier echte synthetische Worker-/MCP-Prüfungen bestanden.
**Im zusätzlichen nativen Korpus noch kein Gewinn vollständiger Sollfelder:**
35 Bilder, 52/79 vorher und nachher. Keine reale Nachbearbeitung oder Installation.

- [x] Ursache wechselnder Markierungen im Code klären: unbestätigte schwache Zeilen
  wurden je nach `.keep`, fehlendem Treffer, Retryfehler oder fehlender Bestätigung
  unterschiedlich bewertet; Zeilen außerhalb des Budgets waren teils unberücksichtigt.
  Historische Einzelfälle ohne damalige Pfadprotokolle nicht rückwirkend behaupten.
- [x] Einheitliche Entscheidung für alle anfänglich unsicheren Zeilen implementieren;
  offene Zeilen und mehrdeutige Kennungen bleiben markiert. Zwei passende starke
  Lesungen können unveränderten Text bestätigen. Unsichere Wortzeilen vor klaren
  kleinen Kennungen priorisieren, unbrauchbare Ausschnitte überspringen.
- [x] Räumlich passende Fragmente derselben Zeile konservativ verbinden und begrenzte
  Graustufen-/Kontrastbehandlung für Zeilenausschnitte testen. Zahlen-/Kennungsgates,
  vier Versuche / höchstens acht native Lesungen und Belegerhalt bewahren.
  Vollständige native Sollfelder bleiben im Korpus unverändert; kein allgemeiner
  Transkriptionsgewinn aus den Codeänderungen ableiten.
- [x] Inhaltsfreie Gründe lokal speichern/anzeigen: unbestätigte Zeile, mehrdeutige
  Kennung, Widerspruch, Budget, geringe mittlere Konfidenz und kurzer Text. Cache
  bewahrt gespeicherte Diagnose; v14 schließt v13-Checkpoints aus. Alte Daten lesbar.
- [x] 108 Tests / 19 Suites neu bestanden (39,017 s). Neuer Zeilen-Wiretest mit
  Belegerhalt, stabiler frischer Wiederholung, unveränderten Originalen/Freigaben,
  geschützter Kennung und drei Widerrufen. Bestehende dichte, Regions- und Raster-
  Wiretests ebenfalls bestanden. Teststarter-/Fixture-/Privacy-Erwartungsfehler
  korrigiert und tatsächliche Wiederholungen dokumentiert; komplette Releaseabnahme offen.
- [ ] **Nächster OCR-Qualitätspunkt:** tatsächlichen Textgewinn am festen schwierigen
  Rasterkorpus erreichen; zwölf sehr blasse/kleine verrauschte Vorlagen stehen
  weiterhin bei 0/24 vollständigen Feldern. Erstdetektion/fehlende Zeilen getrennt
  vom Retry prüfen und Fehlkorrekturen sowie alte Raster-Sollwerte absichern.
- [ ] Hohe Konfidenz trotz falscher Sollfelder weiter untersuchen. Der kleine rechts
  geneigte Testfall verfehlt zwei komplette Sollfelder ohne Prüfmarkierung. Ein
  fehlender Hinweis darf nicht als Fehlerfreiheit oder Vollständigkeit gelten.
- [ ] Separate Paket-/Kundenabnahme und gegebenenfalls ausdrücklich beauftragte reale
  Nachprüfung. Produktiv weiterhin v13 mit den zuvor gemessenen fünf offenen Fällen;
  diese Iteration verarbeitet ausschließlich synthetische Vorlagen.

[Implementierung, Grenzen, Korpus und Befehle](ocr-consistent-lines.md),
[Nachweis](quality/ocr-consistent-lines-2026-11-08.json).

## Reale OCR-Nachprüfung mit v13 · 08.11.2026

Fortschritt: beauftragte Nachprüfung aller fünf Fälle abgeschlossen; ihre fachliche
OCR-Abnahme bleibt offen. Keine Codeänderung oder erneute Installation dieser Wartung.

- [x] Aktuellen Bestand privat sichern, installierten v13-Build prüfen und genau
  D1/D2/D3/D8/D9 zuerst als Kandidat, danach aktiv cachefrei lesen: je 22 Seiten.
  Kandidaten- und aktive OCR-Texte identisch, alle 22 aktiven Seiten mit v13,
  kein Cachetreffer und kein Rückfall auf alte Seiten durch den Belegschutz.
- [x] Ergebnis messen: D9 **+68 Zeichen / neun Zeilen**, andere vier Fälle ohne
  Zusatztext. D9 S.5/6 jetzt 165/135 Regionen ohne Vergleichslimit; weiter Lücken.
  Zusatztext sind Datums-/Zahlenzeilen, keine neuen belegten Analysefelder oder
  gespeicherten Fristen. Keine unabhängige fachliche Genauigkeitsabnahme behaupten.
- [x] Alte Belegzeilen in Reihenfolge, fünf gespeicherte Analysebelege, neun
  Originale/IDs/Referenzen und Freigaben erhalten; vier andere Datensätze vollständig
  unverändert. Neuer lokaler Starttest und tatsächlicher ChatGPT-Anschluss 9/9
  erreichbar. Keine Neukopplung, Keychain-/Clientänderung oder Datenmigration.
- [x] Offene Befunde ehrlich aktualisieren: fünf Dokumente bleiben `partial`,
  markierte Seiten **13 → 14**. D1 S.4/8 neu markiert, S.6 nicht mehr, ohne
  Textänderung. Sieben Seiten mit Geometrielücken, elf mit niedriger Zeilenkonfidenz;
  Gruppen überlappen. Alle neun Basisanalysen bleiben prüfbedürftig.
- [x] Kontext-/Bestätigungsprüfung und wechselnde Prüfmarkierungen im Branch
  überarbeitet und synthetisch geprüft, siehe Folgeiteration oben. Gemessener
  Transkriptionsgewinn bleibt offen; native lange Zeichenregionen und weitere
  dichte Raster-/Tabellenvorlagen bleiben zusätzliche Qualitätsaufgaben.
- [ ] Rollen der neuen Zahlen-/Datumszeilen anhand des lokalen Quellkontexts prüfen,
  bevor daraus Vertragsbeginn, Fälligkeit oder Kündigungsfrist abgeleitet werden.
  Alle fünf realen Fälle bleiben fachlich offen; kein allgemeiner OCR-Qualitätsgewinn.

[Tabelle, Chatwirkung, Belegerhalt und Befehle](ocr-v13-real-review.md),
[Nachweis](quality/ocr-v13-real-review-2026-11-08.json).

## v13-Paket und lokale Aktualisierung · 08.11.2026

- [x] Neues `Vauldy.zip` aus dem aktuellen MCP-Arbeitsbaum gebaut, Version 0.13.0,
  OCR-Konfiguration v13, Mehrfach-OCR und geführter Assistent enthalten. Finales ZIP
  nach Entpacken tief/strikt signaturgeprüft; ad hoc, nicht notarisiert.
- [x] 97 Swift-Tests / 18 Suites erneut bestanden (26,600 s). Paketierte native
  OCR über geschützten stdio, Widerruf, Belegerhalt, Update/Rollback mit Fehlern,
  SIGKILL und Konkurrenz sowie beobachtenden UI-Start ohne Worker geprüft.
- [x] Neun Dokumente/Originale, Profile und vorige App privat lokal gesichert.
  `/Applications/Vauldy.app` und lokale Programmgeneration aktualisiert; neuer
  lokaler Starttest bestätigt Build und neun Freigaben. Alle neun vollständigen
  Dokumentdatensätze und Originale unverändert, 26 Dateien und Clientkonfiguration
  bytegleich. Reguläre Audit-Ergänzung mit erhaltenem Präfix und gültiger Kette.
- [x] Nach macOS-Schlüsselbundbestätigung frischen Hintergrundzugriff erfolgreich
  prüfen und neuen Relay mit bestehender Kopplung starten. Erster Freigabevorgang
  abgelaufen, einmal erneuert und ausdrücklich bestätigt. Tatsächlicher ChatGPT-
  Anschluss über den neuen Agenten erreichbar: 9/9 freigegeben und durchsuchbar.
  Kopplung/Profile erhalten, keine Trennung oder Neukopplung durchgeführt.
- [ ] Developer-ID Application, Notarisierung, sauberer Releasecommit und frischer
  physischer Offline-Kundenmac bleiben separate Kundengates. Persistenter Gesamtstapel
  weiterhin offen; die reale OCR-Nachprüfung folgte separat, siehe oben.

[Paketpfad, Prüfbefehle und Datenerhalt](v13-package-update.md),
[Nachweis](quality/v13-package-update-2026-11-08.json).

## Dichte OCR-Seiten, Mehrfach-OCR und Dokumentenfenster · 08.11.2026

Fortschritt dieser Iteration: vier Umsetzungspakete abgeschlossen; weitergehende
Abnahmen unten bleiben offen. Im MCP-Branch umgesetzt; anschließend als v13-Paket
lokal installiert, siehe Paketiteration oben.

- [x] Dichte visuelle Abdeckung begrenzt segmentieren, Lücken priorisieren und
  exakte Summen bei weiterhin maximal 128 gespeicherten Regionen validieren.
  Native 140-Zeilen-Vorlage: fünf exakte Zusatzfelder **0/5 → 5/5**, 147 Regionen,
  drei Nachlesefenster innerhalb des ursprünglichen Vierer-/Pixelbudgets.
- [x] Unsichere Zeilen geometrisch im Kontext auswählen und vor Ersetzung durch
  einen zweiten Kontext bestätigen; Konflikt-/Kennungsgrenzen erhalten. Spalten
  in der Kleinschriftplanung trennen. Jeder frische Worker-Nachlauf erhält alte
  Belege; Protokoll 3 verhindert Einreichung bei alten laufenden Workern.
- [x] Mehrere Dokumente separat für OCR auswählen, Treffer gesammelt übernehmen,
  mit einem Klick nacheinander frisch verarbeiten, Gesamt-/Seitenfortschritt und
  Abbruch anbieten. Freigaben separat einklappen; klare Dateinamen und getrennte
  OCR-/Basisanalysefilter. Native UI: 6/6 erfolgreich, Abbruch nach drei und
  Fortsetzung der verbleibenden drei; final nochmals 6/6 nach Freigabewechsel.
  Alle sechs Originale/Texte und die unveränderte Zweierfreigabe verifiziert.
- [x] 97 Swift-Tests / 18 Suites neu bestanden (27,110 s), zwei echte stdio-/CLI-
  Prüfungen bestanden; finalen nativen UI-Build und Darstellung geprüft. Neuer
  Wiretest in Regression eingebunden. Produktiv nur Datenerhalt lesend geprüft:
  neun Originale/Texte, Profile und Clientkonfiguration erhalten. Keine Installation,
  echte Dokumentnachbearbeitung oder neue ChatGPT-Kopplung dieser Iteration.
- [ ] **Nächster OCR-Qualitätspunkt:** unabhängige dichte Raster-/Tabellenseiten,
  native Zeichenregionen über 256 Zeichen und verrauschte Einzelzeilen gegen
  exakte Solltexte/Felder sowie Fehlalarme prüfen. Synthetische Grenz-/Abbruchtests
  sind vorhanden, ersetzen diese native Qualitätsabnahme aber nicht.
- [ ] **OCR-Stapel nach Neustart:** bisher liegen noch nicht eingereichte Rest-IDs
  im offenen Einrichtungsfenster. Gesamten Stapel dauerhaft speichern; Beenden,
  Prozessabbruch und Wiederanlauf samt Original-/Beleg-/Freigabeerhalt prüfen.
- [x] Neues Paket und gesonderte reale Nachprüfung der fünf offenen Dokumente /
  bisher 13 markierten Seiten am 08.11. ausgeführt: +68 Zeichen, nun 14 markierte
  Seiten. Die fachliche Abnahme der fünf Fälle bleibt offen, siehe Nachprüfung oben.
- [ ] Große native Dokumentenliste gesondert prüfen. Vollständige Releasegates,
  Developer-ID/Notarisierung und physischer Offline-Kundenmac bleiben offen.

[Änderungen, Codebelege, Befehle und Grenzen](ocr-dense-batch-ux.md),
[Prüfnachweis](quality/ocr-dense-batch-ux-2026-11-08.json).

## v12-Paket, lokale Aktualisierung und reale OCR-Nachprüfung · 07.11.2026

- [x] Neues `Vauldy.zip` aus dem MCP-Branch gebaut, signatur- und paketgeprüft;
  lokales Update mit authentifiziertem Rückweg ausgeführt. Native Einstellungen
  bestätigen passenden Build und verfügbare Vorversion. Vorige App privat gesichert.
- [x] Frische paketierte 4-/5-Punkt-Importe mit sechs exakten Sollfeldern über den
  geschützten MCP geprüft. Update/Rollback samt Abbruch- und Kompatibilitätsfällen
  erneut bestanden. Vorherige 88 Swift-Tests separat referenziert, nicht als neu gezählt.
- [x] Fünf reale Prüffälle erst privat als Kandidat, danach aktiv mit OCR v12 erneut
  gelesen: 22 Seiten, kein Zusatztext, markierte Seiten weiterhin 13. Belegzeilen,
  neun Originale/IDs, Freigaben und Clientkonfiguration erhalten; vier andere
  Datensätze insgesamt unverändert. Alle neun Basisanalysen bleiben prüfbedürftig.
- [x] Bestehende ChatGPT-Kopplung nach bewusster macOS-Schlüsselbundbestätigung mit
  neuen Programmen neu gestartet. Frischer Hintergrundzugriff und tatsächlicher
  Anschlussstatus erfolgreich: 9/9 freigegeben und durchsuchbar, vier Quellen
  vollständig verarbeitet, fünf weiterhin mit Prüfhinweisen. Keine Neukopplung.
- [ ] **Restabnahme dichte Seiten:** Segmentierung und koordinatengebundene
  Fortsetzung am 08.11. umgesetzt; native 147-Regionen-/Fünf-Lücken-Vorlage bestanden.
  Native lange Zeichenregionen und unabhängige Rasterfälle weiter offen, siehe oben.
  D9 S.3/4 erreicht bisher vier Versuche, S.5/6 enthält begrenzte Abdeckungsvergleiche.
- [ ] Unsichere Einzelzeilen: Kontextauswahl und doppelte Bestätigung am 08.11.
  umgesetzt und gezielt getestet. Unabhängige verrauschte native Vorlagen und reale
  Wirkung bleiben offen: zehn der 13 markierten Seiten haben niedrige Zeilenkonfidenzen,
  sieben geometrische Lücken; Gruppen überlappen. Hohe mittlere Konfidenz nicht
  mit gemessener Genauigkeit gleichsetzen.
- [ ] Reale OCR-Fälle bleiben offen: dieser erneute Lauf hat keine zusätzliche
  inhaltliche Antwortgrundlage geschaffen. Developer-ID-/Notarisierungs- und
  Offline-Kundengates bleiben separat offen.

[ZIP, tatsächliche Ergebnisse, Datenerhalt und Befehle](v12-package-ocr-review.md),
[Prüfnachweis](quality/v12-package-ocr-review-2026-11-07.json).

## Kleinstschrift und Chatwirkung · 07.11.2026

- [x] Nicht markierte kleine Druckbereiche mit begrenzter lokaler Detaildetektion prüfen.
  Für winzige Vektorschrift unrotierte PDF-Ausschnitte aus dem Original neu rastern.
  Bestehende doppelte Bestätigung, Zahlenkonflikte, Seitenbindung und Budgets erhalten;
  v11-Checkpoints durch eigene v12-Konfiguration ausschließen.
- [x] Strikte 4-/5-Punkt-Sollfelder: 0/3 → 3/3 und 2/3 → 3/3; 6-Punkt-Kontrolle
  weiterhin 3/3. Normale synthetische Importe bis zum geschützten MCP-Lesen, zur Suche
  nach Hausrat und zum Widerruf prüfen. Keine produktiven Daten oder Freigaben ändern.
- [x] Chatwirkung im regulären Safari-Chat als ausdrücklich benannten Replay der
  tatsächlichen synthetischen MCP-Ergebnisse beobachten: neue Fälle liefern Hausrat,
  49,99 € und 27.01.2026; fehlende alte Angaben bleiben offen; kein aktiver Vertrag
  behauptet. Ein Live-Relay-Aufruf aus diesem Chat war nicht Teil dieses Nachweises.
- [x] Abschluss: 88 Swift-Tests in 15 Suites / 26,835 s bestanden, einschließlich
  verschobenem PDF-Crop, winzigem Zahlenkonflikt, alten Checkpoints und den bestehenden
  Raster-/Privacy-/Indexregressionen. Zwei stdio-Prüfungen bestanden: vier Vorher-/Nachher-
  Bestände mit acht Widerrufsprüfungen sowie bestehende Regionserkennung mit Cache,
  Frischerkennung und Belegerhalt. In die vollständige Regression aufgenommen;
  vollständige Release-/Installerregression in dieser Iteration nicht ausgeführt.
- [ ] Reales Nachlesen der fünf offenen Dokumente / 13 markierten Seiten nach eigener
  Paket-/Quellenprüfung. Synthetische 3/3-Felder schließen diesen Punkt nicht ab.
- [ ] Niedrig aufgelöste Raster-Kleinstschrift und dichte/berührende Tabellen unabhängig
  prüfen. Allgemeine OCR-Genauigkeit und vollständige visuelle Abdeckung bleiben offen.
- [ ] Strukturierte Feldrollen kontextgebunden ergänzen: `Beginn` und `Versicherungsart`
  sind im Text erreichbar, aber noch keine sicheren Regeln für `startDate`/`contractType`.
  Generischen Beginn nicht automatisch als Vertragsbeginn ausgeben. Verarbeitete Seiten
  auch in Chat-Anweisungen eindeutig von vollständig erkanntem Text unterscheiden.
- [ ] Separater Live-Zielchat-Test mit synthetischem Anschluss und neuem Build;
  produktiven Anschluss und Neun-Dokumente-Freigabe dafür unverändert lassen.

[Implementierung, Chatbeobachtung, Grenzen und Befehle](ocr-small-text.md),
[maschineller Nachweis](quality/ocr-small-text-2026-11-07.json).

## Installationspaket und lokaler Neustart vom 07.11.2026

- [x] Aktuelles `Vauldy.zip` aus dem MCP-Arbeitsbaum bauen. Automatischer erster
  Installationsdialog und direkter Übergang zur optionalen Chatbot-Einrichtung umgesetzt.
  Abbruch öffnet den Dialog beim Statuspolling nicht erneut. Native Installation mit
  frischem isolierten Bestand bis zum sichtbaren erfolgreichen Starttest geprüft.
- [x] 80 Swift-Tests in 13 Suites neu bestanden, einschließlich nativer synthetischer OCR.
  Finales ZIP auf Signatur, reale stdio-Aufrufe, Diagnose, Update/Rollback und beobachtenden
  UI-Start geprüft. Zwei fehlgeschlagene Fixture-Starts samt Ursache und neuem tatsächlichen
  Prüfergebnis dokumentiert. [Nachweis und Kommandos](guided-installation-package.md),
  [Messprotokoll](quality/guided-package-2026-11-07.json).
- [x] Auf ausdrücklichen Nutzerwunsch laufende lokale Vauldy-Installation stoppen und
  aktive Konfigurationen zurücksetzen. Alte Programme und Dokumentbestand lokal gesichert,
  zwei Vauldy-Client-Einträge entfernt, fremde Einstellungen erhalten. Safari-Web-App und
  Relay-Schlüsselbundzugang nach zusätzlicher Bestätigung entfernt. Abschließend keine
  aktiven Vauldy-Prozesse oder Apps an den bisherigen Installationspfaden.
- [ ] Kundenpaket mit Developer ID und Notarisierung bauen. Aktuell keine gültige
  Signieridentität vorhanden; bereitgestelltes ZIP bleibt ein ad-hoc-signiertes Testpaket
  für Apple Silicon und macOS ab 14. Kundenprüfung auf frischem physischem Offline-Mac offen.

- [x] **Installation auf dem tatsächlichen Nutzer-Mac am 07.11.2026.** `Vauldy.app`
  unter `/Applications` aus dem geprüften ZIP neu installiert. Bei Beginn waren inzwischen
  wieder ein Profil und neun ausgewählte Dokumente vorhanden. Deshalb nur Programme neu
  installiert und diese Daten/Freigaben erhalten. Die vorhandene App scheiterte an
  Finder-Metadaten in der Signaturprüfung; die unveränderte App aus dem ZIP ist gültig.
  Nativen Assistenten am regulären Installationsort bis zur sichtbaren Meldung
  „Der lokale Server hat den Starttest bestanden“ durchgeführt. Alle 46 zuvor erfassten
  Bestands-/Freigabedateien unverändert. Installierte Binärdateien entsprechen dem Paket,
  App und installierte Bundles bestehen die Signaturprüfung.
  [Aktueller Installationsnachweis](quality/local-install-2026-11-07.json).

- [x] **Regulären ChatGPT-Anschluss am 07.11.2026 verbinden.** Bestehenden privaten
  Dienstzugang erneut über verborgenes stdin lokal bereitgestellt, ohne einen neuen Token
  zu erzeugen oder das Cloud-Deployment zu ändern. Native Auswahl der genau neun bereits
  freigegebenen Dokumente nach ausdrücklicher Bestätigung mit dem angemeldeten Konto gekoppelt.
  Im regulären Safari-Chat zeigt eine vollständige Tabelle 9/9 erreichbare Dokumente und
  `hasMore=false`. Audit: genau zwei Aufrufe (`status`, `list`), jeweils neun Ergebnisse,
  keine vollständigen Textlesungen. Tabelle bei der Beobachtung nach 25,516 s sichtbar;
  bei 14,682 s noch nicht sichtbar. 44 Bestands-/Freigabedateien weiterhin unverändert.
  Separater aktueller Plugin-Status bestätigt neun durchsuchbare und keine fehlenden
  Dokumente. Drei Quellen vollständig verarbeitet, sechs mit Verarbeitungslücken;
  Basisanalyse bei allen neun prüfbedürftig.
  [Regulärer Testchat](https://chatgpt.com/c/6aef1354-9d1c-83ed-bac6-3885a5044c52),
  [Prüfnachweis](quality/chatgpt-nine-documents-2026-11-07.json).

- [x] **Die sechs OCR-Fälle lokal prüfen und gezielt verfeinern, alle neun Basisanalysen
  erneut ausführen (07.11.2026).** Begrenzte Vergrößerung markierter kleiner Bereiche und
  Belegzeilenerhalt implementiert. Zuerst private Kandidatenkopie, danach ausdrückliche
  Wartung des bestehenden Bestands. Sieben zusätzliche Zeilen / 38 Zeichen in drei
  Dokumenten; markierte Seiten 15 → 13; quellseitig vollständig verarbeitete Dokumente
  3 → 4. Neun Originaldateien und sämtliche Freigaben unverändert. Sieben neue Zeilen
  über den installierten MCP lokal auffindbar; bestehender ChatGPT-Anschluss bestätigt
  weiterhin neun durchsuchbare Dokumente. Alle neun Basisanalysen neu berechnet und fünf
  gespeicherte Zitatfelder gegen ihre OCR-Seiten geprüft. Alle neun bleiben fachlich
  prüfbedürftig; fehlende Werte nicht erfunden. 78 Swift-Tests und finale synthetische
  Import-/MCP-/Verfeinerungsprüfung bestanden. Die getrennten extremen 4-/5-Punkt-Proben
  haben ihr vollständiges Sollfeldziel weiterhin nicht erreicht.
  [Umsetzung, Grenzen und Kommandos](ocr-nine-document-review.md),
  [Prüfnachweis](quality/ocr-nine-document-review-2026-11-07.json).
- [ ] **Verbleibende fünf Dokumente / 13 Seiten.** Nicht markierte Kleinstschrift und
  überlappende Tabellen gezielt erschließen; alte belegte Zeilen und Zahlen erhalten.
  Abnahme an unabhängigen synthetischen Sollwerten und anschließend ausdrücklicher lokaler
  Quellenprüfung; keine bloße Entfernung von Review-Hinweisen.
- [ ] **Basisanalyse weiterentwickeln.** Neun Betrefflücken, acht fehlende Übersichten,
  sechs unklare Typen und eine mehrdeutige Struktur behandeln. Belegbare Rollen/Seiten
  mit Positiv-, Konflikt- und Negativfällen prüfen; fehlende Angaben bleiben offen.
- [x] **v11-Paket erstellen und lokale Installation mit Datenerhalt aktualisieren
  (07.11.2026).** Neues `Vauldy.zip` aus dem bytegeprüften MCP-Arbeitsbaum gebaut,
  neue synthetische Update-/Rollbackprüfung bestanden und App/Programmsatz installiert.
  44 Bestands-/Freigabedateien und eine Clientkonfiguration unverändert. Neun Dokumente
  und bestehende ChatGPT-Kopplung erhalten. Nach bewusster macOS-Schlüsselbundfreigabe
  läuft der neue Agent; vorübergehend verwendeter Alttransport wieder beendet. Bestehender
  ChatGPT-Anschluss bestätigt abschließend neun durchsuchbare Dokumente. Native Oberfläche
  bestätigt aktuellen Programmsatz und verfügbaren Rollback. Paket bleibt ad hoc signiert,
  nicht notarisiert. Die vorherigen 78 Swift-Tests gehören zum identischen OCR-Quellstand
  und wurden in dieser Paketiteration nicht als neuer Testlauf ausgegeben.
  [Paket, Prüfbefehle und Rückweg](v11-package-update.md),
  [Prüfnachweis](quality/v11-package-update-2026-11-07.json).

Erreichbarkeit und Inventar sind bestätigt. Die Textverfeinerung ist begrenzt nachgewiesen;
vollständige OCR und fachlich richtige Vertragsauslegung sind keine bestandene Abnahme.
Die zurückgestellte synthetische R6-Abnahme bleibt unverändert offen.

## Review vom 06.11.2026 · nächste Umsetzungsschritte

Auf Nutzerwunsch wurde die Weiterentwicklung für eine Prüfung von Architektur, Performance,
UX/UI und Qualität des durchsuchbaren Textes unterbrochen. [Vollständiger Review](architecture-performance-ux-review-2026-11-06.md),
[neue Messungen](quality/architecture-review-2026-11-06.json). Die folgende Reihenfolge hat
Vorrang vor weiteren Fachwerkzeugen. Iteration 11 bleibt unverändert offen.

- [x] Aktuelle Quellen und isolierte Tests prüfen. Neun OCR-Tests in zwei Suites erneut
  bestanden (2,880 s); Fristen- und Feld-Wiretests erneut bestanden. Fristen: fünf ausgewählte
  Dokumente in einem lokalen Aufruf, 177,4 ms. Kein neuer Build und keine neue Zielchat-/UI-Abnahme.
- [x] **R1 · Suchtext normalisieren.** Soft Hyphens und konservative Zeilentrennung in einer
  separaten, quellengebundenen Suchprojektion behandeln. Abnahme: alle drei Varianten des
  neuen Versicherungs-Probes finden; echte Bindestriche, Kennungen und Zahlen unverändert;
  gleiche Trefferregeln für Liste, Suche, FTS und Passagen; Seitenbelege, Privacy, Widerruf
  und JSON-Lesbarkeit erhalten. Umgesetzt und am 06.11.2026 neu geprüft: sieben Schreibvarianten
  werden in Standard-, Speicher-FTS- und Datei-FTS-Betrieb gefunden; Belege bleiben wörtlich.
  52 Swift-Tests in sechs Suites und die synthetischen Wireprüfungen bestanden.
  [Prüfnachweis](quality/search-normalization-2026-11-06.json)
- [x] **R2 · Schwieriges Raster-PDF verbessern.** Geometrisch begründetes Neurendern aus dem
  Original umgesetzt. Problemfall jetzt 4/4 statt 0/4 Sollfelder; erweiterter Korpus 35/36 statt
  27/36. Acht bisherige Rasterfälle weiterhin strikt bestanden. Zeichen-/Wortfehler, Review,
  drei sequenzielle A/B-Läufe und Speicherwerte erfasst. 28 Swift-Tests und der neue echte
  Worker-/MCP-Test bestanden. Keine erfundenen Werte und kein Anbieterwechsel.
  [Prüfnachweis](quality/ocr-raster-r2-2026-11-06.json)
- [x] **R3 · Speichergrenzen, selektiver Lesepfad und Storage-Pilot.** 20.001 Datensätze
  bei einer Freigabe sind lesbar; Größenfehler und Importgrenzen werden getrennt gemeldet.
  Freigabebezogener Cache, dokumentweiser Leser für Teilfreigaben und schneller Gesamtlader
  für bereits geprüfte Vollfreigaben. Getrennter SQLite-Pilot mit Einzelupdates, Alt-JSON-
  Import/Export, Backup/Restore und getestetem SIGKILL-Rollback; **keine produktive Umstellung**.
  64/96/128-MiB-Grenzen, lange synthetische Texte, Neustart, Widerruf und echter Import
  während MCP-Abfragen gemessen. 79 reguläre Swift-Tests plus ein separat ausgeführter
  Storage-Benchmark bestanden; MCP-Vertrag und drei Suchindexmodi per Wire geprüft.
  [Umsetzung und exakte Kommandos](storage-r3.md),
  [Prüfnachweis](quality/storage-r3-2026-11-06.json).
- [x] **R4 · Build, Fähigkeiten und Verbindungsdiagnose.** Geladener Mach-O-Build statt
  alleiniger Produktversion; tatsächliche Werkzeugliste einschließlich Discovery-Pagination;
  eigener Status für fehlende Fähigkeiten, pausierten Zugriff und lokale Protokollfehler.
  Altprozesse gleicher Version erkennen; externe Chatverbindung nicht aus einem lokalen Test
  ableiten. Neue Paketmanifeste binden Build und Werkzeugliste an die Startprüfung.
  23 Swift-Tests sowie Legacy-/Paket-/Verwaltungs-/MCP-/HTTP-Prüfungen bestanden.
  [Umsetzung und Prüfkommandos](build-diagnosis-r4.md),
  [Prüfnachweis](quality/build-diagnosis-r4-2026-11-06.json).
- [x] **R3b · SQLite-Anbindung für ausdrücklich neue Bestände.** Worker, lokale Verwaltung
  und MCP verwenden den gemeinsamen JSON-/SQLite-Einstieg. Einzelne OCR-Datensätze werden
  gezielt gelesen/geschrieben; Commitgeneration bindet Antworten, Handles, Cursor und Suchindex.
  Neue Bestände nur über `create-sqlite`; bestehende JSON-Bestände bleiben unverändert.
  **97 ausgeführte Swift-Testfunktionen bestanden**, ein optionaler Storage-Benchmark übersprungen.
  Echter nativer Worker-/stdio-Test mit SIGKILL während OCR, automatischem Wiederanlauf,
  paralleler Suche, Widerruf und bytegleichen unveränderten Zeilen bestanden. MCP-Vertrag
  und Werkzeug-Parität geprüft. Kein Rollout/Installer, keine Migration oder 20k-Abnahme.
  [Umsetzung, Änderungen und exakte Kommandos](storage-r3b.md),
  [Prüfnachweis](quality/storage-r3b-2026-11-06.json).
- [x] **R3c · Additive CLI-Migration, geprüftes Backup und Rückweg.** Vorschau mit
  Fingerabdruck und Kapazitätsprüfung; JSON→SQLite, geprüfter Restore und aktueller
  SQLite→JSON-Rückweg jeweils an neue Ziele. Vollständiger Vergleich von IDs, Texten,
  Analyse, Status, Originalkopien und Bookmarkbytes; unbekannte Felder werden abgewiesen.
  Bestehende Profile/Installationspfade werden nicht automatisch umgehängt. Der Dateidialog
  kann SQLite für eine ausdrückliche neue Freigabe lesen; Importziele bleiben ausdrücklich.
  **83 ausgeführte Swift-Testfunktionen bestanden**, ein optionaler Benchmark ausgelassen.
  Echter Import/CLI/MCP/Restore/Rückweg, SIGKILL vor Veröffentlichung sowie tatsächliche
  Ablehnung durch einen älteren JSON-only Writer bestanden. Quelle und Freigaben bytegleich.
  [Umsetzung, Grenzen, Änderungen und Kommandos](storage-r3c.md),
  [Prüfnachweis](quality/storage-r3c-2026-11-06.json).
- [x] **R3d-Prüflauf · Matrix ausgeführt und ausgewertet.** 1k/2k/5k/10k/20k lange
  synthetische SQLite-Dokumente, jeweils 100 Freigaben und Vollfreigabe. In allen Größen:
  SQL-/OCR-Prozessabbruch, automatischer Worker-Neustart, unveränderte Freigaben, alte
  Handles/Cursor und Widerruf nach Neustart geprüft. Indexaufbau mit Widerruf und SIGKILL
  am 20k-Bestand mit 100 Freigaben bestanden. Vollständige Pagination in allen zehn Varianten.
  Die Lastgates sind **nicht** bestanden; keine neue Swift-/Zielchat-/Installerabnahme.
  [Prüfnachweis](quality/storage-r3d-2026-11-06.json).
- [x] **R3d · Ursprüngliches NO-GO für große Vollfreigaben aufgearbeitet.** Im ersten
  Lauf überschritten bereits 5k Vollfreigaben Status-/Listen-P95 und Filterbudget.
  R3d.1 bis R3d.4 behandeln diese Befunde. Der unten dokumentierte synthetische GO gilt
  für die geprüfte Matrix. Der allgemeine SQLite-Standardrollout ist ein eigenes Gate.
  [Ursprüngliche Messmethodik und Ergebnisse](storage-r3d.md).
- [x] **R3d.1 · Kleine SQLite-Projektionen für Status und Listen.** SQLite-Writer
  speichert Projektion und Datensatz atomar. Bestehende SQLite-Bestände sind weiterhin
  lesbar und können Projektionen ausdrücklich per CLI aufbauen. Status und ungefilterte
  kompakte Listen laden nur freigegebene Projektionen. Lesen eines Handles lädt genau
  den zugehörigen Datensatz. Alle zehn Lastvarianten bestanden die R3d.1-Grenzwerte.
  20k Vollfreigaben: erster Status 318 ms, Status-P95 101 ms, Listen-P95 155 ms,
  61,4 MiB Peak-RSS. Alle 200 Seiten vollständig in 45,7 s (R3d: 33,7 s).
  Widerruf, veraltete Handles/Cursor und Wiederanlauf geprüft.
  [Umsetzung, Testbefehle und Messwerte](storage-r3d1.md).
- [x] **R3d.2 · Inkrementeller SQLite-Suchindex.** Ganze Wörter, Teilwortfilter und
  gerankte Suche nutzen dieselbe gespeicherte Kandidatengrundlage mit getrennten
  Trefferregeln. Themen laden Belege seitenweise, Fristen die ausgewählten Handles.
  Bei 20k Vollfreigaben liefert der Versicherungsfilter 5.000 Treffer in 417 ms,
  der Teilwortfilter in 181 ms und der seltene gerankte Marker in 558 ms. Die erste
  Themenseite mit Belegen dauert 7,9 s. Alle zehn Abfragevarianten bestanden.
  Die Journalprüfung der großen Matrix brach ab. Der korrigierte Indexabbruch- und
  Wiederanlauftest mit 2.000 Dokumenten bestand separat. 59 Swift-Testfunktionen und
  vier Wire-/Discovery-Prüfungen bestanden. [Bericht](storage-r3d2.md).
- [x] **R3d.3 · Gemeinsame Lastprüfung ausgeführt.** 1k/2k/5k/10k/20k lange
  synthetische Bestände mit echtem 24-Seiten-Import und anschließender OCR bei
  Vollfreigabe. Alle Größen bestanden die Basisprüfungen, den kompakten Filter
  und die seltene Rangsuche. Bei 20k während OCR lagen deren P95 bei 386 und 510 ms.
  Der Indexabbruch mit SIGKILL, Rollback, Integritätsprüfung, Neuaufbau und
  Vollfreigabe-Abfragen bei 20k ist bestanden.
  [Messbericht und Prüfbefehle](storage-r3d3.md).
- [x] **R3d.3 · Synthetische SQLite-Gesamtlastprüfung — GO nach R3d.4.**
  Die wiederholte Matrix besteht bei 1k/2k/5k/10k/20k Vollfreigaben einschließlich
  der breiten Einwort-Rangsuche während OCR. Der Indexabbruch und Wiederanlauf
  mit 20k Rangprojektionen ist erneut bestanden. Die Aussage gilt für die
  dokumentierte synthetische Last und die geprüften Abfragetypen.
- [x] **R3d.4 · Breite Einwort-Rangsuche beschleunigt.** SQLite speichert gewichtete
  Rangmerkmale transaktional. Volltexte liefern die Belege der besten Treffer.
  Bei 20k beträgt der P95 der breiten Rangsuche 879 ms im ruhenden Bestand und
  1,13 s während OCR. 60 Swift-Testfunktionen, stdio und Relay-Discovery bestanden.
  Mehrwortphrasen behalten die bisherige Bewertung. Der 20k-Testbestand belegt
  mit Rangprojektionen rund 872 MiB. [Bericht](storage-r3d4.md).
- [x] **R5 · Seitenprüfung aus dem Importbericht.** Erster betroffener Seitenhinweis,
  geprüfte Originalvorschau, gespeicherter Text und Vorher-/Nachher-Vergleich nach
  frischer OCR. 34 Swift-Tests bestanden. Nativer Import, langer Dateiname, schmaler
  Dialog, Tastaturwechsel und erneute OCR in einer isolierten Instanz geprüft.
  Die synthetische Freigabe blieb bytegleich. [Prüfbericht](setup-quality-r5.md).
- **R5 · VoiceOver-Abnahme entfällt auf Nutzerwunsch vom 7. November.** Die native
  Tastaturbedienung und Accessibility-Beschriftungen sind geprüft. VoiceOver wurde nach
  ausdrücklicher Erlaubnis vorübergehend aktiviert und anschließend wieder ausgeschaltet.
  Die separate VoiceOver-Abnahme wurde übersprungen. R5 ist im vereinbarten Umfang
  abgeschlossen. [Prüfstand](r5-r6-ocr-package.md).
- [ ] **R6 · Gesamtablauf messen · vorerst zurückgestellt auf Nutzerwunsch vom 7. November.**
  Bei Wiederaufnahme die vorhandene Zielchat-Abnahme fortsetzen. Werkzeugaufrufe inklusive
  Fehlern und Wiederholungen sowie die Zeit bis zur
  sichtbaren Tabelle erfassen und lokale Verarbeitung, Relay und Chat getrennt ausweisen.
  Der Server aus `Vauldy.zip` lieferte im lokalen Fristenpilot drei belegte Zeilen mit zwei
  Aufrufen in zusammen 73,4 ms. Auch nach dem Entsperren ist in Safari nur das bestehende
  Vauldy-Plugin verfügbar. Die isolierte Bereitschaftsdatei und das Chat-Audit fehlen.
  [Prüfstand](r5-r6-ocr-package.md).
- [x] **OCR · Defekte eingebettete PDF-Zeichenzuordnung erkennen.** Bei Zeichen aus dem
  privaten Unicode-Bereich oder unerwarteten Steuerzeichen liest Vision die sichtbare Seite.
  A/B-Test mit künstlich defekter Schriftzuordnung und 35 gezielte Swift-Tests bestanden.
  [Prüfstand](r5-r6-ocr-package.md).
- [x] **OCR · Übersehenen Text aus Type-3-Schriften erfassen.** Ausgewählte Type-3-Schriften
  lösen die sichtbare Seitenerkennung aus, auch in PDF-Formularen. Unbenutzte Fontressourcen
  behalten den eingebetteten Schnellpfad. Zwei synthetische Dokumentarten liefern 6/6 statt
  0/6 Körperfelder. 42 Swift-Tests in sechs Suites und der echte Worker-/MCP-Test einschließlich
  Cache, Frischerkennung, Quellenbelegen und Widerruf bestanden. Cachekonfiguration v7
  verwirft alte Kopfzeilen-Checkpoints. [Umsetzung und Befehle](ocr-vector-text.md),
  [Prüfnachweis](quality/ocr-vector-text-2026-11-07.json).
- [x] **OCR · Quellengebundene Zeilenkoordinaten.** Optionale lokale Metadaten binden
  UTF-16-Textbereiche und Rechtecke an Original-Prüfsumme, Seite, OCR-Konfiguration und
  Seitentext-Prüfsumme. Randbeschnitt, Bildkacheln, PDF-Regionen, Drehung und Hybridtext
  werden zurückgerechnet. Alte Datensätze bleiben lesbar. 60 Swift-Tests in neun Suites
  und der echte Worker-/MCP-Test bestanden. Die Geometrie bleibt lokal, Cache und
  Frischerkennung erhalten die Bindung. [Umsetzung und Befehle](ocr-line-layout.md),
  [Prüfnachweis](quality/ocr-line-layout-2026-11-07.json).
- [x] **OCR · Textblöcke und visueller Abdeckungsvergleich.** Benachbarte Zeilen werden
  geometrisch gruppiert. Eine zusätzliche lokale Vision-Textbereichserkennung prüft
  Zeichenrechtecke gegen die gespeicherten Zeilen. Zwei synthetische PDFs mit freien
  Vektortexten erhalten jeweils drei gezielte Prüfhinweise. Die Grafikvorlage löst
  keinen zusätzlichen Hinweis aus. 68 Swift-Tests in zehn Suites und zwei echte
  Worker-/MCP-Prüfungen bestanden. Metadaten bleiben lokal, v9 schließt alte
  Zeilen-Checkpoints aus. [Umsetzung und Befehle](ocr-block-coverage.md),
  [Prüfnachweis](quality/ocr-block-coverage-2026-11-07.json).
- [x] **OCR · Auffällige Regionen gezielt nachlesen.** Vier Bereiche pro physischer Seite,
  je zwei übereinstimmende Vision-Durchläufe, räumliche Bindung und erneute Abdeckungsprüfung.
  Bestehender Text und Zeilenrechtecke bleiben erhalten. Zwei synthetische Vorlagen liefern
  6/6 zusätzliche Felder. Der echte Worker-/MCP-Test bestätigt drei erhaltene Werte und
  den abgewiesenen widersprüchlichen Betrag. 73 Swift-Tests in elf Suites sowie beide
  Worker-/MCP-Prüfungen bestanden. Cachekonfiguration v10, Cacheabruf, Frischerkennung,
  Quellenbelege und Widerruf sind geprüft. [Umsetzung und Befehle](ocr-marked-region-recovery.md),
  [Prüfnachweis](quality/ocr-marked-region-recovery-2026-11-07.json).
- [ ] **Weitere OCR-Qualität.** Sehr helle, bisher leer klassifizierte Seiten und
  plausibel falsche Zuordnungen innerhalb bereits abgedeckter Textrechtecke gesondert
  prüfen. Mehrdeutige Kennungen und eine breitere Qualitätsmessung an unterschiedlichen
  Vorlagen bleiben eigene Prüfpunkte.

## Abgeschlossen

- [x] Beide Repository-Stände und die Quellabweichungen erfassen. Deutscher Masterprompt und Bestandsaufnahme liegen im App-Repo.
- [x] MCP-Paketierung auf gemeinsame Version, Plattformprüfung und Paketnachweis umstellen.
- [x] Vollständigen Softwarewechsel, Startprüfung und Rollback mit synthetischem Bestand prüfen.
- [x] Reale lokale stdio-Verträge für Privacy, Pagination und Widerruf absichern.
- [x] Installationsassistent in einer isolierten Instanz bis zum lokalen Starttest durchspielen.
- [x] Rekursiven Ordnerimport und gemeinsamen Dokumentzähler implementieren. Der Import von zwölf synthetischen PDFs wurde verifiziert.
- [x] Importoberfläche verbessern. Fortschritt nennt Datei, Schritt und Seitenzahl. Der Bericht trennt neue, bereits vorhandene, fehlgeschlagene und übersprungene Dateien mit Details. Importfilter, sichtbare Auswahl und Gesamtauswahl unterscheiden. Dateiimport, einmaligen Ordnerimport und Überwachung klar benennen. [Ablauf](mcp-installation.md#bestehenden-bestand-und-chatfreigabe-aktualisieren)
- [x] Seitenmarkierungsvertrag in `VauldyDocumentCore` extrahieren und optionalen FTS5-Speicherpilot anbinden.
- [x] Agensi-Anweisungspaket bauen. Die Zielclient-Abnahme steht separat aus.
- [x] Entwicklungsskills an den eigenständigen MCP und den aktuellen Werkzeug-/OCR-Stand anpassen. Drei aktive Skills plus Verweis für den früheren iOS-Skillnamen installiert. Versionierbare Kopien unter `skills/development`, Kunden-Anweisungspaket separat auf 1.1.1 aktualisiert.
- [x] Lokales Installationspaket vom 05.11.2026 mit allen sechs Programmen frisch bauen und an synthetischen Beständen prüfen. Version 0.13.0, arm64, Mindestziel macOS 14.0. ZIP-Signatur, sechs Werkzeuge, Import-Worker, Einrichtungsstart und Update/Rollback lokal bestanden. Ad-hoc-Testpaket; Kundenabnahme bleibt offen.

## Architektur zuerst

- [x] Privat abgelegten, aus JSON wiederaufbaubaren SQLite-Index für ausdrücklich freigegebene Datensätze implementieren. Inkrementelle Änderungen, Profilbindung und Korruptionsrückweg absichern.
- [x] Kompakte Listenmetadaten mit gültigem JSON-Stand und Profil verbinden. Gleichheit der Antworten, Cursor und Quellen prüfen.
- [x] Cachegröße, kompakte Projektion und FTS5 getrennt an 20.000 synthetischen Dokumenten messen. Die Größen 1.000, 2.000, 5.000, 10.000 und 20.000 prüfen. Latenz einschließlich P95, Peak-RSS, Vollständigkeit und Wiederverwendung über Prozessneustarts erfassen.
- [x] Index bei gleichzeitigem Freigabewiderruf, Entfernen einer Verbindung und Prozessabbruch absichern. Stagingreste, SQLite-Journal und liegen gebliebenen getrennten Cache beim Wiederanlauf prüfen.
- [x] Kompakte Pagination im lokalen stdio-Server als Standard für `includeExcerpts=false` aktivieren. Der Dateiindex bleibt optional. JSON bleibt führend. Eine spätere Formatänderung braucht eine eigene Backup- und Restore-Abnahme.
- [x] Verträge des eigenständigen MCP für Dokument-IDs, Seitenbelege, Suchvollständigkeit, Datenschutz und Widerruf festlegen. Interne Swift-Modelle und versionierte Werkzeugantworten abgrenzen. Kompatibilität mit bestehenden Clients und lokalen Daten anhand synthetischer Testfälle prüfen.
- [x] Einen direkten Chatablauf als reproduzierbare Folge der vorhandenen MCP-Werkzeuge messen. Erwartete Treffer, Feldwerte und Fundstellen am synthetischen Versicherungsbestand festhalten.
- [x] Einen lokalen Recherche-Agenten für diesen Auftrag erproben. Listen- und Fundstellenseiten vollständig abrufen. Felder mit Seitenbelegen ausgeben und fehlende, pseudonymisierte oder widersprüchliche Angaben kennzeichnen.
- [x] Agenten und direkten Referenzablauf am selben Bestand vergleichen. Abbruch, Zeitlimit, Quelländerung und Freigabewiderruf prüfen. Den vorhandenen lokalen Modellplaner bei gesperrtem Prozessnetz ausführen.
- [x] Den Pilot als separates Werkzeug im lokalen Codex-Host bereitstellen. Werkzeugerkennung, echte Aufrufe im isolierten Testthread, Tabelle und Widerruf prüfen. Die direkte MCP-Prüfung deckt auch Abbruch und Zeitlimit ab.
- [x] Die automatische Werkzeugwahl aus Freitext mit dem lokalen Apple-Modell und dem isolierten Codex-Host prüfen. Tabelle, Seitenbelege, Widerrufsfehler und ausbleibende Dokumentaufrufe bei engeren oder sachfremden Fragen belegen.
- [x] Themenübersicht als lesendes MCP-Werkzeug bereitstellen. „Zeige alle Versicherungen“ mit synthetischem Bestand in einem Aufruf messen. Policenüberschriften, Erwähnungen und Beleglücken trennen. Datenschutz, Folgeseiten, Quellenänderung und Widerruf prüfen.
- [ ] Themenübersicht im regulären ChatGPT-Gespräch mit einem synthetischen Profil abnehmen. Vorprüfung am 04.11.2026: Die ChatGPT-Pluginseite verlangte eine Anmeldung. Ein separater privater MCP-Testanschluss war in dieser Sitzung nicht verfügbar. Die lokale Vorprüfung mit 150 synthetischen Dokumenten lieferte 19 Kandidaten in einem `tools/call` (448,2 ms). Aufrufzahl und Zeit bis zur sichtbaren Tabelle im regulären Chat bleiben offen. Vor einer Relay-Aktualisierung die Unterstützung auf den Test-Macs prüfen.
- [ ] Die Werkzeugwahl und Darstellung in einem regulären ChatGPT-Webgespräch mit synthetischem Profil abnehmen. Vorprüfung am 04.11.2026. Die erreichbare Weboberfläche zeigte die Anmeldung. Der separate Recherche-Adapter war lokal funktionsfähig. Für den Chat-Aufruf fehlt ein privater Testanschluss, der diesen Adapter im Test-Workspace anbietet. [Abnahmestand und Kriterien](local-first-release.md#abnahme-im-regulären-chatgpt-gespräch)
- [x] Gezielte Feldauslese als sechstes lesendes Werkzeug implementieren. Bis zu zehn ausgewählte Dokumente und acht feste Felder bündeln. Wörtliche, ausdrücklich beschriftete Werte mit physischen Seiten ausgeben. Fehlende, maskierte, widersprüchliche Angaben und unterschiedliche Kostenrollen unterscheiden. Lokale stdio-, HTTP-/OAuth- und Relay-Prüfungen bestanden. [Vertrag und Grenzen](mcp-mvp.md#vertrag-der-feldauslese-v1)
- [x] Fassungsvergleich lokal umsetzen und prüfen. Zwei ausdrücklich ausgewählte Fassungen bei passender belegter Zuordnung vergleichen. Unterschiedliche und nur einseitig belegte Feldtexte mit Seitenbelegen ausgeben. Unklare Paare offenlassen. Originale und gespeicherte Analysen bleiben unverändert. [Werkzeugvertrag](mcp-mvp.md#vertrag-des-fassungsvergleichs-v1)
- [x] Fristenübersicht für bis zu fünf ausgewählte Dokumente pro Aufruf implementieren und synthetisch prüfen. Feste Termine, wörtliche Fristregeln und rechnerische Stichtage mit Seitenbelegen unterscheiden. Fehlende oder widersprüchliche Angaben offenlassen. [Werkzeugvertrag](mcp-mvp.md#vertrag-der-fristenübersicht-v1)
- [ ] Fristenübersicht im regulären ChatGPT-Gespräch mit dem separaten synthetischen Anschluss abnehmen. Werkzeugaufrufe, Fehler und Wiederholungen zählen. Zeit bis zur ersten sichtbaren Tabellenzeile und vollständige Tabelle prüfen. [Vorprüfung vom 06.11.2026](#iteration-11--zielchat-abnahme-der-fristenübersicht-vom-06112026)
- [ ] Den langen Vertragsabruf auf weniger Werkzeugrunden reduzieren. Diagnose vom 05.11.2026 am letzten erhaltenen Aufrufblock vom 04.11.2026, etwa 21.25–21.29 Uhr: 21 Anfragen in 234 Sekunden, davon sieben Leseanfragen mit `invalidArguments`. Erfolgs- und Fehlerantworten benötigten zusammen 24,8 Sekunden lokale Verarbeitung, einschließlich 20,8 Sekunden für die erste Suchantwort. Der Bezug zu einem konkreten Vertrag wurde anhand dieser inhaltsfreien Metadaten nicht festgestellt. Den tatsächlichen Chatablauf mit gebündelter Feldauslese und korrekten Werkzeugargumenten erneut messen.
- [x] OCR-Optimierung am synthetischen Bestand erneut prüfen (04.11.2026). Alle 22 gezielten Tests inklusive acht Raster-PDF-Fällen bestanden mit Zugriff auf native macOS-Texterkennung. Der Worker-/MCP-Test bestätigte unter anderem einen frischen OCR-Durchlauf und die Seitencache-Wiederholung. Sequenzieller Vergleich: 438 ms für die gemischte PDF nach dem System-Warmlauf, 381 ms für eine neue PNG und 208 ms für die PDF-Wiederholung aus dem Cache. Der erste Referenzimport dauerte 58,026 s, der erneute Referenzimport im neuen Prozess nach System-Warmlauf 332 ms. Aus der Differenz lässt sich der Effekt der OCR-Optimierung nicht isolieren. [Prüfbefehle](mcp-mvp.md#bauen-paket-und-prüfung)
- [x] Gezielten lokalen OCR-Zweitlauf umsetzen und gegen denselben Vision-Erstlauf messen. Sieben synthetische Scans, je 23 von 28 exakten Sollfeldern, zwei zusätzliche Prüfmarkierungen. Der saubere Kontrollscan löste keinen Zweitlauf aus. [Vergleich](mcp-mvp.md#vergleich-des-ocr-zweitlaufs)
- [ ] Erkennungsgewinn für blasse Raster-PDFs und schwer lesbare Kennungen an einem größeren synthetischen Korpus belegen. Exakte Feldwerte, Fehlalarme und Wiedererkennung vollständig verfehlter Zeilen separat messen.
- [ ] Lokalen Import und OCR-Worker unter kontrollierter Last messen. Vor einer Kundenfreigabe Referenz-Mac, Dokumentmix, P95, Durchsatz, Speichergrenzen und Suchqualität festlegen.
- [ ] Lokale Worker-Parallelität begrenzen, Abbruch und Wiederaufnahme nach Absturz belegen und einen Diagnosebericht mit technischen Zählern prüfen.
- [ ] Festlegen, wie ein bewusst gestarteter lokaler Import und sein Gesamtfortschritt im Chat sichtbar werden. Technische Einrichtung und Freigaben separat betrachten.

## Nach der Architektur

- [ ] Zwei kompatible Developer-ID-Pakete bauen, notarisieren und die Tickets im finalen ZIP prüfen.
- [ ] Auf einem frischen Offline-Test-Mac Erststart, Update und Rollback mit synthetischen Daten und stabilen Clientpfaden belegen.
- [ ] Agensi-Skill im Zielclient mit dem bestehenden lokalen MCP prüfen. Inventar, Quellenlesen und Widerruf abnehmen.
- [ ] Freigabeentscheidung für Kundenauslieferung und 20.000 reale Dokumente dokumentieren.
- [ ] Optionale Remote- und Lizenzfunktionen bei Bedarf in einem separaten Architekturvorschlag entscheiden. Lokalen stdio-Betrieb offline weiterhin prüfen.

## Iterationen

| Iteration | Stand | Nachweis und nächster Schritt |
| --- | --- | --- |
| 0 · Lokale Produktschnittstelle | Abgeschlossen | Release-Gates, Update/Rollback, Assistent und rekursiver Import. Interne und Kundenabnahme werden getrennt geführt. |
| 1 · Architekturpilot | Abgeschlossen | Seitenvertrag und zuschaltbarer FTS5-Speicherindex. Synthetisches Inventar mit 20.000 Dokumenten vollständig. |
| 2 · Persistenz und Projektion | Abgeschlossen | 21 gezielte Swift-Tests bestanden. Geprüft sind unter anderem Neustart, inkrementelle Änderungen, Korruptionsreparatur, Cursor und Widerruf. |
| 3 · Variantenmessung | Abgeschlossen | Fünf Varianten bei fünf Bestandsgrößen. Bei 20.000 Dokumenten lieferte der Dateimodus alle 200 Seiten in 30,62 s und verwendete den Index nach Neustart bytegleich wieder. [Messwerte](local-first-release.md#variantenmessung) |
| 4 · Widerruf, Wiederanlauf und Standardbetrieb | Abgeschlossen | Der gestoppte Indexschreiber liefert nach Widerruf keine Treffer. Nach zwei realen `SIGKILL`-Abbrüchen sind Bestand und Berechtigungen intakt. Kompakte Pagination ist lokaler Standard. Im 20.000er-Vergleich sank der Median der ersten zehn Folgeseiten von 703 auf 126 ms. [Prüfbefehle](local-first-release.md#prüfbefehle) |
| 5 · MCP-Verträge für den Chatbetrieb | Abgeschlossen | Werkzeugvertrag v1, Seitenbelege, veraltete Handles und Freigabeprüfung vor der Ausgabe abgesichert. 54 gezielte Swift-Tests, separater nativer OCR-Test und MCP-Protokollprüfungen bestanden. [Werkzeugvertrag und Referenzauftrag](mcp-mvp.md#vauldy-werkzeugvertrag-v1) |
| 6 · Recherche-Agent | Lokale Prüfungen bestanden | Der reguläre ChatGPT-Test steht aus. Die Vorprüfung ergab zwei Voraussetzungen, einen angemeldeten Test-Workspace und einen privaten Anschluss für den separaten Recherche-Adapter. [Abnahmestand](local-first-release.md#abnahme-im-regulären-chatgpt-gespräch) |
| 7 · Themenübersicht | Lokal geprüft, Zielchat offen | Ein MCP-Aufruf über 150 synthetische Dokumente mit 149 Freigaben und 19 Kandidaten. Kalt 404,9 ms Median und 450,0 ms P95 (20 Läufe). Warm 373,2 ms Median und 425,2 ms P95 (30 Läufe). Für den Zielchat fehlen die Anmeldung im Test-Workspace und ein separater Testanschluss. [Vertrag und Messbefehl](mcp-mvp.md#vertrag-der-themenübersicht-v1) |
| 8 · Gezielte Feldauslese | Lokal geprüft, Zielchat offen | Ein Inhaltsaufruf statt sechs Leseaufrufen am selben 18-seitigen synthetischen Vertrag. Vier beschriftete Felder mit Seitenbelegen. 43 gezielte Swift-Tests einschließlich nativer OCR und zehn Relay-Tests bestanden. stdio, HTTP/OAuth, Discovery-Parität und unveränderter v1-Basisvertrag geprüft. Die tatsächliche ChatGPT-Laufzeit bleibt offen. [Vertrag, Messwerte und Prüfbefehle](mcp-mvp.md#vertrag-der-feldauslese-v1) |
| 9 · Fassungsvergleich | Lokal geprüft, Zielchat offen | Siebtes Werkzeug. Ein Vergleichsaufruf für zwei ausgewählte 18-seitige synthetische Fassungen. Änderungen der Feldtexte mit Seitenbelegen, unklare Paare ohne Vergleichszeilen. 44 Swift-Tests, stdio, HTTP/OAuth, Relay-Parität und zehn Relay-Tests bestanden. |
| 10 · Fristenübersicht | Lokal geprüft, Zielchat offen | Achtes Werkzeug. Fünf ausgewählte Dokumente in einem Offline-Aufruf (104,7 ms). 22 synthetische Datensätze, 45 Swift-Tests, HTTP/OAuth, Relay-Parität und 10 Relay-Worker-Tests bestanden. [Prüfnachweis](quality/deadline-overview-2026-11-06.json) |
| 11 · Zielchat-Abnahme der Fristenübersicht | Plugin-Einrichtung blockiert | ChatGPT meldete nach Freigabe und einem Wiederholungsversuch ein Anfragelimit. Am isolierten Profil kam keine Anfrage an. Aufrufzahl und Tabellenzeit im Chat sind offen. |
| R1 · Suchtext-Normalisierung | Umgesetzt und lokal geprüft | Sieben Schreibvarianten in drei Indexmodi, wörtliche Fundstellen auf Seite 2, alte Indexversion, Quelländerung und Widerruf geprüft. 52 Swift-Tests in sechs Suites bestanden; Basis-Wirevertrag, Themenübersicht, Feldauslese und Relay-Discovery bestanden. |
| R2 · Raster-PDF-Qualität | Umgesetzt und lokal geprüft | Problemfall 4/4 statt 0/4; neun Scans 35/36 statt 27/36 Felder. 28 Swift-Tests inklusive acht strikter Raster-Originalfälle bestanden. Worker speichert 12/12 Felder aus drei schwierigen PDFs; geschützte MCP-Ausgabe, Cache/Frischerkennung und Widerruf geprüft. |
| R3d · SQLite-Lastprüfung | Gemessen; Lastfreigabe NO-GO | Fünf Größen bis 20k, je 100 Freigaben und Vollfreigabe. 100er-Auswahlen bestehen die lokalen Gates. 20k Vollfreigabe: Status kalt 9,21 s, Liste P95 11,82 s bei nur 17/25 Aufrufen, 1.197 MiB Server-RSS, Filter > 30 s. Pagination, Widerruf und Wiederanlauf bestanden. Als Nächstes R3d.1. |
| OCR · Gezielter Zweitlauf | Lokal geprüft | 33 gezielte Swift-Tests bestanden. Der A/B-Test zeigte zwei zusätzliche Prüfmarkierungen und dieselbe Zahl exakt erkannter Felder. |
| Import · Bedienung | Nativ geprüft | 22 Swift-Tests bestanden. Der gemischte Ordnerimport meldete je eine neue, vorhandene, fehlgeschlagene und übersprungene Datei. Im Assistenten wurden gefilterte Auswahl, Gesamtauswahl und der Abbruch eines laufenden Imports geprüft. |
| Skills · Aktueller MCP-Stand | Aktualisiert und geprüft | Architektur, Import/OCR und Suche/Evidenz auf MCP-only umgestellt. Vier installierte Skillstrukturen, zehn Referenzen und elf bytegleiche Repository-Kopien geprüft. Zwei reale synthetische MCP-Wireprüfungen bestanden. Keine neue Swift-/Installerabnahme aus der Skillpflege abgeleitet. |
| Paket · Aktueller MCP-Branch | Frisch gebaut, lokal geprüft | Sechs Programme aus einer bytegeprüften Kopie von 91 Paket-/Quelldateien gebaut. 50 Swift-Tests in acht Suites sowie zwölf Paketprüfungen bestanden. Nach Anleitungsergänzung Signatur, Verwaltung, Update/Rollback und Einrichtungsstart am finalen ZIP erneut bestanden. Notarisierung, frischer Offline-Mac und Zielchat bleiben offen. |

### Iteration R5 · Qualitätsprüfung in der MCP-Einrichtung

Fortschritt **umgesetzt und nativ geprüft**. Der Importbericht öffnet die betroffene
Originalseite. Tastatur, langer Name, schmaler Dialog und Vergleich nach erneutem
Lesen sind am synthetischen Bestand nachgewiesen. Die separate VoiceOver-Abnahme
entfällt auf Nutzerwunsch vom 7. November. R5 ist damit im vereinbarten Umfang
abgeschlossen. [Ablauf und Prüfungen](setup-quality-r5.md).

### Iteration R3d.4 · Rangsuche

Fortschritt **Rangprojektionen umgesetzt und synthetische Gesamtlastprüfung bestanden**.
Das frühere Timeout der breiten Suche nach „Versicherung“ ist in der wiederholten
Matrix beseitigt. Rangfolge, Quellenbelege, Freigaben und der Wiederanlauf nach
Indexabbruch sind geprüft. Als Nächstes folgt **R5**, die Qualitätsprüfung in der
MCP-Einrichtung. [Messbericht](storage-r3d4.md).

### Iteration R3d.3 · Gemeinsame Lastprüfung

Fortschritt **Prüflauf abgeschlossen, Lastfreigabe NO-GO**. Der echte Import erweiterte
keine Freigabe. Nach ausdrücklicher Vollfreigabe liefen die kompakten Filter und seltenen
Rangabfragen während nativer OCR in allen Größenstufen innerhalb der Grenzen. Bei 20k
wurden alle Einträge vollständig paginiert. Der Indexabbruch und Wiederanlauf bei
20k sind bestanden. Als Nächstes folgt **R3d.4** für häufige Begriffe in der Rangsuche.
[Messbericht](storage-r3d3.md).

### Iteration R3d.2 · Inkrementeller SQLite-Suchindex

Fortschritt: **Index angebunden, Abfragegrenzen bis 20.000 synthetische Vollfreigaben
bestanden.** Treffer, Originalseiten, Pagination und Freigaben wurden geprüft. Der
Wiederanlauf des abgebrochenen Indexaufbaus ist separat bei 2.000 Dokumenten bestätigt.
Als Nächstes folgt **R3d.3**, die gemeinsame Lastabnahme mit parallelem Import und
wiederholten Suchen. [R3d.2-Bericht](storage-r3d2.md).

### Iteration R3d.1 · SQLite-Projektionen

Fortschritt: **Status und ungefilterte kompakte Listen sind bis 20.000 synthetische
Vollfreigaben innerhalb der gesetzten Grenzen gemessen.** Vollständige Pagination und
Lesen per Handle sind geprüft. Der Gesamtabruf aller Seiten war langsamer als in R3d.
Als Nächstes folgt **R3d.2** für Textfilter, gerankte Suche und Übersichten.
[R3d.1-Bericht](storage-r3d1.md).

### Iteration R3d · Lastprüfung vom 06.11.2026

Fortschritt: **Der Prüflauf ist umgesetzt und vollständig über alle fünf Bestandsgrößen
ausgeführt. Die Lastfreigabe bleibt NO-GO. Als Nächstes folgt R3d.1: kleine SQLite-Projektionen
für Status und kompakte Listen.** Bei 20k Dokumenten und 100 Freigaben beträgt die Listen-P95
91,4 ms; bei 20k Vollfreigabe 11,82 s aus einem nach Zeitlimit unvollständigen Messblock.
Die SQLite-Datei belegt rund 720 MiB, der Server bis zum Abbruch rund 1,17 GiB RAM.
SQL-Rollback, OCR-Worker-Neustart, vollständige Pagination, Widerruf und unveränderte Quelle
nach den Leseprüfungen bestanden. Der zusätzliche Indexabbruch-/Widerrufstest verwendet
ausdrücklich 100 Freigaben aus dem 20k-Bestand. Keine Kundenmigration oder Standardumstellung.
Details und exakte Befehle: [R3d-Bericht](storage-r3d.md).

### Iteration R3c · Migration und Rückweg vom 06.11.2026

Fortschritt: **R1 bis R4 sowie R3b und das additive CLI-Inkrement R3c sind umgesetzt.
Als Nächstes folgt R3d: Lastabnahme des angebundenen SQLite-Pfads.** Die Migration erzeugt
geprüfte neue Ziele; vorhandene Kundenbestände, Freigaben und Installationspfade wurden nicht
umgestellt. Ein komfortabler Umschaltassistent bleibt zusätzliche UI-Arbeit, keine durch
R3c behauptete Kundenumstellung. SQLite wird vor R3d nicht zum allgemeinen Standard.
Details: [R3c-Bericht](storage-r3c.md), [vorherige SQLite-Anbindung](storage-r3b.md).

### Iteration R2 · Raster-PDF-Qualität vom 06.11.2026

Ursache: Die bisherige PDF-Zeichentransformation zentrierte den kleinen Scan bei 1× im größeren
Bitmap. Eine bloße Erhöhung der Bitmapauflösung vergrößerte die Schrift nicht. Die neue
Geometrieprüfung nutzt die vorhandenen Vision-Zeilenboxen: Mindestens zwei und mindestens die
Hälfte der Zeilen müssen kleiner als 16 Pixel sein. Nur für eine bekannte einzelne vollseitige
Rastergrafik wird dann einmal explizit in Pixelkoordinaten neu gerendert, begrenzt durch native
Pixeldichte und 3072 Pixel lange Kante. Die Entscheidung verwendet keine Textwerte oder Sollangaben.
Der bestehende konservative Zeilen-Zweitlauf und seine Konfliktregeln bleiben bestehen.

Ein unbedingter neuer Renderpfad verursachte Regressionen im bestehenden Korpus und wurde
verworfen. Die endgültige gezielte Variante lässt alle acht vorhandenen strikten Rasterfälle
auf ihrem bisherigen Pfad bestehen. Reine Kontraständerungen und größere Bitmaps ohne korrekte
Transformation zeigten ebenfalls keinen zuverlässigen Gewinn und wurden nicht übernommen.

Neu gemessene Ergebnisse gegen den bisherigen Standard **einschließlich Zeilen-Zweitlauf**:

| Maß | Vorher | Nachher |
|---|---:|---:|
| Vier Sollfelder des schwierigen Raster-PDFs | 0/4 | 4/4 |
| Exakte Sollfelder in neun synthetischen Scans | 27/36 | 35/36 |
| Zeichenfehler im normalisierten Korpus (984 Zeichen) | 21 | 6 |
| Wortfehler im normalisierten Korpus (92 Wörter) | 10 | 3 |
| Problemfall: Median gesamte Seitenerkennung, drei warme A/B-Läufe | 293 ms | 292 ms |

Die nahezu gleiche Medianzeit ist keine belastbare Beschleunigungszusage. Das Neurendern
verarbeitet im Problemfall zusätzlich 554.400 Pixel (etwa 2,12 MiB pro RGBA-Bitmap); die Summe
der gerenderten Pixel steigt von 1.247.400 auf 1.801.800. Die drei `swift test`-Messaufrufe
meldeten 170.065.920 / 170.393.600 / 171.212.800 Bytes maximale Residentgröße. Das sind Werte
des Testaufrufs, keine isolierte Vorher-/Nachher-Speicherdifferenz je OCR-Dokument.

Die bekannte mehrdeutige Kennung bleibt bei 3/4 korrekten Feldern und erhält Review. Der sehr
blasse Rasterkontrollfall hat vier korrekte Felder, aber weitere Transkriptfehler und bleibt
ebenfalls prüfbedürftig. Somit wird weder vollständige OCR-Qualität noch eine allgemeine
Erkennungsquote für echte Archive behauptet. Die sauberen Kontrollfälle bekommen keinen neuen
Raster-Zweitlauf. Kennungen und Beträge werden nicht aus erwarteten Testwerten ersetzt.

**Prüfungen:** 28 Swift-Tests in vier Suites in 15,990 s bestanden, einschließlich der acht
strikten Raster-Originale, Crop-/Rotationsmarken bei 0/90/180/270°, Pixelgrenze, Cacheversion,
nativer PDF-/PNG-Erkennung, Speicherung, Wiederanlauf und Abbruch. Drei weitere sequenzielle
A/B-Testläufe bestanden. Der neu gebaute Release-Worker speicherte 12/12 Sollfelder aus drei
schwierigen PDFs. Explizite Freigabe, unveränderte Originale, Privacy, physische Seite 1,
Cachetreffer, cachefreier Retry und Widerruf bestanden über reale CLI-/MCP-Aufrufe.
Bestehender Import-/Worker-Wiretest, R1-Suchnormalisierung in drei Modi und Basis-MCP-Wiretest
bestanden ebenfalls. Die vollständige Installerregression und ein regulärer ChatGPT-Test
wurden in dieser Iteration nicht ausgeführt.

Cachekonfiguration v5 schließt alte OCR-Checkpoints aus. Abgeschlossene produktive Importe
werden nicht automatisch geändert. Für vorhandene Dokumente ist weiterhin „Text erneut lesen“
erforderlich. `pdfScaleRetries` ist ein neues optionales lokales Metrikfeld; alte Metriken bleiben
lesbar. Die neue Prüfung ist im Regressionsskript eingetragen; native OCR-Tests laufen dort
nun ausdrücklich sequenziell.

Dateien dieser Iteration:

- `Sources/VauldyCore/NativeLocalDocumentOCR.swift`, `PDFContentInspection.swift`, `LocalOCRMetrics.swift`, `LocalOCRPageCache.swift`.
- `Tests/VauldyMCPRuntimeTests/OCRTargetedRetryTests.swift`, `BaseAnalysisMCPTests.swift`.
- `scripts/mcp/raster_ocr_quality_smoke_test.py` (neu), `regression_test.py`.
- `docs/base-analysis.md`, diese To-do-Liste, `docs/quality/ocr-raster-r2-2026-11-06.json` (neu).

Exakte Build-/Testkommandos, Binärhashes, Fallwerte, Messwiederholungen und die verworfenen
Versuche stehen im [maschinenlesbaren Nachweis](quality/ocr-raster-r2-2026-11-06.json).
Kernkommandos des tatsächlich verwendeten isolierten Builds:

```sh
VAULDY_OCR_AB_FIXTURES=/private/tmp/vauldy-r2-wire-fixtures swift test --package-path /private/tmp/vauldy-deadlines.kTXJpJXZ/source --disable-sandbox --cache-path /private/tmp/vauldy-deadlines.kTXJpJXZ/cache --disable-automatic-resolution --scratch-path /private/tmp/vauldy-deadlines.kTXJpJXZ/source/.build --jobs 4 -debug-info-format none --no-parallel --filter 'OCRTargetedRetryTests|OCRWhiteMarginsTests|BaseAnalysisMCPTests|LocalImportTests'
python3 scripts/mcp/raster_ocr_quality_smoke_test.py /private/tmp/vauldy-deadlines.kTXJpJXZ/source/.build/release/vauldy-local /private/tmp/vauldy-deadlines.kTXJpJXZ/source/.build/release/vauldy-mcp /private/tmp/vauldy-r2-wire-fixtures
python3 scripts/mcp/import_smoke_test.py /private/tmp/vauldy-deadlines.kTXJpJXZ/source/.build/release/vauldy-local /private/tmp/vauldy-deadlines.kTXJpJXZ/source/.build/release/vauldy-mcp
```

Kein neues Installationspaket, keine Produktivinstallation, keine Freigabeerweiterung und kein
Relay-Rollout. Bestehende anderweitige Änderungen im MCP-Branch wurden erhalten.

### Iteration R1 · Suchtext-Normalisierung vom 06.11.2026

Fortschritt: **R1 abgeschlossen; R2 OCR-Qualität ist der nächste Umsetzungsschritt.**
Die neue Suchprojektion ergänzt Schreibvarianten für einzelne Zeilenumbrüche nach Bindestrich,
Soft Hyphen, Zero Width Space, Word Joiner und internes U+FEFF. Sie bewahrt die ursprünglichen
Teilwort-Tokens und schließt Zahlen, erkannte Kennungsbeschriftungen, Großbuchstaben-Codes,
normale Bindestriche sowie Absatz-/Seitengrenzen von der Zusammenziehung aus. Die Regel ist
konservativ für deutsche/englische Wortfragmente; sie ist keine allgemeine OCR-Korrektur.

Listenfilter, Rangsuche und FTS nutzen dieselbe Projektion. Fundstellen und Themenübersicht
bilden Treffer nach vollständiger Privacy-Verarbeitung auf wörtliche Quellbereiche zurück ab.
Der optionale SQLite-Index erhält `user_version=3`; ein alter abgeleiteter Index wird bei Verwendung
neu aufgebaut. Originale, gespeicherter OCR-Text, JSON-Format und Freigaben werden nicht migriert.

Neu ausgeführt: Release-Build und **52 Swift-Tests in sechs Suites, 5,181 s**, darunter fünf
neue Normalisierungstests. Der neue Wiretest findet **7/7 Varianten** in Standard-, Speicher-FTS-
und Datei-FTS-Betrieb. Fünf negative Kontrollfälle und ein nicht freigegebenes Dokument bleiben
korrekt behandelt. Literale Belege auf Seite 2, vollständige Pagination, unveränderte Bestands-
und Profilbytes vor den ausdrücklich simulierten Änderungen, Indexversion/Neustart,
Quelländerung und Widerruf sind geprüft. Der gesamte paginierte Listenabruf benötigte lokal
72,1 / 72,2 / 96,1 ms in den drei Modi; dies ist keine Einzelaufruf- oder ChatGPT-Zeitmessung.

Zusätzlich bestanden: bestehender Basis-Wiretest, Themenübersicht (150 synthetische Dokumente),
Feldauslese (sieben Dokumente, 17 Prüfgruppen) und unveränderte Relay-Discovery. Kein Relay-Rollout.
Frühe Test-Fixtures hatten fehlende Pflichtparameter, einen für SQLite-NOFOLLOW ungeeigneten
temporären Pfad und änderten zunächst nicht die ausgewählte Testquelle. Diese Testaufbaufehler
wurden behoben; nur die abschließenden erfolgreichen Läufe zählen zum Ergebnis.

Die Quellen einschließlich Package-Dateien und Tests wurden mit der isolierten Buildkopie
byteweise abgeglichen. Exakte Kommandos, Ergebnisse und Binärhash stehen im
[maschinenlesbaren Nachweis](quality/search-normalization-2026-11-06.json).

```sh
swift build -c release --package-path /private/tmp/vauldy-deadlines.kTXJpJXZ/source --disable-sandbox --cache-path /private/tmp/vauldy-deadlines.kTXJpJXZ/cache --disable-automatic-resolution --scratch-path /private/tmp/vauldy-deadlines.kTXJpJXZ/source/.build --jobs 4 -debug-info-format none --product vauldy-mcp
swift test --package-path /private/tmp/vauldy-deadlines.kTXJpJXZ/source --disable-sandbox --cache-path /private/tmp/vauldy-deadlines.kTXJpJXZ/cache --disable-automatic-resolution --scratch-path /private/tmp/vauldy-deadlines.kTXJpJXZ/source/.build --jobs 4 -debug-info-format none --no-parallel --filter 'SearchTextNormalizationTests|MCPPassageTests|MCPScalabilityTests|MCPPrivacyBoundaryTests|MCPRetrievalCompletenessTests|VaultRuntimeTests'
python3 scripts/mcp/search_normalization_smoke_test.py /private/tmp/vauldy-deadlines.kTXJpJXZ/source/.build/release/vauldy-mcp
python3 scripts/mcp/smoke_test.py /private/tmp/vauldy-deadlines.kTXJpJXZ/source/.build/release/vauldy-mcp
python3 scripts/mcp/topic_overview_smoke_test.py /private/tmp/vauldy-deadlines.kTXJpJXZ/source/.build/release/vauldy-mcp
python3 scripts/mcp/field_extraction_smoke_test.py /private/tmp/vauldy-deadlines.kTXJpJXZ/source/.build/release/vauldy-mcp
python3 scripts/mcp/export_relay_tools.py /private/tmp/vauldy-deadlines.kTXJpJXZ/source/.build/release/vauldy-mcp --check
git --no-optional-locks -c core.fsmonitor=false diff --check
```

Dateien dieser Iteration:

- Core: `VaultSearchText.swift` (neu), `VaultDocumentFilter.swift`, `VaultRuntime.swift`, `SQLiteVaultTokenIndex.swift`.
- Runtime: `MCPSourceExcerpt.swift`, `ReadOnlyMCPRuntime.swift` (Themenfundstellen).
- Tests: `SearchTextNormalizationTests.swift` (neu), `search_normalization_smoke_test.py` (neu), Integration in `regression_test.py`.
- Dokumentation: `docs/mcp-mvp.md`, diese To-do-Liste und `docs/quality/search-normalization-2026-11-06.json` (neu).

Die vorhandenen anderweitigen Branchänderungen wurden erhalten. Kein neues Installationspaket,
keine Produktivinstallation und keine neue reguläre ChatGPT-Abnahme in dieser Iteration.

### Iteration 11 · Zielchat-Abnahme der Fristenübersicht vom 06.11.2026

In Safari ist der reguläre Chat angemeldet. Der in Safari angelegte private Tunnel
`Vauldy Fristenpilot` ist sichtbar und dem erwarteten ChatGPT-Workspace zugeordnet.
Der Tunnelstart wurde gemeldet. ChatGPT bot den Testtunnel namentlich an.
Nach bestätigtem Sicherheitshinweis meldete ChatGPT bei beiden Speicherversuchen,
dass das Anfragelimit für die Einrichtung erreicht sei und der Tunnel-Client
geprüft werden solle. Das Plugin blieb im Einrichtungsdialog. Lokal waren kein
laufender Tunnel-Client, kein aktives Test-Tunnelprofil und kein Eintrag im Audit
des isolierten Chat-Profils nachweisbar. Die Ursache der ChatGPT-Meldung ist damit
nicht eindeutig. MCP-Aufrufzahl und Zeit bis zur sichtbaren Tabelle bleiben offen.

Der isolierte Testbestand enthält vier synthetische Dokumente, davon drei freigegeben.
Der lokale Offline-Probelauf entdeckte acht Werkzeuge. `list_documents` fand die drei
freigegebenen Dokumente in 79,7 ms. Ein anschließender Aufruf von `get_deadline_overview` lieferte die
drei Fristenzeilen in 48,6 ms. Das Probe-Audit bestätigte zwei gestartete Aufrufe und zwei
vorbereitete Antworten ohne Werkzeugfehler. Der separate Chat-Profilordner blieb ohne Audit.
[Lokaler Probenachweis](../dist/mcp/hosted-deadlines-2026-11-06.PWvBW4pY/local-rehearsal.json)

Beim Start den Runtime-Schlüssel verdeckt im Terminal eingeben und den Tunnel-Client
während der Chat-Prüfung verbunden halten. Der [vorbereitete Tunnelstarter](../dist/mcp/hosted-deadlines-2026-11-06.PWvBW4pY/start-private-tunnel.command)
erwartet die ID dieses Testtunnels. Er bindet den startenden MCP an die per Prüfsumme
verifizierte Binärdatei und das synthetische Profil. Der Tunnel-Client und die lokale
Profilgenerierung wurden geprüft. Der Starter schreibt bei laufendem Client
eine lokale Statusdatei für die Bereitschaftsprüfung. Den Plugin-Dialog erneut
speichern, sobald der laufende Testtunnel lokal erreichbar ist.
[OpenAI Docs zum privaten Secure MCP Tunnel](https://developers.openai.com/api/docs/guides/secure-mcp-tunnels)

Im frischen regulären Chat ausschließlich den synthetischen Anschluss auswählen und fragen:
„Zeige mir die Fristen der Dokumente mit dem Stichwort Fristenpilot als Tabelle. Trenne feste Termine, rechnerische Stichtage und offene Fälle und nenne die Seitenbelege.“
Erwartet werden das Fixdatum 10.03.2027 und die Zahlungsfrist 21.02.2027,
der rechnerische Stichtag 15.03.2027 sowie ein offener Fall wegen zweier
Vertragsenddaten. Jeder belegte Wert verweist auf Seite 1. Das unfreigegebene
Testdokument darf in der Tabelle nicht erscheinen.

Zeit ab Absenden bis zur ersten sichtbaren Tabellenzeile mit Dokumentdaten erfassen.
Zeitpunkt und Inhalt der vollständigen Tabelle separat prüfen. Im Chat-Audit die
`requestStarted`-Ereignisse für dieses Zeitfenster zählen, einschließlich Wiederholungen
und Fehlern. Toolnamen aus der sichtbaren Chat-Aktivität abgleichen, da das Audit nur
Operationsgruppen speichert. Discovery separat zählen. Ziel sind eine Dokumentauswahl
und ein gebündelter Fristenaufruf.

### Iteration 10 · Fristenübersicht vom 06.11.2026

`get_deadline_overview` liefert Vertragsende, Kündigungsfrist, Kündigungsstichtag,
Zahlungsfrist und Termin mit Seitenbelegen. Ein fest genannter Kündigungsstichtag
hat Vorrang. Die Kalenderrechnung benötigt ein eindeutiges Vertragsende und eine
unterstützte, auf derselben physischen Seite belegte Kündigungsfrist. Fehlt beim
Monatsabzug der entsprechende Kalendertag oder ist die Regel bedingt, bleibt das
Ergebnis offen.

Der Offline-stdio-Test verwendete 22 synthetische Datensätze, darunter einen
unfreigegebenen. Fünf bereits ausgewählte Dokumente wurden in einem `tools/call` in
104,7 ms ausgewertet. Geprüft sind unter anderem Schaltjahr, Monats- und Jahresgrenze,
widersprüchliche Daten, Zahlungsfrist einer Rechnung, OCR-Lücken, mehrteilige Quellen,
Maskierung, Quellenänderung und Widerruf. Die Einzelmessung betrifft den lokalen
Werkzeugaufruf nach der Auswahl.

Bestanden sind der Release-Build, 45 gezielte Swift-Tests einschließlich nativer OCR
und Widerruf während der Antworterstellung, die bestehenden stdio-Verträge, HTTP/OAuth,
exakte Relay-Parität und 10 lokale Relay-Worker-Tests. Die sieben bisherigen
Discovery-Definitionen stimmen mit dem vorherigen Teststand überein.
[Prüfbefehle und Ergebnisse](quality/deadline-overview-2026-11-06.json)

Als Nächstes folgt die isolierte Zielchat-Abnahme mit einem Testbuild, der alle acht
Werkzeuge enthält. Sie soll auch den langen Vertragsabruf mit gebündelter Feldauslese
und die Zeit bis zur sichtbaren Tabelle messen.

### Iteration 9 · Fassungsvergleich vom 05.11.2026

Im MCP-Branch `codex/local-first-product-readiness` ergänzt `compare_contract_versions` die
sechs bestehenden Werkzeuge. Deren Discovery-Definitionen stimmen exakt mit dem vorherigen
Testpaket überein. Das neue Werkzeug akzeptiert zwei verschiedene freigegebene Handles und
vergleicht nur explizite Feldtexte. Nummer, Nummernart und Aussteller müssen lokal auf beiden
Seiten eindeutig zusammenpassen. Unvollständige oder mehrseitig nicht eindeutig zugeordnete
Quellen werden abgelehnt. Beide Quellen und die Freigabe werden vor Ausgabe erneut geprüft.
Die Vertragskennung bleibt lokal. Das Werkzeug schreibt weder Originale noch Analyseergebnisse.

Der finale synthetische Wiretest nutzte 14 Datensätze. Bei den zwei Fassungen mit je 18 Seiten
lag die Änderung der Monatsrate auf Seite 18 und wurde mit beiden Zitaten geliefert. Einseitige
Gesamtkosten und Schlussrate blieben getrennt. Konflikte, maskierte Werte, fehlende Seiten,
fehlgeschlagene Basisanalyse, Sammelquellen, geänderte Quelle und Widerruf wurden geprüft.
Der Einzelaufruf nach Dokumentauswahl benötigte 231,3 ms unter Prozess-Netzwerksperre.
Das ist eine lokale Einzelmessung ohne Modellausgabe, Relay und sichtbare ChatGPT-Tabelle.

Bestanden: Release-Build, 44 gezielte Swift-Tests in sechs Suites einschließlich nativer OCR,
stdio- und Regressionstests für Themenübersicht und Feldauslese, HTTP/OAuth, exakte Relay-Parität
und zehn lokale Relay-Worker-Tests. [Exakte Kommandos und Ergebnisse](quality/contract-comparison-2026-11-05.json)
sowie [lokale Testlogs](../dist/mcp/comparison-2026-11-05-0lyob_01/verification.json).

Dateiänderungen: `MCPContractComparison.swift`, `ReadOnlyMCPRuntime.swift`,
`MCPFieldExtraction.swift`, `MCPAuditLog.swift`, `ServerFactory.swift`, `OutputSchemas.swift`,
`RelayClient.swift`, Relay-Discovery und Worker-Tests; neue
`scripts/mcp/contract_comparison_smoke_test.py` und aktualisierte Wire-/Discovery-Gates;
Swift-Tests für Widerruf und Relay-Weiterleitung; Werkzeugdokumentation, To-do-Liste,
Entwicklungsreferenzen und Kunden-Skill 1.2.0 als Quelltext. Keine produktive Installation,
kein neues Installations-ZIP, kein Cloud-Rollout, keine produktiven Dokumente verwendet.

Erneute Zielchat-Vorprüfung: Der In-App-Browser zeigte die Anmeldung. Kein synthetischer
Testanschluss konnte dort ausgewählt werden. Die reguläre ChatGPT-Messung bleibt offen.
Die Fristenübersicht wurde anschließend in Iteration 10 umgesetzt und lokal geprüft.

### Paketiteration vom 05.11.2026

[Lokales Installations-ZIP](../dist/mcp/contracts-2026-11-05-373egj4t/Vauldy-MCP-macOS.zip),
[Kunden-Anweisungspaket 1.1.1](../dist/mcp/contracts-2026-11-05-373egj4t/Vauldy-Lokale-Dokumente-Skill.zip),
[Prüfsummen](../dist/mcp/contracts-2026-11-05-373egj4t/SHA256SUMS).
Der [zusammengefasste Prüfnachweis](quality/package-2026-11-05.json) gehört zu diesem Arbeitsstand.

Alle sechs Programme wurden mit dem regulären Xcode-Buildsystem in einem neuen temporären
Quell-/Buildverzeichnis gebaut. Die 91 Paket-/Quelldateien wurden vor und nach dem Build gegen
den MCP-Arbeitsbranch geprüft. Kein zweiter Git-Branch angelegt. Die Paketierung verwendete
`--skip-build` erst nach diesen sechs frischen Builds; `buildMode=reused` im Manifest bedeutet
hier die Übernahme genau dieser geprüften Binärdateien. Der Arbeitsstand enthält lokale Änderungen,
deshalb behauptet das Paket keinen sauberen Release-Commit. Produktversion 0.13.0 und
Kompatibilitätsepoche stammen aus dem aktuellen Code.

Gefundener Paketierungsfehler: Der File-Provider ergänzt an einem losen kopierten App-Bundle
`com.apple.FinderInfo`, wodurch die strikte Signaturprüfung scheitert. Der Paketierer entfernt
aus eigenen generierten Bundles gezielt FinderInfo/ResourceFork und bietet `--archive-only` für
solche Ausgabeordner. Quarantäne und andere Attribute werden erhalten. Das tatsächlich ausgegebene
ZIP wird nach erneutem lokalem Entpacken strikt geprüft. Ein neuer synthetischer Codesign-Test
belegt Fehlerreproduktion, unveränderte signierte Bytes, Attributerhalt, Idempotenz und Symlinkabwehr.
Der Test ist in der vollständigen Regression eingetragen.

Aktuelle Ergebnisse:

- 50 Swift-Tests in acht Suites bestanden, einschließlich nativer PDF-/PNG-OCR, Privacy, Freigaben,
  Feldauslese, Installation und Grenzen der Schlüsselbundinteraktion. Build und Tests zusammen 58,43 s.
- Zwölf Prüfungen am entpackten Paket bestanden: Signatur, stdio, Themenübersicht, Feldauslese,
  Verwaltung, synthetische Clientregistrierung, Update/Rollback, HTTP/OAuth, Relay-Parität,
  zehn Relay-Worker-Tests, echter Import-Worker und isolierter nativer Einrichtungsstart.
- stdio, Themen, Felder, Verwaltung, Clientregistrierung und Update/Rollback liefen unter einer
  zusätzlichen Prozess-Netzwerksperre. Das ist keine bestätigte Netztrennung des ganzen Macs.
- Der Worker-Test erhielt Originale/Freigaben und prüfte Prozesswiederverwendung, parallele
  Queue-Anfragen, Wiederanbindung, Cache und frische Erkennung. Der erste synthetische gemischte
  PDF-Import dauerte 54,30 s. Das ist ein beobachteter Kaltlauf, kein allgemeines Leistungsversprechen.
- Nach der aktualisierten Paket-Anleitung ZIP neu erzeugt. Fünf Hilfsprogramme bleiben bytegleich;
  der Setup-Code ist nach Signaturentfernung an Testkopien identisch. Die Anleitung ändert die
  Bundle-Signatur des Setup-Programms. Deshalb Signatur, Verwaltung, Update/Rollback einschließlich
  Prozessabbrüchen und Einrichtungsstart am finalen ZIP nochmals ausgeführt und bestanden.
- Kunden-Anweisungspaket enthält genau eine `SKILL.md`, keine Entwicklerreferenzen oder Quellarchive.

Exakte ausgeführte Build- und Paketkommandos stehen im lokalen
[Buildnachweis](../dist/mcp/contracts-2026-11-05-373egj4t/build-proof.json).
Testkommandos, Rückgabecodes und Laufzeiten stehen in
[Swift-Ergebnis](../dist/mcp/contracts-2026-11-05-373egj4t/swift-result.json),
[Paketprüfungen](../dist/mcp/contracts-2026-11-05-373egj4t/wire-verification.json) und
[Abschlussprüfung](../dist/mcp/contracts-2026-11-05-373egj4t/final-artifact-verification.json).
Zusätzlich ausgeführt: `python3 scripts/mcp/package_metadata_smoke_test.py`,
`python3 -m py_compile scripts/mcp/package.py scripts/mcp/package_metadata_smoke_test.py scripts/mcp/regression_test.py`
und `git --no-optional-locks -c core.fsmonitor=false diff --check`.

Dateiänderungen dieser Iteration: `scripts/mcp/package.py`, neuer
`scripts/mcp/package_metadata_smoke_test.py`, `scripts/mcp/regression_test.py`,
`docs/mcp-installation.md`, diese Liste, `docs/quality/package-2026-11-05.json` sowie
`skills/development/vauldy-mcp-development/references/verification.md` und deren installierte Kopie.
Kein produktiver Bestand, Profil, OAuth-Gerät, Schlüsselbund oder Host-Eintrag geändert.
Keine produktive Installation und kein Relay-Rollout.

Freigabe: **GO für isolierte lokale Entwicklertests**. **NO-GO für Kundenauslieferung** bis
Developer-ID-/Notarisierung und Erststart/Update/Rollback auf einem frischen Offline-Test-Mac
bestanden sind. **Agensi-Zielclient und 20.000 reale Dokumente bleiben ohne Freigabe**;
diese Pakettests ersetzen deren eigene Abnahmen nicht. Die reguläre ChatGPT-Messung ist offen.
Nächster Abnahmeschritt ist deren separater synthetischer Testanschluss. Der anschließend
unabhängig umgesetzte Fassungsvergleich ist in Iteration 9 dokumentiert.

### Skillpflege vom 05.11.2026

Der aktive Entwicklungsleitfaden ist `vauldy-mcp-development`. `vauldy-ios-clean-code` bleibt als
kurzer Verweis auf diesen Leitfaden erhalten. `vauldy-import-ocr-sync` behandelt nun den lokalen
macOS-Import, rekursive Batches mit Gesamtfortschritt, Originalzugriff und den begrenzten OCR-Zweitlauf.
`vauldy-ai-search-assistant` beschreibt die sechs lesenden Werkzeuge und ihre Evidenz-/Privacy-Grenzen.
Die aktuellen Einstiege laden keine frühere App-/VLM-/Cloud-Anbieterpipeline als Entwicklungsstandard.

Elf Dateien unter `skills/development` sind als geprüfte Kopien nach `~/.codex/skills` übernommen.
Die bisherigen verwalteten Dateien wurden vorher lokal gesichert; zusätzliche vorhandene Referenzen
blieben erhalten. UI-Metadaten und bestehende Aufrufregeln wurden berücksichtigt. Das separate
Kunden-Anweisungspaket `skills/vauldy-lokale-dokumente/SKILL.md` ist Version 1.1.1. Es enthält nur
Anweisungen für vorhandene MCP-Werkzeuge, keine Entwicklungsreferenzen oder App-Quelltexte.

Ausgeführt:

```sh
python3.11 ~/.codex/skills/.system/skill-creator/scripts/quick_validate.py ~/.codex/skills/vauldy-mcp-development
python3.11 ~/.codex/skills/.system/skill-creator/scripts/quick_validate.py ~/.codex/skills/vauldy-ai-search-assistant
python3.11 ~/.codex/skills/.system/skill-creator/scripts/quick_validate.py ~/.codex/skills/vauldy-import-ocr-sync
python3.11 ~/.codex/skills/.system/skill-creator/scripts/quick_validate.py ~/.codex/skills/vauldy-ios-clean-code
python3 scripts/mcp/field_extraction_smoke_test.py .build/arm64-apple-macosx/release/vauldy-mcp
python3 scripts/mcp/topic_overview_smoke_test.py .build/arm64-apple-macosx/release/vauldy-mcp
git --no-optional-locks -c core.fsmonitor=false diff --check
```

Alle vier Skillvalidierungen sowie beide Wireprüfungen bestanden. Zusätzlich Metadaten,
lokale Verweisziele, das einzelne Kundenpaket und die bytegleichen installierten Kopien geprüft.
Die Wireprüfungen bestätigen den beschriebenen Werkzeugvertrag am vorhandenen Release-Programm,
keine automatische Werkzeugwahl eines Chatmodells. Es wurde kein neuer Swift-Build und kein neues
Installationspaket erstellt. Frühere Testzahlen und Latenzwerte wurden nicht als neue Messungen ausgegeben.

Die erneute Zielchat-Vorprüfung am 05.11.2026 zeigte im erreichbaren In-App-Browser die
ChatGPT-Anmeldung. Ein separater privater synthetischer Testanschluss wurde dort nicht verifiziert.
Die Messung im regulären Chat bleibt offen. Das Paket mit sechs Werkzeugen ist in der
Paketiteration oben bereitgestellt und lokal geprüft. Der Fassungsvergleich ist danach im
MCP-Branch ergänzt worden. Die Fristenübersicht folgte in Iteration 10. Die isolierte Zielchat-Abnahme bleibt offen.

### Iteration 8 · Prüfnachweis vom 05.11.2026

Fortschritt: Implementierung und lokale Prüfung abgeschlossen. Die Abnahme im regulären Zielchat
bleibt offen. Keine Dokumentmigration und keine produktive Installation oder Relay-Bereitstellung
durchgeführt. JSON, Freigabeprofile und Originaldateien sind keine Schreibziele des neuen Werkzeugs.
Der bestehende Auditpfad zählt die Auslese als Lesezugriff.

Ausgeführte Prüfungen, jeweils mit ausschließlich synthetischen Beständen:

```sh
export GIT_OPTIONAL_LOCKS=0
export CLANG_MODULE_CACHE_PATH=/tmp/vauldy-topic-clang
export SWIFTPM_MODULECACHE_OVERRIDE=/tmp/vauldy-topic-swift
swift build --build-system native -c release --disable-sandbox --disable-automatic-resolution --jobs 4 -debug-info-format none --product vauldy-mcp
swift test --build-system native --disable-sandbox --disable-automatic-resolution --jobs 4 -debug-info-format none -Xswiftc -parse-as-library --no-parallel --filter 'MCPFieldExtractionTests|MCPRetrievalCompletenessTests|MCPPrivacyBoundaryTests|MCPPassageTests|RelayConnectionTests|LocalImportTests/scannedPDFAndPNGUseRealVisionWithoutApp'
python3 scripts/mcp/field_extraction_smoke_test.py .build/arm64-apple-macosx/release/vauldy-mcp --benchmark
python3 scripts/mcp/smoke_test.py .build/arm64-apple-macosx/release/vauldy-mcp
python3 scripts/mcp/topic_overview_smoke_test.py .build/arm64-apple-macosx/release/vauldy-mcp
python3 scripts/mcp/oauth_smoke_test.py .build/arm64-apple-macosx/debug/vauldy-local .build/arm64-apple-macosx/debug/vauldy-mcp-http
python3 scripts/mcp/export_relay_tools.py .build/arm64-apple-macosx/release/vauldy-mcp --check
node --test cloud/chatgpt-relay/tests/relay.mjs
git --no-optional-locks -c core.fsmonitor=false diff --check
```

Ergebnisse: 43 Swift-Tests in sechs Suites bestanden, einschließlich des nativen PDF-/PNG-OCR-Tests.
Zehn Node-Tests bestanden. stdio-, Themen-, HTTP-/OAuth- und Paritätsprüfungen bestanden. Der
Feldtest prüfte sieben synthetische Datensätze und 17 Prüfgruppen einschließlich vollständig
übertragener Konfliktbelege, Quellenänderung, Widerruf und unveränderter Bestand-/Profilbytes.
Die vier Basiswerkzeuge behalten ihren bisherigen Schemafingerabdruck. Eine vollständige
Installer-/UI-Regression wurde in dieser Iteration nicht ausgeführt.

Die lokale Buildumgebung benötigte wieder lokal verfügbare, unverändert versionierte
Abhängigkeitsdateien. Vorherige Versuche brachen durch Materialisierung ausgelagerter Dateien
während der Kompilierung ab. Das neue Xcode-Buildsystem blieb beim Öffnen seiner Builddatenbank
stehen. Der erfolgreiche Lauf nutzte deshalb das bisherige SwiftPM-Buildsystem und für die
bestehenden `@main`-Einstiege die explizite Parsingoption. Diese Umgebungsfehler werden nicht
als bestandene Tests gezählt.

Geänderte Dateien dieser Iteration, zusätzlich zu zuvor vorhandenen Branchänderungen:

- Runtime: `Sources/VauldyMCPRuntime/MCPFieldExtraction.swift` (neu), `ReadOnlyMCPRuntime.swift`, `MCPAuditLog.swift`.
- Protokoll: `Sources/VauldyMCPProtocol/ServerFactory.swift`, `OutputSchemas.swift`.
- Relay: `Sources/VauldyRelay/RelayClient.swift`, `cloud/chatgpt-relay/worker/index.js`, `cloud/chatgpt-relay/tests/relay.mjs`.
- Swift-Prüfungen: `Tests/VauldyMCPRuntimeTests/MCPFieldExtractionTests.swift` (neu), `MCPRetrievalCompletenessTests.swift`, `RelayConnectionTests.swift`.
- Wire-/Regressionsskripte: `scripts/mcp/field_extraction_smoke_test.py` (neu), `smoke_test.py`, `management_smoke_test.py`, `oauth_smoke_test.py`, `customer_release_smoke_test.py`, `regression_test.py`.
- Anleitung: `README.md`, `skills/vauldy-lokale-dokumente/SKILL.md`, `docs/mcp-mvp.md`, diese To-do-Liste und `docs/quality/field-extraction-benchmark.json` (neu).

Nächster Schritt: Den langen Vertragsabruf im isolierten regulären Chat erneut messen. Nach
gezielter Auswahl des synthetischen VW-Vertrags Vertragsart, Kosten, Laufzeit und Kündigungsfrist
abfragen. Erwartung: ein Feldaufruf für den bereits ausgewählten Vertrag, korrekte Seitenbelege
und keine unnötige vollständige Textlesung. Bei notwendiger vorheriger Suche diese zusätzlich
zählen. Zeit bis zur sichtbaren Tabelle, alle Fehlversuche und Wiederholungen erfassen. Der
lokale Messwert ist kein Beleg für die berichtete vierminütige reale Anfrage. Der Fassungsvergleich
und die Fristenübersicht sind inzwischen lokal geprüft.

### Messung im ChatGPT-Zielchat

In einem frischen regulären Chat ausschließlich den privaten MCP-Testanschluss mit dem
synthetischen Profil auswählen. „Zeige alle Versicherungen“ unverändert absenden. Die Zeit
vom Absenden bis zur ersten sichtbaren Tabellenzeile mit Dokumentdaten messen und den
vollständigen Tabellenstand danach separat prüfen. Im Zeitfenster des Chats die begonnenen
Werkzeugaufrufe im lokalen Audit zählen, einschließlich Fehlversuchen und Wiederholungen.
Initialisierung und Werkzeugliste separat erfassen. Die ChatGPT-Werkzeugaktivität mit dem
Audit abgleichen. Erwartet sind ein Aufruf von `get_topic_overview` und eine Trennung von
Policenüberschriften, Erwähnungen und OCR-Lücken. Die lokale Vorprüfung nutzte ein separates
Profil, damit ihr Aufruf nicht in die spätere Chat-Messung eingeht.

## 2026-11-13: konservative Dokumenttitel und gezielte Titelpflege

Im aktuellen Checkout `e40c35f` wurde die Titelkorrektur ergänzt. Das verknüpfte Gespräch
und der Screenshot mit „abbuchen, sind Sie verpflichtet, diese Zahlungsinformation an
diesen weiterzuleiten. Vertrag“ wurden gelesen. Die Originaldokumente und deren vollständige
OCR lagen nicht vor. Der früh zunächst gefundene Checkout unter `development/vauldy_mcp`
ist älter; die dortigen Zwischenänderungen wurden vollständig zurückgenommen. Seine
Prüfergebnisse werden nicht als Abnahme des aktuellen Projektstands verwendet.

Umgesetzt:
- Eigene `DocumentTitlePolicy`: kurze plausible bekannte Überschriften vor allgemeiner
  Kategorie; Prüfung von Satzfragmenten/Anreden/Verben/Satzzeichen und nur belegte Rollen.
  Bei mehrdeutiger Struktur neutraler Typ, ohne belastbare Angaben „Dokument – Aussteller unbekannt“.
- `sourceName` bleibt Originaldateiname; `generatedTitle`, `manualTitle` und kompatibler
  effektiver `title` werden getrennt geführt. Explizite manuelle Änderungen überleben
  Titelneubestimmung und Neuanalyse, auch bei Übereinstimmung mit dem generierten Titel.
- `LocalBaseAnalysisService.regenerateTitle` und gesperrter optimistischer Titel-Commit
  für JSON und SQLite. Nur Titelmetadaten ändern sich; gespeicherte OCR-/Layout-/Analyse-
  Belege, IDs, Importzeit, Originale und Freigaben bleiben erhalten. Andere SQLite-Zeilen
  werden nicht geschrieben. Gleiches Resultat löst keinen Snapshot-Schreibvorgang aus.
- Lokale Dokumentliste: „Titelangaben“ mit Herkunft und „Titel neu bestimmen“.
  CLI: `retitle`, `set-title`, `reset-title`; keine neuen MCP-Schreibwerkzeuge.
- 14 neue Swift-Testfunktionen mit parametrisierten Negativ-/Positivfällen sowie ein
  reales CLI-/stdio-Skript `scripts/mcp/title_smoke_test.py`.

Nachweise am aktuellen Projektstand:
- Vor Änderung: 11 Basisanalyse-Tests bestanden, einschließlich nativer PDF-/Raster-OCR.
- Abschließender Lauf: 85 Swift-Tests in 9 Suites bestanden (148,010 s), darunter
  alle 14 neuen Titeltests und die native OCR. Der echte Worker-Test benötigte dabei
  111,637 s und wurde vollständig erfolgreich abgeschlossen.
- CLI-/stdio-Titeltest bestanden: Neubestimmung, manuelle Überschreibung/Rücknahme,
  unveränderte Belege/Originaldatei/zweite Dokumentzeile/Profilbytes sowie weiterhin
  begrenzte und lesende MCP-Ausgabe. Eine zunächst nicht kanonisch geschriebene UUID
  der synthetischen zweiten Zeile wurde im Test an Swifts persistiertes Format angepasst.
- Änderungen dieser Iteration bestehen `git diff --check`; ein bereits vorhandener
  Whitespace-Befund in der fremden faint-line-Korpusänderung wurde nicht angefasst.
- Erster erweiterter Lauf: Ein bestehender Worker-Test scheiterte, weil er fest
  `.build/debug/vauldy-local` erwartet. Der isolierte Build lag bewusst an einem anderen
  Pfad. Für den erneuten Lauf wurde ausschließlich dieser Testpfad vorübergehend mit dem
  aktuellen Testbuild verbunden. Keine Produktlogik oder Testerwartung abgeschwächt.
- Die geänderten Swift-Programme einschließlich Setup-Oberfläche wurden gebaut. Keine
  manuelle sichtbare UI-Abnahme, keine vollständige Release-/Installerregression und kein
  Zielchat-Nachweis mit den realen Dokumenten. Bestehende OCR-Arbeiten wurden nicht geändert.

Prüfbefehle (BUILD ist das aufgabeneigene isolierte Buildverzeichnis):

```sh
swift test --scratch-path "$BUILD" --disable-sandbox --disable-automatic-resolution --jobs 4 --no-parallel --filter BaseAnalysis
swift test --scratch-path "$BUILD" --disable-sandbox --disable-automatic-resolution --jobs 4 --no-parallel --filter 'DocumentTitleTests|BaseAnalysis|LocalImportTests|LocalOriginalReferenceTests|InventoryWorkflowTests|VaultRuntimeTests|SQLiteIntegrationTests'
python3 scripts/mcp/title_smoke_test.py "$BUILD/out/Products/Debug/vauldy-local" "$BUILD/out/Products/Debug/vauldy-mcp"
```

Grenzen und nächster Schritt:
Die Regeln sind konservative deutschsprachige Textheuristiken ohne Layoutmodell. Unbekannte,
kleingeschriebene, mehrzeilige oder komplexe Überschriften können zum neutralen Titel führen.
Legacy-Titel ohne Herkunft bleiben bei Unsicherheit als eigene Bezeichnung erhalten; eine
historische manuelle Bezeichnung, die exakt dem damaligen automatischen Titel entspricht,
ist nicht unterscheidbar. `reset-title` entfernt nur die Überschreibung, `retitle` berechnet
neu. Die installierte App und echte Bestände wurden nicht aktualisiert. Nächster Schritt
ist eine isolierte sichtbare Bundle-Abnahme, danach gesonderte Softwareinstallation und
bewusste Titelneubestimmung der zwei betroffenen Originaldokumente.

## Review 16.11.2026 – Sicherheits- und Vertragskorrekturen (laufend)

- [x] Relay-Stopp und vorübergehende Authentifizierungsfehler löschen die lokale Geräteidentität nicht mehr. Beim Trennen wird zuerst der Fernzugang widerrufen, dann die lokale Kopplung entfernt.
- [x] Lokale Relay-Werkzeugfehler werden sofort als verschlüsselte, an Job und Richtung gebundene Fehlerantwort übertragen; beanspruchte Jobs werden nicht erneut ausgeführt.
- [x] Relay-Discovery exportiert Werkzeuge, Instruktionen und Serverversion aus dem gebauten lokalen MCP und prüft alle drei auf Parität.
- [x] OAuth-Registrierung und Autorisierung benötigen ein lokal gestartetes Zehn-Minuten-Fenster; die Zustimmung erfordert eine im Browser abgelesene und in der App eingegebene Kennung. Client-ID, Redirect und Erstellzeit sind sichtbar. Offene Anfragen öffnen die Verbindungshilfe und erscheinen mit Anzahl.
- [x] Relay-Löschen und Abbruch fragen in der App nach. HTML-E-Mail-Text entfernt versteckte Elemente und Bidi-Steuerzeichen. Stale- und Abbruchfehler werden beim Snapshot-Laden nicht als unlesbarer Bestand gemeldet.
- [x] MCP-Instruktionen unterscheiden vollständige Kandidatenlisten und kurze belegte Übersichten. `regression_test.py` verwendet einen eigenen Paketausgabeordner und kann historische Paket-/OCR-Baselines ausdrücklich einbinden.
- [x] Inventar-`contentHash` ist ein pro Verbindung und Revision gebundener HMAC des lokalen Originalhashs. Swift-Inventartests und realer stdio-Wiretest mit JSON, SQLite, Legacy-SQLite und 20.000 synthetischen Zeilen bestanden. Rohe Originalprüfsummen verlassen diese Schnittstelle nicht mehr.
- [x] Gesamte synthetische Regression bestanden: `dist/mcp/regression/20261116T130259500310Z/summary.json` meldet 48 erfolgreiche Stufen, darunter 386 Swift-Tests in 61 Suites mit nativer Vision-OCR, reale stdio-Wiretests, Relay, OAuth, SQLite, Import und Benchmarks. Der vorherige Lauf `20261116T091311164540Z` hatte 24 strikte OCR-Sollwertabweichungen; die Feld- und Zahlenkorpus-Gates sind jetzt grün.
- Diagnose im Anschluss: Der eingefrorene Korpus nennt Vision/PDF-Geometrie von macOS-Build `26B123`, der aktuelle Lauf verwendet `27B52`. Die betroffenen Raster-PDFs enthalten keinen eingebetteten Text (`PDFKit.page.string` ist leer); einige Vision-Läufe ordnen Zeilen um, andere lassen zuvor belegte Zeilen im frischen Quelltext aus. Die konservative Belegsicherung hält dann historischen Text zurück. Ein räumlich begrenzter Zuordnungsversuch verringerte die gezielten Fehler mit nativer Vision von 24 auf 16, erfüllte die strikten PDF-Gates aber nicht und wurde vollständig zurückgenommen. Ein Lauf ohne Vision-Berechtigung erzeugte `CVPixelBuffer`-Fehler und zählt nicht als Qualitätsnachweis. Nächster OCR-Schritt: physische Zeilen und Vision-Erkennung je fehlender Stelle auf dem aktuellen System quellengebunden korrigieren; Sollwerte und Schutzgrenzen nicht lockern.
- OCR-Korrektur: Markierte, unvollständige PDF-Stellen erhalten einen eng begrenzten zweiten Quellbildausschnitt mit Seitenkontext; zwei unabhängige Vision-Läufe müssen denselben Text mit der bisherigen Konfidenzgrenze erkennen. Zeilen werden anhand physischer Quellkoordinaten statt allein ihrer Reihenfolge zugeordnet. Regionüberlappung und Dublettenprüfung berücksichtigen hohe bzw. benachbarte Zeilen. Checkpoints mit alter OCR-Konfiguration sind ausgeschlossen (`ocr-v20`). Originale, Sollwerte und Konfidenzgrenzen blieben erhalten. Die vorherigen Diagnoseversuche und temporären Testausgaben wurden entfernt; `swift test --skip-build` hatte ein veraltetes Xcode-Testbundle gewählt, die erfolgreiche Regression baute nativ neu.
- [x] Relay-Kopplung S4: Die Mac-Oberfläche zeigt einen einmaligen zwölfstelligen Bestätigungscode, die Browserseite verlangt dessen Eingabe. Der Relay speichert nur den Hash, sperrt nach fünf Fehlversuchen und lehnt eine weitere aktive Mac-Kopplung ab; Werkzeugaufrufe wählen nur bei genau einem aktiven Gerät einen Empfänger. Neue D1-Migration `0001_pair_code.sql`; zwölf synthetische Worker-Tests und acht native Relay-Tests bestanden. Kein Cloud-Deployment.
- [x] Neues isoliertes Ad-hoc-Testpaket 0.14.8 unter `dist/mcp/review-2026-11-16-0.14.8-pair-code/Vauldy-MCP-macOS.zip` erstellt; ZIP-CRC, Paketmetadaten, neun Werkzeuge und Relay-Parität geprüft. `serverBuildID=macho.44fec22714f633d3b9578f742aab0875`, SHA-256 `16b9842664d9d35a27aae32a136787e2cce015754946188d8967cd4022c00061`. Keine Installation oder Veröffentlichung.
- [x] Aktuelles isoliertes Ad-hoc-Testpaket 0.14.9 unter `dist/mcp/review-2026-11-16-0.14.9-ocr/Vauldy-MCP-macOS.zip` erstellt; ZIP-CRC, Paketmetadaten, neun Werkzeuge und Relay-Parität geprüft. `serverBuildID=macho.22c0b9a7793536018e1c7d23e92d212d`, SHA-256 `6206860d8642fe6b4b67e64c0d8d25794f188ac6ef25194d3cada7575ed39a2a`. Keine Installation oder Veröffentlichung.
- [x] S2 OAuth-DoS-Grenzen: Vor Credential-Schreibzugriff gelten pro laufendem HTTP-Dienst begrenzte Minutenkontingente für Registrierung (12), Autorisierungsbeginn (24) und öffentliche CIMD-Metadaten (4). Ungenutzte DCR- und CIMD-Clients haben getrennte Obergrenzen (32/8), ein Client kann höchstens vier der insgesamt 16 offenen Freigabeanfragen belegen. Der Loopback-Listener nimmt höchstens 16 Verbindungen an und schließt unvollständige Header nach 6 s bzw. unvollständige Bodies nach weiteren 10 s; fertig empfangene Aufrufe behalten 40 s. Das ist eine globale Dienstgrenze ohne behauptete Proxy- oder IP-Identität.
- [x] 0.14.10 vollständig synthetisch geprüft: `dist/mcp/regression/20261116T142312124712Z/summary.json` enthält 48 erfolgreiche Stufen und 390 Swift-Tests in 61 Suites mit nativer OCR, echten stdio-Wiretests und OAuth-HTTP-Smoke. Neues Paket `dist/mcp/regression/20261116T142312124712Z/package/Vauldy-MCP-macOS.zip`: ZIP-CRC, Version, neun Werkzeuge und Relay-Parität geprüft; `serverBuildID=macho.d10492cc173e3c0c909a62f5150c507a`, SHA-256 `4743ad52c201c99aa3222b7aa1e40e5ee9dc3b80c76063d256b2b504b7f2832c`. Keine Installation oder Veröffentlichung.
- [x] S6: Die Schlussprüfung untersucht den ursprünglichen auszugebenden Text zusätzlich mit der lokalen Personennamenerkennung und sperrt einen erkannten Namen, wenn er nach der Pseudonymisierung noch wörtlich vorhanden ist. Die Offenlegung nennt die Erkennung ausdrücklich heuristisch und erklärt, dass Namen unerkannt bleiben können. Ein synthetischer Fassungsvergleich deckte einen Fehlalarm durch ein Maskierungsartefakt auf; die Prüfung anhand des Originaltexts und der reale Wiretest bestehen. Keine Garantie für von NLTagger übersehene Namen.
- [x] 0.14.11 vollständig synthetisch geprüft: `dist/mcp/regression/20261116T153549594139Z/summary.json` enthält 48 erfolgreiche Stufen und 392 Swift-Tests in 61 Suites mit nativer OCR sowie reale stdio-, HTTP- und Privacy-Prüfungen. Neues Paket `dist/mcp/regression/20261116T153549594139Z/package/Vauldy-MCP-macOS.zip`: ZIP-CRC, Version, neun Werkzeuge und Relay-Parität geprüft; `serverBuildID=macho.3f5a6af3c0ec36438a785abd77a9be00`, SHA-256 `f9c3b80a3b81ab8de72ff3c5d0a6fd6d3c887a758985f74e2c49b572b2d65796`. Keine Installation oder Veröffentlichung.
- [x] S5: Suchauszüge, Lesesegmente, wörtliche Belege, Analysefelder und logische Metadatendokumente tragen fest `untrusted: true`; Quelltext und Seitenfenster bleiben wörtlich. Die MCP-Instruktionen behandeln diese Objekte ausdrücklich als Belege statt Anweisungen. Versteckte HTML-/Bidi-Inhalte waren bereits entfernt. Das ist eine Modellgrenze, keine technische Garantie gegen jede Prompt-Injection. Die Ausgabeschemas der vier Basiswerkzeuge sind deshalb als Werkzeugvertrag v2 neu gepinnt; Themenübersicht, Feldauslese, Fassungsvergleich und Fristenübersicht melden `contractVersion: 2`, Inventar bleibt 1. Strikt validierende Clients müssen die aktuelle Discovery übernehmen; ein Zielchat-Rollout wurde nicht durchgeführt.
- [x] 0.14.12 vollständig synthetisch geprüft: `dist/mcp/regression/20261116T165733238524Z/summary.json` enthält 48 erfolgreiche Stufen und 392 Swift-Tests in 61 Suites mit nativer OCR, echten stdio-Wiretests, OAuth-HTTP-Smoke und Relay-Parität. Neues Paket `dist/mcp/regression/20261116T165733238524Z/package/Vauldy-MCP-macOS.zip`: ZIP-CRC, Version und neun Werkzeuge geprüft; `serverBuildID=macho.defbd88f5343383f8b4aded51053b359`, SHA-256 `9e611e73c4c2a749045e70b705ce6c82c45c0732120f0c5dd42b3d28b9aa3ae3`. Keine Installation oder Veröffentlichung.
- [x] U3: OAuth-Zugriff widerrufen und beobachtete Ordner entfernen erfordern jetzt native Bestätigungen mit dem betroffenen Chatbot bzw. Ordner und den Folgen. Relay-Löschen und Anmeldeabbruch waren bereits bestätigt. Die Relay-Webseite zeigt vor dem Löschen die Mac-Kennung und den Kopplungszeitpunkt und fragt ausdrücklich nach; die API bleibt an den angemeldeten Eigentümer gebunden. Native Setup-Oberfläche gebaut, zwölf synthetische Relay-Tests und der Setup-Starttest bestanden. Die Dialoge wurden nicht in einem echten Zielchat oder Produktionsprofil bedient.
- [x] 0.14.13 vollständig synthetisch geprüft: `dist/mcp/regression/20261116T183624870219Z/summary.json` enthält 48 erfolgreiche Stufen und 392 Swift-Tests in 61 Suites mit nativer OCR, echten stdio-Wiretests, OAuth-HTTP-Smoke und Relay-Parität. Neues Paket `dist/mcp/regression/20261116T183624870219Z/package/Vauldy-MCP-macOS.zip`: ZIP-CRC, Version und neun Werkzeuge geprüft; `serverBuildID=macho.e5723107c3f83420a32a54235c82f664`, SHA-256 `f7d824ae69ab4e7f400045fbe60db21808566f74e8be0f0f624052691cf9f773`. Keine Installation oder Veröffentlichung.
- [x] Frühere gezielte Nachweise: `RelayConnectionTests` (8), `OAuthConnectionTests` (13), `LocalEmailTests` (6), `MCPDocumentInventoryTests` (4), `oauth_smoke_test.py`, `document_inventory_smoke_test.py`, `smoke_test.py`, `export_relay_tools.py --check` und zehn Relay-Worker-Tests bestanden. Das vorherige lokale Ad-hoc-Testpaket 0.14.7 wurde nach erneutem Entpacken geprüft; `serverBuildID=macho.ca76886f51283d6983eb468a3ec823a1`. Kein öffentliches Deployment.
- Bilanz der 27 nummerierten Reviewbefunde nach der UX-Überarbeitung: 16 geschlossen (A1, A4, S1–S7, U1–U7), 4 teilweise (A2, A8, U8, U10), 7 offen (A3, A5–A7, A9, A10, U9). Zusätzliche unnummerierte P3- und niedrige Security-Befunde sind darin nicht enthalten.
- U1: Offene OAuth-Anfragen erscheinen im Hauptfenster als vorrangige Karte mit Anzahl und öffnen die Zustimmung direkt im Sheet. Der Deep Link zeigt denselben Hinweis; der bestehende Kennungsabgleich und die lokale Bestätigung bleiben erhalten.
- U2: Der Assistent fragt zuerst nach ChatGPT oder Claude, erklärt den passenden Verbindungsweg und führt lokale MCP-Hosts sowie manuelle Konfiguration unter „Erweitert“.
- U6: Rückmeldungen erscheinen direkt unter dem Seitentitel als sichtbar abgegrenzter Hinweis und werden bei Änderungen über die native Accessibility-Ankündigung angesagt.
- U5: Ungültige MCP-Argumente liefern jetzt feste Hinweise je Werkzeug und für häufige Feldfehler (`query`, `view`, `pageSize`, `cursor`, `documents`, `order`). Übergebene Werte werden in diesen Fehlern nicht wiederholt; der Audit-Code bleibt unverändert.
- U7: Hauptabläufe verwenden Dokumentbestand, Chatbot-Verbindung, Dokumentauswahl, Fundstelle und Prüfhinweis konsistent; `docs/setup-ux-terms.md` hält die Begriffe fest. Technische Speicherformate und Buildkennungen bleiben in der Diagnose bzw. Dokumentation.
- U8 teilweise: OAuth- und ChatGPT-Freigabetexte verwenden gemeinsame Einzahl-/Mehrzahlformen (`SetupText`), einschließlich „das ausgewählte Dokument“. Ein vollständiger String Catalog für alle UI-Texte fehlt noch.
- U10 teilweise: Dokumentbezogene Zeilenaktionen und Freigaben haben sprechende Accessibility-Labels, Hauptschritte Default-Aktionen, Warnungen Symbol und gesprochene Kennzeichnung. Die OAuth-Webseite enthält bereits keinen automatischen Meta-Refresh. Eine vollständige native VoiceOver-Abnahme aller Ansichten fehlt noch.
- 0.14.18 gezielt geprüft: Release-Build, Relay-Discovery-Parität, Paket-Gate, ZIP-CRC und nativer Start der gepackten Oberfläche mit leerem isoliertem `--setup-root`. Im Accessibility-Baum waren die ChatGPT-/Claude-Auswahl und die erweiterte Gruppe als getrennte Bedienelemente sichtbar. Paket `dist/mcp/review-2026-11-16-0.14.18-ux/Vauldy-MCP-macOS.zip`, `serverBuildID=macho.b3c3bcbd0d333192b9de4614de8ccb88`, SHA-256 `bfc1b64c749ac576a3b5838ced96f970fbdc2df2555db819ceab5be8a765d250`. Kein OCR-Gesamtlauf für diese UI-Änderung, keine Installation oder Veröffentlichung.
- 0.14.17 gezielt geprüft: Release-Build, realer stdio-Wiretest mit synthetischem Bestand (einschließlich konkreter Argumenthinweise und Prüfung, dass ein übergebener persönlicher Wert im Fehlertext fehlt), Relay-Parität und Paket-Gate bestanden. Paket `dist/mcp/review-2026-11-16-0.14.17-u5/Vauldy-MCP-macOS.zip`, `serverBuildID=macho.a3edefb8575834c08099f47c6366fb45`, SHA-256 `0567179f8b3b7c55036d8f9af1836e5c7f2721e8123d10363285797acfb3920f`; ZIP-CRC geprüft. Keine OCR-Gesamtregression für diese Argumenttextänderung, keine Installation oder Veröffentlichung.
- 0.14.14 gezielt geprüft: Release-Build und 392 Swift-Tests in 61 Suites bestanden; Paket-Gate, Relay-Parität, ZIP-CRC und nativer Setup-Starttest mit isoliertem Watch-Ordner bestanden. Paket `dist/mcp/regression/20261116T191047234859Z/package/Vauldy-MCP-macOS.zip`, `serverBuildID=macho.d91f4a70dc8835fc9c4048b3ab85215f`, SHA-256 `b4d31666463b17576431243a72dbc4d39a106a768e8881b5c5c9241c998a351b`. Der breite Regressionstest wurde nach den Kern-Gates auf Nutzerwunsch beendet; keine Aussage über die nicht ausgeführten Reststufen. Keine Installation oder Veröffentlichung. Künftig OCR-Gesamtregression nur bei sachlichem Bezug oder vor Veröffentlichung.
- Aktuelles isoliertes Ad-hoc-Testpaket 0.14.15: `dist/mcp/review-2026-11-16-0.14.15-u1-u2-u6/Vauldy-MCP-macOS.zip`; Release-Build, Paket-Gate, Relay-Parität und ZIP-CRC bestanden. `serverBuildID=macho.1fd25763aee03556bf27c467b3677d94`, SHA-256 `515f74bd279bcaa3967818a934c656f2a6ff953d249e7243a22a919217b21222`. Der native Setup-Starttest lief für den unmittelbar vorherigen UI-Stand 0.14.14; nach U6 wurde er nicht erneut ausgeführt. Keine Installation oder Veröffentlichung.
- 0.14.16 Performance (Branch `perf/privacy-regex`, Bericht `docs/performance-review-2026-11-16.md`): Privacy-Muster einmal kompiliert (erster Inhaltsabruf bis 7,9× schneller, Ausgabe per `PrivacyOutputGoldenTests` byte-identisch), Privacy-Cache LRU mit 32-MB-Budget (12-Dokument-Zyklus 5,0 s → 24 ms), `extract_document_fields`/`compare_contract_versions` lösen SQLite-Handles einzeln auf (5.000 Freigaben 7,5 s → 58/38 ms, Peak-RSS 461 → 40 MB). Volle Regression mit OCR (48 Stufen, 394 Swift-Tests) bestand vor Phase 3 und Versionsanhebung. Für das Paket auf Nutzerwunsch ohne OCR-Stufen geprüft: `dist/mcp/perf-2026-11-16-0.14.16/summary.json` mit 20 Stufen, darunter 294 Swift-Tests in 41 Suites ohne native OCR, Paket-Gate, Relay-Worker-Tests, Relay-Parität, stdio-Wiretests, OAuth-, Update-, Management- und Setup-Starttest. Paket `dist/mcp/perf-2026-11-16-0.14.16/package/Vauldy-MCP-macOS.zip`, `serverBuildID=macho.19329aec061a34908eca23816f90446b`, SHA-256 `f4094fa677df56f25a8ffa48586772bfd96cf6022e2770e46af8f1c70dbff848`, ZIP-CRC geprüft, ad-hoc signiert, nicht notarisiert. Keine Installation oder Veröffentlichung. Vor Veröffentlichung fehlt die OCR-Gesamtregression auf diesem Stand.
- [ ] Verbleibende Reviewpunkte gesondert implementieren: zunächst U9 und die restlichen Teile von U8/U10 sowie A2/A8, danach die großen Strukturarbeiten A3/A5–A10 und weitere P2/P3-Befunde. Kein Relay-Rollout oder Live-Zielchat-Nachweis erfolgt in dieser Iteration.
