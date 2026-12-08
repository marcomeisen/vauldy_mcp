import Foundation
import Testing
@testable import VauldyCore
import VauldyDocumentIntelligence
@testable import VauldyMCPSetup

@Suite("Document names in the setup list")
struct SetupDocumentNameTests {
    @Test func neutralGeneratedTitleShowsLabeledFilenameFallback() {
        let document = VaultDocument(title: DocumentTitlePolicy.fallback,
                                     sourceName: "Passender Dokumenttitel.pdf")
        #expect(SetupDocumentName.usesFilename(document))
        #expect(SetupDocumentName.display(document) == "Passender Dokumenttitel")
    }

    @Test func confirmedAndManuallyChosenTitlesRemainVisible() {
        let automatic = VaultDocument(title: "Versicherungsschein – Beispiel GmbH",
                                      sourceName: "Scan_001.pdf")
        #expect(!SetupDocumentName.usesFilename(automatic))
        #expect(SetupDocumentName.display(automatic) == automatic.title)

        var manual = VaultDocument(title: DocumentTitlePolicy.fallback,
                                   sourceName: "Scan_002.pdf")
        manual.setManualTitle("Eigene Bezeichnung")
        #expect(!SetupDocumentName.usesFilename(manual))
        #expect(SetupDocumentName.display(manual) == "Eigene Bezeichnung")
    }

    @Test(arguments: ["Dokument – Aussteller unbekannt", "Dokument", "Ohne Titel", "Freigegebenes Dokument", ""])
    func legacyNeutralNamesUseTheSameClearlyMarkedFilenameFallback(_ title: String) {
        let document = VaultDocument(title: title, sourceName: "/synthetic/folder/Scan_001.pdf")
        #expect(SetupDocumentName.display(document) == "Scan_001")
        #expect(SetupDocumentName.usesFilename(document))
    }

    @Test func oldAutomaticNamesKeepUsefulPartsWithoutMissingIssuerPlaceholder() {
        for (old, expected) in [("Rechnung – Aussteller unbekannt", "Rechnung"),
                                ("Versicherungsschein – Hausrat – Aussteller unbekannt – 2025", "Versicherungsschein – Hausrat – 2025")] {
            var document = VaultDocument(title: DocumentTitlePolicy.fallback, sourceName: "Scan_001.pdf")
            document.setGeneratedTitle(old)
            let before = document
            #expect(SetupDocumentName.display(document) == expected)
            #expect(LocalDocumentName(document).automaticTitle == expected)
            #expect(!SetupDocumentName.usesFilename(document))
            #expect(document == before)
            #expect(document.generatedTitle == old)
        }
    }

    @Test(arguments: ["Dokument – Aussteller unbekannt", "Rechnung – Aussteller unbekannt", "Dokument", "Scan_001.pdf"])
    func explicitManualNamesAreNeverReinterpreted(_ title: String) {
        var document = VaultDocument(title: DocumentTitlePolicy.fallback, sourceName: "Scan_001.pdf")
        document.setManualTitle(title)
        #expect(SetupDocumentName.display(document) == title)
        #expect(!SetupDocumentName.usesFilename(document))
    }

    @Test func ambiguousLegacyCustomNamesArePreservedWithoutAutomaticProvenance() {
        let document = VaultDocument(title: "Eigene Ablage – Aussteller unbekannt", sourceName: "Scan_001.pdf")
        #expect(SetupDocumentName.display(document) == document.title)
        #expect(!SetupDocumentName.usesFilename(document))
    }

    @Test func absentSourceNameRemainsNeutralWithoutInventingIssuer() {
        let document = VaultDocument(title: "Dokument – Aussteller unbekannt", sourceName: "")
        #expect(SetupDocumentName.display(document) == "Dokument")
        #expect(!SetupDocumentName.usesFilename(document))
    }

    @Test func visibleNamesDetermineOrderWithStableIDTies() {
        let legacyTitle = "Dokument – Aussteller unbekannt"
        var manual = VaultDocument(id: UUID(uuidString: "00000000-0000-0000-0000-000000000001")!,
                                   title: legacyTitle, sourceName: "Scan_001.pdf")
        manual.setManualTitle("Ablage 2")
        let filename = VaultDocument(id: UUID(uuidString: "00000000-0000-0000-0000-000000000002")!,
                                     title: legacyTitle, sourceName: "Ablage 2.pdf")
        var automatic = VaultDocument(id: UUID(uuidString: "00000000-0000-0000-0000-000000000003")!,
                                      title: legacyTitle, sourceName: "Scan_003.pdf")
        automatic.setGeneratedTitle("Rechnung – Aussteller unbekannt")
        let last = VaultDocument(id: UUID(uuidString: "00000000-0000-0000-0000-000000000004")!,
                                 title: legacyTitle, sourceName: "Zahlung.pdf")
        let input = [last, filename, automatic, manual]
        let expected = [manual, filename, automatic, last]

        #expect(LocalDocumentName.sorted(input) == expected)
        #expect(LocalDocumentName.sorted(Array(input.reversed())) == expected)
        #expect(expected.map { LocalDocumentName($0).value } == ["Ablage 2", "Ablage 2", "Rechnung", "Zahlung"])
    }
}
