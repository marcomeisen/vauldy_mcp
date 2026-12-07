import Foundation
import Testing
import VauldyCore
@testable import VauldyMCPRuntime

@Suite("Native companion: one honest next step")
struct MCPCompanionStateTests {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    @Test func noProfileCannotInheritAnotherSavedPairing() {
        let other = profile()
        let state = MCPCompanionState(profile: nil, relay: paired(other), now: now)
        #expect(state.phase == .notConfigured)
        #expect(state.action == .startSetup)
        #expect(state.grantedDocumentCount == 0)
        #expect(state.localRequestObservedAt == nil)
    }

    @Test func emptySelectionNeedsDocumentsInsteadOfResumeOrSignIn() {
        var empty = profile()
        empty.allowedDocumentIDs = []; empty.enabled = false
        var relay = paired(empty); relay.keychainNeedsApproval = true
        let state = MCPCompanionState(profile: empty, relay: relay, now: now)
        #expect(state.phase == .noDocuments)
        #expect(state.action == .selectDocuments)
        #expect(state.grantedDocumentCount == 0)
    }

    @Test func pauseOverridesTransportRepairsAndKeepsTheExactSelection() {
        var paused = profile(); paused.enabled = false
        let before = paused
        var locked = paired(paused); locked.keychainNeedsApproval = true
        var changed = paired(paused); changed.grantNeedsUpdate = true
        var failed = paired(paused); failed.hasError = true
        var stopped = paired(paused); stopped.running = false
        let expired = MCPCompanionState.RelayStatus(provisioned: true, profileID: paused.connectionID,
            pairingPending: true, pairingExpires: now.addingTimeInterval(-1))
        let oldProcess = MCPServerInstance(connectionID: paused.connectionID, version: "old", lastRequestAt: now)
        for relay in [locked, changed, failed, stopped, expired] {
            let state = MCPCompanionState(profile: paused, instances: [oldProcess], relay: relay, now: now)
            #expect(state.phase == .paused)
            #expect(state.action == .resumeAccess)
            #expect(state.grantedDocumentCount == before.allowedDocumentIDs.count)
        }
        #expect(paused == before)
    }

    @Test func keychainApprovalDoesNotBecomeAReplacementLogin() {
        let p = profile()
        // A locked keychain cannot return the stored pairing/profile facts.
        let relay = MCPCompanionState.RelayStatus(keychainNeedsApproval: true, hasError: true)
        let state = MCPCompanionState(profile: p, relay: relay, now: now)
        #expect(state.phase == .keychainApprovalRequired)
        #expect(state.action == .authorizeKeychain)
        #expect(state.grantedDocumentCount == p.allowedDocumentIDs.count)
    }

    @Test func grantChangeAndMissingDisclosureCannotBeHiddenByRunningServices() {
        var p = profile()
        var relay = paired(p); relay.grantNeedsUpdate = true; relay.hasError = true
        let changed = MCPCompanionState(profile: p, relay: relay, now: now)
        #expect(changed.phase == .grantConfirmationRequired)
        #expect(changed.action == .reviewGrant)
        p.acknowledgedCloudDisclosure = false
        #expect(MCPCompanionState(profile: p, relay: paired(p), now: now).phase == .grantConfirmationRequired)
    }

    @Test func pendingSignInHasAnExactExpiryBoundary() {
        let p = profile()
        for offset in [-1.0, 0.0, 1.0] {
            let relay = MCPCompanionState.RelayStatus(provisioned: true, profileID: p.connectionID,
                pairingPending: true, pairingExpires: now.addingTimeInterval(offset), running: true)
            let state = MCPCompanionState(profile: p, relay: relay, now: now)
            #expect(state.phase == (offset <= 0 ? .signInExpired : .signInPending))
            #expect(state.action == .signIn)
        }
        let incomplete = MCPCompanionState.RelayStatus(provisioned: true, profileID: p.connectionID,
            pairingPending: true, running: true)
        #expect(MCPCompanionState(profile: p, relay: incomplete, now: now).phase == .statusUnavailable)
        // Pairing expiry is not a device-token expiry. A completed pairing must
        // not be invalidated using that old, unrelated timestamp.
        var complete = paired(p); complete.pairingExpires = now.addingTimeInterval(-1)
        #expect(MCPCompanionState(profile: p, relay: complete, now: now).phase == .configured)
    }

