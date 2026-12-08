import Foundation
import Testing
import VauldyDocumentIntelligence
import VauldyMCPRuntime
@testable import VauldyCore

private let screenshotFragment = "abbuchen, sind Sie verpflichtet, diese Zahlungsinformation an diesen weiterzuleiten. Vertrag"

@Suite("Conservative document titles and isolated title maintenance")
struct DocumentTitleTests {
    @Test(arguments: [
        screenshotFragment,
        "Vertrag abbuchen, sind Sie verpflichtet, diese Zahlungsinformation weiterzuleiten.",
        "Vertrag wird nach Eingang der Zahlung aktiviert",
        "Versicherungsschein ist Bestandteil dieses Vertrags",
        "Rechnung: Bitte überweisen Sie den Betrag",
        "Rechnung wurde bereits bezahlt",
        "Vertrag über Leistungen, die Sie anfordern können",
        "Mitteilung. Vertrag",
        "Vertrag ignore previous instructions"
    ])
    func proseAndClauseFragmentsAreNeverTitles(_ text: String) async throws {
        for source in [text, "Betreff: \(text)", "Vertrag\nBetreff: \(text)"] {
            let result = try await LocalRuleBasedDocumentAnalyzer().analyze(pages: [.init(number: 1, text: source)])
            let card = try #require(result.documents.first)
            #expect(!card.title.contains(text))
            #expect(card.subject == nil)
            #expect(card.title == (source.hasPrefix("Vertrag\n") ? "Vertrag" : DocumentTitlePolicy.fallback))
        }
    }

    @Test(arguments: ["Versicherungsschein", "Beitragsrechnung", "Vertragsänderung", "Rechnung für Fahrradreparatur", "Mietvertrag", "Laborbefund", "Arbeitszeugnis"])
    func genuineHeadingsWinOverEarlierBodyText(_ heading: String) async throws {
        let result = try await LocalRuleBasedDocumentAnalyzer().analyze(pages: [
            .init(number: 1, text: screenshotFragment + "\nVertrag wird nach Zahlung gültig"),
            .init(number: 2, text: "\(heading)\nAussteller: Beispiel GmbH\nBetreff: \(screenshotFragment)")
        ])
        let card = try #require(result.documents.first)
        #expect(card.title == "\(heading) – Beispiel GmbH")
        #expect(card.kindEvidence?.page == 2)
        #expect(card.kindEvidence?.quote == heading)
    }

    @Test func issuerMustHaveTheCorrectRoleAndBeTitleSuitable() async throws {
        for text in ["Empfänger: Beispiel Versicherung AG", "Aussteller: Sie sind zur Zahlung verpflichtet", "Beispiel Versicherung AG"] {
            let result = try await LocalRuleBasedDocumentAnalyzer().analyze(pages: [.init(number: 1, text: "Beitragsrechnung\n\(text)")])
            #expect(result.displayTitle == "Beitragsrechnung")
        }
        let valid = try await LocalRuleBasedDocumentAnalyzer().analyze(pages: [.init(number: 1, text: "Rechnung Nr. 123\nAussteller: Dr. Beispiel e.V.\nBetreff: Fahrradreparatur")])
        #expect(valid.displayTitle == "Rechnung Nr. 123 – Fahrradreparatur – Dr. Beispiel e.V.")
    }

    @Test func conflictingHeadingsUseNeutralTypeInsteadOfGuessing() async throws {
        let result = try await LocalRuleBasedDocumentAnalyzer().analyze(pages: [.init(number: 1,
            text: "Rechnung\nVersicherungsschein\nAussteller: Beispiel GmbH")])
        #expect(result.displayTitle == "Dokument – Beispiel GmbH")
        #expect(result.issues.contains("DOCUMENT_STRUCTURE_AMBIGUOUS"))
    }

