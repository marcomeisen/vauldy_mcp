import AppKit
import UniformTypeIdentifiers
import VauldyCore
import VauldyMCPRuntime
import VauldyRelay

extension SetupModel {
    /// Presentation only. Authorization remains in the existing inventory and
    /// relay management boundaries, never in the overview's state machine.
    var simpleReadiness: MCPCompanionState {
        let profile = activeConnection
        let relay: MCPCompanionState.RelayStatus? = profile.map(usesChatGPTRelay) == true ? .init(
            provisioned: relayState.provisioned,
            paired: relayState.paired,
            profileID: relayState.profileID,
            pairingPending: relayState.pairID != nil,
            pairingExpires: relayState.pairingExpires,
            running: relayRunning,
            keychainNeedsApproval: relayState.keychainNeedsApproval,
            grantNeedsUpdate: relayState.grantNeedsUpdate,
            hasError: !relayError.isEmpty || !managementError.isEmpty
        ) : nil
        return MCPCompanionState(profile: profile, instances: managementError.isEmpty ? instances : nil,
            binding: profile.flatMap { bindings[$0.connectionID] },
            expectedBuildID: software?.installedBuildID, relay: relay)
    }

    func usesChatGPTRelay(_ profile: MCPAccessProfile) -> Bool {
        // Earlier setup versions also allowed a locally typed profile in the
        // relay picker. Its exact saved binding still takes precedence.
        if (relayState.paired || relayState.pairID != nil), relayState.profileID == profile.connectionID { return true }
        guard profile.connectionKind == .oauth else { return false }
        // A self-hosted OAuth connection must not be presented as a ChatGPT relay.
        if oauthConnections.contains(where: { $0.profileID == profile.connectionID }) { return false }
        if showingSetup && relayProfileID == profile.connectionID && clientSelection == "oauth-chatgpt" { return true }
        return uiFlowPreferences.isChatGPTRelay(profileID: profile.connectionID)
    }

    func beginSimpleSetup(useExample: Bool = false) {
        guard !busy, !importing else { return }
        if software?.state == .notInstalled {
            exampleAfterInstallation = useExample
            connectAfterInstallation = false
            showingInstallation = true
            return
        }
        newConnection()
        if useExample { selectDocumentsOnSetupAppear = false; self.useExample() }
    }

    func continueSimpleSetup() {
        guard !busy, !importing else { return }
        if !managementError.isEmpty {
            Task { await refreshManagement(checkBindings: true) }
            return
        }
        switch simpleReadiness.action {
        case .startSetup: beginSimpleSetup()
        case .selectDocuments:
            if let profile = activeConnection { startInventoryWorkflow(profile: profile) }
            else { beginSimpleSetup() }
        case .resumeAccess:
            resumeCandidate = activeConnection
        case .authorizeKeychain: authorizeRelay()
        case .reviewGrant:
            if let profile = activeConnection { startInventoryWorkflow(profile: profile) }
        case .openConnectionSettings:
            if let profile = activeConnection, usesChatGPTRelay(profile) {
                showSimpleConnection(profile)
            } else {
                section = activeConnection?.connectionKind == .oauth ? .oauth : .connections
            }
        case .signIn:
            if let profile = activeConnection { showSimpleConnection(profile) }
        case .startService: startRelay()
        case .askFirstQuestion:
            if let profile = activeConnection { showSimpleConnection(profile) }
        }
    }

    func showSimpleConnection(_ profile: MCPAccessProfile) {
        guard !busy, !importing else { return }
        activeConnectionID = profile.connectionID
        editing = profile
        if usesChatGPTRelay(profile) {
            clientSelection = "oauth-chatgpt"
            relayProfileID = profile.connectionID
        } else if profile.connectionKind == .oauth {
            clientSelection = "oauth-claude"
        } else {
            clientSelection = profile.desktopClient?.rawValue ?? "manual"
        }
        inventoryWorkflow = nil
        setupStep = 2
        showingSetup = true
    }

