import Foundation
import VauldyDocumentIntelligence

/// A read-only name for native administration. A filename is a labelled display
/// fallback, never issuer evidence. This projection is not an MCP output DTO.
public struct LocalDocumentName: Equatable, Sendable {
    public let value: String
    public let usesFilename: Bool
    public let automaticTitle: String?

    /// Order by the visible name, resolving saved evidence once per document.
    public static func sorted(_ documents: [VaultDocument]) -> [VaultDocument] {
        documents.map { (document: $0, name: Self($0).value, id: $0.id.uuidString) }
            .sorted { lhs, rhs in
                let comparison = lhs.name.localizedStandardCompare(rhs.name)
                return comparison == .orderedSame ? lhs.id < rhs.id : comparison == .orderedAscending
            }
            .map { $0.document }
    }

    public init(_ document: VaultDocument) {
        let stored = document.title.trimmingCharacters(in: .whitespacesAndNewlines)
        let legacyAutomatic = Self.isLegacyAutomatic(document)
        let automatic = document.generatedTitle ?? (legacyAutomatic ? stored : nil)
        let candidate = automatic.map(DocumentTitlePolicy.removingLegacyMissingIssuer)
        let useful = candidate.flatMap { DocumentTitlePolicy.isNeutralTitle($0) ? nil : $0 }
        let automaticWasFilename = automatic.map { Self.isFilename($0, of: document) } ?? false

        // Reuse only source-bound, revalidated saved evidence. This does not read
        // originals, rerun OCR/analyzers, save metadata or alter a grant.
        if automatic != nil && (useful == nil || automaticWasFilename) {
            if let analysis = document.currentBaseAnalysis,
               analysis.status != .failed, analysis.status != .unavailable {
                let resolved = document.resolvedTitle(using: analysis).value
                automaticTitle = DocumentTitlePolicy.isNeutralTitle(resolved) ? nil : resolved
            } else {
                automaticTitle = nil
            }
        } else {
            automaticTitle = useful
        }

        if let manual = document.manualTitle {
            value = manual
            usesFilename = false
        } else if (document.generatedTitle == document.title || legacyAutomatic), let automaticTitle {
            value = automaticTitle
            usesFilename = false
        } else if !stored.isEmpty, !legacyAutomatic, document.generatedTitle != document.title {
            // Legacy titles without automatic provenance may be personal names.
            value = stored
            usesFilename = false
        } else if let filename = Self.filename(document.sourceName) {
            value = filename
            usesFilename = true
        } else {
            value = DocumentTitlePolicy.fallback
            usesFilename = false
        }
    }

    static func isLegacyAutomatic(_ document: VaultDocument) -> Bool {
        guard document.manualTitle == nil, document.generatedTitle == nil else { return false }
        return DocumentTitlePolicy.isNeutralTitle(document.title)
            || isFilename(document.title, of: document)
            || document.title == document.baseAnalysis?.displayTitle
    }

    static func isFilename(_ title: String, of document: VaultDocument) -> Bool {
        guard let filename = filename(document.sourceName) else { return false }
        return title == filename || title == URL(fileURLWithPath: document.sourceName).lastPathComponent
    }

    private static func filename(_ sourceName: String) -> String? {
        guard !sourceName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
        let name = URL(fileURLWithPath: sourceName).deletingPathExtension().lastPathComponent
        return name.isEmpty ? nil : name
    }
}