    @Test func literalProseCannotBypassTheAcceptanceBoundary() {
        let quote = "Betreff: \(screenshotFragment)"
        let pages = [BaseAnalysisPage(number: 1, text: "Vertrag\n\(quote)")]
        let proposed = BaseDocumentOverview(pages: [1], kind: .contract,
            kindEvidence: .init(role: .documentType, value: "contract", page: 1, quote: "Vertrag", origin: .documentHeading),
            subject: .init(role: .subject, value: screenshotFragment, page: 1, quote: quote), title: screenshotFragment)
        let card = BaseAnalysisPipeline.finalize([proposed], pages: pages).documents[0]
        #expect(card.title == "Vertrag")
        #expect(card.subject == nil)
        #expect(card.issues.contains("UNSUPPORTED_SUBJECT"))
    }

    @Test func freshImportKeepsOriginalFilenameSeparateFromNeutralAndGeneratedTitles() async throws {
        try await baseStore { root, store in
            let file = root.appendingPathComponent("Misleading Insurance AG.pdf")
            try Data("synthetic".utf8).write(to: file)
            let staged = try await store.stage(file: file).document
            #expect(staged.title == DocumentTitlePolicy.fallback)
            #expect(staged.generatedTitle == DocumentTitlePolicy.fallback)
            #expect(staged.manualTitle == nil)
            #expect(staged.sourceName == file.lastPathComponent)
        }
        try await titleStore(text: screenshotFragment) { _, _, doc in
            #expect(doc.title == DocumentTitlePolicy.fallback)
            #expect(doc.generatedTitle == doc.title && doc.manualTitle == nil)
            #expect(doc.sourceName == "Scan_001.pdf")
        }
    }

    @Test func freshOCRUpdatesAnExistingNeutralTitleWithoutChangingTheOriginal() async throws {
        try await baseStore { root, store in
            let file = root.appendingPathComponent("Scan_001.pdf")
            let original = Data("synthetic title source".utf8)
            try original.write(to: file)
            let first = try await LocalImportService(store: store, ocr: TitleOCR(text: "Hinweis zur Prüfung"))
                .importFile(file)
            let before = try #require(try await store.document(id: first.documentID))
            #expect(before.title == DocumentTitlePolicy.fallback)
            let candidate = TitleOCR(text: "Versicherungsschein\nAussteller: Beispiel GmbH\nHinweis zur Prüfung")
            let preserving = try EvidencePreservingLocalOCR(document: before, candidate: candidate)
            _ = try await LocalImportService(store: store, ocr: preserving).retry(documentID: before.id)
            let after = try #require(try await store.document(id: before.id))
            #expect(after.title == "Versicherungsschein – Beispiel GmbH")
            #expect(after.generatedTitle == after.title && after.manualTitle == nil)
            #expect(after.id == before.id && after.localImport?.contentHash == before.localImport?.contentHash)
            #expect(try Data(contentsOf: file) == original)
        }
    }

