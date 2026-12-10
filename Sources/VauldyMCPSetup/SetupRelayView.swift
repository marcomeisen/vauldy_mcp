import SwiftUI
import AppKit
import VauldyRelay
import VauldyMCPRuntime
import CryptoKit

struct SetupRelayView: View {
    @ObservedObject var model: SetupModel
    @State private var confirmDisconnect = false
    @State private var confirmCancel = false
    private var working: Bool { model.busy || model.relayRefreshing || model.importing }
    private var profile: MCPAccessProfile? { model.relayConnectionProfile }
    private var selectionConfirmed: Bool {
        guard let profile else { return false }
        return profile.enabled && profile.acknowledgedCloudDisclosure
            && !profile.allowedDocumentIDs.isEmpty && !model.relayState.grantNeedsUpdate
            && !model.relayNeedsNewConnection
    }
    private var macConnected: Bool {
        selectionConfirmed && model.relayState.paired && model.relayRunning
            && !model.relayState.keychainNeedsApproval && model.relayError.isEmpty
    }

    var body: some View {
        GroupBox("ChatGPT verbinden") {
            VStack(alignment: .leading, spacing: 18) {
                Text("Vauldy führt dich von der Dokumentauswahl bis zu deiner ersten Frage in ChatGPT.")
                    .foregroundStyle(SetupDesign.secondary)
                SetupChatGPTSteps(selectionConfirmed: selectionConfirmed, macConnected: macConnected)
                Divider()
                nextStep
                    .disabled(working)
                if model.relayAuthorizing {
                    ProgressView("Warte auf deine Schlüsselbundfreigabe …")
                    Button("Freigabe abbrechen", role: .cancel, action: model.cancelRelayAuthorization)
                } else if model.busy {
                    ProgressView("Verbindung wird vorbereitet …")
                }
                if !model.relayError.isEmpty { SetupNotice(text: model.relayError, warning: true) }
                DisclosureGroup("Weitere Optionen") {
                    VStack(alignment: .leading, spacing: 12) {
                        Button("Status erneut prüfen") {
                            Task { await model.refreshRelay(explicit: true); await model.refreshManagement(checkBindings: true) }
                        }
                        if profile != nil {
                            Button("Dokumentauswahl bearbeiten", action: model.editRelayGrant)
                        }
                        if model.relayState.paired {
                            Button("Gespeicherte Anmeldung im Browser öffnen") {
                                if let url = URL(string: RelayCredentials.origin) { NSWorkspace.shared.open(url) }
                            }
                            Button("ChatGPT-Verbindung trennen", role: .destructive) { confirmDisconnect = true }
                        } else if model.relayState.pairID != nil {
                            Button("Anmeldung abbrechen", role: .cancel) { confirmCancel = true }
                        }
                    }.padding(.top, 10).disabled(working)
                }
                .font(.callout)
            }.padding(12)
        }
        .task {
            while !Task.isCancelled {
                await model.refreshRelay()
                do { try await Task.sleep(for: .seconds(2)) } catch { return }
            }
        }
        .confirmationDialog("Dokumentzugriff für ChatGPT bestätigen?", isPresented: Binding(get: { model.relayApproval != nil }, set: { if !$0 { model.relayApproval = nil } }), titleVisibility: .visible) {
            if let p = model.relayApproval { Button("Auswahl bestätigen und anmelden") {
                model.simplePairingCode = String(format: "%06d%06d", Int.random(in: 0...999_999), Int.random(in: 0...999_999))
                model.beginRelay(profile: p, pairingCodeHash: SHA256.hash(data: Data(model.simplePairingCode.utf8)).map { String(format: "%02x", $0) }.joined())
                model.relayApproval = nil
            } }
            Button("Abbrechen", role: .cancel) { model.relayApproval = nil }
        } message: {
            if let p = model.relayApproval { Text("ChatGPT darf \(SetupText.selectedDocuments(p.allowedDocumentIDs.count)) aus „\(p.connectionName)“ lesen. Angeforderte Inhalte werden auf diesem Mac bereinigt und an ChatGPT übertragen. Originaldateien bleiben lokal. Eine geänderte Auswahl erfordert eine neue Bestätigung.") }
        }
        .confirmationDialog("ChatGPT-Verbindung trennen?", isPresented: $confirmDisconnect, titleVisibility: .visible) {
            Button("Verbindung trennen", role: .destructive, action: model.disconnectRelay)
            Button("Behalten", role: .cancel) { }
        } message: {
            Text("Der Online-Gerätezugriff wird widerrufen und anschließend die lokale Anmeldung entfernt. Deine Dokumente und die lokale Dokumentauswahl bleiben erhalten.")
        }
        .confirmationDialog("Anmeldung abbrechen?", isPresented: $confirmCancel, titleVisibility: .visible) {
            Button("Anmeldung abbrechen", role: .destructive, action: model.disconnectRelay)
            Button("Fortsetzen", role: .cancel) { }
        }
    }

