import Foundation
import Testing
import VauldyMCPRuntime
@testable import VauldyRelay

private final class PendingSignInMemory: RelayCredentialPersistence, @unchecked Sendable {
    private let lock = NSLock()
    private var data: Data
    private var readCount = 0
    private var writeCount = 0
    private var afterInitialRead: Data?

    init(_ credentials: RelayCredentials) throws {
        data = try JSONEncoder().encode(credentials)
    }

    func read(allowUserInteraction: Bool) throws -> Data? {
        lock.lock(); defer { lock.unlock() }
        #expect(!allowUserInteraction)
        let observed = data
        readCount += 1
        if readCount == 1, let replacement = afterInitialRead { data = replacement }
        return observed
    }

    func write(_ value: Data) throws {
        lock.lock(); defer { lock.unlock() }
        data = value
        writeCount += 1
    }

    func replace(_ credentials: RelayCredentials, afterFirstRead: Bool = false) throws {
        let replacement = try JSONEncoder().encode(credentials)
        lock.lock(); defer { lock.unlock() }
        if afterFirstRead { afterInitialRead = replacement }
        else { data = replacement }
    }

    var bytes: Data { lock.lock(); defer { lock.unlock() }; return data }
    var writes: Int { lock.lock(); defer { lock.unlock() }; return writeCount }
}

private struct PendingSignInFixture {
    let installation: MCPInstallation
    let profile: MCPAccessProfile
    let pending: RelayCredentials
    let persistence: PendingSignInMemory
    var store: RelayCredentialStore { .init(installation: installation, persistence: persistence) }
    var service: RelayService { .init(installation: installation) }
    var profileURL: URL { installation.profileURL(profile.connectionID) }

    init(expired: Bool = false) throws {
        installation = .init(root: FileManager.default.temporaryDirectory
            .appendingPathComponent("vauldy-pending-sign-in-" + UUID().uuidString))
        profile = .init(vaultPath: installation.root.appendingPathComponent("synthetic.json").path,
            allowedDocumentIDs: [UUID()], enabled: true, acknowledgedCloudDisclosure: true)
        try FileMCPProfileSource(url: installation.profileURL(profile.connectionID)).save(profile)
        var credentials = RelayCredentials(serviceToken: "PRIVATE-synthetic-service")
        credentials.deviceToken = "PRIVATE-synthetic-device"
        credentials.privateKey = Data(repeating: 1, count: 32)
        credentials.verifier = "PRIVATE-synthetic-verifier"
        credentials.pairID = "synthetic-pending-attempt"
        credentials.pairingExpires = Date().addingTimeInterval(expired ? -60 : 300)
        credentials.profileID = profile.connectionID
        credentials.revision = profile.revision
        credentials.profileFingerprint = try RelayCredentials.fingerprint(profile)
        pending = credentials
        persistence = try PendingSignInMemory(credentials)
    }

    var completed: RelayCredentials {
        var result = pending
        result.paired = true
        result.pairID = nil
        result.verifier = nil
        result.pairingExpires = nil
        return result
    }

    var cancelRequest: RelayUIRequest {
        var request = RelayUIRequest(.cancelPendingSignIn, profileID: profile.connectionID)
        request.expectedPairID = pending.pairID
        return request
    }
}

