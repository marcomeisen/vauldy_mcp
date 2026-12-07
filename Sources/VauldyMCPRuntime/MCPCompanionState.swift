import Foundation

/// A read-only presentation of the next useful step in the native companion.
///
/// This value does not read credentials, start services, change grants, or infer
/// successful ChatGPT use from a local probe. The public relay status currently
/// contains no end-to-end response evidence, so there is intentionally no
/// "ready", "last successful chat", or "answer delivered" state.
public struct MCPCompanionState: Sendable {
    public enum Phase: Equatable, Sendable {
        case notConfigured, noDocuments, paused, keychainApprovalRequired
        case grantConfirmationRequired, serviceNotConfigured
        case signInRequired, signInPending, signInExpired, serviceStopped
        case statusUnavailable, connectionMismatch, registrationRequired, restartRequired, configured
    }

    public enum Action: Equatable, Sendable {
        case startSetup, selectDocuments, resumeAccess, authorizeKeychain
        case reviewGrant, openConnectionSettings, signIn, startService, askFirstQuestion
    }

    /// Safe facts copied from RelayUIState by the UI target. Keeping this input
    /// independent avoids a Runtime -> Relay dependency and any credential read.
    public struct RelayStatus: Equatable, Sendable {
        public var provisioned: Bool
        public var paired: Bool
        public var profileID: UUID?
        public var pairingPending: Bool
        public var pairingExpires: Date?
        public var running: Bool
        public var keychainNeedsApproval: Bool
        public var grantNeedsUpdate: Bool
        public var hasError: Bool

        public init(provisioned: Bool = false, paired: Bool = false, profileID: UUID? = nil,
                    pairingPending: Bool = false, pairingExpires: Date? = nil,
                    running: Bool = false, keychainNeedsApproval: Bool = false,
                    grantNeedsUpdate: Bool = false, hasError: Bool = false) {
            self.provisioned = provisioned
            self.paired = paired
            self.profileID = profileID
            self.pairingPending = pairingPending
            self.pairingExpires = pairingExpires
            self.running = running
            self.keychainNeedsApproval = keychainNeedsApproval
            self.grantNeedsUpdate = grantNeedsUpdate
            self.hasError = hasError
        }
    }

    public let phase: Phase
    public let grantedDocumentCount: Int
    /// A matching non-diagnostic local process received a request. Even when
    /// present this is not evidence of a successful response in the target chat.
    public let localRequestObservedAt: Date?
    private let usesRelay: Bool

    public init(profile: MCPAccessProfile?, instances: [MCPServerInstance]? = nil,
                binding: MCPClientBinding? = nil, expectedBuildID: String? = nil,
                relay: RelayStatus? = nil, now: Date = Date()) {
        let connection = profile.map {
            MCPConnectionState(profile: $0, instances: instances, binding: binding, expectedBuildID: expectedBuildID)
        }
        grantedDocumentCount = profile?.allowedDocumentIDs.count ?? 0
        usesRelay = relay != nil
        // A malformed/future marker cannot become a "last used" claim.
        let observedAt = connection?.localRequestObservedAt
        localRequestObservedAt = observedAt.flatMap { $0 <= now ? $0 : nil }
        phase = Self.resolve(profile: profile, connection: connection, relay: relay, now: now)
    }

