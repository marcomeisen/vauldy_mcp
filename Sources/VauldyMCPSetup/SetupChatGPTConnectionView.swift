import AppKit
import CryptoKit
import SwiftUI
import VauldyMCPRuntime
import VauldyRelay

/// Keeps sign-in, recovery and the first useful question in the same setup.
/// A saved pairing is deliberately not labelled as a successful chat answer.
struct SetupChatGPTConnectionView: View {
    @ObservedObject var model: SetupModel
    @State private var questionCopied = false
    @State private var resumeProfile: MCPAccessProfile?

    private var state: MCPCompanionState { model.simpleReadiness }
    private var working: Bool { model.busy || model.relayRefreshing || model.importing }
    private var selectionConfirmed: Bool {
        guard let profile = model.activeConnection, !model.relayNeedsNewConnection else { return false }
        if model.relayState.paired || model.relayState.pairID != nil,
           model.relayState.profileID != profile.connectionID { return false }
        return profile.enabled && profile.acknowledgedCloudDisclosure
            && !profile.allowedDocumentIDs.isEmpty && !model.relayState.grantNeedsUpdate
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            VStack(alignment: .leading, spacing: 8) {
                Text(state.phase == .configured ? "Stelle deine erste Frage." : "Mit ChatGPT verbinden.")
                    .font(SetupDesign.title)
                Text(state.detail).foregroundStyle(SetupDesign.secondary)
            }
            SetupChatGPTSteps(selectionConfirmed: selectionConfirmed, macConnected: state.phase == .configured)
            if model.relayNeedsNewConnection {
                recovery(title: "Die bisherige Dokumentfreigabe ist nicht mehr verfügbar.",
                    detail: "Die gespeicherte Anmeldung kann diese Auswahl nicht mehr verwenden. Richte eine neue Verbindung mit einer ausdrücklich bestätigten Auswahl ein.",
                    action: "Verbindung neu einrichten", perform: model.openRelayConnection)
            } else if let profile = model.activeConnection {
                Label("\(SetupText.documents(profile.allowedDocumentIDs.count)) für \(profile.connectionName) ausgewählt", systemImage: "doc.text")
                    .font(.callout)
                content
            } else {
                Button("Dokumentauswahl öffnen", action: model.setupBackToDocuments)
                    .buttonStyle(SetupPrimaryButtonStyle())
            }
            if model.relayAuthorizing {
                ProgressView("Warte auf deine Bestätigung am Mac …")
                Button("Abbrechen", role: .cancel, action: model.cancelRelayAuthorization)
            } else if model.busy {
                ProgressView("Verbindung wird vorbereitet …")
            }
            if !model.relayError.isEmpty { SetupNotice(text: model.relayError, warning: true) }
            if model.failure && !model.message.isEmpty { SetupNotice(text: model.message, warning: true) }
        }
        .task {
            while !Task.isCancelled {
                await model.refreshRelay()
                do { try await Task.sleep(for: .seconds(2)) } catch { return }
            }
        }
        .confirmationDialog("Zugriff für ChatGPT fortsetzen?", isPresented: Binding(get: { resumeProfile != nil }, set: { if !$0 { resumeProfile = nil } }), titleVisibility: .visible) {
            if let profile = resumeProfile {
                Button("Zugriff fortsetzen") { model.setAccess(true, profile: profile); resumeProfile = nil }
            }
            Button("Pausiert lassen", role: .cancel) { resumeProfile = nil }
        } message: {
            if let profile = resumeProfile {
                Text("Die gespeicherte Auswahl mit \(SetupText.documents(profile.allowedDocumentIDs.count)) wird wieder zugänglich. Neue Dokumente werden nicht hinzugefügt.")
            }
        }
    }

    @ViewBuilder private var content: some View {
        switch state.phase {
        case .configured:
            firstQuestion
        case .signInRequired:
            VStack(alignment: .leading, spacing: 14) {
                Text("1. Öffne die Anmeldung mit dem Button unten.")
                Text("2. Melde dich im Browser an und gib den hier angezeigten Bestätigungscode ein.")
                Text("3. Kehre zu Vauldy zurück. Die Ansicht zeigt dir den nächsten Schritt.")
                Text("ChatGPT kann angeforderte Inhalte aus deiner bestätigten Auswahl lesen und verarbeiten. Neue Dokumente bleiben bis zu deiner Freigabe lokal.")
                    .font(.callout).foregroundStyle(SetupDesign.secondary)
                Button("Mit ChatGPT anmelden", systemImage: "arrow.up.right", action: model.startSimpleSignIn)
                    .buttonStyle(SetupPrimaryButtonStyle()).disabled(working)
                    .accessibilityIdentifier("simple-sign-in")
            }
            .padding(20).setupPanel()
        case .signInPending:
            pendingSignIn
        case .signInExpired:
            if model.relayState.supportsPendingSignInCancellation {
                recovery(title: "Die Anmeldung ist abgelaufen.", detail: "Du kannst die Anmeldung erneut starten. Deine Dokumente und die bestätigte Auswahl sind gespeichert.", action: "Erneut anmelden", perform: model.restartSimpleSignIn)
            } else {
                updateRequired
            }
        case .keychainApprovalRequired:
            recovery(title: "Einmal am Mac bestätigen", detail: "Erlaube dem Vauldy-Verbindungsdienst den Zugriff auf die gespeicherte Anmeldung. „Abbrechen“ lässt die Verbindung gespeichert.", action: "Mac-Freigabe bestätigen", perform: model.authorizeRelay)
        case .serviceStopped:
            recovery(title: "Verbinde jetzt diesen Mac.", detail: "Deine Anmeldung und Dokumentauswahl sind gespeichert. Starte den Dienst, damit ChatGPT Dokumente von diesem Mac anfragen kann.", action: "Mac verbinden", perform: model.startRelay)
        case .paused:
            recovery(title: "Zugriff pausiert", detail: "Deine Auswahl bleibt erhalten. Setze den Zugriff fort, wenn ChatGPT sie wieder lesen darf.", action: "Zugriff fortsetzen") {
                resumeProfile = model.activeConnection
            }
        case .noDocuments, .grantConfirmationRequired:
            recovery(title: "Bestätige zuerst deine Dokumentauswahl.", detail: "Prüfe, welche Dokumente ChatGPT verwenden darf. Danach führt Vauldy dich hier weiter.", action: "Dokumentauswahl prüfen", perform: model.editRelayGrant)
        case .serviceNotConfigured:
            recovery(title: "Der Verbindungszugang fehlt noch.", detail: "Der private Zugang für ChatGPT ist auf diesem Mac noch nicht eingerichtet. Deine Dokumentauswahl ist gespeichert.", action: "Verbindungshilfe öffnen") {
                model.finishSimpleSetup(); model.section = .oauth
            }
        case .statusUnavailable:
            recovery(title: "Verbindung erneut prüfen", detail: "Der letzte Status konnte nicht bestätigt werden. Deine Dokumente und Freigaben bleiben gespeichert.", action: "Erneut prüfen") {
                Task { await model.refreshRelay(explicit: true); await model.refreshManagement(checkBindings: true) }
            }
        case .connectionMismatch, .restartRequired, .registrationRequired, .notConfigured:
            recovery(title: state.title, detail: state.detail, action: "Verbindung öffnen") {
                model.finishSimpleSetup(); model.section = .oauth
            }
        }
    }

    private var pendingSignIn: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Schließe die Anmeldung im Browser ab.").font(.headline)
            if model.simplePairingCode.isEmpty || model.simplePairingID != model.relayState.pairID {
                Text("Der Bestätigungscode ist nach dem Schließen der App nicht mehr verfügbar. Starte die Anmeldung erneut.")
                    .foregroundStyle(SetupDesign.secondary)
                if model.relayState.supportsPendingSignInCancellation {
                    Button("Anmeldung neu starten", action: model.restartSimpleSignIn)
                        .buttonStyle(SetupPrimaryButtonStyle()).disabled(working)
                } else { updateRequired }
            } else {
                Text("Gib dort diesen Bestätigungscode ein:").foregroundStyle(SetupDesign.secondary)
                Text("\(model.simplePairingCode.prefix(6)) \(model.simplePairingCode.suffix(6))")
                    .font(.title2.monospacedDigit()).textSelection(.enabled)
                    .accessibilityIdentifier("simple-pairing-code")
                Button("Anmeldung im Browser öffnen", systemImage: "arrow.up.right", action: model.openPendingSignIn)
                    .buttonStyle(SetupPrimaryButtonStyle()).disabled(working)
                if !model.relayRunning {
                    Button("Auf diesem Mac fortsetzen", action: model.resumeRelay).disabled(working)
                }
                Text("Diese Ansicht geht weiter, sobald die Anmeldung gespeichert ist.")
                    .font(.callout).foregroundStyle(SetupDesign.secondary)
            }
        }
        .padding(20).setupPanel()
    }

    private var firstQuestion: some View {
        VStack(alignment: .leading, spacing: 18) {
            Label("Eine Frage zum Ausprobieren", systemImage: "bubble.left")
                .font(.headline)
            Text(model.firstQuestion).textSelection(.enabled)
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 10) { questionActions }
                VStack(alignment: .leading, spacing: 10) { questionActions }
            }
            VStack(alignment: .leading, spacing: 8) {
                Text("1. Öffne einen Chat in ChatGPT.")
                Text("2. Wähle in diesem Chat das Plugin „Vauldy“ aus.")
                Text("3. Füge die kopierte Frage ein und sende sie ab.")
            }.font(.callout)
            Text("Die Antwort erscheint in ChatGPT. Prüfe die genannten Dokumente und Seiten. Erst eine Antwort aus diesem Chat bestätigt, dass der Zugriff dort funktioniert.")
                .font(.callout).foregroundStyle(SetupDesign.secondary)
            Label("Der Mac muss eingeschaltet und mit dem Internet verbunden sein.", systemImage: "desktopcomputer")
                .font(.callout).foregroundStyle(SetupDesign.secondary)
        }
        .padding(20).setupPanel()
    }

    private var updateRequired: some View {
        recovery(title: "Vauldy auf diesem Mac aktualisieren", detail: "Die installierte Version kann eine begonnene Anmeldung noch nicht sicher erneuern. Deine Dokumentauswahl bleibt erhalten.", action: "Einstellungen öffnen") {
            model.finishSimpleSetup(); model.section = .settings
        }
    }

    @ViewBuilder private var questionActions: some View {
        Button("Frage kopieren und ChatGPT öffnen", systemImage: "arrow.up.right") {
            model.copyFirstQuestion(); questionCopied = true; model.openChatGPT()
        }
            .buttonStyle(SetupPrimaryButtonStyle())
            .accessibilityIdentifier("simple-open-chatgpt")
        Button(questionCopied ? "Frage kopiert" : "Frage kopieren") {
            model.copyFirstQuestion(); questionCopied = true
        }.buttonStyle(SetupSecondaryButtonStyle())
    }

    private func recovery(title: String, detail: String, action: String, perform: @escaping () -> Void) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title).font(.headline)
            Text(detail).foregroundStyle(SetupDesign.secondary)
            Button(action, action: perform).buttonStyle(SetupPrimaryButtonStyle()).disabled(working)
        }
        .padding(20).setupPanel()
    }
}