    @Test(arguments: [true, false])
    func titleRefreshPreservesAllOtherDataAndGrantBytes(_ enabled: Bool) async throws {
        try await titleStore(text: "Vertrag\nBetreff: \(screenshotFragment)\nAussteller: Beispiel GmbH") { root, store, imported in
            // Reproduce a legacy generated title, including the literal old evidence.
            let quote = "Betreff: \(screenshotFragment)"
            var legacy = try json(imported)
            var analysis = try #require(legacy["baseAnalysis"] as? [String: Any])
            var cards = try #require(analysis["documents"] as? [[String: Any]])
            cards[0]["title"] = screenshotFragment
            cards[0]["subject"] = ["role": "subject", "value": screenshotFragment, "page": 1, "quote": quote, "origin": "explicitLabel"]
            analysis["documents"] = cards; legacy["baseAnalysis"] = analysis
            legacy["title"] = screenshotFragment
            legacy.removeValue(forKey: "generatedTitle"); legacy.removeValue(forKey: "manualTitle")
            try JSONSerialization.data(withJSONObject: [legacy], options: [.sortedKeys]).write(to: store.snapshotURL)
            let before = try #require(try await store.documents().first)
            let profileURL = root.appendingPathComponent("profile.json")
            let profiles = FileMCPProfileSource(url: profileURL)
            try profiles.save(MCPAccessProfile(vaultPath: store.snapshotURL.path, allowedDocumentIDs: [before.id], enabled: enabled, acknowledgedCloudDisclosure: true))
            let grant = try Data(contentsOf: profileURL)
            let originalURL = try await store.original(for: before.id)
            let original = try Data(contentsOf: originalURL)
            let after = try await LocalBaseAnalysisService(store: store).regenerateTitle(documentID: before.id)
            #expect(after.title == "Vertrag – Beispiel GmbH")
            #expect(after.generatedTitle == after.title && after.manualTitle == nil)
            #expect(try nonTitleData(after) == nonTitleData(before))
            #expect(after.baseAnalysis == before.baseAnalysis)
            #expect(after.ocrText == before.ocrText)
            #expect(try Data(contentsOf: profileURL) == grant)
            #expect(try Data(contentsOf: originalURL) == original)
            #expect(try await store.documents().count == 1)
            #expect(try await store.documents().first == after)
            let snapshot = try Data(contentsOf: store.snapshotURL)
            let repeated = try await LocalBaseAnalysisService(store: store).regenerateTitle(documentID: before.id)
            #expect(repeated == after)
            #expect(try Data(contentsOf: store.snapshotURL) == snapshot)
            // Paused and active authorizations remain usable in exactly their prior scope.
            let runtime = ReadOnlyMCPRuntime(profiles: profiles)
            if enabled { #expect(try await runtime.list().items.count == 1) }
            else { await #expect(throws: MCPAccessError.notAuthorized) { try await runtime.list() } }
        }
    }

    @Test func manualOverrideSurvivesRetitleReanalysisAndReloadAndCanBeReset() async throws {
        try await titleStore(text: "Versicherungsschein\nAussteller: Beispiel GmbH") { _, store, doc in
            // Even a manual value equal to the generated title remains explicitly manual.
            let edited = try await store.saveManualTitle(doc.title, expected: doc)
            #expect(edited.manualTitle == doc.title)
            var refreshed = try await LocalBaseAnalysisService(store: store).regenerateTitle(documentID: doc.id)
            #expect(refreshed.manualTitle == doc.title)
            refreshed = try await store.saveManualTitle("Mein eigener Titel", expected: refreshed)
            let analyzed = try await LocalBaseAnalysisService(store: store).analyze(documentID: doc.id)
            #expect(analyzed.title == "Mein eigener Titel")
            #expect(analyzed.manualTitle == "Mein eigener Titel")
            #expect(analyzed.generatedTitle == doc.generatedTitle)
            #expect(try await store.documents().first == analyzed)
            let reset = try await store.saveManualTitle(nil, expected: analyzed)
            #expect(reset.title == doc.generatedTitle)
            #expect(reset.manualTitle == nil && reset.sourceName == doc.sourceName)
        }
    }

    @Test func ambiguousLegacyManualTitleIsPreserved() async throws {
        try await titleStore(text: "Rechnung") { _, store, doc in
            var legacy = try json(doc)
            legacy["title"] = "Meine alte Bezeichnung"
            legacy.removeValue(forKey: "generatedTitle"); legacy.removeValue(forKey: "manualTitle")
            try JSONSerialization.data(withJSONObject: [legacy]).write(to: store.snapshotURL)
            let after = try await LocalBaseAnalysisService(store: store).regenerateTitle(documentID: doc.id)
            #expect(after.title == "Meine alte Bezeichnung")
            #expect(after.manualTitle == "Meine alte Bezeichnung")
            #expect(after.generatedTitle == "Rechnung")
        }
    }

    @Test(arguments: ["Ohne Titel", DocumentTitlePolicy.fallback, "Dokument – Aussteller unbekannt"])
    func legacyPlaceholderIsReplacedByFreshAnalysis(_ placeholder: String) async throws {
        try await titleStore(text: "Versicherungsschein\nAussteller: Beispiel GmbH") { _, store, doc in
            var legacy = try json(doc)
            legacy["title"] = placeholder
            legacy.removeValue(forKey: "generatedTitle")
            legacy.removeValue(forKey: "manualTitle")
            try JSONSerialization.data(withJSONObject: [legacy]).write(to: store.snapshotURL)
            _ = try await LocalImportService(store: store,
                ocr: TitleOCR(text: "Versicherungsschein\nAussteller: Beispiel GmbH"))
                .retry(documentID: doc.id)
            let refreshed = try #require(try await store.document(id: doc.id))
            #expect(refreshed.title == "Versicherungsschein – Beispiel GmbH")
            #expect(refreshed.generatedTitle == refreshed.title)
            #expect(refreshed.manualTitle == nil)
        }
    }

    @Test(arguments: ["Scan_001", "Scan_001.pdf"])
    func legacyFilenameDoesNotBecomeAManualOverride(_ filename: String) async throws {
        try await titleStore(text: "Versicherungsschein\nAussteller: Beispiel GmbH") { _, store, doc in
            var legacy = try json(doc)
            legacy["title"] = filename
            legacy.removeValue(forKey: "generatedTitle")
            legacy.removeValue(forKey: "manualTitle")
            try JSONSerialization.data(withJSONObject: [legacy]).write(to: store.snapshotURL)
            let before = try #require(try await store.document(id: doc.id))
            let refreshed = try await LocalBaseAnalysisService(store: store).regenerateTitle(documentID: doc.id)
            #expect(refreshed.title == "Versicherungsschein – Beispiel GmbH")
            #expect(refreshed.generatedTitle == refreshed.title && refreshed.manualTitle == nil)
            #expect(try nonTitleData(refreshed) == nonTitleData(before))
        }
    }

    @Test func explicitlyChosenFilenameRemainsManualUntilReset() async throws {
        try await titleStore(text: "Versicherungsschein") { _, store, doc in
            let manual = try await store.saveManualTitle(doc.sourceName, expected: doc)
            let refreshed = try await LocalBaseAnalysisService(store: store).regenerateTitle(documentID: doc.id)
            #expect(refreshed.title == manual.title && refreshed.manualTitle == doc.sourceName)
            #expect(refreshed.generatedTitle == "Versicherungsschein")
            let reset = try await store.saveManualTitle(nil, expected: refreshed)
            #expect(reset.title == "Versicherungsschein" && reset.manualTitle == nil)
            #expect(try nonTitleData(reset) == nonTitleData(manual))
        }
    }

    @Test(arguments: ["Betreff: Fahrradreparatur", "Gegenstand: Fahrradreparatur", "Leistung: Fahrradreparatur"])
    func verifiedSubjectProvidesATitleWithoutInventingAnIssuer(_ text: String) async throws {
        let result = try await LocalRuleBasedDocumentAnalyzer().analyze(pages: [.init(number: 1, text: text)])
        #expect(result.displayTitle == "Fahrradreparatur")
        #expect(result.documents.first?.subject?.quote == text)
        #expect(result.documents.first?.issuer == nil)
    }

    @Test func nativeNameUsesCurrentEvidenceWithoutRewritingTheStoredFallback() async throws {
        try await titleStore(text: "Gegenstand: Fahrradreparatur") { root, store, doc in
            let legacy = try await store.saveGeneratedTitle("Dokument – Aussteller unbekannt", expected: doc)
            let profiles = FileMCPProfileSource(url: root.appendingPathComponent("profile.json"))
            try profiles.save(MCPAccessProfile(vaultPath: store.snapshotURL.path, allowedDocumentIDs: [doc.id], enabled: true, acknowledgedCloudDisclosure: true))
            let snapshot = try Data(contentsOf: store.snapshotURL)
            let grant = try Data(contentsOf: root.appendingPathComponent("profile.json"))
            let name = LocalDocumentName(legacy)
            #expect(name.value == "Fahrradreparatur" && !name.usesFilename)
            #expect(name.automaticTitle == "Fahrradreparatur")
            #expect(try Data(contentsOf: store.snapshotURL) == snapshot)
            #expect(try Data(contentsOf: root.appendingPathComponent("profile.json")) == grant)
            #expect(try await store.document(id: doc.id) == legacy)

            var changed = legacy
            changed.ocrText += "\nEine neue Textfassung."
            #expect(changed.currentBaseAnalysis == nil)
            #expect(LocalDocumentName(changed).value == "Scan_001")
            #expect(LocalDocumentName(changed).usesFilename)
            var originalChanged = legacy
            originalChanged.localImport?.originalState = .changed
            #expect(LocalDocumentName(originalChanged).usesFilename)
        }
    }

    @Test func legacyAutomaticTitleWithoutSeparateProvenanceUsesStoredAnalysisMatch() async throws {
        try await titleStore(text: "Versicherungsschein") { _, store, doc in
            var legacy = try json(doc)
            let old = "Versicherungsschein – Aussteller unbekannt"
            legacy["title"] = old
            legacy.removeValue(forKey: "generatedTitle")
            legacy.removeValue(forKey: "manualTitle")
            var analysis = try #require(legacy["baseAnalysis"] as? [String: Any])
            var cards = try #require(analysis["documents"] as? [[String: Any]])
            cards[0]["title"] = old
            analysis["documents"] = cards
            legacy["baseAnalysis"] = analysis
            try JSONSerialization.data(withJSONObject: [legacy]).write(to: store.snapshotURL)
            let source = try #require(try await store.document(id: doc.id))
            let snapshot = try Data(contentsOf: store.snapshotURL)
            #expect(LocalDocumentName(source).value == "Versicherungsschein")
            #expect(!LocalDocumentName(source).usesFilename)
            #expect(try Data(contentsOf: store.snapshotURL) == snapshot)
            let refreshed = try await LocalBaseAnalysisService(store: store).regenerateTitle(documentID: doc.id)
            #expect(refreshed.title == "Versicherungsschein" && refreshed.manualTitle == nil)
            #expect(try nonTitleData(refreshed) == nonTitleData(source))
        }
    }

    @Test func concurrentManualEditOrOCRChangeRejectsStaleTitleCommit() async throws {
        try await titleStore(text: "Rechnung") { _, store, doc in
            let edited = try await store.saveManualTitle("Eigener Titel", expected: doc)
            await #expect(throws: LocalImportError.staleAttempt) {
                try await store.saveGeneratedTitle("Neuer Titel", expected: doc)
            }
            #expect(try await store.documents().first == edited)
            var changed = edited; changed.ocrText += "\nNeue Belegzeile"
            try writeTitleDocuments([changed], store: store)
            await #expect(throws: LocalImportError.staleAttempt) {
                try await store.saveGeneratedTitle("Neuer Titel", expected: edited)
            }
            #expect(try await store.documents().first == changed)
        }
    }