    @ViewBuilder private var nextStep: some View {
        if model.relayState.keychainNeedsApproval {
            actionCard(title: "Bestätige die gespeicherte Anmeldung am Mac.",
                detail: "Erlaube dem Vauldy-Verbindungsdienst den Zugriff im macOS-Schlüsselbund. Wähle dort „Immer erlauben“, damit die Verbindung im Hintergrund arbeiten kann. Du kannst abbrechen; die Anmeldung bleibt gespeichert.",
                action: "Mac-Freigabe bestätigen", perform: model.authorizeRelay)
        } else if model.relayNeedsNewConnection {
            actionCard(title: "Die bisherige Dokumentfreigabe ist nicht mehr verfügbar.",
                detail: "Die Anmeldung verweist auf eine Auswahl, die auf diesem Mac nicht mehr geöffnet werden kann. Richte die Verbindung mit einer neuen, ausdrücklich bestätigten Auswahl ein.",
                action: "Verbindung neu einrichten", perform: model.openRelayConnection)
        } else if !model.relayState.provisioned {
            actionCard(title: "Der Verbindungszugang fehlt noch.",
                detail: "Der private Zugang zum Vauldy-Verbindungsdienst ist auf diesem Mac noch nicht eingerichtet. Die Dokumentauswahl ist gespeichert. Sobald der Zugang bereitgestellt wurde, kannst du hier fortfahren.",
                action: "Status erneut prüfen", perform: refreshConnection)
        } else if model.relayState.paired {
            if let profile, !profile.enabled && !profile.allowedDocumentIDs.isEmpty {
                actionCard(title: "Der Dokumentzugriff ist pausiert.",
                    detail: "Entscheide, ob ChatGPT deine gespeicherte Auswahl wieder nutzen darf.",
                    action: "Zugriff prüfen", perform: model.openRelayConnection)
            } else if !selectionConfirmed {
                actionCard(title: "Bestätige zuerst deine Dokumentauswahl.",
                    detail: "Prüfe, welche Dokumente ChatGPT lesen darf. Danach führt Vauldy dich zur Verbindung und zu deiner ersten Frage.",
                    action: "Dokumentauswahl prüfen", perform: model.editRelayGrant)
            } else if !model.relayError.isEmpty || !model.managementError.isEmpty {
                actionCard(title: "Prüfe den aktuellen Verbindungsstatus.",
                    detail: "Der letzte Verbindungsversuch ist noch nicht bestätigt. Prüfe den Status erneut, damit Vauldy dir den nächsten Schritt zeigen kann.",
                    action: "Status erneut prüfen", perform: refreshConnection)
            } else if !model.relayRunning {
                actionCard(title: "Starte die Verbindung auf diesem Mac.",
                    detail: "Deine Anmeldung und die Dokumentauswahl sind gespeichert. Lass den Mac für Anfragen aus ChatGPT eingeschaltet und mit dem Internet verbunden.",
                    action: "Mac verbinden", perform: model.startRelay)
            } else {
                actionCard(title: "Öffne jetzt Vauldy in ChatGPT.",
                    detail: "Die Anmeldung ist gespeichert und der Dienst auf deinem Mac läuft. Als Nächstes wählst du Vauldy in einem Chat aus und stellst eine Frage.",
                    action: "Weiter zu ChatGPT", perform: model.openRelayConnection)
            }
        } else if model.relayState.pairID != nil {
            actionCard(title: "Schließe deine Anmeldung im Browser ab.",
                detail: "Vauldy zeigt dir den Bestätigungscode und öffnet die begonnene Anmeldung. Danach kehrst du zu Vauldy zurück.",
                action: "Anmeldung fortsetzen", perform: model.openRelayConnection)
        } else {
            actionCard(title: "Verbinde deine Auswahl mit ChatGPT.",
                detail: "Prüfe deine Dokumentauswahl und melde dich anschließend im Browser mit deinem ChatGPT-Konto an. Du brauchst keinen API-Schlüssel.",
                action: "Mit ChatGPT verbinden", perform: model.openRelayConnection)
        }
    }

