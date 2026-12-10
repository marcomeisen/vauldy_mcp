import Darwin
import Foundation

/// Local UI routing only. An ID in this file never authorizes a document, proves
/// a login, or substitutes for the relay's exact profile/revision checks.
/// Reads are cached so rendering the overview does not touch the filesystem.
struct SetupFlowPreferences: Sendable {
    enum Failure: LocalizedError, Equatable {
        case invalidFile, unavailable

        var errorDescription: String? {
            "Die lokale Verbindungszuordnung konnte nicht gespeichert werden. Dokumente und Freigaben bleiben unverändert."
        }
    }

    private struct Snapshot: Codable {
        var version = 1
        var chatGPTRelayProfileIDs: [UUID]
    }

    private static let maximumBytes = 1_000_000
    private static let maximumProfiles = 20_000
    private let root: URL
    private(set) var chatGPTRelayProfileIDs: Set<UUID> = []
    private(set) var hasReadError = false

    init(root: URL) {
        self.root = root.standardizedFileURL
        do { chatGPTRelayProfileIDs = try Self.read(root: self.root) }
        catch { hasReadError = true }
    }

    func isChatGPTRelay(profileID: UUID) -> Bool {
        chatGPTRelayProfileIDs.contains(profileID)
    }

    mutating func markChatGPTRelay(profileID: UUID) throws {
        do {
            try Self.prepare(root: root)
            // Merge under our own small lock; never lock or rewrite an access
            // profile. A second setup process must not lose earlier UI choices.
            let lock = Darwin.open(root.appendingPathComponent("setup-flow.lock").path,
                O_CREAT | O_RDWR | O_NOFOLLOW | O_NONBLOCK | O_CLOEXEC, S_IRUSR | S_IWUSR)
            guard lock >= 0 else { throw Failure.unavailable }
            defer { Darwin.close(lock) }
            var lockInfo = stat()
            guard fstat(lock, &lockInfo) == 0, lockInfo.st_mode & S_IFMT == S_IFREG,
                  lockInfo.st_nlink == 1 else { throw Failure.invalidFile }
            guard flock(lock, LOCK_EX | LOCK_NB) == 0 else { throw Failure.unavailable }
            defer { flock(lock, LOCK_UN) }
            var ids = try Self.read(root: root)
            ids.insert(profileID)
            guard ids.count <= Self.maximumProfiles else { throw Failure.invalidFile }
            let snapshot = Snapshot(chatGPTRelayProfileIDs: ids.sorted { $0.uuidString < $1.uuidString })
            let encoder = JSONEncoder(); encoder.outputFormatting = [.sortedKeys]
            try Self.write(try encoder.encode(snapshot), root: root)
            chatGPTRelayProfileIDs = ids
            hasReadError = false
        } catch {
            // An unreadable/changed file is never silently replaced with a
            // guessed association, and stale cached associations are dropped.
            chatGPTRelayProfileIDs = []
            hasReadError = true
            throw error
        }
    }

    private static func prepare(root: URL) throws {
        var info = stat()
        if Darwin.lstat(root.path, &info) == 0 {
            guard info.st_mode & S_IFMT == S_IFDIR else { throw Failure.invalidFile }
        } else {
            guard errno == ENOENT else { throw Failure.unavailable }
            try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true,
                attributes: [.posixPermissions: 0o700])
        }
    }

    private static func read(root: URL) throws -> Set<UUID> {
        var rootInfo = stat()
        if Darwin.lstat(root.path, &rootInfo) != 0 {
            guard errno == ENOENT else { throw Failure.unavailable }
            return []
        }
        guard rootInfo.st_mode & S_IFMT == S_IFDIR else { throw Failure.invalidFile }
        let url = root.appendingPathComponent("setup-flow.json")
        let descriptor = Darwin.open(url.path, O_RDONLY | O_NOFOLLOW | O_NONBLOCK | O_CLOEXEC)
        if descriptor < 0 {
            guard errno == ENOENT else { throw Failure.invalidFile }
            return []
        }
        let handle = FileHandle(fileDescriptor: descriptor, closeOnDealloc: true)
        defer { try? handle.close() }
        var info = stat()
        guard fstat(descriptor, &info) == 0, info.st_mode & S_IFMT == S_IFREG,
              info.st_size <= off_t(maximumBytes) else { throw Failure.invalidFile }
        let data = try handle.read(upToCount: maximumBytes + 1) ?? Data()
        guard data.count <= maximumBytes,
              let snapshot = try? JSONDecoder().decode(Snapshot.self, from: data),
              snapshot.version == 1, snapshot.chatGPTRelayProfileIDs.count <= maximumProfiles else {
            throw Failure.invalidFile
        }
        let ids = Set(snapshot.chatGPTRelayProfileIDs)
        guard ids.count == snapshot.chatGPTRelayProfileIDs.count else { throw Failure.invalidFile }
        return ids
    }

    private static func write(_ data: Data, root: URL) throws {
        guard data.count <= maximumBytes else { throw Failure.invalidFile }
        let temporary = root.appendingPathComponent(".setup-flow-\(UUID()).tmp")
        let descriptor = Darwin.open(temporary.path,
            O_CREAT | O_EXCL | O_WRONLY | O_NOFOLLOW | O_CLOEXEC, S_IRUSR | S_IWUSR)
        guard descriptor >= 0 else { throw Failure.unavailable }
        let handle = FileHandle(fileDescriptor: descriptor, closeOnDealloc: true)
        defer { try? handle.close(); try? FileManager.default.removeItem(at: temporary) }
        guard fchmod(descriptor, S_IRUSR | S_IWUSR) == 0 else { throw Failure.unavailable }
        try handle.write(contentsOf: data)
        try handle.synchronize()
        guard Darwin.rename(temporary.path, root.appendingPathComponent("setup-flow.json").path) == 0 else {
            throw Failure.unavailable
        }
        let directory = Darwin.open(root.path, O_RDONLY | O_DIRECTORY | O_NOFOLLOW | O_CLOEXEC)
        guard directory >= 0 else { throw Failure.unavailable }
        defer { Darwin.close(directory) }
        guard fsync(directory) == 0 else { throw Failure.unavailable }
    }
}
