import Foundation
import Testing
@testable import VauldyCore
import VauldyMCPRuntime
@testable import VauldyRelay

private final class GrantRecoveryMemory: RelayCredentialPersistence, @unchecked Sendable {
    private let lock = NSLock()
    private var data: Data
    private var replacementAfterRead: Data?
    private var readCount = 0
    private var writeCount = 0

    init(_ credentials: RelayCredentials) throws { data = try JSONEncoder().encode(credentials) }
    func read(allowUserInteraction: Bool) throws -> Data? {
        lock.lock(); defer { lock.unlock() }
        #expect(!allowUserInteraction)
        readCount += 1
        let observed = data
        if let replacementAfterRead { data = replacementAfterRead; self.replacementAfterRead = nil }
        return observed
    }
    func write(_ value: Data) throws {
        lock.lock(); defer { lock.unlock() }
        data = value; writeCount += 1
    }
    func replace(_ credentials: RelayCredentials, afterNextRead: Bool = false) throws {
        let value = try JSONEncoder().encode(credentials)
        lock.lock(); defer { lock.unlock() }
        if afterNextRead { replacementAfterRead = value } else { data = value }
    }
    var bytes: Data { lock.lock(); defer { lock.unlock() }; return data }
    var reads: Int { lock.lock(); defer { lock.unlock() }; return readCount }
    var writes: Int { lock.lock(); defer { lock.unlock() }; return writeCount }
}

private struct GrantRecoveryFixture {
    let installation: MCPInstallation
    let profile: MCPAccessProfile
    let credentials: RelayCredentials
    let persistence: GrantRecoveryMemory
    var store: RelayCredentialStore { .init(installation: installation, persistence: persistence) }
    var source: FileMCPProfileSource { .init(url: installation.profileURL(profile.connectionID)) }
    var localStore: LocalDocumentStore { .init(root: installation.root.appendingPathComponent("vault")) }
    var service: RelayService { .init(installation: installation) }

    init() throws {
        installation = .init(root: FileManager.default.temporaryDirectory
            .appendingPathComponent("vauldy-relay-grant-recovery-" + UUID().uuidString).resolvingSymlinksInPath())
        let local = LocalDocumentStore(root: installation.root.appendingPathComponent("vault"))
        try local.locked { }
        // Existing missing documents may remain in an exact grant. These tests
        // exercise identity recovery only; they never grant or read new content.
        var profile = MCPAccessProfile(vaultPath: local.snapshotURL.path,
            allowedDocumentIDs: [UUID()], enabled: true, acknowledgedCloudDisclosure: true)
        profile.connectionKind = .oauth; profile.connectionName = "ChatGPT"
        try FileMCPProfileSource(url: installation.profileURL(profile.connectionID)).save(profile)
        self.profile = profile
        var credentials = RelayCredentials(serviceToken: "PRIVATE-synthetic-service")
        credentials.paired = true; credentials.deviceToken = "PRIVATE-synthetic-device"
        credentials.privateKey = Data(repeating: 7, count: 32)
        credentials.profileID = profile.connectionID; credentials.revision = profile.revision
        credentials.profileFingerprint = try RelayCredentials.fingerprint(profile)
        self.credentials = credentials
        persistence = try GrantRecoveryMemory(credentials)
    }

    func response(_ operation: RelayUIRequest.Operation, profileID: UUID? = nil) async -> RelayUIResponse {
        await RelayUIManager.handle(.init(operation, profileID: profileID), store: store) {
            Issue.record("Grant status/recovery must not request interactive keychain authorization")
            return .init(state: .init())
        }
    }
}

