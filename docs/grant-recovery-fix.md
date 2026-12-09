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

Die native Ausführung und das neue Installationspaket werden für den konkreten
Quellstand in `docs/local-first-todo.md` und einem maschinenlesbaren Prüfnachweis
dokumentiert, sobald die macOS-Prüfungen abgeschlossen sind. Ein lokaler
Linux-Checkout kann diese nativen macOS-Prüfungen nicht ersetzen.