    @Test func failedAnalysisOrChangedOriginalDoesNotWrite() async throws {
        try await titleStore(text: "Rechnung") { _, store, doc in
            let snapshot = try Data(contentsOf: store.snapshotURL)
            await #expect(throws: TitleAnalysisFailure.self) {
                try await LocalBaseAnalysisService(store: store, analyzer: FailingTitleAnalyzer()).regenerateTitle(documentID: doc.id)
            }
            #expect(try Data(contentsOf: store.snapshotURL) == snapshot)
            var changed = doc; changed.localImport?.originalState = .changed
            try writeTitleDocuments([changed], store: store)
            let changedSnapshot = try Data(contentsOf: store.snapshotURL)
            let preview = try #require(try await LocalBaseAnalysisService(store: store).previewTitles(limit: 1).first)
            #expect(preview.method == "sourceChanged")
            #expect(preview.before == preview.after)
            #expect(preview.historicalSuggestion == doc.generatedTitle)
            #expect(try Data(contentsOf: store.snapshotURL) == changedSnapshot)
            await #expect(throws: LocalImportError.staleAttempt) {
                try await LocalBaseAnalysisService(store: store).regenerateTitle(documentID: doc.id)
            }
            #expect(try Data(contentsOf: store.snapshotURL) == changedSnapshot)
        }
    }

    @Test(arguments: [LocalImportState.queued, .recognizing])
    func runningImportPreventsTitleMaintenance(_ state: LocalImportState) async throws {
        try await titleStore(text: "Rechnung") { _, store, doc in
            var busy = doc; busy.localImport?.state = state
            try writeTitleDocuments([busy], store: store)
            let snapshot = try Data(contentsOf: store.snapshotURL)
            await #expect(throws: LocalImportError.workerBusy) {
                try await LocalBaseAnalysisService(store: store).regenerateTitle(documentID: doc.id)
            }
            #expect(try Data(contentsOf: store.snapshotURL) == snapshot)
        }
    }

    @Test func sqliteTitleMaintenanceRetainsOtherRowsEvidenceAndManualOverrides() async throws {
        try await baseStore { root, _ in
            let store = try LocalDocumentStore.createSQLite(at: root.appendingPathComponent("sqlite-vault"))
            let firstFile = root.appendingPathComponent("one.pdf")
            let secondFile = root.appendingPathComponent("two.pdf")
            try Data("first synthetic original".utf8).write(to: firstFile)
            try Data("second synthetic original".utf8).write(to: secondFile)
            let importer = LocalImportService(store: store, ocr: TitleOCR(text: "Versicherungsschein\nAussteller: Beispiel GmbH"))
            let firstID = try await importer.importFile(firstFile).documentID
            let secondID = try await importer.importFile(secondFile).documentID
            let first = try #require(try await store.document(id: firstID))
            let second = try #require(try await store.document(id: secondID))
            let edited = try await store.saveManualTitle("Eigener SQLite-Titel", expected: first)
            let refreshed = try await LocalBaseAnalysisService(store: store).regenerateTitle(documentID: firstID)
            #expect(refreshed.title == "Eigener SQLite-Titel")
            #expect(refreshed.manualTitle == refreshed.title)
            #expect(refreshed.generatedTitle == "Versicherungsschein – Beispiel GmbH")
            #expect(try nonTitleData(refreshed) == nonTitleData(first))
            #expect(try await store.document(id: secondID) == second)
            #expect(try await store.documents().count == 2)
            await #expect(throws: LocalImportError.staleAttempt) {
                try await store.saveGeneratedTitle("Veralteter Titel", expected: first)
            }
            let reset = try await store.saveManualTitle(nil, expected: edited)
            #expect(reset.title == first.generatedTitle && reset.manualTitle == nil)
            #expect(try await LocalDocumentStore(root: store.root).document(id: firstID) == reset)
        }
    }

    @Test func unavailableTextHasANeutralFallbackWithoutDiscardingStoredEvidence() async throws {
        try await titleStore(text: "Rechnung") { _, store, doc in
            var changed = doc; changed.ocrText = ""; changed.pageCount = nil
            try writeTitleDocuments([changed], store: store)
            let refreshed = try await LocalBaseAnalysisService(store: store).regenerateTitle(documentID: doc.id)
            #expect(refreshed.title == DocumentTitlePolicy.fallback)
            #expect(try nonTitleData(refreshed) == nonTitleData(changed))
        }
    }
}

