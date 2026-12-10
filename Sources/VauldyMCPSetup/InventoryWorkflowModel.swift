import AppKit
import SwiftUI
import VauldyCore
import VauldyMCPRuntime
import VauldyRelay

struct InventoryGrantApproval {
    let profile: MCPAccessProfile
    let ids: Set<UUID>
    let digest: String
    let acknowledgedReview: Bool
}

@MainActor
final class InventoryWorkflowModel: ObservableObject, Identifiable {
    let id = UUID()
    let installation: MCPInstallation
    let store: LocalDocumentStore
    let worker: LocalImportWorker
    let localExecutable: URL
    @Published var profile: MCPAccessProfile
    let updatesChatGPT: Bool
    var createConnection: (@MainActor (MCPAccessProfile, String) async throws -> Void)?
    @Published var onlyUnshared = false
    @Published var localChoices: [UUID: String] = [:]
    private static var lastOverview: (url: URL, report: MCPInventoryQualityReport)?
    // Display findings survive a cheap list refresh only while the saved record
    // version still matches. They never replace the fresh confirmation report.
    private var checkedDisplayRows: [UUID: MCPInventoryQualityReport.Row] = [:]
    private var checkingSelectedOriginals = false
    @Published var disclosureText: String?
    func showDisclosure(_ id: UUID) {
        let url = snapshotURL
        run("Chatbot-Vorschau wird lokal vorbereitet …") { [self] in
            let text = try await Task.detached {
                guard let document = try LocalInventoryFingerprint.selectedDocuments(url, ids: [id]).first else { throw MCPAccessError.unavailable }
                return try ReadOnlyMCPRuntime.disclosurePreview(document)
            }.value
            try Task.checkCancellation()
            disclosureText = text.isEmpty ? "Kein lesbarer Text verfügbar." : text
        }
    }
    var documentFingerprints: [UUID: String] = [:]
    var isNewConnection: Bool { createConnection != nil }
    var snapshotURL: URL { LocalDocumentStore.resolvedSnapshotURL(URL(fileURLWithPath: profile.vaultPath)) }
    var usesLocalStore: Bool { snapshotURL == store.snapshotURL }
    func currentReport(verifyOriginalIDs: Set<UUID>? = nil, grantScope: Set<UUID>? = nil) async throws -> MCPInventoryQualityReport {
        if usesLocalStore {
            return try await MCPInventoryQualityService(store: store).report(verifyOriginalIDs: verifyOriginalIDs, grantScope: grantScope,
                onOriginalCheck: { [weak self] index, total, name in
                    Task { @MainActor in
                        guard let self, self.busy, self.checkingSelectedOriginals else { return }
                        self.reportCheckDone = index - 1
                        self.reportCheckTotal = total
                        self.currentOriginalName = name
                        self.currentOriginalStartedAt = Date()
                        self.progress = "Original \(index) von \(total) prüfen · \(name)"
                    }
                }) { [weak self] done, total in
                if done == total || done % 20 == 0 {
                    Task { @MainActor in
                        guard let self, self.busy, self.checkingSelectedOriginals else { return }
                        self.reportCheckDone = done
                        self.reportCheckTotal = total
                        if done == total {
                            self.currentOriginalName = ""; self.currentOriginalStartedAt = nil
                            self.progress = "\(done) Originale geprüft."
                        }
                    }
                }
            }
        }
        return try await MCPInventoryQualityService.archiveReport(at: snapshotURL, verifyOriginalIDs: verifyOriginalIDs, grantScope: grantScope)
    }
    var selectionChanged: Bool { selected != profile.allowedDocumentIDs }
    let didUpdate: @MainActor (RelayUIState?) -> Void
    var relayDidRespond: (@MainActor (RelayUIResponse) -> Void)?
    let requestRelay: @Sendable (RelayUIRequest) async throws -> RelayUIResponse
    @Published var step = 0
    @Published var sources: [LocalWatchedFolder] = []
    @Published var sourceIDs: Set<UUID> = []
    @Published var recursive = true
    @Published var plan: LocalInventoryPlan?
    @Published var importIssues: [LocalInventoryPlan.Issue] = []
    @Published var report: MCPInventoryQualityReport?
    @Published var selected: Set<UUID> = []
    @Published var acknowledged = false
    @Published var acknowledgedReview = false
    @Published var busy = false
    @Published var committing = false
    @Published var progress = ""
    @Published var reportCheckDone = 0
    @Published var reportCheckTotal = 0
    @Published var reportPreparing = false
    @Published var currentOriginalName = ""
    @Published var currentOriginalStartedAt: Date?
    @Published var error = ""
    @Published var completed = false
    @Published var updatedAccessEnabled = false
    @Published var search = ""
    @Published var previewURL: URL?
    var previewAccess: LocalOriginalAccess?
    var task: Task<Void, Never>?