@Suite("Pending sign-in cancellation preserves completed connections")
struct RelayPendingSignInTests {
    @Test(arguments: [false, true])
    func cancelsOnlyTheMatchingPendingAttempt(expired: Bool) throws {
        let fixture = try PendingSignInFixture(expired: expired)
        defer { try? FileManager.default.removeItem(at: fixture.installation.root) }
        let profileBefore = try Data(contentsOf: fixture.profileURL)
        let result = try fixture.store.cancelPendingSignIn(
            expectedPairID: try #require(fixture.pending.pairID), profileID: fixture.profile.connectionID)
        let stored = try fixture.store.load()
        let saved = try #require(stored)
        #expect(result.serviceToken == fixture.pending.serviceToken)
        #expect(saved.serviceToken == fixture.pending.serviceToken)
        #expect(!saved.paired && saved.pairID == nil && saved.deviceToken == nil)
        #expect(saved.privateKey == nil && saved.verifier == nil && saved.profileID == nil)
        #expect(fixture.service.stopRequested)
        #expect(fixture.persistence.writes == 1)
        #expect(try Data(contentsOf: fixture.profileURL) == profileBefore)
    }

    @Test(arguments: ["otherAttempt", "otherProfile", "paired", "noPending"])
    func staleCancellationNeitherWritesNorStops(mismatch: String) throws {
        let fixture = try PendingSignInFixture()
        defer { try? FileManager.default.removeItem(at: fixture.installation.root) }
        var saved = fixture.pending
        switch mismatch {
        case "otherAttempt": saved.pairID = "different-pending-attempt"
        case "otherProfile": saved.profileID = UUID()
        case "paired": saved = fixture.completed
        default: saved.pairID = nil
        }
        try fixture.persistence.replace(saved)
        let before = fixture.persistence.bytes
        #expect(throws: RelayFailure.changedSignIn) {
            try fixture.store.cancelPendingSignIn(
                expectedPairID: try #require(fixture.pending.pairID), profileID: fixture.profile.connectionID)
        }
        #expect(fixture.persistence.bytes == before && fixture.persistence.writes == 0)
        #expect(!fixture.service.stopRequested)
    }

    @Test func completionAfterCancellationCannotRestoreTheAttempt() throws {
        let fixture = try PendingSignInFixture()
        defer { try? FileManager.default.removeItem(at: fixture.installation.root) }
        _ = try fixture.store.cancelPendingSignIn(
            expectedPairID: try #require(fixture.pending.pairID), profileID: fixture.profile.connectionID)
        let afterCancellation = fixture.persistence.bytes
        #expect(throws: RelayFailure.signInRequired) {
            try fixture.store.completePairing(expectedID: fixture.pending.pairID, completed: fixture.completed)
        }
        #expect(fixture.persistence.bytes == afterCancellation && fixture.persistence.writes == 1)
    }

    @Test func cancellationAfterCompletionPreservesTheNewConnection() throws {
        let fixture = try PendingSignInFixture()
        defer { try? FileManager.default.removeItem(at: fixture.installation.root) }
        try fixture.store.completePairing(expectedID: fixture.pending.pairID, completed: fixture.completed)
        let completedBytes = fixture.persistence.bytes
        #expect(throws: RelayFailure.changedSignIn) {
            try fixture.store.cancelPendingSignIn(
                expectedPairID: try #require(fixture.pending.pairID), profileID: fixture.profile.connectionID)
        }
        #expect(fixture.persistence.bytes == completedBytes && fixture.persistence.writes == 1)
        #expect(!fixture.service.stopRequested)
        #expect(try fixture.store.load()?.paired == true)
    }

    @Test(arguments: ["completed", "differentAttempt", "differentProfile"])
    func managerRevalidatesInsideTheCredentialLock(change: String) async throws {
        let fixture = try PendingSignInFixture()
        defer { try? FileManager.default.removeItem(at: fixture.installation.root) }
        var current = fixture.pending
        switch change {
        case "completed": current = fixture.completed
        case "differentAttempt": current.pairID = "new-pending-attempt"
        default: current.profileID = UUID()
        }
        // Simulates a change after the UI manager's initial read and before the
        // mutation's locked read; no real keychain or network is involved.
        try fixture.persistence.replace(current, afterFirstRead: true)
        let response = await RelayUIManager.handle(fixture.cancelRequest, store: fixture.store) {
            Issue.record("Pending cancellation must never authorize the keychain")
            return .init(state: .init())
        }
        let stored = try JSONDecoder().decode(RelayCredentials.self, from: fixture.persistence.bytes)
        #expect(response.error != nil && response.authorizationURL == nil)
        #expect(stored.paired == current.paired && stored.pairID == current.pairID)
        #expect(stored.profileID == current.profileID && stored.deviceToken == current.deviceToken)
        #expect(fixture.persistence.writes == 0 && !fixture.service.stopRequested)
        let publicResponse = String(decoding: try JSONEncoder().encode(response), as: UTF8.self)
        #expect(!publicResponse.contains("PRIVATE-") && !publicResponse.contains("serviceToken"))
    }

    @Test func managerReturnsOnlyTheClearedPublicState() async throws {
        let fixture = try PendingSignInFixture()
        defer { try? FileManager.default.removeItem(at: fixture.installation.root) }
        let response = await RelayUIManager.handle(fixture.cancelRequest, store: fixture.store) {
            Issue.record("Pending cancellation must never authorize the keychain")
            return .init(state: .init())
        }
        #expect(response.error == nil && response.authorizationURL == nil)
        #expect(response.state.provisioned && !response.state.paired && !response.state.running)
        #expect(response.state.pairID == nil && response.state.profileID == nil)
        #expect(fixture.persistence.writes == 1 && fixture.service.stopRequested)
        let publicResponse = String(decoding: try JSONEncoder().encode(response), as: UTF8.self)
        #expect(!publicResponse.contains("PRIVATE-") && !publicResponse.contains("serviceToken"))
    }

    @Test func managerRequiresAnExactAttemptAndProfile() async throws {
        let fixture = try PendingSignInFixture()
        defer { try? FileManager.default.removeItem(at: fixture.installation.root) }
        let before = fixture.persistence.bytes
        for request in [RelayUIRequest(.cancelPendingSignIn),
                        RelayUIRequest(.cancelPendingSignIn, profileID: fixture.profile.connectionID)] {
            let response = await RelayUIManager.handle(request, store: fixture.store) {
                Issue.record("Pending cancellation must not request interactive authorization")
                return .init(state: .init())
            }
            #expect(response.error != nil)
            #expect(fixture.persistence.bytes == before && fixture.persistence.writes == 0)
            #expect(!fixture.service.stopRequested)
        }
    }

    @Test func olderAgentsDoNotClaimSafePendingCancellation() throws {
        let oldState = try JSONDecoder().decode(RelayUIState.self, from: Data("{}".utf8))
        #expect(!oldState.supportsPendingSignInCancellation)
        #expect(RelayUIState().supportsPendingSignInCancellation)
        #expect(!RelayUIRequest.Operation.cancelPendingSignIn.allowsUserInteraction)
    }
}
