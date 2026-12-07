import Foundation
import VauldyCore

/// A fixed import plan for a mixed file/folder picker. It changes no file or
/// grant; the importer still validates and opens each original independently.
struct SetupImportSelection: Sendable {
    enum SelectionError: LocalizedError, Equatable {
        case unselectedFile

        var errorDescription: String? {
            "Die Datei gehört nicht zur aktuellen Importauswahl. Bitte wähle sie erneut aus."
        }
    }

    let files: [URL]
    private let storageByURL: [URL: LocalOriginalStorage]

    init(directFiles: [URL], folderFiles: [URL]) {
        var ordered: [URL] = []
        var storageByIdentity: [String: LocalOriginalStorage] = [:]
        var identitiesByURL: [URL: String] = [:]

        // Process explicit files first: the user's choice of an individual
        // file keeps managed-copy semantics even when a folder also finds it.
        for (candidates, storage) in [(directFiles, LocalOriginalStorage.managedCopy),
                                      (folderFiles, LocalOriginalStorage.referenced)] {
            for url in candidates where url.isFileURL {
                let normalized = url.standardizedFileURL
                let identity = normalized.resolvingSymlinksInPath().path
                identitiesByURL[normalized] = identity
                guard storageByIdentity[identity] == nil else { continue }
                ordered.append(url)
                storageByIdentity[identity] = storage
            }
        }

        var assigned: [URL: LocalOriginalStorage] = [:]
        for (url, identity) in identitiesByURL {
            if let storage = storageByIdentity[identity] { assigned[url] = storage }
        }
        files = ordered
        storageByURL = assigned
    }

    /// Only URLs included in this selection can be imported. Lookup uses the
    /// recorded assignment, never a later filesystem/symlink resolution that
    /// could silently switch reference retention to a managed copy or back.
    func storage(for file: URL) throws -> LocalOriginalStorage {
        guard let storage = storageByURL[file.standardizedFileURL] else {
            throw SelectionError.unselectedFile
        }
        return storage
    }
}