    init(installation: MCPInstallation, executable: URL, profile: MCPAccessProfile, updatesChatGPT: Bool,
         relayRequest: (@Sendable (RelayUIRequest) async throws -> RelayUIResponse)? = nil,
         didUpdate: @escaping @MainActor (RelayUIState?) -> Void) {
        self.installation = installation; self.profile = profile; self.updatesChatGPT = updatesChatGPT; self.didUpdate = didUpdate
        requestRelay = relayRequest ?? { request in try await RelayUIControl(installation: installation).request(request) }
        selected = profile.allowedDocumentIDs
        localExecutable = executable
        store = .init(root: installation.root.appendingPathComponent("vault"))
        worker = .init(store: store, executable: executable, watchFolders: false)
    }
    var reviewCount: Int { report.map { selected.subtracting(profile.allowedDocumentIDs).intersection($0.selectionReviewIDs).count } ?? 0 }
    var addedCount: Int { selected.subtracting(profile.allowedDocumentIDs).count }
    var removedCount: Int { profile.allowedDocumentIDs.subtracting(selected).count }
    var visibleRows: [MCPInventoryQualityReport.Row] {
        report?.rows.filter { row in
            (!onlyUnshared || !profile.allowedDocumentIDs.contains(row.id))
                && (search.isEmpty || row.title.localizedCaseInsensitiveContains(search))
        }.sorted { left, right in
            let leftRank = profile.allowedDocumentIDs.contains(left.id) ? 2 : left.selectable ? 0 : 1
            let rightRank = profile.allowedDocumentIDs.contains(right.id) ? 2 : right.selectable ? 0 : 1
            return leftRank == rightRank ? left.title.localizedStandardCompare(right.title) == .orderedAscending : leftRank < rightRank
        } ?? []
    }
    var visibleNewEligibleIDs: Set<UUID> {
        let reviewIDs = report?.selectionReviewIDs ?? []
        return Set(visibleRows.filter {
            $0.selectable && !reviewIDs.contains($0.id) && !profile.allowedDocumentIDs.contains($0.id)
        }.map(\.id))
    }
    var visibleReviewSelectableIDs: Set<UUID> {
        let reviewIDs = report?.selectionReviewIDs ?? []
        return Set(visibleRows.filter {
            $0.selectable && reviewIDs.contains($0.id) && !profile.allowedDocumentIDs.contains($0.id)
        }.map(\.id))
    }
    var visibleReviewKeptLocalCount: Int { visibleReviewSelectableIDs.count(where: isKeptLocal) }
    var newSelectableCount: Int {
        report?.rows.count { $0.selectable && !profile.allowedDocumentIDs.contains($0.id) } ?? 0
    }
    var unavailableNewCount: Int {
        report?.rows.count { !$0.selectable && !profile.allowedDocumentIDs.contains($0.id) } ?? 0
    }
    var newlySelectedIDs: Set<UUID> { selected.subtracting(profile.allowedDocumentIDs) }
    var blockedSelectedIDs: Set<UUID> {
        guard let report else { return [] }
        // A pending check alone must not block selecting a previously readable
        // original. Confirmation still verifies every newly selected original.
        return newlySelectedIDs.subtracting(report.selectableIDs)
    }
    var canRestoreSelectedOriginalAccess: Bool {
        let blocked = blockedSelectedIDs
        return usesLocalStore && (report?.rows.contains {
            blocked.contains($0.id) && $0.requiresOriginalVerification && $0.original != .available
        } ?? false)
    }
    func blockedSelectionReason(for id: UUID) -> String {
        guard let row = report?.rows.first(where: { $0.id == id }) else {
            return "Nicht mehr im aktuellen Dokumentbestand."
        }
        if row.original == .changed { return "Die Originaldatei wurde verändert. Wähle die aktuelle Fassung neu aus." }
        if row.original == .unavailable { return "Die Originaldatei ist nicht erreichbar. Erteile den Zugriff auf den Originalordner erneut." }
        if !row.readable { return "Es ist noch kein nutzbarer Dokumenttext vorhanden. Prüfe den Text dieses Dokuments." }
        return "Der Zugriff auf die Originaldatei muss erneut geprüft werden."
    }
    func removeBlockedSelection() {
        guard !busy else { return }
        selected.subtract(blockedSelectedIDs)
        acknowledged = false; acknowledgedReview = false
        error = ""; step = 1
    }
    var selectedOutsideVisibleRowsCount: Int {
        newlySelectedIDs.subtracting(Set(visibleRows.map(\.id))).count
    }
    func selectAllVisibleEligible() {
        guard !busy else { return }
        selected.formUnion(visibleNewEligibleIDs)
        acknowledged = false; acknowledgedReview = false
        error = ""
    }
    func selectAllVisibleReview() {
        guard !busy else { return }
        selected.formUnion(visibleReviewSelectableIDs)
        acknowledged = false; acknowledgedReview = false
        error = ""
    }
    func clearNewSelection() {
        guard !busy else { return }
        selected.subtract(newlySelectedIDs)
        acknowledged = false; acknowledgedReview = false
        error = ""
    }
    func loadSources() async {
        do { sources = try await LocalWatchedFolderStore(store: store).folders(); sourceIDs = Set(sources.filter(\.enabled).map(\.id)) }
        catch { self.error = error.localizedDescription }
    }
    func chooseSources() {
        let panel = NSOpenPanel(); panel.title = "Originalordner auswählen"
        panel.message = "Originaldateien bleiben unverändert. Dieser einmalige Abgleich richtet keine Ordnerüberwachung ein."
        panel.canChooseFiles = false; panel.canChooseDirectories = true; panel.allowsMultipleSelection = true
        guard panel.runModal() == .OK else { return }
        do {
            let service = LocalInventoryReconciler(store: store)
            for url in panel.urls {
                let folder = try service.source(url, recursive: recursive)
                if let prior = sources.firstIndex(where: { $0.path == folder.path }) { sourceIDs.remove(sources[prior].id); sources.remove(at: prior) }
                sources.append(folder); sourceIDs.insert(folder.id)
            }
            plan = nil; error = ""
        } catch { self.error = error.localizedDescription }
    }
    func run(_ message: String, operation: @escaping @MainActor () async throws -> Void) {
        guard !busy else { return }
        busy = true; progress = message; error = ""
        task = Task {
            defer { busy = false; task = nil; progress = "" }
            do { try await operation() }
            catch is CancellationError { self.error = "Abgebrochen. Bereits erfasste Dokumente bleiben erhalten; die Freigabe wurde nicht erweitert." }
            catch { self.error = error.localizedDescription }
        }
    }
    func inspect() {
        let chosen = sources.filter { sourceIDs.contains($0.id) }
        run("Quellen werden gelesen und mit dem Bestand verglichen …") { [self] in
            plan = try await LocalInventoryReconciler(store: store).inspect(chosen)
        }
    }
    func makeReport() async throws {
        let currentProfile = isNewConnection ? profile : try FileMCPProfileSource(url: installation.profileURL(profile.connectionID)).load()
        guard currentProfile.vaultPath == profile.vaultPath else { throw LocalInventoryError.wrongStore }
        profile = currentProfile
        report = nil; acknowledged = false; acknowledgedReview = false
        reportCheckDone = 0; reportCheckTotal = 0; reportPreparing = false
        currentOriginalName = ""; currentOriginalStartedAt = nil
        reportPreparing = true
        progress = "Freigabeübersicht wird vorbereitet …"
        let digest = try LocalInventoryFingerprint.snapshot(snapshotURL)
        let value: MCPInventoryQualityReport
        if let cached = Self.lastOverview, cached.url == snapshotURL, cached.report.snapshotDigest == digest {
            value = cached.report
        } else {
            if usesLocalStore { value = try await MCPInventoryQualityService(store: store).overview() }
            else { value = try await currentReport(verifyOriginalIDs: []) }
            Self.lastOverview = (snapshotURL, value)
        }
        let versions = Dictionary(uniqueKeysWithValues: value.rows.map { ($0.id, $0.version) })
        checkedDisplayRows = checkedDisplayRows.filter { versions[$0.key] == $0.value.version }
        report = .init(createdAt: value.createdAt, snapshotDigest: value.snapshotDigest,
            rows: value.rows.map { checkedDisplayRows[$0.id] ?? $0 })
        documentFingerprints = Dictionary(uniqueKeysWithValues: value.rows.map { ($0.id, $0.localFingerprint) })
        if !isNewConnection { localChoices = try MCPLocalDocumentChoices(installation: installation).load(for: profile.connectionID) }
        step = 1
    }
    func importAndReport() {
        guard let plan else { return }
        run("Neue und geänderte Dateien werden lokal erfasst …") { [self] in
            let result = try await LocalInventoryReconciler(store: store).apply(plan, worker: worker) { [weak self] value in
                Task { @MainActor in self?.progress = value.stage }
            }
            importIssues = result.issues
            try await makeReport()
        }
    }
    func reportOnly() {
        run("Dokumente und Originalzugriff werden geprüft …") { [self] in
            try await makeReport()
            // Explicit retry also revisits known failures after deselection.
            // Otherwise a repaired source with the same saved record version
            // would remain permanently disabled by its previous display finding.
            let present = Set(report?.rows.map(\.id) ?? [])
            let previouslyBlocked = Set(checkedDisplayRows.values.filter { !$0.selectable }.map(\.id))
                .intersection(present)
            let ids = newlySelectedIDs.union(previouslyBlocked)
            guard !ids.isEmpty else { return }
            let current = try await verifyOriginals(ids)
            incorporateVerification(current)
            if !blockedSelectedIDs.isEmpty {
                throw InventoryWorkflowProblem(message: selectionProblemDescription)
            }
            if reviewCount > 0 {
                error = "\(SetupText.documents(reviewCount)) \(reviewCount == 1 ? "hat" : "haben") Prüfhinweise. Prüfe die Hinweise und bestätige anschließend deine Auswahl erneut."
            }
        }
    }

