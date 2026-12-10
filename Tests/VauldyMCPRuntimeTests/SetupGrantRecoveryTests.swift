import Foundation
import Testing
@testable import VauldyCore
@testable import VauldyMCPRuntime
@testable import VauldyMCPSetup

private struct GrantRecoveryOCR: LocalDocumentOCR {
    func recognize(file: URL, progress: @escaping @Sendable (LocalImportProgress) -> Void) async throws -> LocalOCRResult {
        .init(pages: [.init(info: .init(page: 1, method: .embeddedText),
            text: "Rechnung\nAussteller: Beispiel Service GmbH\nGegenstand: Wartung Fahrrad\nRechnungsdatum: 01.01.2026\nGesamtbetrag: 49,99 EUR")])
    }
}

@MainActor
private final class GrantCreationSpy {
    var calls: [(profile: MCPAccessProfile, digest: String)] = []
}

private struct GrantRecoveryFixture {
    let root: URL
    let sources: URL
    let installation: MCPInstallation
    var store: LocalDocumentStore { .init(root: installation.root.appendingPathComponent("vault")) }

    init() throws {
        root = FileManager.default.temporaryDirectory
            .appendingPathComponent("vauldy-grant-recovery-" + UUID().uuidString).resolvingSymlinksInPath()
        sources = root.appendingPathComponent("sources")
        installation = .init(root: root.appendingPathComponent("installation"))
        try FileManager.default.createDirectory(at: sources, withIntermediateDirectories: true)
    }

    func source(_ name: String) -> URL { sources.appendingPathComponent(name) }

    func imported(_ name: String, _ bytes: String) async throws -> UUID {
        try Data(bytes.utf8).write(to: source(name))
        return try await LocalImportService(store: store, ocr: GrantRecoveryOCR())
            .importFile(source(name), storage: .referenced).documentID
    }

    func profile(_ ids: Set<UUID>) throws -> MCPAccessProfile {
        let profile = MCPAccessProfile(vaultPath: store.snapshotURL.path, allowedDocumentIDs: ids,
            enabled: true, acknowledgedCloudDisclosure: true)
        try FileMCPProfileSource(url: installation.profileURL(profile.connectionID)).save(profile)
        return profile
    }

    @MainActor
    func newWorkflow(_ spy: GrantCreationSpy) -> InventoryWorkflowModel {
        var draft = MCPAccessProfile(vaultPath: store.snapshotURL.path)
        draft.connectionName = "ChatGPT"
        draft.connectionKind = .oauth
        let model = InventoryWorkflowModel(installation: installation,
            executable: URL(fileURLWithPath: "/not-launched"), profile: draft, updatesChatGPT: false) { _ in }
        model.createConnection = { profile, digest in spy.calls.append((profile, digest)) }
        return model
    }
}

@MainActor
private func awaitGrantOperation(_ model: InventoryWorkflowModel) async throws {
    let task = try #require(model.task)
    await task.value
    #expect(!model.busy)
}

@MainActor
private func confirmGrant(_ model: InventoryWorkflowModel) async throws {
    model.step = 2
    model.acknowledged = true
    model.acknowledgedReview = true
    model.prepareApproval()
    try await awaitGrantOperation(model)
}

@Suite("Native grant failure recovery without partial authorization")
struct SetupGrantRecoveryTests {
    @Test @MainActor func initialDraftRequiresConsentThenCreatesExactlyTheConfirmedActiveGrant() async throws {
        let f = try GrantRecoveryFixture()
        defer { try? FileManager.default.removeItem(at: f.root) }
        let first = try await f.imported("first.pdf", "first original")
        let second = try await f.imported("second.pdf", "second original")
        let unselected = try await f.imported("local.pdf", "unselected original")
        let spy = GrantCreationSpy(), model = f.newWorkflow(spy)
        #expect(!model.profile.enabled && !model.profile.acknowledgedCloudDisclosure)
        #expect(model.profile.allowedDocumentIDs.isEmpty)
        try await model.makeReport()
        model.setSelected(true, id: first)
        model.setSelected(true, id: second)
        let snapshot = try Data(contentsOf: f.store.snapshotURL)

        model.prepareApproval()
        #expect(model.task == nil && spy.calls.isEmpty)
        try await confirmGrant(model)

        let created = try #require(spy.calls.first)
        #expect(spy.calls.count == 1)
        #expect(created.profile.allowedDocumentIDs == [first, second])
        #expect(!created.profile.allowedDocumentIDs.contains(unselected))
        #expect(created.profile.enabled && created.profile.acknowledgedCloudDisclosure)
        #expect(created.profile.connectionID == model.profile.connectionID)
        try created.profile.validate()
        try f.store.withGrant(created.digest, ids: [first, second]) {}
        #expect(model.completed && model.updatedAccessEnabled && model.error.isEmpty)
        #expect(try Data(contentsOf: f.store.snapshotURL) == snapshot)
        #expect(try Data(contentsOf: f.source("first.pdf")) == Data("first original".utf8))
        #expect(try Data(contentsOf: f.source("second.pdf")) == Data("second original".utf8))
    }