    private static func resolve(profile: MCPAccessProfile?, connection: MCPConnectionState?,
                                relay: RelayStatus?, now: Date) -> Phase {
        guard let profile, let connection else { return .notConfigured }
        // An empty grant cannot be resumed. A paused nonempty grant takes
        // precedence over transport repairs, without altering its selection.
        if profile.allowedDocumentIDs.isEmpty { return .noDocuments }
        if !profile.enabled { return .paused }
        if !profile.acknowledgedCloudDisclosure { return .grantConfirmationRequired }
        guard (try? profile.validate()) != nil else { return .statusUnavailable }

        if let relay {
            // Locked keychain status may omit the saved pairing facts. It must
            // never be interpreted as a lost connection or a fresh sign-in.
            if relay.keychainNeedsApproval { return .keychainApprovalRequired }
            if relay.paired || relay.pairingPending {
                guard let id = relay.profileID else { return .statusUnavailable }
                if id != profile.connectionID { return .connectionMismatch }
            }
            if relay.grantNeedsUpdate { return .grantConfirmationRequired }
            if !relay.paired, relay.pairingPending, let expires = relay.pairingExpires,
               expires <= now { return .signInExpired }
            // Preserve a failed observation as unknown, even when the previous
            // pairing and process-running facts are still present.
            if relay.hasError { return .statusUnavailable }
            if !relay.provisioned { return .serviceNotConfigured }
            if !relay.paired {
                if relay.pairingPending {
                    guard relay.profileID == profile.connectionID,
                          relay.pairingExpires != nil else { return .statusUnavailable }
                    return .signInPending
                }
                return .signInRequired
            }
            guard relay.profileID == profile.connectionID else { return .statusUnavailable }
            if connection.restartRequired { return .restartRequired }
            if !relay.running { return .serviceStopped }
            // A running local relay is not a cloud reachability check. Paired
            // credentials are not evidence of a response in the target chat.
            return .configured
        }

        // A plain OAuth profile alone does not establish a remote login. The UI
        // can still open that connection's existing detailed settings.
        if profile.connectionKind == .oauth { return .statusUnavailable }
        if connection.binding == .conflict { return .connectionMismatch }
        if connection.restartRequired { return .restartRequired }
        if connection.binding == .notRegistered { return .registrationRequired }
        if connection.binding == .unavailable || !connection.serverKnown { return .statusUnavailable }
        // Local stdio starts on demand in the registered client. A stopped
        // process is therefore not a reason to run a background service here.
        if connection.binding == .registered || connection.running { return .configured }
        return .registrationRequired
    }

    public var title: String {
        switch phase {
        case .notConfigured: "Vauldy einrichten"
        case .noDocuments: "Dokumente auswählen"
        case .paused: "Zugriff pausiert"
        case .keychainApprovalRequired: "Mac-Freigabe erforderlich"
        case .grantConfirmationRequired: "Dokumentauswahl bestätigen"
        case .serviceNotConfigured: "ChatGPT-Verbindung einrichten"
        case .signInRequired: "Mit ChatGPT anmelden"
        case .signInPending: "Anmeldung abschließen"
        case .signInExpired: "Anmeldung abgelaufen"
        case .serviceStopped: "Verbindung fortsetzen"
        case .statusUnavailable: "Verbindung prüfen"
        case .connectionMismatch: "Verbindung zuordnen"
        case .registrationRequired: "Chatbot verbinden"
        case .restartRequired: "Verbindung neu starten"
        case .configured: "Verbindung eingerichtet"
        }
    }