    private func verifyOriginals(_ ids: Set<UUID>) async throws -> MCPInventoryQualityReport {
        reportPreparing = false; reportCheckDone = 0; reportCheckTotal = ids.count
        currentOriginalName = ""; currentOriginalStartedAt = nil
        progress = ids.isEmpty ? "Bestand und Freigabe werden geprüft …" : "Originalzugriff prüfen · 0 von \(ids.count)"
        checkingSelectedOriginals = true
        defer {
            checkingSelectedOriginals = false
            currentOriginalName = ""; currentOriginalStartedAt = nil
        }
        let current = try await currentReport(verifyOriginalIDs: ids, grantScope: ids)
        try Task.checkCancellation()
        reportCheckDone = ids.count
        progress = "\(ids.count) Originale geprüft."
        return current
    }

    private func incorporateVerification(_ current: MCPInventoryQualityReport) {
        var updates: [UUID: MCPInventoryQualityReport.Row] = [:]
        for row in current.rows {
            var display = row
            // This merged overview is not a reusable grant attestation. The
            // next confirmation always obtains its own scoped verification.
            display.originalVerificationPending = row.requiresOriginalVerification
            updates[row.id] = display
            checkedDisplayRows[row.id] = display
            documentFingerprints[row.id] = row.localFingerprint
        }
        let overview = report ?? current
        let existingIDs = Set(overview.rows.map(\.id))
        let rows = overview.rows.map { updates[$0.id] ?? $0 }
            + current.rows.filter { !existingIDs.contains($0.id) }.compactMap { updates[$0.id] }
        report = .init(createdAt: overview.createdAt, snapshotDigest: overview.snapshotDigest, rows: rows)
    }

