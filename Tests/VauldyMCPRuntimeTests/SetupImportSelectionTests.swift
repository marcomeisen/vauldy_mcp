import Foundation
import Testing
import VauldyCore
import VauldyDemoDocuments
@testable import VauldyMCPSetup

@Suite("Mixed picker preserves original retention choices")
struct SetupImportSelectionTests {
    @Test func explicitFilesWinOverFolderOverlapWithoutChangingOriginals() throws {
        try fixture { root, a, b in
            let separate = root.appendingPathComponent("explicit.pdf")
            try FileManager.default.copyItem(at: a, to: separate)
            let before = try Data(contentsOf: a)
            let selection = SetupImportSelection(directFiles: [a, separate], folderFiles: [a, b])
            #expect(selection.files == [a, separate, b])
            #expect(isManagedCopy(try selection.storage(for: a)))
            #expect(isManagedCopy(try selection.storage(for: separate)))
            #expect(!isManagedCopy(try selection.storage(for: b)))
            #expect(try Data(contentsOf: a) == before)
            #expect(try Data(contentsOf: separate) == before)
        }
    }

    @Test func symlinkAndNormalisedFolderAliasesKeepTheExplicitFileChoice() throws {
        try fixture { root, a, b in
            let alias = root.appendingPathComponent("a-link.pdf")
            try FileManager.default.createSymbolicLink(at: alias, withDestinationURL: a)
            let normalizedAlias = URL(fileURLWithPath: root.path + "/folder/../folder/a.pdf")
            let selection = SetupImportSelection(directFiles: [a, a], folderFiles: [alias, normalizedAlias, b])
            #expect(selection.files == [a, b])
            #expect(isManagedCopy(try selection.storage(for: a)))
            #expect(isManagedCopy(try selection.storage(for: alias)))
            #expect(isManagedCopy(try selection.storage(for: normalizedAlias)))
            #expect(!isManagedCopy(try selection.storage(for: b)))
            #expect(try alias.resourceValues(forKeys: [.isSymbolicLinkKey]).isSymbolicLink == true)
        }
    }

    @Test func overlappingFoldersDoNotDuplicateSourcesOrCollapseDifferentOriginalFiles() throws {
        try fixture { root, a, b in
            // Both PDFs have identical bytes but are different original files.
            // The import service owns content deduplication, not this UI plan.
            #expect(try Data(contentsOf: a) == Data(contentsOf: b))
            let alias = root.appendingPathComponent("another-a.pdf")
            try FileManager.default.createSymbolicLink(at: alias, withDestinationURL: a)
            let selection = SetupImportSelection(directFiles: [], folderFiles: [a, b, alias, b])
            #expect(selection.files == [a, b])
            for file in selection.files { #expect(!isManagedCopy(try selection.storage(for: file))) }
            #expect(!isManagedCopy(try selection.storage(for: alias)))
        }
    }

    @Test func retentionDoesNotChangeAfterAliasRetargetingAndUnselectedURLsAreRejected() throws {
        try fixture { root, a, b in
            let alias = root.appendingPathComponent("folder-source.pdf")
            try FileManager.default.createSymbolicLink(at: alias, withDestinationURL: b)
            let selection = SetupImportSelection(directFiles: [a], folderFiles: [alias])
            #expect(selection.files == [a, alias])
            #expect(!isManagedCopy(try selection.storage(for: alias)))
            try FileManager.default.removeItem(at: alias)
            try FileManager.default.createSymbolicLink(at: alias, withDestinationURL: a)
            // The storage policy is frozen. The importer must separately reject
            // or revalidate a changed source; the UI cannot turn it into a copy.
            #expect(!isManagedCopy(try selection.storage(for: alias)))
            #expect(isManagedCopy(try selection.storage(for: a)))
            #expect(throws: SetupImportSelection.SelectionError.unselectedFile) {
                try selection.storage(for: b)
            }
            #expect(throws: SetupImportSelection.SelectionError.unselectedFile) {
                try selection.storage(for: URL(string: "https://example.invalid/document.pdf")!)
            }
        }
    }
}

private func isManagedCopy(_ storage: LocalOriginalStorage) -> Bool {
    if case .managedCopy = storage { return true }
    return false
}

private func fixture(_ body: (URL, URL, URL) throws -> Void) throws {
    let root = FileManager.default.temporaryDirectory.appendingPathComponent("vauldy-mixed-picker-test-\(UUID())")
    let folder = root.appendingPathComponent("folder")
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: root) }
    let a = folder.appendingPathComponent("a.pdf"), b = folder.appendingPathComponent("b.pdf")
    try ExampleDocument.writePDF(to: a)
    try FileManager.default.copyItem(at: a, to: b)
    try body(root, a, b)
}
