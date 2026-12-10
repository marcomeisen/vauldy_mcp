# Wiederaufnahme einer blockierten Dokumentfreigabe · 0.15.2

## Beobachtung und Ursache

Der gemeldete Einrichtungsdialog zeigt eine Vorschau mit 275 neu ausgewählten
Dokumenten und gleichzeitig „Kein Dokumentzugriff freigegeben“. Diese Vorschau
belegt noch keine gespeicherte Freigabe: Die eigentliche Originalprüfung erfolgt
erst nach der ausdrücklichen Bestätigung.

Im Code besteht eine reproduzierbare Wiederholungsfalle. Wird bei der
abschließenden Prüfung ein ausgewähltes Original nicht mehr erreicht oder als
verändert erkannt, lehnt `validateSelection` die geplante Freigabe ab. Die native
Oberfläche hat bisher nur die allgemeine Autorisierungsfehlermeldung angezeigt,
den aktuellen Prüfbericht aber verworfen. Die sichtbaren Zeilen blieben auf dem
alten, zunächst auswählbaren Stand. „Dokumente erneut prüfen“ lud wiederum eine
schnelle Übersicht ohne neue Originalprüfung, gegebenenfalls aus dem Cache.

Die genaue Originalzugriffsursache einzelner Kundendokumente ist damit noch nicht
festgestellt. Der reale Vauldy-Mac war beim Statusabruf nicht verbunden. Die
Diagnose und Regression verwenden ausschließlich isolierte synthetische Bestände.

## Korrektur

- Die abschließend geprüften Zeilen werden in die vollständige sichtbare
  Dokumentübersicht übernommen. Nicht ausgewählte Dokumente und bereits bestehende
  Freigaben bleiben sichtbar. Die ausgewählten IDs werden nicht still geändert.
- Bei einer blockierten neuen Auswahl nennt die Oberfläche betroffene Dokumente
  und unterscheidet fehlenden Originalzugriff, veränderte Originale und fehlenden
  nutzbaren Text. Die Zustimmung wird zurückgesetzt und die Auswahl wieder geöffnet.
- „Originalzugriff erneut prüfen“ verifiziert die neu ausgewählten Originale und
  bereits als fehlerhaft geprüfte Dokumente tatsächlich erneut. Auch eine inzwischen
  abgewählte und anschließend reparierte Datei wird dadurch wieder auswählbar,
  ohne automatisch ausgewählt zu werden. Diese Aktion speichert keine Freigabe. Bekannte Prüfbefunde
  bleiben bei einem schnellen Listenrefresh erhalten, solange die Datensatzversion
  übereinstimmt.
- Die Nutzer können Originalzugriff wiederherstellen oder blockierte Dokumente
  ausdrücklich abwählen. Die verbleibende genaue Auswahl benötigt anschließend
  wieder eine Bestätigung. Es entsteht keine automatische Teilfreigabe.
- Die Anzeige „Freigabe wird gespeichert“ erscheint erst, nachdem die aktuelle
  Auswahlprüfung bestanden ist. Freigabe und anschließende ChatGPT-Anmeldung bleiben
  getrennte Schritte mit eigenem Ergebnis.

## Unveränderte Autorisierungsgrenzen

Die eigentliche Entscheidung verwendet weiterhin ausschließlich den frisch
geprüften, auf neu ausgewählte IDs begrenzten Bericht. Die zusammengeführte
Anzeige ist ausdrücklich kein wiederverwendbarer Originalnachweis. Ein früherer
Prüfbefund ersetzt weder aktuelle Originalbytes noch Digest, Profilrevision,
Empfängerbindung oder ausdrückliche Zustimmung.

`MCPInventoryQualityReport.validateSelection` bleibt unverändert. Bereits
freigegebene IDs werden über den bestehenden `preserving`-Vertrag erhalten;
fehlende oder veränderte Originale werden dadurch nicht erneut autorisiert.
Keine Profil-, Original- oder Anmeldedaten aus der Kundeninstallation werden für
Tests verwendet. Ein Softwareupdate erweitert keine bestehende Freigabe.

## Regression und Paket

`SetupGrantRecoveryTests` prüft den echten nativen Model-Ablauf mit synthetischen
Originalen: gültiger Erstgrant, fehlendes und verändertes Original, vollständiger
Bericht nach Ablehnung, erneute Prüfung mit wiederhergestellten Originalbytes,
ausdrückliches Abwählen, erneute Auswählbarkeit nach Reparatur bei leerer Auswahl
und Erhalt einer bestehenden Auswahl beim Hinzufügen.
Erstmaliges Anlegen verwendet einen Callback-Spy, das Aktualisieren eines
bestehenden Profils durchläuft die tatsächliche lokale Speicherung.

Der [native Prüflauf](https://github.com/marcomeisen/vauldy_mcp/actions/runs/48246895771)
auf `36447d93482739c34ee4c01068498499f687aa47` bestand mit **121 Tests in 12 Suites**.
Alle sechs neuen Recovery-Testfunktionen bestanden, einschließlich beider Fälle
fehlender und veränderter Originale. Frischer Release-Build, paketierte stdio,
Titelpflege über CLI/MCP, isolierter Startup-Smoke und Herkunftsprüfung bestanden.

Das geprüfte Paket ist **0.15.2**, Apple Silicon, mindestens macOS 14,
Build `macho.2dd26d1fcb5e3e6ab21b33f11b951487`. ZIP SHA-256:
`526d3f57083835e620faf1d7d6c94a2a9da7057230eb2b893c24ab19925fe623`.
Der heruntergeladene äußere und innere ZIP-Inhalt wurde auf CRC, Prüfsummen,
Quellstand, Manifest sowie identische Bytes aller sechs Programme geprüft.
[GitHub-Paket mit Nachweisen](https://github.com/marcomeisen/vauldy_mcp/actions/runs/48246895771/artifacts/16256554026)
(Artefakt bis 16.12.2026).

Die [vollständige Swift-Suite](https://github.com/marcomeisen/vauldy_mcp/actions/runs/48246895720)
führte 460 Tests in 68 Suites aus und meldete weiterhin **207 Issues in 11 Suites**.
Die neue Recovery-Suite bestand auch in diesem Lauf. Die fehlgeschlagenen Suiten
und ihre jeweiligen Issue-Zahlen entsprechen exakt dem vorigen 0.15.1-Lauf;
der Vergleich ist keine vollständige Ursachenklärung aller alten Abweichungen.

Das ad-hoc signierte Paket bleibt eine Entwicklungsvorschau. Native Sichtprüfung
und tatsächlicher Zielchat-Nachweis auf der Kundeninstallation sind separat.
Vollständige Daten stehen im [Prüfnachweis](quality/grant-recovery-2026-12-09/summary.json)
und im [Entwicklungsstand](local-first-todo.md).