    private var selectionProblemDescription: String {
        let ids = blockedSelectedIDs.sorted { $0.uuidString < $1.uuidString }
        let examples = ids.prefix(2).map { id in
            let title = report?.rows.first(where: { $0.id == id })?.title ?? "Dokument \(id.uuidString.prefix(8))"
            let name = String(title.prefix(100)).replacingOccurrences(of: "\n", with: " ")
            return "„\(name)“: \(blockedSelectionReason(for: id))"
        }.joined(separator: " ")
        return "Für \(SetupText.documents(ids.count)) ist die Freigabe noch nicht möglich. \(examples) Die Auswahl wurde noch nicht gespeichert."
    }
    func isKeptLocal(_ id: UUID) -> Bool {
        guard let fingerprint = documentFingerprints[id] else { return false }
        return localChoices[id] == "*" || localChoices[id] == fingerprint
    }
    func keepLocal(_ id: UUID) {
        guard !busy, !isNewConnection, !profile.allowedDocumentIDs.contains(id),
              let fingerprint = documentFingerprints[id] else { return }
        do {
            try MCPLocalDocumentChoices(installation: installation).keepLocal([id: fingerprint], for: profile)
            localChoices = try MCPLocalDocumentChoices(installation: installation).load(for: profile.connectionID)
            selected.remove(id)
            acknowledged = false
            didUpdate(nil)
        } catch { self.error = error.localizedDescription }
    }
    func preview(_ id: UUID) {
        run("Original wird geöffnet …") { [self] in
            previewAccess?.close()
            let access = try await store.openOriginal(for: id)
            previewAccess = access; previewURL = access.url
        }
    }
    func setSelected(_ value: Bool, id: UUID) {
        guard !busy, !value || profile.allowedDocumentIDs.contains(id) || report?.selectableIDs.contains(id) == true else { return }
        if value { selected.insert(id) } else { selected.remove(id) }
        acknowledged = false; acknowledgedReview = false
        error = ""
    }
    func prepareApproval() {
        guard !busy, acknowledged, let report, blockedSelectedIDs.isEmpty,
              reviewCount == 0 || acknowledgedReview else { return }
        confirm(.init(profile: profile, ids: selected, digest: LocalInventoryFingerprint.grantDigest(Dictionary(uniqueKeysWithValues: report.rows.filter { newlySelectedIDs.contains($0.id) }.map { ($0.id, $0.version) })), acknowledgedReview: acknowledgedReview))
    }
    func confirm(_ frozen: InventoryGrantApproval) {
        run("Bestand und bestätigte Freigabe werden erneut geprüft …") { [self] in
            committing = true; defer { committing = false }
            let newlyGranted = frozen.ids.subtracting(frozen.profile.allowedDocumentIDs)
            let current = try await verifyOriginals(newlyGranted)
            incorporateVerification(current)
            guard current.snapshotDigest == frozen.digest else {
                acknowledged = false; acknowledgedReview = false; step = 1
                throw LocalInventoryError.changed
            }
            do {
                try current.validateSelection(frozen.ids, acknowledgedReview: frozen.acknowledgedReview, preserving: frozen.profile.allowedDocumentIDs)
            } catch MCPAccessError.notAuthorized {
                acknowledged = false; acknowledgedReview = false; step = 1
                if !blockedSelectedIDs.isEmpty { throw InventoryWorkflowProblem(message: selectionProblemDescription) }
                let review = newlyGranted.intersection(current.reviewIDs).count
                if review > 0 {
                    throw InventoryWorkflowProblem(message: "\(SetupText.documents(review)) \(review == 1 ? "hat" : "haben") Prüfhinweise. Prüfe die Hinweise und bestätige die angezeigte Auswahl erneut. Die Freigabe wurde noch nicht gespeichert.")
                }
                throw InventoryWorkflowProblem(message: "Die ausgewählten Originale konnten noch nicht vollständig bestätigt werden. Prüfe sie erneut, bevor du die Freigabe bestätigst.")
            }
            progress = "Originale geprüft · Freigabe wird gespeichert …"
            if let createConnection {
                var created = frozen.profile
                try created.applySelection(frozen.ids, acknowledged: true, newConnection: true)
                try await createConnection(created, frozen.digest)
                updatedAccessEnabled = created.enabled
                completed = true
                didUpdate(nil)
                return
            }
            let state: RelayUIState?
            if updatesChatGPT {
                let response = try await requestRelay(.init(profileID: profile.connectionID,
                    revision: frozen.profile.revision, profileFingerprint: try frozen.profile.disclosureFingerprint(), documentIDs: frozen.ids, snapshotDigest: frozen.digest, nativeVerification: current.nativeVerification,
                    acknowledgedReview: frozen.acknowledgedReview))
                relayDidRespond?(response)
                if let problem = response.error { didUpdate(response.state); throw InventoryWorkflowProblem(message: problem) }
                state = response.state
            } else {
                let update = {
                    try LocalInventoryFingerprint.checkGrant(frozen.digest, url: self.snapshotURL, ids: newlyGranted)
                    return try self.installation.updateSelection(frozen.ids, for: frozen.profile.connectionID, expectedRevision: frozen.profile.revision,
                        acknowledgedDisclosure: true, expectedFingerprint: frozen.profile.disclosureFingerprint())
                }
                if usesLocalStore { _ = try store.withGrant(frozen.digest, ids: newlyGranted, perform: update) }
                else { _ = try update() }
                state = nil
            }
            updatedAccessEnabled = try FileMCPProfileSource(url: installation.profileURL(profile.connectionID)).load().enabled
            completed = true; didUpdate(state)
        }
    }

}
struct InventoryWorkflowProblem: LocalizedError {
    let message: String
    var errorDescription: String? { message }
}

