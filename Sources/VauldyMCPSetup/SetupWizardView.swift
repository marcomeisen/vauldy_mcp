import SwiftUI
import VauldyMCPRuntime

/// Ein zusammenhängender Weg vom lokalen Import bis zur Nutzung im Chatbot.
/// Die Dokumentfreigabe bleibt ein eigener, nativ bestätigter Vorgang.
struct SetupWizardView: View {
    @ObservedObject var model: SetupModel
    @Environment(\.dismiss) private var dismiss
    @State private var showingOtherClients = false
    @State private var showingAllDocuments = false
    @State private var showingImportDetails = false

    private var steps: [String] { ["Dokumente", "Freigabe", model.clientSelection == "oauth-chatgpt" ? "ChatGPT" : "Verbindung"] }
    private var working: Bool { model.busy || model.inventoryWorkflow?.busy == true }
    private var existing: MCPAccessProfile? {
        MCPDesktopClient(rawValue: model.clientSelection).flatMap { model.existingConnection(for: $0) }
    }
    private var recipient: String {
        switch model.clientSelection {
        case "oauth-chatgpt": "ChatGPT"
        case "oauth-claude": "Claude"
        default: MCPDesktopClient(rawValue: model.clientSelection)?.title ?? "deinem Chatbot"
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack {
                Text("Vauldy einrichten").font(.headline)
                Spacer()
                Text("Auf diesem Mac").font(.callout).foregroundStyle(SetupDesign.secondary)
            }
            progress
            Divider()
            Group {
                switch model.setupStep {
                case 0:
                    ScrollView {
                        documents
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(2)
                    }
                case 1:
                    if let workflow = model.inventoryWorkflow {
                        InventoryWorkflowView(model: workflow, embedded: true,
                            onContinue: model.continueAfterGrant,
                            onClose: model.setupBackToDocuments,
                            onKeepLocal: model.keepSetupLocalOnly)
                    } else {
                        grantRecovery
                    }
                default:
                    ScrollView {
                        connection
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(2)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            if model.setupStep != 1 {
                Divider()
                footer
            }
        }
        .padding(28)
        .frame(minWidth: 700, idealWidth: 800, minHeight: 610, idealHeight: 700)
        .foregroundStyle(SetupDesign.text)
        .background(SetupDesign.paper)
        .tint(SetupDesign.accent)
        .interactiveDismissDisabled(working || (model.inventoryWorkflow?.selectionChanged == true && model.inventoryWorkflow?.completed == false))
        .onAppear {
            showingOtherClients = model.clientSelection != "oauth-chatgpt"
            if model.selectDocumentsOnSetupAppear {
                model.selectDocumentsOnSetupAppear = false
                model.chooseDocuments()
            }
        }
    }

    private var progress: some View {
        HStack(spacing: 20) {
            ForEach(Array(steps.enumerated()), id: \.offset) { index, title in
                HStack(spacing: 7) {
                    Image(systemName: index < model.setupStep ? "checkmark.circle.fill" : "\(index + 1).circle")
                    Text(title)
                }
                .font(.callout.weight(index == model.setupStep ? .semibold : .regular))
                .foregroundStyle(index == model.setupStep ? SetupDesign.accent : SetupDesign.secondary)
                .accessibilityLabel("Schritt \(index + 1) von \(steps.count): \(title)")
                .accessibilityAddTraits(index == model.setupStep ? .isSelected : [])
            }
        }
        .accessibilityIdentifier("simple-setup-progress")
    }

    private var documents: some View {
        VStack(alignment: .leading, spacing: 22) {
            if model.documents.isEmpty && !model.importing {
                welcome
            } else {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Deine Dokumente").font(SetupDesign.title)
                    Text("Wähle jetzt die Unterlagen aus. Im nächsten Schritt entscheidest du, was \(recipient) lesen darf.")
                        .foregroundStyle(SetupDesign.secondary)
                }
                if model.importing { SetupImportProgress(model: model) }
                if !model.documents.isEmpty { documentSummary }
                Button("Weitere Dokumente hinzufügen", systemImage: "plus", action: model.chooseDocuments)
                    .buttonStyle(SetupSecondaryButtonStyle())
                    .disabled(model.busy || model.importing)
            }
            if !model.importing, let report = model.importReport {
                if report.batchError != nil || report.cancelled || !report.issues.isEmpty {
                    SetupImportStatusView(model: model)
                } else {
                    VStack(alignment: .leading, spacing: 8) {
                        if !report.summary.isEmpty { Text(report.summary).font(.callout) }
                        DisclosureGroup("Details zum Import", isExpanded: $showingImportDetails) {
                            SetupImportStatusView(model: model).padding(.top, 8)
                        }
                    }
                }
            }
            otherClients
            if model.failure && !model.message.isEmpty { SetupNotice(text: model.message, warning: true) }
            if model.busy { ProgressView("Dokumente werden vorbereitet …").controlSize(.small) }
        }
    }

    private var welcome: some View {
        VStack(alignment: .leading, spacing: 20) {
            Image(systemName: "doc.on.doc")
                .font(.system(size: 28, weight: .light))
                .foregroundStyle(SetupDesign.accent)
                .padding(16)
                .background(SetupDesign.soft, in: RoundedRectangle(cornerRadius: 15))
            Text("Deine Unterlagen.\nEinfach fragen.")
                .font(SetupDesign.welcomeTitle)
                .fixedSize(horizontal: false, vertical: true)
            Text("Verbinde ausgewählte Dokumente mit \(recipient).")
                .font(.title3).foregroundStyle(SetupDesign.secondary)
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 10) { welcomeActions }
                VStack(alignment: .leading, spacing: 10) { welcomeActions }
            }
            .disabled(model.busy || model.importing)
            Text("Einzelne Dateien oder einen ganzen Ordner auswählen.")
                .font(.callout).foregroundStyle(SetupDesign.secondary)
            Label("Du entscheidest, welche Unterlagen der Chatbot lesen darf.", systemImage: "lock")
                .font(.callout).foregroundStyle(SetupDesign.secondary)
        }
        .padding(.vertical, 16)
    }