@Suite("Unavailable relay grants remain revoked and recovery is identity scoped")
struct RelayGrantRecoveryTests {
    @Test func removedGrantIsReportedWithoutRebindingToAnotherSameNamedProfile() async throws {
        let f = try GrantRecoveryFixture()
        defer { try? FileManager.default.removeItem(at: f.installation.root) }
        var other = f.profile; other.connectionID = UUID()
        let otherSource = FileMCPProfileSource(url: f.installation.profileURL(other.connectionID))
        try otherSource.save(other)
        let otherBytes = try Data(contentsOf: otherSource.url)
        let snapshot = try Data(contentsOf: f.localStore.snapshotURL)
        let archive = try f.installation.removeConnection(f.profile.connectionID, expectedRevision: f.profile.revision)
        let archivedProfile = archive.appendingPathComponent("profile.json")
        let archivedBytes = try Data(contentsOf: archivedProfile), credentialsBefore = f.persistence.bytes
        #expect(try f.installation.profiles().map(\.connectionID) == [other.connectionID])

        let status = await f.response(.status)
        #expect(status.error == nil && status.state.paired && status.state.provisioned && status.state.supportsScopedDisconnect)
        #expect(status.state.grantNeedsUpdate && status.state.grantProfileUnavailable)
        #expect(status.state.profileID == f.profile.connectionID && !status.state.running)
        #expect(throws: RelayFailure.grantUnavailable) { try f.credentials.validatedProfile(installation: f.installation) }

        let start = await f.response(.start)
        #expect(start.error == RelayFailure.grantUnavailable.errorDescription)
        #expect(start.state.paired && start.state.grantProfileUnavailable && !start.state.running)
        #expect(!f.service.stopRequested && !FileManager.default.fileExists(atPath: f.service.root.path))
        #expect(f.persistence.bytes == credentialsBefore && f.persistence.writes == 0)
        #expect(try Data(contentsOf: otherSource.url) == otherBytes)
        #expect(try Data(contentsOf: archivedProfile) == archivedBytes)
        #expect(try Data(contentsOf: f.localStore.snapshotURL) == snapshot)
        #expect(throws: MCPAccessError.notAuthorized) { try f.source.save(f.profile) }
        let encoded = String(decoding: try JSONEncoder().encode(status), as: UTF8.self)
        #expect(!encoded.contains("PRIVATE-") && !encoded.contains("deviceToken") && !encoded.contains("privateKey"))
    }

    @Test(arguments: ["missing", "malformed", "unconfirmed", "foreignID"])
    func unreadableOrForeignGrantNeverBecomesAnEditableBinding(kind: String) async throws {
        let f = try GrantRecoveryFixture()
        defer { try? FileManager.default.removeItem(at: f.installation.root) }
        var changed = f.profile
        switch kind {
        case "missing": try FileManager.default.removeItem(at: f.source.url)
        case "malformed": try Data("{ broken grant".utf8).write(to: f.source.url)
        case "unconfirmed":
            changed.acknowledgedCloudDisclosure = false
            try JSONEncoder().encode(changed).write(to: f.source.url)
        default:
            changed.connectionID = UUID()
            try f.source.save(changed)
            // Even a matching fingerprint cannot make the wrong decoded ID
            // the local grant named by the saved credential.
            var credential = f.credentials
            credential.profileFingerprint = try RelayCredentials.fingerprint(changed)
            try f.persistence.replace(credential)
            #expect(throws: RelayFailure.grantUnavailable) { try credential.validatedProfile(installation: f.installation) }
        }
        let before = f.persistence.bytes, profileBefore = try? Data(contentsOf: f.source.url)
        let status = await f.response(.status)
        #expect(status.error == nil && status.state.grantProfileUnavailable && status.state.grantNeedsUpdate)
        #expect(status.state.profileID == f.profile.connectionID)
        let started = await f.response(.start)
        #expect(started.error == RelayFailure.grantUnavailable.errorDescription)
        #expect(!started.state.running && f.persistence.bytes == before && f.persistence.writes == 0)
        #expect((try? Data(contentsOf: f.source.url)) == profileBefore)
        #expect(!FileManager.default.fileExists(atPath: f.service.root.path))
    }

    @Test func changedExistingGrantCanBeReconfirmedWithoutReplacingSavedIdentity() async throws {
        let f = try GrantRecoveryFixture()
        defer { try? FileManager.default.removeItem(at: f.installation.root) }
        var changed = f.profile; changed.revision = UUID(); changed.connectionName = "Meine Dokumente"
        try f.source.save(changed)
        let bytes = try Data(contentsOf: f.source.url)
        let status = await f.response(.status)
        #expect(status.error == nil && status.state.grantNeedsUpdate && !status.state.grantProfileUnavailable)
        #expect(status.state.supportsGrantUpdate && status.state.profileID == changed.connectionID)
        let started = await f.response(.start)
        #expect(started.error == RelayFailure.changedGrant.errorDescription && !started.state.running)
        #expect(try Data(contentsOf: f.source.url) == bytes)
        #expect(f.persistence.writes == 0)

        let updated = try f.store.updateGrant(profileID: changed.connectionID, expectedRevision: changed.revision,
            expectedFingerprint: changed.disclosureFingerprint(), ids: changed.allowedDocumentIDs,
            digest: LocalInventoryFingerprint.snapshot(f.localStore.snapshotURL), expectedDeviceToken: f.credentials.deviceToken)
        #expect(updated.deviceToken == f.credentials.deviceToken && updated.privateKey == f.credentials.privateKey)
        #expect(updated.profileID == f.credentials.profileID && updated.serviceToken == f.credentials.serviceToken && updated.paired)
        #expect(try f.source.load().allowedDocumentIDs == changed.allowedDocumentIDs)
        #expect(try updated.validatedProfile(installation: f.installation) == f.source.url)
        let repaired = await f.response(.status)
        #expect(repaired.error == nil && !repaired.state.grantNeedsUpdate && !repaired.state.grantProfileUnavailable)
    }