extension SetupModel {
    func startInventoryWorkflow(profile requested: MCPAccessProfile? = nil, newDocuments: Bool = false,
                                sources: Bool = false, guidedChatGPT: Bool = false) {
        guard connectionActionAvailable() else { return }
        guard let requestedProfile = requested ?? activeConnection else {
            relayError = "Wähle zuerst die Dokumentfreigabe aus, die du mit ChatGPT verwenden möchtest."
            presentRelayRecovery()
            return
        }
        guard let executable = localExecutable else {
            relayError = "Die Vauldy-Programme fehlen. Öffne das vollständige Installationspaket und aktualisiere die Software."
            showError(relayError)
            return
        }
        busy = true
        inventoryPresentationTask = Task {
            defer { busy = false; inventoryPresentationTask = nil }
            do {
                // Re-read the exact profile; a stale list entry cannot resurrect
                // a removed grant or substitute another similarly named one.
                let target = try FileMCPProfileSource(url: installation.profileURL(requestedProfile.connectionID)).load()
                guard target.connectionID == requestedProfile.connectionID else { throw MCPAccessError.stale }
                var paired = false
                if target.connectionKind == .oauth || guidedChatGPT || usesChatGPTRelay(target) {
                    let response = try await requestRelay(.init(.status))
                    acceptRelayResponse(response)
                    if response.state.keychainNeedsApproval {
                        section = .oauth
                        throw InventoryWorkflowProblem(message: "Bestätige zuerst den Schlüsselbundzugriff über „Mac-Freigabe bestätigen“. Danach kannst du die Dokumentauswahl öffnen.")
                    }
                    if let error = response.error { throw InventoryWorkflowProblem(message: error) }
                    paired = response.state.paired && response.state.profileID == target.connectionID
                    if paired && response.state.grantProfileUnavailable {
                        presentRelayRecovery()
                        throw InventoryWorkflowProblem(message: "Die Dokumentfreigabe dieser Anmeldung ist nicht mehr verfügbar. Richte die Verbindung mit einer vorhandenen Auswahl neu ein.")
                    }
                    if paired && !response.state.supportsGrantUpdate {
                        section = .settings
                        throw InventoryWorkflowProblem(message: "Aktualisiere unter Einstellungen die Vauldy-Software, um diese Freigabe zu bearbeiten.")
                    }
                }
                let workflow = InventoryWorkflowModel(installation: installation, executable: executable, profile: target,
                    updatesChatGPT: paired, relayRequest: requestRelay) { [weak self] state in
                        guard let self else { return }
                        if let state { self.relayState = state; self.relayRunning = state.running }
                        self.refreshConnections()
                        self.refreshLocalChoices()
                        if self.activeConnectionID == target.connectionID,
                           let updated = self.activeConnection {
                            self.load(URL(fileURLWithPath: updated.vaultPath), profile: updated)
                        }
                    }
                workflow.relayDidRespond = { [weak self] response in self?.acceptRelayResponse(response) }
                workflow.onlyUnshared = newDocuments
                workflow.step = sources ? 0 : 1
                activeConnectionID = target.connectionID
                if guidedChatGPT {
                    editing = target
                    relayProfileID = target.connectionID
                    clientSelection = "oauth-chatgpt"
                    showingSetup = true
                }
                inventoryWorkflow = workflow
                if showingSetup { setupStep = 1 }
                failure = false; message = ""
                if !sources { workflow.reportOnly() }
            } catch {
                relayError = error.localizedDescription
                if (relayState.paired || relayState.pairID != nil),
                   relayState.profileID == requestedProfile.connectionID,
                   (try? FileMCPProfileSource(url: installation.profileURL(requestedProfile.connectionID)).load()) == nil {
                    presentRelayRecovery()
                }
                showError(error.localizedDescription)
            }
        }
    }
}
