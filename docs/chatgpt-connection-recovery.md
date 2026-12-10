# ChatGPT-Verbindung wiederherstellen · 0.15.3

## Gemeldeter Ablauf

Die Verbindungshilfe zeigt eine gespeicherte Anmeldung, einen gestoppten Dienst,
eine geänderte Dokumentfreigabe und gleichzeitig „Kein Dokumentzugriff freigegeben“.
„Freigabe bearbeiten“ öffnet keine Ansicht. Mehrere gleich gewichtete Buttons
lassen offen, welcher Schritt zuerst erforderlich ist.

## Reproduzierbare Ursachen

Beim Entfernen einer lokalen Verbindung wurden deren Profil und Zugriff widerrufen.
Die zugehörige ChatGPT-Geräteanmeldung blieb im Schlüsselbund bestehen. Die Profilliste
blendet entfernte Profile korrekt aus. Der bisherige Bearbeiten-Button suchte nur
nach der alten Profil-ID und führte ohne Treffer keine Aktion aus. „Mac verbinden“
versuchte trotzdem, das widerrufene Profil zu laden, und lieferte den allgemeinen
Zugriffsfehler. Eine neue, eventuell gleichnamige Dokumentfreigabe ersetzt diese
alte Gerätebindung nicht.

Zusätzlich blieb ein alter Startfehler in `relayError` stehen, wenn eine anschließende
Freigabeprüfung oder -aktualisierung erfolgreich war. Die Statuspolitik setzt
Hintergrundabfragen bei Fehlern bewusst aus. Damit konnte die Oberfläche auch nach
einer erfolgreichen Korrektur weiter auf dem Fehlerzustand stehen bleiben.

Dies sind aus dem Code und mit synthetischen Profilen nachvollziehbare Ursachen.
Der Screenshot allein belegt nicht, welche Profilhistorie auf dem Kunden-Mac vorliegt.
Ein echter Aufruf aus diesem Chat ist erst nach Aktualisierung und lokaler Verbindung
möglich; er wird durch die native CI nicht ersetzt.

## Verhalten der Korrektur

| Zustand | Nächste Aktion |
| --- | --- |
| Zugeordnete Freigabe vorhanden, Auswahl geändert | Die exakte Auswahl im geführten Dialog öffnen und bestätigen. |
| Zugeordnete Freigabe nicht mehr verfügbar | Wiederherstellung öffnen, bisherige Anmeldung ausdrücklich trennen, gespeicherte Auswahl wählen oder neue Auswahl bestätigen. |
| Alte Programmversion kann nicht gezielt trennen | Zuerst „Software aktualisieren“; danach den aktuellen Status lesen. |
| Schlüsselbund verlangt Zustimmung | „Mac-Freigabe bestätigen“; automatische Statusabfragen bleiben nichtinteraktiv. |
| Anmeldung und Freigabe vorhanden, Dienst gestoppt | „Mac verbinden“. |
| Anmeldung gespeichert, lokaler Dienst läuft | Frage kopieren, ChatGPT öffnen, Vauldy auswählen und die Frage absenden. |

Die Verbindungshilfe zeigt jeweils eine hervorgehobene Aktion und die drei Schritte
Dokumentauswahl, Mac-Verbindung und erste Frage. Statusprüfung, Browser-Anmeldeseite
und Trennen stehen unter „Weitere Optionen“. Einstellungen für selbst betriebene
Anschlüsse und Claude sind eingeklappt. Eine gespeicherte Anmeldung oder ein laufender
lokaler Dienst gilt weiterhin nicht als Nachweis einer erfolgreichen ChatGPT-Antwort.

Die Wiederherstellung verwendet einen eigenen sichtbaren Dialog. Beim Übergang aus
dem Einrichtungsdialog wird zuerst dessen Schließen abgewartet; die nächste Ansicht
wird anschließend geöffnet. Nach erfolgreicher Trennung ist keine Ersatzfreigabe
vorausgewählt. Eine ausdrückliche Auswahl setzt nur die native Routeninformation;
sie startet weder eine Anmeldung noch verändert sie Zugriffsrechte.

Ein erfolgreicher Status oder eine erfolgreiche Grant-Antwort ersetzt einen alten
Fehler und die gleichlautende allgemeine Warnung. Unabhängige Meldungen, etwa zu
einem Importfehler, bleiben erhalten. Tatsächlich fehlgeschlagene Antworten bleiben sichtbar. Die Freigabeprüfung
liest das genaue gespeicherte Profil erneut, bevor sie den Auswahlprozess öffnet.

## Identität und Widerruf

`grantProfileUnavailable` kennzeichnet eine nicht ladbare oder unter falscher ID
abgelegte Gerätefreigabe. Gültige Profile mit geänderter Revision bleiben über den
bestehenden `updateGrant`-Ablauf bearbeitbar. Widerrufene IDs bleiben gesperrt.

Die native Bestätigung hält die angezeigte Profil-ID fest. Der neue Agent unterstützt
`supportsScopedDisconnect`: Er prüft die erwartete Profil-ID vor Stopp oder Netzaufruf,
vergleicht danach unter der Credentials-Sperre Profil, Gerätetoken, Pairing-ID und
Pairing-Zustand und prüft nach erfolgreichem Remote-Widerruf dieselbe Identität erneut.
Nil-Werte gehören zu diesem Vergleich. Eine zwischenzeitlich entstandene Anmeldung
wird nicht gelöscht. Alte Agenten melden die Fähigkeit nicht; gezielte Wiederherstellung
und automatische Bereinigung verlangen dann zuerst ein Softwareupdate.