    @Test(arguments: [LocalOriginalState.unavailable, .changed])
    @MainActor func failedOriginalCheckShowsCurrentRowsAndPreservesTheEntireUncommittedSelection(_ failure: LocalOriginalState) async throws {
        let f = try GrantRecoveryFixture()
        defer { try? FileManager.default.removeItem(at: f.root) }
        let good = try await f.imported("good.pdf", "good original")
        let blocked = try await f.imported("blocked.pdf", "before")
        let local = try await f.imported("local.pdf", "unselected original")
        let spy = GrantCreationSpy(), model = f.newWorkflow(spy)
        try await model.makeReport()
        model.setSelected(true, id: good)
        model.setSelected(true, id: blocked)
        #expect(model.report?.rows.first { $0.id == blocked }?.selectable == true)
        let snapshot = try Data(contentsOf: f.store.snapshotURL)
        let draft = model.profile
        if failure == .unavailable { try FileManager.default.removeItem(at: f.source("blocked.pdf")) }
        else { try Data("after".utf8).write(to: f.source("blocked.pdf")) }

        try await confirmGrant(model)

        #expect(spy.calls.isEmpty && !model.completed && !model.updatedAccessEnabled)
        #expect(model.profile == draft)
        #expect(model.step == 1 && !model.acknowledged && !model.acknowledgedReview)
        #expect(model.selected == [good, blocked])
        #expect(model.blockedSelectedIDs == [blocked])
        let report = try #require(model.report)
        #expect(Set(report.rows.map(\.id)) == [good, blocked, local])
        let row = try #require(report.rows.first { $0.id == blocked })
        #expect(row.original == failure && !row.selectable)
        #expect(!model.error.isEmpty && model.error != MCPAccessError.notAuthorized.errorDescription)
        #expect(try Data(contentsOf: f.store.snapshotURL) == snapshot)
        #expect(!FileManager.default.fileExists(atPath: f.installation.profileURL(draft.connectionID).path))
        #expect(try Data(contentsOf: f.source("good.pdf")) == Data("good original".utf8))
        #expect(try Data(contentsOf: f.source("local.pdf")) == Data("unselected original".utf8))
        if failure == .changed { #expect(try Data(contentsOf: f.source("blocked.pdf")) == Data("after".utf8)) }
        else { #expect(!FileManager.default.fileExists(atPath: f.source("blocked.pdf").path)) }
    }

    @Test @MainActor func explicitRetryRechecksTheOriginalAndRestoredBytesNeedFreshConsent() async throws {
        let f = try GrantRecoveryFixture()
        defer { try? FileManager.default.removeItem(at: f.root) }
        let id = try await f.imported("selected.pdf", "confirmed original")
        let local = try await f.imported("local.pdf", "unselected original")
        let spy = GrantCreationSpy(), model = f.newWorkflow(spy)
        try await model.makeReport()
        model.setSelected(true, id: id)
        let snapshot = try Data(contentsOf: f.store.snapshotURL)
        try Data("changed original".utf8).write(to: f.source("selected.pdf"))
        try await confirmGrant(model)
        #expect(model.blockedSelectedIDs == [id] && spy.calls.isEmpty)

        model.reportOnly()
        try await awaitGrantOperation(model)
        #expect(model.report?.rows.first { $0.id == id }?.original == .changed)
        #expect(model.blockedSelectedIDs == [id])
        #expect(model.selected == [id] && spy.calls.isEmpty)
        #expect(Set(model.report?.rows.map(\.id) ?? []) == [id, local])

        // Restore the exact bytes at the same source, retaining bookmark identity.
        try Data("confirmed original".utf8).write(to: f.source("selected.pdf"))
        model.reportOnly()
        try await awaitGrantOperation(model)
        #expect(model.report?.rows.first { $0.id == id }?.original == .available)
        #expect(model.blockedSelectedIDs.isEmpty && model.selected == [id])
        #expect(!model.acknowledged && !model.acknowledgedReview && spy.calls.isEmpty)
        model.prepareApproval()
        #expect(model.task == nil && spy.calls.isEmpty)

        try await confirmGrant(model)
        #expect(model.completed && model.error.isEmpty && spy.calls.count == 1)
        #expect(spy.calls.first?.profile.allowedDocumentIDs == [id])
        #expect(try Data(contentsOf: f.store.snapshotURL) == snapshot)
        #expect(try Data(contentsOf: f.source("selected.pdf")) == Data("confirmed original".utf8))
    }

    @Test @MainActor func explicitRemovalOfBlockedDocumentsRequiresASeparateExactConfirmation() async throws {
        let f = try GrantRecoveryFixture()
        defer { try? FileManager.default.removeItem(at: f.root) }
        let good = try await f.imported("good.pdf", "good original")
        let blocked = try await f.imported("blocked.pdf", "blocked original")
        let local = try await f.imported("local.pdf", "unselected original")
        let spy = GrantCreationSpy(), model = f.newWorkflow(spy)
        try await model.makeReport()
        model.setSelected(true, id: good)
        model.setSelected(true, id: blocked)
        try FileManager.default.removeItem(at: f.source("blocked.pdf"))
        let snapshot = try Data(contentsOf: f.store.snapshotURL)
        try await confirmGrant(model)
        #expect(model.selected == [good, blocked] && spy.calls.isEmpty)

        model.acknowledged = true
        model.acknowledgedReview = true
        model.removeBlockedSelection()
        #expect(model.selected == [good] && model.blockedSelectedIDs.isEmpty)
        #expect(!model.acknowledged && !model.acknowledgedReview)
        #expect(!model.completed && spy.calls.isEmpty)
        #expect(Set(model.report?.rows.map(\.id) ?? []) == [good, blocked, local])
        model.prepareApproval()
        #expect(model.task == nil && spy.calls.isEmpty)

        try await confirmGrant(model)
        #expect(model.completed && model.error.isEmpty && spy.calls.count == 1)
        #expect(spy.calls.first?.profile.allowedDocumentIDs == [good])
        #expect(try Data(contentsOf: f.store.snapshotURL) == snapshot)
        #expect(!FileManager.default.fileExists(atPath: f.source("blocked.pdf").path))
    }

    @Test @MainActor func restoredDeselectedOriginalBecomesSelectableWithoutBeingAutomaticallyGranted() async throws {
        let f = try GrantRecoveryFixture()
        defer { try? FileManager.default.removeItem(at: f.root) }
        let id = try await f.imported("selected.pdf", "confirmed original")
        let spy = GrantCreationSpy(), model = f.newWorkflow(spy)
        try await model.makeReport()
        model.setSelected(true, id: id)
        let snapshot = try Data(contentsOf: f.store.snapshotURL)
        try Data("changed original".utf8).write(to: f.source("selected.pdf"))
        try await confirmGrant(model)
        #expect(model.blockedSelectedIDs == [id] && spy.calls.isEmpty)
        model.removeBlockedSelection()
        #expect(model.selected.isEmpty)
        #expect(model.report?.rows.first { $0.id == id }?.selectable == false)

        try Data("confirmed original".utf8).write(to: f.source("selected.pdf"))
        model.reportOnly()
        try await awaitGrantOperation(model)
        #expect(model.report?.rows.first { $0.id == id }?.original == .available)
        #expect(model.report?.rows.first { $0.id == id }?.selectable == true)
        #expect(model.selected.isEmpty && spy.calls.isEmpty && !model.completed)
        #expect(!model.acknowledged && !model.acknowledgedReview)

        model.setSelected(true, id: id)
        #expect(model.selected == [id] && spy.calls.isEmpty)
        try await confirmGrant(model)
        #expect(model.completed && model.error.isEmpty && spy.calls.count == 1)
        #expect(spy.calls.first?.profile.allowedDocumentIDs == [id])
        #expect(try Data(contentsOf: f.store.snapshotURL) == snapshot)
        #expect(try Data(contentsOf: f.source("selected.pdf")) == Data("confirmed original".utf8))
    }

    @Test @MainActor func addingADocumentKeepsAnExistingGrantWhoseOriginalIsUnavailable() async throws {
        let f = try GrantRecoveryFixture()
        defer { try? FileManager.default.removeItem(at: f.root) }
        let existing = try await f.imported("existing.pdf", "existing original")
        let added = try await f.imported("added.pdf", "new original")
        let local = try await f.imported("local.pdf", "unselected original")
        let profile = try f.profile([existing])
        let otherProfile = try f.profile([local])
        let otherURL = f.installation.profileURL(otherProfile.connectionID)
        let otherBytes = try Data(contentsOf: otherURL)
        try FileManager.default.removeItem(at: f.source("existing.pdf"))
        _ = try await f.store.checkOriginals()
        let snapshot = try Data(contentsOf: f.store.snapshotURL)
        let model = InventoryWorkflowModel(installation: f.installation,
            executable: URL(fileURLWithPath: "/not-launched"), profile: profile, updatesChatGPT: false) { _ in }
        try await model.makeReport()
        #expect(model.report?.rows.first { $0.id == existing }?.original == .unavailable)
        #expect(model.selected == [existing])
        model.setSelected(true, id: added)
        #expect(model.blockedSelectedIDs.isEmpty)

        try await confirmGrant(model)

        #expect(model.completed && model.error.isEmpty && model.updatedAccessEnabled)
        let saved = try FileMCPProfileSource(url: f.installation.profileURL(profile.connectionID)).load()
        #expect(saved.allowedDocumentIDs == [existing, added])
        #expect(saved.connectionID == profile.connectionID && saved.revision != profile.revision)
        #expect(saved.enabled && saved.acknowledgedCloudDisclosure)
        #expect(!saved.allowedDocumentIDs.contains(local))
        #expect(try Data(contentsOf: otherURL) == otherBytes)
        #expect(try Data(contentsOf: f.store.snapshotURL) == snapshot)
        #expect(!FileManager.default.fileExists(atPath: f.source("existing.pdf").path))
        #expect(try Data(contentsOf: f.source("added.pdf")) == Data("new original".utf8))
    }
}