/// Shows local prerequisites without claiming a successful response in ChatGPT.
struct SetupChatGPTSteps: View {
    let selectionConfirmed: Bool
    let macConnected: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            step(1, "Dokumentauswahl bestätigen", complete: selectionConfirmed)
            step(2, "Mac mit ChatGPT verbinden", complete: selectionConfirmed && macConnected)
            step(3, "Vauldy in ChatGPT auswählen und eine Frage stellen", complete: false)
        }.font(.callout)
    }

    private func step(_ number: Int, _ title: String, complete: Bool) -> some View {
        Label {
            Text(title)
        } icon: {
            Image(systemName: complete ? "checkmark.circle.fill" : "\(number).circle")
        }
        .foregroundStyle(complete ? SetupDesign.text : SetupDesign.secondary)
        .accessibilityLabel("Schritt \(number): \(title)\(complete ? ", erledigt" : "")")
    }
}

extension SetupModel {
    func startSimpleSignIn() {
        guard !busy, !relayRefreshing, let profile = activeConnection,
              profile.enabled, profile.acknowledgedCloudDisclosure,
              !profile.allowedDocumentIDs.isEmpty, !relayState.paired, relayState.pairID == nil else { return }
        simplePairingCode = Self.newPairingCode()
        beginRelay(profile: profile, pairingCodeHash: Self.pairingHash(simplePairingCode))
    }

