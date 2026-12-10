import Foundation
import Testing
import VauldyCore
import VauldyMCPRuntime
import VauldyRelay
@testable import VauldyMCPSetup

private actor ConnectionRecoveryRelay {
    private var replies: [RelayUIResponse]
    private var observed: [RelayUIRequest] = []

    init(_ replies: [RelayUIResponse]) { self.replies = replies }

    func request(_ request: RelayUIRequest) -> RelayUIResponse {
        observed.append(request)
        guard !replies.isEmpty else {
            Issue.record("Unexpected relay operation in isolated setup recovery: \(request.operation.rawValue)")
            return .init(state: .init(), error: "Unexpected synthetic relay operation")
        }
        return replies.removeFirst()
    }

    var requests: [RelayUIRequest] { observed }
}

private struct ConnectionRecoveryFixture {
    let root: URL
    let installation: MCPInstallation
    let vault: URL
    let document: VaultDocument

    init() throws {
        root = FileManager.default.temporaryDirectory
            .appendingPathComponent("vauldy-connection-routing-" + UUID().uuidString)
            .resolvingSymlinksInPath()
        installation = .init(root: root.appendingPathComponent("installation"))
        vault = root.appendingPathComponent("synthetic-documents.json")
        document = VaultDocument(title: "Synthetische Wartungsrechnung", sourceName: "beleg.pdf",
            ocrText: "--- Seite 1 ---\nWartung 49,99 EUR.", pageCount: 1)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        let encoder = JSONEncoder(); encoder.dateEncodingStrategy = .iso8601
        try encoder.encode([document]).write(to: vault)
    }

    func profile(name: String = "ChatGPT") throws -> MCPAccessProfile {
        var profile = MCPAccessProfile(vaultPath: vault.path, allowedDocumentIDs: [document.id],
            enabled: true, acknowledgedCloudDisclosure: true)
        profile.connectionKind = .oauth
        profile.connectionName = name
        try FileMCPProfileSource(url: installation.profileURL(profile.connectionID)).save(profile)
        return profile
    }

    func bytes(_ profile: MCPAccessProfile) throws -> Data {
        try Data(contentsOf: installation.profileURL(profile.connectionID))
    }

    @MainActor func model(_ relay: ConnectionRecoveryRelay) -> SetupModel {
        SetupModel(installation: installation, relayRequest: { request in await relay.request(request) },
            executable: URL(fileURLWithPath: "/not-launched-by-routing-tests"))
    }
}

private func boundState(_ id: UUID, changed: Bool = false, running: Bool = false) -> RelayUIState {
    var state = RelayUIState()
    state.provisioned = true
    state.paired = true
    state.profileID = id
    state.grantNeedsUpdate = changed
    state.running = running
    return state
}

@MainActor private func finishPresentation(_ model: SetupModel) async {
    await model.inventoryPresentationTask?.value
    await model.inventoryWorkflow?.task?.value
}