    private func refreshConnection() {
        Task { await model.refreshRelay(explicit: true); await model.refreshManagement(checkBindings: true) }
    }

    private func actionCard(title: String, detail: String, action: String, perform: @escaping () -> Void) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title).font(.headline)
            Text(detail).foregroundStyle(SetupDesign.secondary)
            Button(action, action: perform).buttonStyle(SetupPrimaryButtonStyle())
        }
    }
}

extension SetupModel {
    var relayControl: RelayUIControl { .init(installation: installation) }
    func refreshRelay(explicit: Bool = false) async {
        guard !relayRefreshing, RelayStatusRefreshPolicy.shouldRefresh(approvalNeeded: relayState.keychainNeedsApproval, hasError: !relayError.isEmpty, busy: busy, explicit: explicit) else { return }
        relayRefreshing = true; defer { relayRefreshing = false }
        do {
            let r = try await requestRelay(.init(.status))
            acceptRelayResponse(r)
        } catch { relayError = error.localizedDescription }
    }
    func authorizeRelay() {
        guard !busy, !relayRefreshing else { return }
        busy = true; relayAuthorizing = true; relayError = ""
        relayAuthorizationTask = Task {
            defer { busy = false; relayAuthorizing = false; relayAuthorizationTask = nil }
            do {
                let r = try await requestRelay(.init(.authorize))
                guard !Task.isCancelled else { return }
                acceptRelayResponse(r)
            } catch is CancellationError { }
            catch { relayError = error.localizedDescription }
        }
    }
    func cancelRelayAuthorization() {
        relayAuthorizationTask?.cancel()
        relayError = "Freigabe abgebrochen. Die gespeicherte Verbindung bleibt erhalten."
    }
    func beginRelay(profile: MCPAccessProfile, pairingCodeHash: String) {
        guard !busy, !relayRefreshing else { return }
        busy = true; relayError = ""
        Task {
            defer { busy = false }
            do {
                var request = RelayUIRequest(.begin, profileID: profile.connectionID, revision: profile.revision)
                request.pairingCodeHash = pairingCodeHash
                let r = try await requestRelay(request)
                relayState = r.state; relayRunning = r.state.running
                if r.error == nil, r.authorizationURL != nil { simplePairingID = r.state.pairID }
                else { simplePairingCode = ""; simplePairingID = nil }
                if let error = r.error { relayError = error }
                if let url = r.authorizationURL, !NSWorkspace.shared.open(url) { relayError = "Die Anmeldung konnte nicht geöffnet werden." }
            } catch { relayError = error.localizedDescription }
        }
    }
    func resumeRelay() { startRelay() }
    func startRelay() {
        guard connectionActionAvailable(), !relayRefreshing else { return }
        if relayNeedsNewConnection { presentRelayRecovery(); return }
        if relayState.grantNeedsUpdate { editRelayGrant(); return }
        if let profile = relayConnectionProfile,
           !profile.enabled || !profile.acknowledgedCloudDisclosure || profile.allowedDocumentIDs.isEmpty {
            openRelayConnection()
            return
        }
        busy = true; relayError = ""
        relayActionTask = Task {
            defer { busy = false; relayActionTask = nil }
            do {
                let response = try await requestRelay(.init(.start))
                acceptRelayResponse(response)
                if relayNeedsNewConnection { presentRelayRecovery() }
            } catch { relayError = error.localizedDescription }
        }
    }
    func disconnectRelay() {
        guard !busy, !relayRefreshing else { return }
        busy = true
        Task {
            defer { busy = false }
            do {
                let r = try await requestRelay(.init(.disconnect, profileID: relayState.profileID))
                acceptRelayResponse(r)
                if r.error == nil { simplePairingCode = ""; simplePairingID = nil }
            } catch { relayError = error.localizedDescription }
        }
    }
}