    public var detail: String {
        switch phase {
        case .notConfigured:
            "Wähle deine Dokumente aus und verbinde Vauldy mit deinem Chatbot."
        case .noDocuments:
            "Für diese Verbindung sind noch keine Dokumente ausgewählt. Neue Importe bleiben zunächst nur lokal."
        case .paused:
            "Über diese Verbindung kann dein Chatbot aktuell keine Dokumente abrufen. Deine Dokumente und die gespeicherte Auswahl bleiben erhalten."
        case .keychainApprovalRequired:
            "Bestätige den Zugriff auf die gespeicherte Verbindung im macOS-Schlüsselbund. Deine gespeicherte Verbindung bleibt erhalten."
        case .grantConfirmationRequired:
            "Prüfe und bestätige, welche Dokumente dein Chatbot lesen darf. Die Verbindung wird dabei nicht neu angelegt."
        case .serviceNotConfigured:
            "Der Verbindungszugang ist auf diesem Mac noch nicht eingerichtet. Deine Dokumentauswahl ist gespeichert."
        case .signInRequired:
            "Deine Dokumentauswahl ist gespeichert. Verbinde sie jetzt mit deinem ChatGPT-Konto."
        case .signInPending:
            "Schließe die begonnene Anmeldung im Browser ab. Deine Dokumentauswahl ist bereits gespeichert."
        case .signInExpired:
            "Die begonnene Anmeldung ist abgelaufen. Starte sie erneut; deine Dokumentauswahl bleibt erhalten."
        case .serviceStopped:
            "Der Verbindungsdienst auf diesem Mac ist gestoppt. Starte ihn für Anfragen aus ChatGPT."
        case .statusUnavailable:
            "Der aktuelle Verbindungsstatus ist nicht bestätigt. Prüfe die Verbindung; deine gespeicherte Auswahl bleibt erhalten."
        case .connectionMismatch:
            "Die Anmeldung oder der Chatbot-Eintrag gehört zu einer anderen Verbindung. Prüfe die Zuordnung in den Einstellungen."
        case .registrationRequired:
            "Deine Dokumentauswahl ist gespeichert. Verbinde diese vorhandene Freigabe jetzt mit deinem Chatbot."
        case .restartRequired:
            "Eine ältere Version des Verbindungsdienstes läuft noch. Starte die Verbindung neu; deine Auswahl bleibt erhalten."
        case .configured:
            usesRelay
                ? "Die Anmeldung ist gespeichert und der Dienst auf diesem Mac läuft. Stelle eine Frage in ChatGPT und prüfe die Quelle in der Antwort."
                : "Die Verbindung ist lokal eingerichtet. Stelle eine Frage in deinem Chatbot und prüfe die Quelle in der Antwort."
        }
    }

    public var action: Action {
        switch phase {
        case .notConfigured: .startSetup
        case .noDocuments: .selectDocuments
        case .paused: .resumeAccess
        case .keychainApprovalRequired: .authorizeKeychain
        case .grantConfirmationRequired: .reviewGrant
        case .serviceNotConfigured, .statusUnavailable, .connectionMismatch, .registrationRequired, .restartRequired: .openConnectionSettings
        case .signInRequired, .signInPending, .signInExpired: .signIn
        case .serviceStopped: .startService
        case .configured: .askFirstQuestion
        }
    }

    public var actionTitle: String {
        switch phase {
        case .notConfigured: "Einrichtung starten"
        case .noDocuments: "Dokumente auswählen"
        case .paused: "Zugriff fortsetzen"
        case .keychainApprovalRequired: "Mac-Freigabe bestätigen"
        case .grantConfirmationRequired: "Auswahl prüfen"
        case .serviceNotConfigured: "Verbindung einrichten"
        case .signInRequired: "Mit ChatGPT anmelden"
        case .signInPending: "Anmeldung fortsetzen"
        case .signInExpired: "Erneut anmelden"
        case .serviceStopped: "Verbindung fortsetzen"
        case .statusUnavailable, .connectionMismatch: "Verbindung prüfen"
        case .registrationRequired: "Chatbot verbinden"
        case .restartRequired: "Verbindung öffnen"
        case .configured: "Erste Frage stellen"
        }
    }

    public var symbol: String {
        switch phase {
        case .notConfigured, .noDocuments: "doc.badge.plus"
        case .paused: "pause.circle"
        case .keychainApprovalRequired: "key"
        case .grantConfirmationRequired: "doc.badge.gearshape"
        case .serviceNotConfigured, .signInRequired, .signInPending, .registrationRequired: "link"
        case .signInExpired, .statusUnavailable, .connectionMismatch: "exclamationmark.circle"
        case .serviceStopped, .restartRequired: "arrow.clockwise.circle"
        case .configured: "bubble.left.and.bubble.right"
        }
    }

    public var tone: MCPConnectionState.Tone {
        switch phase {
        case .notConfigured, .noDocuments, .paused, .signInRequired, .signInPending, .registrationRequired, .configured: .neutral
        case .statusUnavailable: .unknown
        case .keychainApprovalRequired, .grantConfirmationRequired, .serviceNotConfigured,
             .signInExpired, .serviceStopped, .connectionMismatch, .restartRequired: .attention
        }
    }
}