    func chooseDocuments() {
        guard !busy, !importing else { return }
        let panel = NSOpenPanel()
        panel.title = "Dokumente auswählen"
        panel.prompt = "Hinzufügen"
        panel.message = "Wähle Dateien oder Ordner. Vauldy liest sie auf diesem Mac. Die Freigabe für einen Chatbot bestimmst du danach."
        panel.allowedContentTypes = [.pdf, .png, .jpeg, .tiff, .heic] + [UTType(filenameExtension: "eml")].compactMap { $0 }
        panel.canChooseFiles = true
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = true
        let subfolders = NSButton(checkboxWithTitle: "Unterordner einbeziehen", target: nil, action: nil)
        subfolders.state = .on
        subfolders.sizeToFit()
        panel.accessoryView = subfolders
        panel.isAccessoryViewDisclosed = true
        guard panel.runModal() == .OK else { return }
        importFiles(panel.urls, folderRecursive: subfolders.state == .on)
    }

    func setupBackToDocuments() {
        guard !busy, !importing, inventoryWorkflow?.busy != true else { return }
        if let workflow = inventoryWorkflow, !workflow.isNewConnection {
            activeConnectionID = workflow.profile.connectionID
            inventoryWorkflow = nil
            setupStep = 2
            return
        }
        // Returning does not remove a saved connection or any imported file.
        inventoryWorkflow = nil
        setupStep = 0
    }

    func continueAfterGrant() {
        guard !busy, let workflow = inventoryWorkflow, workflow.completed,
              let profile = connections.first(where: { $0.connectionID == workflow.profile.connectionID }) else { return }
        activeConnectionID = profile.connectionID
        relayProfileID = profile.connectionID
        inventoryWorkflow = nil
        setupStep = 2
    }

    func keepSetupLocalOnly() {
        guard !busy, inventoryWorkflow?.busy != true else { return }
        inventoryWorkflow = nil
        showingSetup = false
        setupStep = 0
        section = .overview
        failure = false
        message = importing
            ? "Der Import läuft weiter. Die hinzugefügten Dokumente bleiben zunächst nur auf diesem Mac."
            : "Die hinzugefügten Dokumente bleiben auf diesem Mac. Es wurde keine weitere Chatbot-Freigabe erteilt."
    }

    func finishSimpleSetup() {
        guard !busy, inventoryWorkflow?.busy != true else { return }
        showingSetup = false
        inventoryWorkflow = nil
        section = .overview
    }

    var firstQuestion: String {
        guard let profile = activeConnection,
              LocalDocumentStore.resolvedSnapshotURL(URL(fileURLWithPath: profile.vaultPath)) == vaultURL,
              let document = documents.first(where: { profile.allowedDocumentIDs.contains($0.id) }) else {
            return "Fasse eines meiner freigegebenen Dokumente in drei Punkten zusammen. Nenne den Dokumenttitel und die Seiten als Quellen."
        }
        let title = String(documentDisplayName(document).replacingOccurrences(of: "\n", with: " ").prefix(140))
        return "Fasse das Dokument „\(title)“ in drei Punkten zusammen. Nenne die Seiten als Quellen und sage, wenn etwas nicht eindeutig belegt ist."
    }

    func copyFirstQuestion() {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(firstQuestion, forType: .string)
        message = "Frage kopiert. Du kannst sie im Chatbot einfügen."
        failure = false
    }

    func openChatGPT() {
        guard let url = URL(string: "https://chatgpt.com/") else { return }
        if !NSWorkspace.shared.open(url) { showError("ChatGPT konnte nicht geöffnet werden. Öffne chatgpt.com in deinem Browser.") }
    }

    func openAssistant() {
        guard let profile = activeConnection else { beginSimpleSetup(); return }
        if usesChatGPTRelay(profile) { openChatGPT(); return }
        let client = client(for: profile)
        if let identifier = client.map({ $0 == .claude ? "com.anthropic.claudefordesktop" : "com.openai.chat" }),
           let app = NSWorkspace.shared.urlForApplication(withBundleIdentifier: identifier) {
            NSWorkspace.shared.openApplication(at: app, configuration: .init())
        } else if profile.connectionKind == .oauth,
                  oauthConnections.contains(where: { $0.profileID == profile.connectionID && $0.provider == .claude && !$0.revoked }),
                  let url = URL(string: "https://claude.ai/") {
            NSWorkspace.shared.open(url)
        } else {
            section = .connections
            showError("Öffne deinen eingerichteten Chatbot und wähle dort Vauldy für deine Frage aus.")
        }
    }
}