    @Test func staleRecoveryDisconnectDoesNotStopOrClearAnotherProfile() async throws {
        let f = try GrantRecoveryFixture()
        defer { try? FileManager.default.removeItem(at: f.installation.root) }
        let before = f.persistence.bytes, profileBefore = try Data(contentsOf: f.source.url)
        let response = await f.response(.disconnect, profileID: UUID())
        #expect(response.error == RelayFailure.changedSignIn.errorDescription)
        #expect(response.state.paired && response.state.profileID == f.profile.connectionID)
        #expect(f.persistence.reads == 1 && f.persistence.writes == 0 && f.persistence.bytes == before)
        #expect(!f.service.stopRequested && !FileManager.default.fileExists(atPath: f.service.root.path))
        #expect(try Data(contentsOf: f.source.url) == profileBefore)
    }

    @Test func replacementBetweenInitialReadAndStopIsNotDisconnected() async throws {
        let f = try GrantRecoveryFixture()
        defer { try? FileManager.default.removeItem(at: f.installation.root) }
        var replacement = f.credentials
        replacement.profileID = UUID(); replacement.deviceToken = "PRIVATE-replacement-device"
        try f.persistence.replace(replacement, afterNextRead: true)
        let response = await f.response(.disconnect, profileID: f.profile.connectionID)
        #expect(response.error == RelayFailure.changedSignIn.errorDescription)
        #expect(!f.service.stopRequested && f.persistence.writes == 0)
        let saved = try #require(try f.store.load())
        #expect(saved.deviceToken == replacement.deviceToken && saved.profileID == replacement.profileID && saved.paired)
    }

    @Test(arguments: ["device", "profile"])
    func replacementWhileRemoteDisconnectIsPendingCannotBeCleared(kind: String) throws {
        let f = try GrantRecoveryFixture()
        defer { try? FileManager.default.removeItem(at: f.installation.root) }
        _ = try f.store.prepareDisconnect(expected: f.credentials, expectedProfileID: f.profile.connectionID)
        #expect(f.service.stopRequested)
        var replacement = f.credentials
        if kind == "device" { replacement.deviceToken = "PRIVATE-replacement-device" }
        else { replacement.profileID = UUID() }
        try f.persistence.replace(replacement)
        let before = f.persistence.bytes
        #expect(throws: RelayFailure.changedSignIn) {
            try f.store.clearDevice(expected: f.credentials)
        }
        #expect(f.persistence.bytes == before && f.persistence.writes == 0)
    }

    @Test func exactCompletedDisconnectRetainsProvisioningAndDoesNotAlterLocalGrant() throws {
        let f = try GrantRecoveryFixture()
        defer { try? FileManager.default.removeItem(at: f.installation.root) }
        let before = try Data(contentsOf: f.source.url)
        _ = try f.store.prepareDisconnect(expected: f.credentials, expectedProfileID: f.profile.connectionID)
        try f.store.clearDevice(expected: f.credentials)
        let saved = try #require(try f.store.load())
        #expect(saved.serviceToken == f.credentials.serviceToken)
        #expect(!saved.paired && saved.profileID == nil && saved.deviceToken == nil && saved.privateKey == nil)
        #expect(try Data(contentsOf: f.source.url) == before)
    }

    @Test(arguments: ["pending", "provisioned"])
    func newlyCompletedOrCreatedLoginIsNotClearedByAnEarlierDisconnect(kind: String) throws {
        let f = try GrantRecoveryFixture()
        defer { try? FileManager.default.removeItem(at: f.installation.root) }
        var observed = f.credentials
        if kind == "pending" { observed.paired = false; observed.pairID = "old-pending-attempt" }
        else { observed = RelayCredentials(serviceToken: f.credentials.serviceToken) }
        try f.persistence.replace(observed)
        _ = try f.store.prepareDisconnect(expected: observed, expectedProfileID: observed.profileID)
        try f.persistence.replace(f.credentials)
        let completed = f.persistence.bytes
        #expect(throws: RelayFailure.changedSignIn) { try f.store.clearDevice(expected: observed) }
        #expect(f.persistence.bytes == completed && f.persistence.writes == 0)
    }

    @Test func olderStatusDoesNotInventUnavailableGrantEvidence() throws {
        let legacy = Data("{\"provisioned\":true,\"paired\":true,\"grantNeedsUpdate\":true,\"running\":false}".utf8)
        let decoded = try JSONDecoder().decode(RelayUIState.self, from: legacy)
        #expect(decoded.grantNeedsUpdate && !decoded.grantProfileUnavailable && !decoded.supportsScopedDisconnect)
    }
}