    func openPendingSignIn() {
        guard let id = relayState.pairID else { return }
        var target = URLComponents(string: RelayCredentials.origin + "/pair")
        target?.queryItems = [.init(name: "id", value: id)]
        if let url = target?.url, !NSWorkspace.shared.open(url) {
            relayError = "Die Anmeldung konnte nicht im Browser geöffnet werden. Versuche es erneut."
        }
    }

    func restartSimpleSignIn() {
        guard !busy, !relayRefreshing, !relayState.paired,
              relayState.supportsPendingSignInCancellation, let expectedPairID = relayState.pairID,
              let profile = activeConnection, profile.enabled,
              profile.acknowledgedCloudDisclosure, !profile.allowedDocumentIDs.isEmpty else { return }
        busy = true
        relayError = ""
        Task {
            defer { busy = false }
            do {
                let current = try await requestRelay(.init(.status))
                relayState = current.state; relayRunning = current.state.running
                if let error = current.error { relayError = error; return }
                // The browser may have completed while this view was open.
                guard !current.state.paired else { simplePairingCode = ""; simplePairingID = nil; return }
                var cancel = RelayUIRequest(.cancelPendingSignIn, profileID: profile.connectionID)
                cancel.expectedPairID = expectedPairID
                let cleared = try await requestRelay(cancel)
                relayState = cleared.state; relayRunning = cleared.state.running
                if let error = cleared.error { relayError = error; return }
                simplePairingID = nil
                simplePairingCode = Self.newPairingCode()
                var request = RelayUIRequest(.begin, profileID: profile.connectionID, revision: profile.revision)
                request.pairingCodeHash = Self.pairingHash(simplePairingCode)
                let result = try await requestRelay(request)
                relayState = result.state; relayRunning = result.state.running
                relayError = result.error ?? ""
                if result.error == nil, result.authorizationURL != nil { simplePairingID = result.state.pairID }
                else { simplePairingCode = ""; simplePairingID = nil }
                if let url = result.authorizationURL, !NSWorkspace.shared.open(url) {
                    relayError = "Die Anmeldung konnte nicht im Browser geöffnet werden."
                }
            } catch { relayError = error.localizedDescription }
        }
    }

    private static func newPairingCode() -> String {
        String(format: "%06d%06d", Int.random(in: 0...999_999), Int.random(in: 0...999_999))
    }

    private static func pairingHash(_ code: String) -> String {
        SHA256.hash(data: Data(code.utf8)).map { String(format: "%02x", $0) }.joined()
    }
}
