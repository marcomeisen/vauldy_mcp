import AppKit
import QuickLook
import SwiftUI
import VauldyCore
import VauldyMCPRuntime

struct SetupView: View {
    @ObservedObject var model: SetupModel
    @State private var showingPendingApproval = false
    @State private var showingSharing = false
    var body: some View {
        NavigationSplitView {
            sidebar
        } detail: {
            ScrollViewReader { scroll in
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        if model.section != .overview || showingSharing { header }
                        if model.busy { ProgressView("Wird vorbereitet …").controlSize(.small) }
                        if !model.managementError.isEmpty { SetupNotice(text: model.managementError, warning: true) }
                        if !model.message.isEmpty {
                            if model.failure {
                                SetupNotice(text: model.message, warning: true)
                                    .padding(14)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(SetupDesign.warningSurface, in: RoundedRectangle(cornerRadius: 8))
                                    .accessibilityIdentifier("setup-message")
                            } else {
                                DisclosureGroup("Letzte Meldung") {
                                    SetupNotice(text: model.message)
                                        .padding(.top, 6)
                                        .accessibilityIdentifier("setup-message")
                                }
                                .font(SetupDesign.caption)
                                .foregroundStyle(SetupDesign.secondary)
                            }
                        }
                        if model.section != .overview { SetupImportStatusView(model: model) }
                        if !model.oauthPending.isEmpty { pendingApprovalBanner }
                        if showingSharing { sharing }
                        else { switch model.section {
                        case .overview: SetupCompanionOverview(model: model)
                        case .connections: connections
                        case .documents: SetupDocumentsView(model: model)
                        case .folders:
                            SetupFoldersView(model: model)
                        case .oauth: connections
                        case .settings: settings
                        } }
                    }
                    .padding(28)
                    .frame(maxWidth: 860, alignment: .leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .background(SetupDesign.paper)
                .onChange(of: model.shownImportDocumentIDs) { _, ids in
                    if ids != nil { scroll.scrollTo(SetupDocumentList.scrollAnchor, anchor: .top) }
                }
            }
        }
        .navigationTitle("Vauldy")
        .tint(SetupDesign.accent)
        .foregroundStyle(SetupDesign.text)
        .onChange(of: model.section) { _, _ in showingSharing = false }
        .onChange(of: model.message) { _, message in
            if !message.isEmpty {
                NSAccessibility.post(element: NSApplication.shared, notification: .announcementRequested,
                                     userInfo: [.announcement: message, .priority: NSAccessibilityPriorityLevel.high.rawValue])
            }
        }
        .frame(minWidth: 640, minHeight: 520)
        .sheet(item: Binding(get: { model.showingSetup ? nil : model.inventoryWorkflow }, set: { model.inventoryWorkflow = $0 })) { workflow in InventoryWorkflowView(model: workflow) }
        .sheet(isPresented: $model.showingInstallation, onDismiss: model.installationWizardDismissed) {
            SoftwareInstallationWizard(model: model)
        }
        .sheet(isPresented: $model.showingSetup) { SetupWizardView(model: model) }
        .sheet(isPresented: $showingPendingApproval) {
            ScrollViewReader { scroll in
                ScrollView {
                    SetupOAuthView(model: model)
                        .padding(24)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .onAppear { scroll.scrollTo("oauth-pending-requests", anchor: .top) }
            }
            .frame(minWidth: 520, idealWidth: 640, minHeight: 420)
            .safeAreaInset(edge: .bottom) {
                HStack {
                    Spacer()
                    Button("Schließen") { showingPendingApproval = false }
                }.padding(16).background(SetupDesign.paper)
            }
        }
        .sheet(item: $model.diagnosisProfile) { profile in SetupDiagnosisView(model: model, profileID: profile.connectionID) }
        .alert("Dokumentzugriff fortsetzen?", isPresented: Binding(get: { model.resumeCandidate != nil }, set: { if !$0 { model.resumeCandidate = nil } })) {
            if let profile = model.resumeCandidate {
                Button("Zugriff fortsetzen") { model.setAccess(true, profile: profile); model.resumeCandidate = nil }
            }
            Button("Abbrechen", role: .cancel) { model.resumeCandidate = nil }
        } message: {
            if let profile = model.resumeCandidate {
                Text("\(profile.connectionName) darf wieder auf \(SetupText.documents(profile.allowedDocumentIDs.count)) zugreifen. Chatbot und gespeicherte Auswahl bleiben unverändert; neue Importe werden nicht freigegeben.")
            }
        }
        .alert("Verbindung löschen?", isPresented: Binding(get: { model.removalCandidate != nil }, set: { if !$0 { model.removalCandidate = nil } })) {
            if let profile = model.removalCandidate {
                Button("Verbindung löschen", role: .destructive) { model.removeConnection(profile); model.removalCandidate = nil }
            }
            Button("Abbrechen", role: .cancel) { model.removalCandidate = nil }
        } message: {
            if let profile = model.removalCandidate {
                Text("„\(profile.connectionName)“ wird entfernt und ihr Dokumentzugriff gesperrt. Der passende Eintrag im Chatbot wird entfernt. Deine Dokumente bleiben erhalten; der deaktivierte Verbindungsverlauf bleibt lokal archiviert.")
            }
        }
        .quickLookPreview($model.previewURL)
        .onChange(of: model.previewURL) { _, url in
            if url == nil { model.previewAccess?.close(); model.previewAccess = nil }
        }
        .confirmationDialog("Geprüfte Kopien durch Originalverweise ersetzen?", isPresented: $model.showingOriginalMigration, titleVisibility: .visible) {
            Button("Geprüfte Kopien entfernen", role: .destructive) { model.applyOriginalMigration() }
            Button("Abbrechen", role: .cancel) { model.originalMigration = nil }
        } message: {
            Text("\(model.originalMigration?.report.eligibleDocuments ?? 0) Kopien stimmen vollständig mit erreichbaren Originalen überein. Vor dem Entfernen werden Zugriff und Inhalt erneut geprüft. Originaldateien bleiben unverändert; nicht geprüfte Kopien bleiben erhalten.")
        }
    }

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(spacing: 9) {
                Image(systemName: "square.stack.3d.up")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(SetupDesign.onAccent)
                    .frame(width: 29, height: 29)
                    .background(SetupDesign.accent, in: RoundedRectangle(cornerRadius: 8))
                    .accessibilityHidden(true)
                Text("Vauldy").font(.system(size: 18, weight: .semibold))
            }
            .padding(.horizontal, 18)
            .padding(.top, 22)

            List(selection: Binding<MCPSetupSection?>(
                get: {
                    guard !showingSharing else { return nil }
                    switch model.section {
                    case .overview: return .overview
                    case .documents, .folders: return .documents
                    default: return nil
                    }
                },
                set: { if let section = $0 { showingSharing = false; model.navigate(section) } }
            )) {
                Label("Übersicht", systemImage: "house").tag(MCPSetupSection.overview)
                Label("Dokumente", systemImage: "doc.on.doc").tag(MCPSetupSection.documents)
            }
            .listStyle(.sidebar)
            .scrollContentBackground(.hidden)
            .accessibilityLabel("Hauptnavigation")

            VStack(alignment: .leading, spacing: 15) {
                Button {
                    showingSharing = false
                    model.navigate(.settings)
                } label: {
                    Label("Einstellungen", systemImage: "slider.horizontal.3")
                        .font(.system(size: 12, weight: .medium))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(9)
                        .contentShape(RoundedRectangle(cornerRadius: 6))
                }
                .buttonStyle(.plain)
                .background(isSettingsDestination ? SetupDesign.soft : .clear, in: RoundedRectangle(cornerRadius: 6))
                .accessibilityAddTraits(isSettingsDestination ? .isSelected : [])
                Label("Auf diesem Mac", systemImage: "laptopcomputer")
                    .font(.system(size: 11))
                    .foregroundStyle(SetupDesign.secondary)
                    .padding(.horizontal, 9)
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 20)
        }
        .foregroundStyle(SetupDesign.text)
        .background(SetupDesign.ground)
        .navigationSplitViewColumnWidth(min: 160, ideal: 180, max: 240)
    }

    private var isSettingsDestination: Bool {
        showingSharing || [.settings, .connections, .oauth].contains(model.section)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            if showingSharing || model.section == .connections || model.section == .oauth {
                Button("Zurück zu Einstellungen", systemImage: "arrow.left") {
                    showingSharing = false
                    model.navigate(.settings)
                }
                .buttonStyle(.borderless)
                .font(SetupDesign.caption)
            } else if model.section == .folders {
                Button("Zur Dokumentliste", systemImage: "arrow.left") { model.navigate(.documents) }
                    .buttonStyle(.borderless)
                    .font(SetupDesign.caption)
            }
            Text(pageTitle)
                .font(SetupDesign.title)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(subtitle)
                .font(SetupDesign.body)
                .foregroundStyle(SetupDesign.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var pageTitle: String {
        if showingSharing { return "Dokumentfreigaben" }
        return switch model.section {
        case .documents: "Deine Dokumente"
        case .folders: "Deine Ordner"
        case .connections, .oauth: "Deine Assistenten"
        default: model.section.title
        }
    }

    private var subtitle: String {
        if showingSharing { return "Du entscheidest für jeden Assistenten, welche Unterlagen er lesen darf." }
        return switch model.section {
        case .overview: "Deine Unterlagen. Einfach fragen."
        case .connections: "Verbindungen und Dokumentzugriff verwalten."
        case .documents: "Alles an einem Ort. Du bestimmst, was du teilst."
        case .folders: "Neue Dokumente aus deinen Ordnern übernehmen."
        case .oauth: "Anmeldung fortsetzen oder deine Verbindung wiederherstellen."
        case .settings: "Vauldy im Alltag."
        }
    }

    private var settings: some View {
        VStack(alignment: .leading, spacing: 24) {
            SetupSettingsView(model: model)
            if !model.connections.isEmpty {
                Button("Freigaben pro Assistent verwalten", systemImage: "checkmark.shield") {
                    showingSharing = true
                }
                .buttonStyle(.borderless)
            }
        }
    }

    private var pendingApprovalBanner: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("\(model.oauthPending.count) offene \(model.oauthPending.count == 1 ? "Verbindungsanfrage" : "Verbindungsanfragen")", systemImage: "person.crop.circle.badge.questionmark")
                .font(.headline)
                .foregroundStyle(SetupDesign.warning)
            Text("Prüfe die Anfrage und bestätige nur einen Verbindungsvorgang, den du selbst gestartet hast.")
                .font(.callout).foregroundStyle(SetupDesign.secondary)
            Button("Freigaben bestätigen") { showingPendingApproval = true }
                .buttonStyle(SetupPrimaryButtonStyle())
                .accessibilityLabel("\(model.oauthPending.count) offene Verbindungsanfragen prüfen")
                .accessibilityIdentifier("oauth-pending-open")
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(SetupDesign.warningSurface, in: RoundedRectangle(cornerRadius: 9))
    }

    private var connections: some View {
        VStack(alignment: .leading, spacing: 18) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) { connectionActions }
                VStack(alignment: .leading, spacing: 10) { connectionActions }
            }
            if model.connections.isEmpty {
                Text("Noch keine gespeicherte Verbindung. Wähle einen Assistenten aus.")
                    .foregroundStyle(SetupDesign.secondary)
            }
            ForEach(model.connections, id: \.connectionID) { profile in SetupConnectionCard(model: model, profile: profile) }
            DisclosureGroup("Anmeldung und Verbindungshilfe\(model.oauthPending.isEmpty ? "" : " · \(model.oauthPending.count) offen")", isExpanded: Binding(get: { model.section == .oauth || !model.oauthPending.isEmpty }, set: { model.section = $0 ? .oauth : .connections })) {
                SetupOAuthView(model: model)
            }
        }
    }

    @ViewBuilder private var connectionActions: some View {
        Button("Mit ChatGPT verbinden") { model.beginSimpleSetup() }
            .buttonStyle(SetupSecondaryButtonStyle())
            .disabled(model.busy || model.importing)
        Button("Mit Claude verbinden") {
            model.newConnection()
            model.clientSelection = MCPDesktopClient.claude.rawValue
        }
        .buttonStyle(.borderless)
        .disabled(model.busy || model.importing)
    }
    private var sharing: some View {
        VStack(alignment: .leading, spacing: 18) {
            if model.connections.isEmpty {
                ContentUnavailableView("Noch keine Verbindung", systemImage: "checkmark.shield",
                    description: Text("Verbinde einen Chatbot und wähle anschließend seine Dokumente aus."))
                Button("Mit ChatGPT verbinden") { model.beginSimpleSetup() }
                    .buttonStyle(SetupPrimaryButtonStyle())
            } else {
                SetupConnectionPicker(model: model)
                if let profile = model.activeConnection {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text(profile.connectionName).font(.title2.weight(.semibold))
                            Spacer()
                            SetupStatusBadge(text: profile.enabled ? "Zugriff aktiv" : "Zugriff pausiert",
                                tone: profile.enabled ? .good : .attention)
                        }
                        Text("\(SetupText.documents(profile.allowedDocumentIDs.count)) derzeit freigegeben")
                        Text("Neue Importe bleiben für diesen Chatbot zunächst gesperrt. Du kannst alle freigabefähigen Treffer gemeinsam auswählen und die genaue Liste vor dem Speichern prüfen.")
                            .foregroundStyle(.secondary)
                        Button("Dokumente auswählen und Freigabe prüfen") { model.startInventoryWorkflow(profile: profile) }
                            .buttonStyle(SetupPrimaryButtonStyle())
                            .disabled(model.busy || model.importing)
                    }.padding(22).frame(maxWidth: .infinity, alignment: .leading)
                        .setupPanel()
                }
            }
        }
    }
}

