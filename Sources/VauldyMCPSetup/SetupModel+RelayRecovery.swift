import Foundation
import VauldyMCPRuntime
import VauldyRelay

enum SetupRelayRecoveryContinuation {
    case existing(UUID)
    case newSelection
}

extension SetupModel {
    /// A stored login belongs to one exact profile. A new grant with the same
    /// display name is never a substitute for that binding.
    var relayConnectionProfile: MCPAccessProfile? {
        if relayState.paired || relayState.pairID != nil {
            guard !relayState.grantProfileUnavailable, let id = relayState.profileID else { return nil }
            return connections.first { $0.connectionID == id }
        }
        if let id = relayProfileID {
            return connections.first { $0.connectionID == id && $0.connectionKind == .oauth }
        }
        return activeConnection.flatMap { usesChatGPTRelay($0) ? $0 : nil }
    }

    var relayNeedsNewConnection: Bool {
        (relayState.paired || relayState.pairID != nil) && relayConnectionProfile == nil
    }

    var relayConnectionChoices: [MCPAccessProfile] {
        connections.filter { profile in
            profile.connectionKind == .oauth && profile.enabled && profile.acknowledgedCloudDisclosure
                && !profile.allowedDocumentIDs.isEmpty
                && !oauthConnections.contains(where: { $0.profileID == profile.connectionID })
        }
    }

    /// A successful fresh observation replaces an earlier failure. Keeping the
    /// old error would suppress all subsequent background status refreshes.
    func acceptRelayResponse(_ response: RelayUIResponse) {
        let previousError = relayError
        relayState = response.state
        relayRunning = response.state.running
        relayError = response.error ?? ""
        if response.error == nil, !previousError.isEmpty, failure, message == previousError {
            message = ""
            failure = false
        }
        if response.state.paired || response.state.pairID != simplePairingID {
            simplePairingCode = ""
            simplePairingID = nil
        }
    }

    func openRelayConnection() {
        guard connectionActionAvailable() else { return }
        if relayState.keychainNeedsApproval { authorizeRelay(); return }
        guard let profile = relayConnectionProfile else {
            presentRelayRecovery()
            return
        }
        showSimpleConnection(profile)
    }

    func presentRelayRecovery() {
        relayRecoveryContinuation = nil
        if showingSetup {
            relayRecoveryAfterSetup = true
            inventoryWorkflow = nil
            showingSetup = false
        } else {
            showingRelayRecovery = true
        }
    }

    func setupWizardDismissed() {
        if relayRecoveryAfterSetup {
            relayRecoveryAfterSetup = false
            showingRelayRecovery = true
        }
    }

    func editRelayGrant() {
        guard connectionActionAvailable() else { return }
        guard let profile = relayConnectionProfile else {
            presentRelayRecovery()
            return
        }
        startInventoryWorkflow(profile: profile, guidedChatGPT: true)
    }

    /// Called only after the native recovery confirmation. Revocation must
    /// succeed before the UI offers a replacement login. No profile is selected
    /// or enabled automatically, and a different current login is not removed.
    func reconnectRelay() {
        reconnectRelay(expectedProfileID: relayState.profileID)
    }

    func reconnectRelay(expectedProfileID: UUID?) {
        guard connectionActionAvailable(), !relayRefreshing else { return }
        guard relayState.supportsScopedDisconnect else {
            relayError = "Aktualisiere zuerst die Vauldy-Software. Die installierte Version kann diese Anmeldung noch nicht gezielt erneuern."
            return
        }
        guard expectedProfileID == relayState.profileID else {
            relayError = "Die Anmeldung hat sich inzwischen geändert. Prüfe die angezeigte Verbindung und bestätige sie erneut."
            return
        }
        guard relayState.paired || relayState.pairID != nil else {
            relayProfileID = nil
            showingRelayRecovery = true
            return
        }
        guard let expectedID = expectedProfileID else {
            relayError = "Die gespeicherte Anmeldung konnte nicht eindeutig zugeordnet werden. Aktualisiere den Status und versuche es erneut."
            return
        }
        busy = true
        relayError = ""
        relayActionTask = Task {
            defer { busy = false; relayActionTask = nil }
            do {
                let response = try await requestRelay(.init(.disconnect, profileID: expectedID))
                acceptRelayResponse(response)
                guard response.error == nil else { return }
                guard !response.state.paired, response.state.pairID == nil else {
                    relayError = "Die gespeicherte Anmeldung hat sich geändert. Prüfe den Status erneut, bevor du fortfährst."
                    return
                }
                relayProfileID = nil
                simplePairingCode = ""; simplePairingID = nil
                refreshConnections()
                showingRelayRecovery = true
            } catch { relayError = error.localizedDescription }
        }
    }

    func chooseRelayRecoveryProfile(_ id: UUID) {
        guard connectionActionAvailable(), !relayState.paired, relayState.pairID == nil,
              relayConnectionChoices.contains(where: { $0.connectionID == id }) else { return }
        relayRecoveryContinuation = .existing(id)
        showingRelayRecovery = false
    }

    func createRelayRecoverySelection() {
        guard connectionActionAvailable(), !relayState.paired, relayState.pairID == nil else { return }
        relayRecoveryContinuation = .newSelection
        showingRelayRecovery = false
    }

    /// Present the next sheet only after the recovery sheet has closed.
    func relayRecoveryDismissed() {
        let next = relayRecoveryContinuation
        relayRecoveryContinuation = nil
        switch next {
        case .existing(let id):
            do {
                let profile = try FileMCPProfileSource(url: installation.profileURL(id)).load()
                guard profile.connectionID == id, profile.connectionKind == .oauth,
                      profile.enabled, profile.acknowledgedCloudDisclosure,
                      !profile.allowedDocumentIDs.isEmpty else { throw MCPAccessError.stale }
                refreshConnections()
                try uiFlowPreferences.markChatGPTRelay(profileID: id)
                relayProfileID = id
                showSimpleConnection(profile)
            } catch {
                relayError = "Diese Dokumentauswahl ist nicht mehr verfügbar. Wähle die Freigabe erneut aus."
                showingRelayRecovery = true
            }
        case .newSelection:
            beginSimpleSetup()
        case nil: break
        }
    }

    @discardableResult
    func connectionActionAvailable() -> Bool {
        if busy {
            relayError = "Vauldy schließt den laufenden Vorgang ab. Danach kannst du hier fortfahren."
            return false
        }
        if importing {
            relayError = "Der Dokumentimport läuft noch. Warte, bis er abgeschlossen ist, und öffne dann die Freigabe."
            return false
        }
        return true
    }
}