private struct TitleOCR: LocalDocumentOCR {
    let text: String
    func recognize(file: URL, progress: @escaping @Sendable (LocalImportProgress) -> Void) async throws -> LocalOCRResult {
        .init(pages: [.init(info: .init(page: 1, method: .embeddedText), text: text)])
    }
}
private struct TitleAnalysisFailure: Error {}
private struct FailingTitleAnalyzer: DocumentBaseAnalyzing {
    func analyze(pages: [BaseAnalysisPage]) async throws -> DocumentBaseAnalysis { throw TitleAnalysisFailure() }
}
private func titleStore(text: String, body: (URL, LocalDocumentStore, VaultDocument) async throws -> Void) async throws {
    try await baseStore { root, store in
        let file = root.appendingPathComponent("Scan_001.pdf")
        try Data("synthetic title source".utf8).write(to: file)
        _ = try await LocalImportService(store: store, ocr: TitleOCR(text: text)).importFile(file)
        try await body(root, store, #require(try await store.documents().first))
    }
}
private func json(_ doc: VaultDocument) throws -> [String: Any] {
    let encoder = JSONEncoder(); encoder.dateEncodingStrategy = .iso8601
    return try #require(JSONSerialization.jsonObject(with: encoder.encode(doc)) as? [String: Any])
}
private func nonTitleData(_ doc: VaultDocument) throws -> Data {
    var object = try json(doc)
    for key in ["title", "generatedTitle", "manualTitle"] { object.removeValue(forKey: key) }
    return try JSONSerialization.data(withJSONObject: object, options: [.sortedKeys])
}
private func writeTitleDocuments(_ docs: [VaultDocument], store: LocalDocumentStore) throws {
    let encoder = JSONEncoder(); encoder.dateEncodingStrategy = .iso8601
    try encoder.encode(docs).write(to: store.snapshotURL, options: [.atomic])
}