struct SetupConnectionCard: View {
    @ObservedObject var model: SetupModel
    let profile: MCPAccessProfile
    var expanded = false
    private var status: MCPConnectionState { model.state(for: profile) }
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "bubble.left.and.bubble.right").font(.title2).padding(10).background(.quaternary, in: RoundedRectangle(cornerRadius: 10))
                VStack(alignment: .leading, spacing: 4) {
                    Text(profile.connectionName.isEmpty ? "Mein Chatbot" : profile.connectionName).font(.headline)
                    Text(model.bindingLabel(profile)).font(.callout).foregroundStyle(.secondary)
                    SetupStatusBadge(text: status.headline, tone: status.tone)
                        .padding(.top, 4)
                }
                Spacer(minLength: 0)
            }
            if expanded {
                VStack(alignment: .leading, spacing: 7) {
                    Text(status.headline).font(.title2.weight(.semibold))
                    Text(status.explanation).foregroundStyle(.secondary)
                }
            }
            Divider()
            VStack(alignment: .leading, spacing: 8) {
                Label(model.relayState.paired && model.relayState.profileID == profile.connectionID ? (model.relayRunning ? "Mac-Dienst läuft" : "Mac-Dienst gestoppt") : status.serverLabel, systemImage: status.running ? "checkmark.circle" : "clock")
                Label("\(SetupText.documents(profile.allowedDocumentIDs.count)) freigegeben", systemImage: "doc.on.doc")
                Label(profile.enabled ? "Zugriff freigegeben" : "Zugriff gesperrt", systemImage: profile.enabled ? "checkmark.shield" : "lock.shield")
            }.font(.callout).foregroundStyle(.secondary)
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) { connectionControls }.fixedSize(horizontal: true, vertical: false)
                VStack(alignment: .leading, spacing: 10) { connectionControls }
            }
            VStack(alignment: .leading, spacing: 10) {
                Label("Neue Dokumente werden nie automatisch für diesen Chatbot freigegeben.", systemImage: "lock").font(.caption).foregroundStyle(.secondary)
                Button("Verbindung löschen", role: .destructive) { model.removalCandidate = profile }
                    .accessibilityLabel("Verbindung mit \(profile.connectionName) löschen")
                    .disabled(model.busy || model.accessChanges.contains(profile.connectionID))
            }
        }.padding(22).frame(maxWidth: .infinity, alignment: .leading)
            .setupPanel()
    }

    @ViewBuilder private var connectionControls: some View {
        if profile.enabled {
            Button("Dokumentzugriff pausieren") { model.setAccess(false, profile: profile) }
                .accessibilityLabel("Dokumentzugriff für \(profile.connectionName) pausieren")
                .disabled(model.accessChanges.contains(profile.connectionID))
        } else {
            Button("Dokumentzugriff fortsetzen") { model.resumeCandidate = profile }
                .buttonStyle(SetupPrimaryButtonStyle())
                .accessibilityLabel("Dokumentzugriff für \(profile.connectionName) fortsetzen")
                .disabled(profile.allowedDocumentIDs.isEmpty || model.accessChanges.contains(profile.connectionID))
        }
        Button("Freigabe bearbeiten") { model.startInventoryWorkflow(profile: profile) }
            .accessibilityLabel("Freigabe für \(profile.connectionName) bearbeiten")
        Button("Verbindung prüfen") { model.showConnectionHelp(profile) }
            .accessibilityLabel("Verbindung mit \(profile.connectionName) prüfen")
    }
}

struct SetupStatusBadge: View {
    let text: String
    let tone: MCPConnectionState.Tone
    private var color: Color {
        switch tone {
        case .good: SetupDesign.accent
        case .neutral: SetupDesign.secondary
        case .attention, .unknown: SetupDesign.warning
        }
    }
    var body: some View { Text(text).font(.caption.weight(.medium)).padding(.horizontal, 8).padding(.vertical, 5).foregroundStyle(color).background(color.opacity(0.10), in: RoundedRectangle(cornerRadius: 6)) }
}

struct SetupNotice: View {
    let text: String
    var warning = false
    var body: some View {
        Label(text, systemImage: warning ? "exclamationmark.triangle" : "info.circle")
            .font(.callout).foregroundStyle(warning ? SetupDesign.warning : SetupDesign.secondary)
            .textSelection(.enabled)
            .accessibilityLabel(warning ? "Warnung: \(text)" : text)
            .accessibilityAddTraits(.updatesFrequently)
    }
}

extension MCPAccessProfile: Identifiable { public var id: UUID { connectionID } }