    @Test func anotherProfilesPairingNeverConfirmsTheSelectedConnection() {
        let p = profile()
        var relay = paired(profile()); relay.grantNeedsUpdate = true
        #expect(MCPCompanionState(profile: p, relay: relay, now: now).phase == .connectionMismatch)
        relay.profileID = nil
        #expect(MCPCompanionState(profile: p, relay: relay, now: now).phase == .statusUnavailable)
    }

    @Test func provisioningAndSignInRemainSeparateFacts() {
        let p = profile()
        let missing = MCPCompanionState(profile: p, relay: .init(), now: now)
        #expect(missing.phase == .serviceNotConfigured)
        #expect(missing.action == .openConnectionSettings)
        let unsigned = MCPCompanionState(profile: p, relay: .init(provisioned: true), now: now)
        #expect(unsigned.phase == .signInRequired)
        #expect(unsigned.action == .signIn)
    }

    @Test func aStoppedRelayOrFailedStatusCannotUseAnOldRequestAsReadinessProof() {
        let p = profile()
        let process = MCPServerInstance(connectionID: p.connectionID, version: MCPBuild.version, lastRequestAt: now)
        var relay = paired(p); relay.running = false
        let stopped = MCPCompanionState(profile: p, instances: [process], relay: relay, now: now)
        #expect(stopped.phase == .serviceStopped)
        #expect(stopped.action == .startService)
        relay.running = true; relay.hasError = true
        let failed = MCPCompanionState(profile: p, instances: [process], relay: relay, now: now)
        #expect(failed.phase == .statusUnavailable)
        #expect(failed.action == .openConnectionSettings)
    }

    @Test func localProbeAndReceivedRequestNeverProveAnAnswerInTheTargetChat() {
        let p = profile()
        let receivedAt = now.addingTimeInterval(-30)
        let actual = MCPServerInstance(connectionID: p.connectionID, version: MCPBuild.version, lastRequestAt: receivedAt)
        var diagnostic = actual; diagnostic.diagnostic = true; diagnostic.lastRequestAt = now
        var foreign = actual; foreign.connectionID = UUID(); foreign.lastRequestAt = now
        let unknown = MCPServerInstance(version: MCPBuild.version, lastRequestAt: now)
        let connected = MCPCompanionState(profile: p, instances: [], relay: paired(p), now: now)
        let probed = MCPCompanionState(profile: p, instances: [diagnostic], relay: paired(p), now: now)
        let observed = MCPCompanionState(profile: p, instances: [actual, diagnostic, foreign, unknown], relay: paired(p), now: now)
        for state in [connected, probed, observed] {
            #expect(state.phase == .configured)
            #expect(state.action == .askFirstQuestion)
            if case .good = state.tone { Issue.record("Local evidence must not imply successful target-chat use") }
        }
        #expect(connected.localRequestObservedAt == nil)
        #expect(probed.localRequestObservedAt == nil)
        #expect(observed.localRequestObservedAt == receivedAt)
        #expect(!MCPConnectionState(profile: p, instances: [diagnostic, foreign, unknown]).requestObserved)
    }

    @Test func futureLocalMarkersAreNotPresentedAsLastUse() {
        let p = profile()
        let future = MCPServerInstance(connectionID: p.connectionID, version: MCPBuild.version,
            lastRequestAt: now.addingTimeInterval(60))
        #expect(MCPCompanionState(profile: p, instances: [future], relay: paired(p), now: now).localRequestObservedAt == nil)
    }