@Suite("Native ChatGPT connection recovery follows the exact saved grant")
struct SetupConnectionRecoveryTests {
    @Test @MainActor func removedGrantOpensRecoveryAndNeverSubstitutesAnotherSameNamedSelection() async throws {
        let f = try ConnectionRecoveryFixture()
        defer { try? FileManager.default.removeItem(at: f.root) }
        let old = try f.profile(), remaining = try f.profile()
        let archive = try f.installation.removeConnection(old.connectionID, expectedRevision: old.revision)
        let oldBytes = try Data(contentsOf: archive.appendingPathComponent("profile.json"))
        let remainingBytes = try f.bytes(remaining), vaultBytes = try Data(contentsOf: f.vault)
        let relay = ConnectionRecoveryRelay([]), model = f.model(relay)
        // An older installed agent can report only grantNeedsUpdate. Missing
        // exact identity must still route to recovery, never a same-name grant.
        model.relayState = boundState(old.connectionID, changed: true)
        model.activeConnectionID = remaining.connectionID
        model.relayProfileID = remaining.connectionID

        #expect(model.relayConnectionProfile == nil && model.relayNeedsNewConnection)
        model.openRelayConnection()
        await finishPresentation(model)
        #expect(model.showingRelayRecovery && !model.showingSetup)
        #expect(model.inventoryWorkflow == nil)
        model.showingRelayRecovery = false
        model.editRelayGrant()
        await finishPresentation(model)
        #expect(model.showingRelayRecovery && model.inventoryWorkflow == nil)
        #expect(await relay.requests.isEmpty)
        #expect(try f.bytes(remaining) == remainingBytes)
        #expect(try Data(contentsOf: archive.appendingPathComponent("profile.json")) == oldBytes)
        #expect(try Data(contentsOf: f.vault) == vaultBytes)
        #expect(throws: MCPAccessError.notAuthorized) {
            try FileMCPProfileSource(url: f.installation.profileURL(old.connectionID)).load()
        }
    }

    @Test @MainActor func openingTheConnectionUsesItsBoundProfileEvenWhenAnotherProfileIsActive() async throws {
        let f = try ConnectionRecoveryFixture()
        defer { try? FileManager.default.removeItem(at: f.root) }
        let bound = try f.profile(), other = try f.profile()
        let before = try f.bytes(bound), otherBefore = try f.bytes(other)
        let relay = ConnectionRecoveryRelay([]), model = f.model(relay)
        model.relayState = boundState(bound.connectionID)
        model.activeConnectionID = other.connectionID
        model.relayProfileID = other.connectionID

        model.openRelayConnection()

        #expect(model.showingSetup && model.setupStep == 2)
        #expect(!model.showingRelayRecovery && !model.relayNeedsNewConnection)
        #expect(model.activeConnectionID == bound.connectionID)
        #expect(model.relayProfileID == bound.connectionID)
        #expect(model.inventoryWorkflow == nil)
        #expect(await relay.requests.isEmpty)
        #expect(try f.bytes(bound) == before && f.bytes(other) == otherBefore)
    }

    @Test @MainActor func editingAChangedExistingGrantOpensTheExactSelectionAndClearsAnObsoleteStartError() async throws {
        let f = try ConnectionRecoveryFixture()
        defer { try? FileManager.default.removeItem(at: f.root) }
        let bound = try f.profile(), other = try f.profile()
        let before = try f.bytes(bound), otherBefore = try f.bytes(other)
        let state = boundState(bound.connectionID, changed: true)
        let relay = ConnectionRecoveryRelay([.init(state: state)]), model = f.model(relay)
        model.relayState = state
        model.relayError = MCPAccessError.notAuthorized.errorDescription ?? "Previous start failed"
        model.activeConnectionID = other.connectionID

        model.editRelayGrant()
        await finishPresentation(model)

        let workflow = try #require(model.inventoryWorkflow)
        #expect(model.showingSetup && model.setupStep == 1)
        #expect(model.activeConnectionID == bound.connectionID)
        #expect(model.relayError.isEmpty && !model.busy)
        #expect(workflow.profile == bound && workflow.updatesChatGPT)
        #expect(workflow.selected == bound.allowedDocumentIDs)
        #expect(!workflow.acknowledged && !workflow.acknowledgedReview && !workflow.completed)
        #expect(await relay.requests.map(\.operation) == [.status])
        #expect(try f.bytes(bound) == before && f.bytes(other) == otherBefore)
    }

    @Test @MainActor func failedStatusShowsItsErrorWithoutCreatingAnUnboundGrantWorkflow() async throws {
        let f = try ConnectionRecoveryFixture()
        defer { try? FileManager.default.removeItem(at: f.root) }
        let bound = try f.profile()
        let before = try f.bytes(bound)
        let state = boundState(bound.connectionID, changed: true)
        let error = "Synthetic status failure; keep the saved pairing"
        let relay = ConnectionRecoveryRelay([.init(state: state, error: error), .init(state: state)]), model = f.model(relay)
        model.relayState = state
        model.activeConnectionID = bound.connectionID

        model.editRelayGrant()
        await finishPresentation(model)

        #expect(model.inventoryWorkflow == nil && !model.busy)
        #expect(model.relayError == error && model.failure)
        #expect(model.message == error)
        #expect(model.relayState.paired && model.relayState.profileID == bound.connectionID)
        #expect(await relay.requests.map(\.operation) == [.status])
        #expect(try f.bytes(bound) == before)

        await model.refreshRelay(explicit: true)
        #expect(model.relayError.isEmpty && model.message.isEmpty && !model.failure)
        #expect(await relay.requests.map(\.operation) == [.status, .status])
        // A successful connection observation must not hide an unrelated error.
        model.message = "A separate import needs attention"
        model.failure = true
        model.acceptRelayResponse(.init(state: state))
        #expect(model.failure && model.message == "A separate import needs attention")
    }

    @Test @MainActor func successfulExplicitStatusRefreshResumesObservationAfterAnOldGrantError() async throws {
        let f = try ConnectionRecoveryFixture()
        defer { try? FileManager.default.removeItem(at: f.root) }
        let bound = try f.profile()
        let state = boundState(bound.connectionID, running: true)
        let relay = ConnectionRecoveryRelay([.init(state: state), .init(state: state)]), model = f.model(relay)
        model.activeConnectionID = bound.connectionID
        model.relayState = boundState(bound.connectionID, changed: true)
        model.relayError = "An earlier Mac start was blocked by the old grant"

        await model.refreshRelay(explicit: true)
        await model.refreshRelay()

        #expect(model.relayError.isEmpty && model.relayRunning)
        #expect(model.simpleReadiness.phase == .configured)
        #expect(await relay.requests.map(\.operation) == [.status, .status])
    }

    @Test @MainActor func aGrantFailureRemainsVisibleUntilAnExplicitSuccessfulRetryReplacesIt() async throws {
        let f = try ConnectionRecoveryFixture()
        defer { try? FileManager.default.removeItem(at: f.root) }
        let bound = try f.profile(), before = try f.bytes(bound)
        let failed = boundState(bound.connectionID, changed: true)
        let recovered = boundState(bound.connectionID, running: true)
        let error = "Synthetic grant update failed; the saved login remains"
        let relay = ConnectionRecoveryRelay([
            .init(state: failed, error: error), .init(state: recovered)
        ])
        let model = f.model(relay)
        model.activeConnectionID = bound.connectionID
        model.relayState = failed
        // The relay is injected here to verify native presentation of success
        // and failure. RelayGrantRecoveryTests separately exercise its actual
        // credential/profile boundary; no real service or login is contacted.
        let workflow = InventoryWorkflowModel(installation: f.installation,
            executable: URL(fileURLWithPath: "/not-launched-by-routing-tests"),
            profile: bound, updatesChatGPT: true,
            relayRequest: { request in await relay.request(request) }) { _ in }
        workflow.relayDidRespond = { response in model.acceptRelayResponse(response) }
        try await workflow.makeReport()
        workflow.step = 2
        workflow.acknowledged = true
        workflow.prepareApproval()
        let failedAttempt = try #require(workflow.task)
        await failedAttempt.value

        #expect(!workflow.completed && workflow.error == error)
        #expect(model.relayError == error && model.relayState.grantNeedsUpdate)
        #expect(model.simpleReadiness.phase == .grantConfirmationRequired)
        #expect(try f.bytes(bound) == before)

        workflow.acknowledged = true
        workflow.prepareApproval()
        let successfulAttempt = try #require(workflow.task)
        await successfulAttempt.value

        #expect(workflow.completed && workflow.error.isEmpty)
        #expect(model.relayError.isEmpty && model.relayRunning)
        #expect(model.simpleReadiness.phase == .configured)
        let requests = await relay.requests
        #expect(requests.map(\.operation) == [.updateGrant, .updateGrant])
        #expect(requests.allSatisfy {
            $0.profileID == bound.connectionID && $0.revision == bound.revision
                && Set($0.documentIDs ?? []) == bound.allowedDocumentIDs
                && $0.acknowledgedDisclosure == true && $0.nativeVerification != nil
        })
        #expect(try f.bytes(bound) == before)
    }

    @Test @MainActor func failedDisconnectKeepsTheOldPairingAndDoesNotBeginAnotherLogin() async throws {
        let f = try ConnectionRecoveryFixture()
        defer { try? FileManager.default.removeItem(at: f.root) }
        let remaining = try f.profile(), oldID = UUID()
        let before = try f.bytes(remaining)
        var state = boundState(oldID, changed: true)
        state.grantProfileUnavailable = true
        let error = "The previous connection could not be revoked"
        let relay = ConnectionRecoveryRelay([.init(state: state, error: error)]), model = f.model(relay)
        model.relayState = state
        model.activeConnectionID = remaining.connectionID
        model.showingRelayRecovery = true

        model.reconnectRelay()
        let task = try #require(model.relayActionTask)
        await task.value

        let requests = await relay.requests
        #expect(requests.map(\.operation) == [.disconnect])
        #expect(requests.first?.profileID == oldID)
        #expect(model.relayError == error && !model.busy)
        #expect(model.relayState.paired && model.relayState.profileID == oldID)
        #expect(model.showingRelayRecovery && !model.showingSetup)
        #expect(model.inventoryWorkflow == nil)
        #expect(try f.bytes(remaining) == before)
    }

    @Test @MainActor func successfulExplicitResetOpensAChooserWithoutRebindingOrChangingSavedGrants() async throws {
        let f = try ConnectionRecoveryFixture()
        defer { try? FileManager.default.removeItem(at: f.root) }
        let remaining = try f.profile(), oldID = UUID()
        let before = try f.bytes(remaining), vaultBefore = try Data(contentsOf: f.vault)
        var reset = RelayUIState(); reset.provisioned = true
        let relay = ConnectionRecoveryRelay([.init(state: reset)]), model = f.model(relay)
        model.relayState = boundState(oldID, changed: true)
        model.activeConnectionID = remaining.connectionID
        model.relayProfileID = remaining.connectionID
        model.showingRelayRecovery = true

        model.reconnectRelay()
        let task = try #require(model.relayActionTask)
        await task.value

        let requests = await relay.requests
        #expect(requests.map(\.operation) == [.disconnect])
        #expect(requests.first?.profileID == oldID)
        #expect(!model.relayState.paired && model.relayState.profileID == nil)
        #expect(model.showingRelayRecovery && !model.showingSetup)
        #expect(model.relayProfileID == nil && model.inventoryWorkflow == nil)
        #expect(model.relayError.isEmpty && !model.busy)
        #expect(try f.bytes(remaining) == before)
        #expect(try Data(contentsOf: f.vault) == vaultBefore)
    }

    @Test @MainActor func aConfirmationForAnEarlierProfileCannotDisconnectTheNowCurrentLogin() async throws {
        let f = try ConnectionRecoveryFixture()
        defer { try? FileManager.default.removeItem(at: f.root) }
        let previous = try f.profile(), current = try f.profile()
        let previousBytes = try f.bytes(previous), currentBytes = try f.bytes(current)
        let relay = ConnectionRecoveryRelay([]), model = f.model(relay)
        model.relayState = boundState(previous.connectionID, changed: true)
        model.showingRelayRecovery = true
        let confirmedID = model.relayState.profileID
        // A status observation can replace the displayed login while its old
        // native confirmation dialog is still open.
        model.relayState = boundState(current.connectionID, running: true)
        model.relayRunning = true
        model.relayProfileID = current.connectionID

        model.reconnectRelay(expectedProfileID: confirmedID)

        #expect(await relay.requests.isEmpty)
        #expect(model.relayActionTask == nil && !model.busy)
        #expect(!model.relayError.isEmpty)
        #expect(model.relayState.paired && model.relayState.profileID == current.connectionID)
        #expect(model.relayRunning && model.relayProfileID == current.connectionID)
        #expect(try f.bytes(previous) == previousBytes)
        #expect(try f.bytes(current) == currentBytes)
    }

    @Test @MainActor func anOlderAgentWithoutScopedDisconnectRequiresAnUpdateBeforeRecovery() async throws {
        let f = try ConnectionRecoveryFixture()
        defer { try? FileManager.default.removeItem(at: f.root) }
        let old = try f.profile()
        let archive = try f.installation.removeConnection(old.connectionID, expectedRevision: old.revision)
        let archivedBytes = try Data(contentsOf: archive.appendingPathComponent("profile.json"))
        let legacyValues: [String: Any] = [
            "provisioned": true, "paired": true, "profileID": old.connectionID.uuidString,
            "grantNeedsUpdate": true, "running": false
        ]
        let legacy = try JSONSerialization.data(withJSONObject: legacyValues)
        let relay = ConnectionRecoveryRelay([]), model = f.model(relay)
        model.relayState = try JSONDecoder().decode(RelayUIState.self, from: legacy)
        model.showingRelayRecovery = true
        #expect(!model.relayState.supportsScopedDisconnect)

        model.reconnectRelay(expectedProfileID: old.connectionID)

        #expect(await relay.requests.isEmpty)
        #expect(model.relayActionTask == nil && !model.busy)
        #expect(model.showingRelayRecovery && model.relayError.contains("Software"))
        #expect(model.relayState.paired && model.relayState.profileID == old.connectionID)
        #expect(model.inventoryWorkflow == nil)
        #expect(try Data(contentsOf: archive.appendingPathComponent("profile.json")) == archivedBytes)
        #expect(throws: MCPAccessError.notAuthorized) {
            try FileMCPProfileSource(url: f.installation.profileURL(old.connectionID)).load()
        }
    }

    @Test @MainActor func anExplicitReplacementChoiceOpensChatGPTSignInWithoutGrantingOrStartingIt() async throws {
        let f = try ConnectionRecoveryFixture()
        defer { try? FileManager.default.removeItem(at: f.root) }
        let selected = try f.profile(name: "Meine vorhandene Auswahl")
        let before = try f.bytes(selected)
        let relay = ConnectionRecoveryRelay([]), model = f.model(relay)
        model.relayState.provisioned = true
        model.showingRelayRecovery = true
        model.clientSelection = "oauth-claude"

        model.chooseRelayRecoveryProfile(selected.connectionID)
        #expect(!model.showingRelayRecovery && !model.showingSetup)
        // SwiftUI invokes this only once the old sheet has actually closed.
        model.relayRecoveryDismissed()

        #expect(model.showingSetup && model.setupStep == 2)
        #expect(model.clientSelection == "oauth-chatgpt")
        #expect(model.activeConnectionID == selected.connectionID)
        #expect(model.relayProfileID == selected.connectionID)
        #expect(model.simpleReadiness.phase == .signInRequired)
        #expect(!model.relayState.paired && model.relayState.profileID == nil)
        #expect(model.inventoryWorkflow == nil)
        #expect(await relay.requests.isEmpty)
        #expect(try f.bytes(selected) == before)
    }

    @Test @MainActor func aSelectionRemovedBeforeTheRecoverySheetClosesCannotBeReactivated() async throws {
        let f = try ConnectionRecoveryFixture()
        defer { try? FileManager.default.removeItem(at: f.root) }
        let selected = try f.profile()
        let relay = ConnectionRecoveryRelay([]), model = f.model(relay)
        model.relayState.provisioned = true
        model.showingRelayRecovery = true
        model.chooseRelayRecoveryProfile(selected.connectionID)
        let archive = try f.installation.removeConnection(selected.connectionID, expectedRevision: selected.revision)
        let archivedBytes = try Data(contentsOf: archive.appendingPathComponent("profile.json"))

        model.relayRecoveryDismissed()

        #expect(model.showingRelayRecovery && !model.showingSetup)
        #expect(!model.relayError.isEmpty)
        #expect(model.relayProfileID == nil && model.inventoryWorkflow == nil)
        #expect(!model.relayState.paired && model.relayState.profileID == nil)
        #expect(await relay.requests.isEmpty)
        #expect(try Data(contentsOf: archive.appendingPathComponent("profile.json")) == archivedBytes)
        #expect(throws: MCPAccessError.notAuthorized) {
            try FileMCPProfileSource(url: f.installation.profileURL(selected.connectionID)).load()
        }
    }
}