    @ViewBuilder private var welcomeActions: some View {
        Button("Dokumente auswählen", systemImage: "folder", action: model.chooseDocuments)
            .buttonStyle(SetupPrimaryButtonStyle())
            .keyboardShortcut(.defaultAction)
            .accessibilityIdentifier("setup-choose-documents")
        Button("Mit Beispiel ausprobieren", action: model.useExample)
            .buttonStyle(SetupSecondaryButtonStyle())
            .accessibilityIdentifier("setup-use-example")
    }

    private var documentSummary: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("\(SetupText.documents(model.documents.count)) auf diesem Mac", systemImage: "doc.text")
                .font(.headline)
            Text("Hinzufügen allein erteilt keine Freigabe für einen Chatbot.")
                .font(.callout).foregroundStyle(SetupDesign.secondary)
            ForEach(Array(model.documents.prefix(4)), id: \.id) { document in
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: "doc.text").foregroundStyle(SetupDesign.secondary)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(model.documentDisplayName(document)).lineLimit(2)
                        Text((model.usesFilenameInsteadOfGeneratedTitle(document) ? "Dateiname · " : "") + model.importLabel(document, compact: true))
                            .font(.caption).foregroundStyle(SetupDesign.secondary)
                    }
                    Spacer(minLength: 0)
                }
            }
            DisclosureGroup("Alle Dokumente ansehen", isExpanded: $showingAllDocuments) {
                SetupDocumentList(model: model).padding(.top, 8)
            }
        }
        .padding(16)
        .setupPanel()
    }

    private var otherClients: some View {
        DisclosureGroup("Ich nutze einen anderen Assistenten", isExpanded: $showingOtherClients) {
            VStack(alignment: .leading, spacing: 12) {
                Text("Jeder Assistent erhält eine eigene Dokumentauswahl.")
                    .font(.callout).foregroundStyle(SetupDesign.secondary)
                Picker("Assistent", selection: $model.clientSelection) {
                    Text("ChatGPT").tag("oauth-chatgpt")
                    Text("Claude Desktop auf diesem Mac").tag("claude")
                    Text("Claude über einen eigenen Anschluss").tag("oauth-claude")
                    ForEach(MCPDesktopClient.allCases.filter { $0 != .claude }, id: \.rawValue) { client in
                        Text("\(client.title) · lokale Konfiguration").tag(client.rawValue)
                    }
                    Text("Anderer Assistent · manuelle Konfiguration").tag("manual")
                }
                if model.clientSelection == "oauth-claude" {
                    Text("Dafür ist ein bereits eingerichteter, erreichbarer HTTPS-Anschluss erforderlich.")
                        .font(.callout).foregroundStyle(SetupDesign.secondary)
                }
                TextField("Name der Verbindung (optional)", text: $model.connectionName)
                    .textFieldStyle(.roundedBorder)
                Button("Vorhandenes Dokumentarchiv auswählen", action: model.chooseVault)
                if let existing {
                    SetupNotice(text: "Für diesen Assistenten besteht bereits „\(existing.connectionName)“. Du kannst diese Verbindung öffnen; sie wird nicht ersetzt.")
                }
            }
            .padding(.top, 10)
        }
        .disabled(model.busy || model.importing)
    }

    @ViewBuilder private var connection: some View {
        if model.clientSelection == "oauth-chatgpt" {
            SetupChatGPTConnectionView(model: model)
        } else if let profile = model.activeConnection, profile.connectionKind == .oauth {
            Text("Mit Claude verbinden").font(SetupDesign.title)
            SetupOAuthView(model: model, includesChatGPT: false)
        } else if let profile = model.activeConnection {
            VStack(alignment: .leading, spacing: 18) {
                Image(systemName: "bubble.left.and.bubble.right")
                    .font(.system(size: 30, weight: .light)).foregroundStyle(SetupDesign.accent)
                Text("Im Chatbot weiter").font(SetupDesign.title)
                Text(model.registrationMessage)
                Text("Öffne deinen Chatbot und frage nach einem ausgewählten Dokument. Falls er bereits geöffnet ist, lade seine Vauldy-Verbindung neu.")
                    .foregroundStyle(SetupDesign.secondary)
                Text("Die erste Antwort aus dem Chatbot bestätigt, dass die Verbindung dort funktioniert.")
                    .font(.callout).foregroundStyle(SetupDesign.secondary)
                HStack(spacing: 10) {
                    Button("Erste Frage kopieren", action: model.copyFirstQuestion)
                        .buttonStyle(SetupPrimaryButtonStyle())
                    Button("Konfiguration kopieren") { model.copyConfiguration(for: profile) }
                        .buttonStyle(SetupSecondaryButtonStyle())
                }
            }
        } else {
            grantRecovery
        }
    }

    private var grantRecovery: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Mit deinen Dokumenten fortfahren").font(.title2.weight(.semibold))
            Text("Die Dokumente bleiben erhalten. Öffne die Auswahl, um die Einrichtung fortzusetzen.")
                .foregroundStyle(SetupDesign.secondary)
            Button("Zur Dokumentauswahl", action: model.setupBackToDocuments)
                .buttonStyle(SetupPrimaryButtonStyle())
        }
    }

    private var footer: some View {
        HStack(spacing: 12) {
            if model.setupStep == 0 && !model.documents.isEmpty {
                Button("Nur lokal behalten", action: model.keepSetupLocalOnly)
                    .disabled(working)
                    .accessibilityIdentifier("setup-keep-local")
            } else {
                Button("Später fortsetzen") { dismiss() }.disabled(working)
            }
            if model.importing {
                Text("Der Import läuft beim Schließen weiter.")
                    .font(.caption).foregroundStyle(SetupDesign.secondary)
            }
            Spacer(minLength: 8)
            if model.setupStep == 0, !model.documents.isEmpty {
                if let existing {
                    Button("Bestehende Verbindung öffnen") {
                        model.activeConnectionID = existing.connectionID
                        model.section = .connections
                        dismiss()
                    }
                    .buttonStyle(SetupPrimaryButtonStyle())
                    .disabled(working || model.importing)
                } else {
                    Button("Weiter zur Freigabe", action: model.prepareNewGrant)
                        .buttonStyle(SetupPrimaryButtonStyle())
                        .keyboardShortcut(.defaultAction)
                        .disabled(working || model.importing)
                        .accessibilityIdentifier("setup-review-grant")
                }
            } else if model.setupStep == 2 {
                Button("Zur Übersicht", action: model.finishSimpleSetup)
                    .buttonStyle(SetupSecondaryButtonStyle())
                    .disabled(working)
            }
        }
    }
}