    @Test func localClientStartsOnDemandButUnknownOrConflictingBindingsStayUnconfirmed() {
        let p = profile()
        let configured = MCPCompanionState(profile: p, instances: [], binding: .registered, now: now)
        #expect(configured.phase == .configured)
        #expect(configured.action == .askFirstQuestion)
        #expect(MCPCompanionState(profile: p, instances: nil, binding: .registered, now: now).phase == .statusUnavailable)
        #expect(MCPCompanionState(profile: p, instances: [], binding: .unavailable, now: now).phase == .statusUnavailable)
        #expect(MCPCompanionState(profile: p, instances: [], binding: .conflict, now: now).phase == .connectionMismatch)
        let old = MCPServerInstance(connectionID: p.connectionID, version: "old")
        #expect(MCPCompanionState(profile: p, instances: [old], binding: .registered, now: now).phase == .restartRequired)
        #expect(MCPCompanionState(profile: p, instances: [old], relay: paired(p), now: now).phase == .restartRequired)
        var oauth = p; oauth.connectionKind = .oauth
        #expect(MCPCompanionState(profile: oauth, instances: [], now: now).phase == .statusUnavailable)
    }

    @Test func missingClientRegistrationRepairsTheExistingGrantInsteadOfCreatingAnother() {
        let p = profile()
        let before = p
        let process = MCPServerInstance(connectionID: p.connectionID, version: MCPBuild.version, lastRequestAt: now)
        for instances in [[], [process]] {
            let state = MCPCompanionState(profile: p, instances: instances, binding: .notRegistered, now: now)
            #expect(state.phase == .registrationRequired)
            #expect(state.action == .openConnectionSettings)
            #expect(state.grantedDocumentCount == p.allowedDocumentIDs.count)
        }
        let manual = MCPCompanionState(profile: p, instances: [], now: now)
        #expect(manual.phase == .registrationRequired)
        #expect(manual.action == .openConnectionSettings)
        #expect(p == before)
    }

    @Test func newLocalImportsDoNotExpandSavedGrantsOrChangeTheirNextStep() async throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("vauldy-companion-test-\(UUID())")
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let store = LocalDocumentStore(root: root.appendingPathComponent("vault"))
        let first = root.appendingPathComponent("first.pdf")
        let second = root.appendingPathComponent("second.pdf")
        try Data("synthetic original one".utf8).write(to: first)
        try Data("synthetic original two".utf8).write(to: second)
        let service = LocalImportService(store: store, ocr: CompanionFixtureOCR())
        let imported = try await service.importFile(first)
        let source = FileMCPProfileSource(url: root.appendingPathComponent("connection/profile.json"))
        let p = MCPAccessProfile(vaultPath: store.snapshotURL.path, allowedDocumentIDs: [imported.documentID],
            enabled: true, acknowledgedCloudDisclosure: true)
        try source.save(p)
        let originalProfileBytes = try Data(contentsOf: source.url)
        let before = MCPCompanionState(profile: try source.load(), instances: [], binding: .registered, now: now)

        let added = try await service.importFile(second)
        let reloaded = try source.load()
        let after = MCPCompanionState(profile: reloaded, instances: [], binding: .registered, now: now)
        #expect(try await store.documents().count == 2)
        #expect(added.documentID != imported.documentID)
        #expect(!reloaded.allowedDocumentIDs.contains(added.documentID))
        #expect(after.grantedDocumentCount == 1)
        #expect(after.phase == before.phase && after.action == before.action)
        #expect(try Data(contentsOf: source.url) == originalProfileBytes)
        #expect(try Data(contentsOf: first) == Data("synthetic original one".utf8))
        #expect(try Data(contentsOf: second) == Data("synthetic original two".utf8))
    }

    private func profile() -> MCPAccessProfile {
        MCPAccessProfile(vaultPath: "/synthetic-companion/documents.json", allowedDocumentIDs: [UUID(), UUID()],
            enabled: true, acknowledgedCloudDisclosure: true)
    }

    private func paired(_ profile: MCPAccessProfile) -> MCPCompanionState.RelayStatus {
        .init(provisioned: true, paired: true, profileID: profile.connectionID, running: true)
    }
}

private struct CompanionFixtureOCR: LocalDocumentOCR {
    func recognize(file: URL, progress: @escaping @Sendable (LocalImportProgress) -> Void) async throws -> LocalOCRResult {
        .init(pages: [.init(info: .init(page: 1, method: .embeddedText), text: "Synthetischer Beleg. Jahresbeitrag: 129,60 EUR.")])
    }
}