Beim ausdrücklichen Entfernen einer Relay-Freigabe wird zuerst der lokale Zugriff
widerrufen und anschließend nur die dazugehörige Geräteanmeldung getrennt. Scheitert
dieser zweite Schritt, bleibt der lokale Zugriff gesperrt und die Oberfläche benennt
die noch notwendige Verbindungsprüfung. Ein Netzwerk- oder Autorisierungsfehler wird
nicht als erfolgreicher Remote-Widerruf behandelt.

Originale, bestehende Dokumentauswahlen, Review-Grenzen, Fingerprints, Snapshot-Prüfung,
Native-Verification und die Privacy-Grenze werden nicht gelockert. Beschädigte,
weiterhin vorhandene Profil-Dateien werden nicht automatisch gelöscht oder umgedeutet;
ihr Verwaltungsfehler bleibt sichtbar.

## Regression

`RelayGrantRecoveryTests` prüft die tatsächliche Profilentfernung, nicht verfügbare
Profile, gleichnamige fremde Profile, weiterhin bestätigbare geänderte Freigaben,
gezieltes Trennen, konkurrierende Anmeldungen und alte Statusantworten.
`SetupConnectionRecoveryTests` prüft die echten nativen Model-Routen mit injizierter
Relay-Kommunikation: sichtbare Wiederherstellung, exakte Profilauswahl, erfolgreicher
und fehlerhafter Status, fehlgeschlagene und erfolgreiche Grant-Antworten, explizite
Trennung, Auswahlwechsel zwischen Dialogen und die Versionsgrenze.

Alle Bestände, Profile und Credentials sind synthetisch und isoliert. Es wird kein
Kundendokument, produktiver Schlüsselbund oder echter ChatGPT-Login als Test verwendet.
## Geprüftes Installationspaket

Der [native Vorschau-Lauf](https://github.com/marcomeisen/vauldy_mcp/actions/runs/48487244631)
auf `70e8a64e7a4f546c4c487fc508aa4f9676111b98` besteht mit **177 Tests in 18 Suites**
(12,450 s reine Testlaufzeit). Beide neuen Recovery-Suiten bestehen. Der frische
Release-Build aller sechs Programme, reale paketierte stdio, Titelpflege über
CLI/MCP, isolierter nativer Startup-Smoke sowie ZIP-, Programm- und Icon-Nachweise
bestehen ebenfalls. Umgebung: macOS 15.8.2 ARM64, Xcode 26.3, Apple Swift 6.2.4.

Das tatsächlich geprüfte Paket ist **0.15.3**, Build
`macho.19c0e535d6a33f7aa6fa5fdf39c3b091`, Apple Silicon, mindestens macOS 14.
Das Installations-ZIP hat 22.724.812 Bytes und SHA-256
`745bddbd982abf167b5f51c05d0b2a6591c286ee4ab54b0cad8c367522527675`.
Beim Download wurden äußerer Artefakt-Digest, beide ZIP-CRCs, innerer ZIP-Digest,
Manifest, alle sechs Programm-Hashes und das Logo erneut verglichen.
[GitHub-Artefakt](https://github.com/marcomeisen/vauldy_mcp/actions/runs/48487244631/artifacts/16374685226)
(bis 17.12.2026).

Die [vollständige Swift-Suite](https://github.com/marcomeisen/vauldy_mcp/actions/runs/48487244648)
für denselben Quellstand führte **481 Tests in 70 Suites** aus und meldete nach
981,942 s **207 Issues in 11 Suites**. Beide neuen Recovery-Suiten bestehen auch
dort. Die fehlgeschlagenen Suite-Namen und die jeweiligen Issue-Zahlen stimmen
exakt mit 0.15.2 überein. Das ist keine vollständige Ursachenanalyse dieser
Abweichungen und kein Vergleich mit dem ursprünglichen `main`.

Alle tatsächlichen Ergebnisse und der Vergleich stehen im
[Prüfnachweis](quality/chatgpt-connection-2026-12-10/summary.json).
Das Paket bleibt eine ad-hoc signierte Entwicklungsvorschau, kein als fehlerfrei
abgenommenes Kundenrelease. Der Nutzer führt den Test auf seinem Mac später durch.
Installation dort und erfolgreicher Aufruf aus dem Zielchat sind noch nicht bestätigt.

## Ablauf auf dem Mac

1. Die bisher geöffnete Einrichtungs-App schließen und die neue App aus dem ZIP öffnen.
2. „Software aktualisieren“ ausführen, damit auch die installierten Programme 0.15.3 verwenden.
3. Die ChatGPT-Verbindung öffnen. Bei „Dokumentauswahl prüfen“ die genaue Auswahl
   bestätigen. Bei „Verbindung neu einrichten“ die bisherige Anmeldung ausdrücklich
   trennen und anschließend eine gespeicherte Auswahl wählen oder eine neue anlegen.
4. Wenn angeboten, den Mac verbinden beziehungsweise die Anmeldung im Browser
   abschließen. Den in Vauldy angezeigten Code dort eingeben.
5. „Frage kopieren und ChatGPT öffnen“ wählen, Vauldy im Chat auswählen und die Frage
   absenden. Eine tatsächliche Antwort mit Dokument- und Seitenquellen bestätigt
   erst den erfolgreichen Zugriff aus diesem Chat.
