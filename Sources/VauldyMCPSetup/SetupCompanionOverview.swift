import SwiftUI
import VauldyCore
import VauldyMCPRuntime

/// Die Übersicht erklärt nur die nächste Nutzerhandlung. Betrieb, Diagnose und
/// zusätzliche Verbindungen bleiben über die Einstellungen erreichbar.
struct SetupCompanionOverview: View {
    @ObservedObject var model: SetupModel

    private var recentDocuments: [VaultDocument] {
        Array(model.documents.sorted { $0.importedAt > $1.importedAt }.prefix(3))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 28) {
            if model.connections.isEmpty {
                if model.documents.isEmpty { welcome }
                else { localDocuments }
            } else {
                if model.connections.count > 1 { SetupConnectionPicker(model: model) }
                connectionSummary
            }

            if model.importing || model.pendingCount > 0 {
                preparingDocuments
            }

            if !model.localChoicesError.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    SetupNotice(text: model.localChoicesError, warning: true)
                    Button("Erneut prüfen") { model.refreshLocalChoices() }
                        .buttonStyle(.borderless)
                        .disabled(model.busy || model.importing)
                }
            }

            if let profile = model.activeConnection, !model.unavailableGrantedDocuments.isEmpty {
                originalAccess(for: profile)
            }

            if let profile = model.activeConnection, model.localChoicesError.isEmpty, !model.pendingGrantDocuments.isEmpty {
                newDocuments(for: profile)
            }

            if !recentDocuments.isEmpty { recentDocumentsSection }
        }
        .frame(maxWidth: 720, alignment: .leading)
        .foregroundStyle(SetupDesign.text)
        .padding(.vertical, 8)
    }

    private var welcome: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Willkommen bei Vauldy")
                .font(SetupDesign.caption)
                .foregroundStyle(SetupDesign.secondary)

            Image(systemName: "doc.on.doc")
                .font(.system(size: 24))
                .foregroundStyle(SetupDesign.accent)
                .frame(width: 48, height: 48)
                .background(SetupDesign.soft, in: RoundedRectangle(cornerRadius: 12))
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 14) {
                Text("Deine Unterlagen.\nEinfach fragen.")
                    .font(SetupDesign.welcomeTitle)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Text("Verbinde ausgewählte Dokumente mit ChatGPT. Vauldy bereitet sie auf deinem Mac vor.")
                    .font(SetupDesign.body)
                    .foregroundStyle(SetupDesign.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            ViewThatFits(in: .horizontal) {
                HStack(spacing: 10) { welcomeActions }
                VStack(alignment: .leading, spacing: 10) { welcomeActions }
            }
            .padding(.top, 6)

            Text("Einzelne Dateien oder einen ganzen Ordner auswählen.")
                .font(SetupDesign.caption)
                .foregroundStyle(SetupDesign.secondary)

            Divider().overlay(SetupDesign.line).padding(.top, 6)
            Label("Du entscheidest, welche Unterlagen ChatGPT lesen darf.", systemImage: "lock")
                .font(SetupDesign.caption)
                .foregroundStyle(SetupDesign.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityIdentifier("companion-welcome")
    }

    @ViewBuilder private var welcomeActions: some View {
        Button("Dokumente auswählen", systemImage: "folder") {
            model.beginSimpleSetup()
        }
        .buttonStyle(SetupPrimaryButtonStyle())
        .disabled(model.busy || model.importing)
        .accessibilityIdentifier("simple-setup-documents")

        Button("Mit Beispiel ausprobieren") {
            model.beginSimpleSetup(useExample: true)
        }
        .buttonStyle(SetupSecondaryButtonStyle())
        .disabled(model.busy || model.importing)
        .accessibilityIdentifier("simple-setup-example")
    }

    private var localDocuments: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Deine Unterlagen sind auf diesem Mac.")
                .font(SetupDesign.title)
                .accessibilityAddTraits(.isHeader)
            Text("Wähle, welche Dokumente ChatGPT lesen darf. Du kannst sie auch nur lokal behalten.")
                .font(SetupDesign.body)
                .foregroundStyle(SetupDesign.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Button("Mit ChatGPT verwenden", action: model.continueSimpleSetup)
                .buttonStyle(SetupPrimaryButtonStyle())
                .disabled(model.busy || model.importing)
                .accessibilityIdentifier("simple-setup-continue")
        }
    }

    private var connectionSummary: some View {
        let readiness = model.simpleReadiness
        return VStack(alignment: .leading, spacing: 15) {
            if readiness.tone == .attention || readiness.tone == .unknown {
                Image(systemName: readiness.symbol)
                    .font(.system(size: 22))
                    .foregroundStyle(SetupDesign.warning)
                    .frame(width: 46, height: 46)
                    .background(SetupDesign.warningSurface, in: RoundedRectangle(cornerRadius: 11))
                    .accessibilityHidden(true)
            }
            Text(readiness.title)
                .font(SetupDesign.title)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(readiness.detail)
                .font(SetupDesign.body)
                .foregroundStyle(SetupDesign.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Button(readiness.actionTitle, action: model.continueSimpleSetup)
                .buttonStyle(SetupPrimaryButtonStyle())
                .disabled(model.busy || model.relayAuthorizing)
                .accessibilityIdentifier("companion-next-action")
        }
        .accessibilityIdentifier("companion-connection-summary")
    }

    private var preparingDocuments: some View {
        let isPreparing = model.importing || model.watchRunning
        return HStack(alignment: .center, spacing: 12) {
            if isPreparing {
                ProgressView().controlSize(.small)
            } else {
                Image(systemName: "clock")
                    .foregroundStyle(SetupDesign.secondary)
                    .accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(isPreparing ? "Deine Dokumente werden vorbereitet." : "Dokumente warten noch auf Vorbereitung.")
                    .font(.system(size: 13, weight: .medium))
                Text(isPreparing
                    ? "Bereits freigegebene Dokumente bleiben verfügbar, wenn die Verbindung besteht."
                    : "Öffne die Dokumentliste, um den nächsten Schritt zu sehen.")
                    .font(SetupDesign.caption)
                    .foregroundStyle(SetupDesign.secondary)
            }
            Spacer(minLength: 4)
            Button("Ansehen") { model.navigate(.documents) }
                .buttonStyle(.borderless)
        }
        .padding(15)
        .background(SetupDesign.ground, in: RoundedRectangle(cornerRadius: 8))
    }

    private func newDocuments(for profile: MCPAccessProfile) -> some View {
        let count = model.pendingGrantDocuments.count
        return Button {
            model.startInventoryWorkflow(profile: profile, newDocuments: true)
        } label: {
            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(count == 1 ? "Ein neues Dokument" : "\(count) neue Dokumente")
                        .font(.system(size: 13, weight: .semibold))
                    Text("Wähle, was \(profile.connectionName) lesen darf.")
                        .font(SetupDesign.caption)
                        .foregroundStyle(SetupDesign.secondary)
                }
                Spacer(minLength: 8)
                Image(systemName: "arrow.right").accessibilityHidden(true)
            }
            .multilineTextAlignment(.leading)
            .padding(17)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(SetupDesign.soft, in: RoundedRectangle(cornerRadius: 9))
            .contentShape(RoundedRectangle(cornerRadius: 9))
        }
        .buttonStyle(.plain)
        .disabled(model.busy || model.importing)
        .accessibilityLabel("\(SetupText.documents(count)) neu. Dokumentfreigabe für \(profile.connectionName) prüfen")
        .accessibilityIdentifier("companion-new-documents")
    }

    private func originalAccess(for profile: MCPAccessProfile) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Einige Originale brauchen deine Hilfe.", systemImage: "exclamationmark.circle")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(SetupDesign.warning)
            Text("Gespeicherte Texte bleiben erhalten. Prüfe fehlende oder veränderte Originale.")
                .font(SetupDesign.caption)
                .foregroundStyle(SetupDesign.secondary)
            Button("Originalzugriff wiederherstellen") {
                model.startInventoryWorkflow(profile: profile, sources: true)
            }
            .buttonStyle(.borderless)
            .disabled(model.busy || model.importing)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(SetupDesign.warningSurface, in: RoundedRectangle(cornerRadius: 9))
        .accessibilityIdentifier("companion-original-access")
    }

    private var recentDocumentsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            ViewThatFits(in: .horizontal) {
                HStack {
                    recentHeading
                    Spacer(minLength: 12)
                    addDocumentsButton
                }
                VStack(alignment: .leading, spacing: 8) {
                    recentHeading
                    addDocumentsButton
                }
            }
            VStack(spacing: 0) {
                ForEach(recentDocuments, id: \.id) { document in
                    Divider().overlay(SetupDesign.line)
                    recentDocument(document)
                }
                Divider().overlay(SetupDesign.line)
            }
            Button("Alle Dokumente ansehen") { model.navigate(.documents) }
                .font(SetupDesign.caption)
                .buttonStyle(.borderless)
        }
    }

    private var recentHeading: some View {
        Text("Zuletzt hinzugefügt")
            .font(.system(size: 13, weight: .semibold))
            .accessibilityAddTraits(.isHeader)
    }

    private var addDocumentsButton: some View {
        Button("Dokumente hinzufügen", systemImage: "plus") { model.chooseDocuments() }
            .font(SetupDesign.caption)
            .buttonStyle(.borderless)
            .disabled(model.busy || model.importing)
    }

    private func recentDocument(_ document: VaultDocument) -> some View {
        Button { model.preview(document) } label: {
            HStack(alignment: .center, spacing: 12) {
                Image(systemName: "doc.text")
                    .font(.system(size: 17))
                    .foregroundStyle(SetupDesign.secondary)
                    .frame(width: 34, height: 39)
                    .background(SetupDesign.ground, in: RoundedRectangle(cornerRadius: 5))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    Text(model.documentDisplayName(document))
                        .font(.system(size: 13, weight: .medium))
                        .fixedSize(horizontal: false, vertical: true)
                    Text("Hinzugefügt \(document.importedAt.formatted(date: .abbreviated, time: .omitted))")
                        .font(SetupDesign.caption)
                        .foregroundStyle(SetupDesign.secondary)
                    Text(model.documentSharingLabel(document))
                        .font(SetupDesign.caption)
                        .foregroundStyle(SetupDesign.secondary)
                }
                Spacer(minLength: 6)
                Image(systemName: "arrow.up.right")
                    .font(.caption)
                    .foregroundStyle(SetupDesign.secondary)
                    .accessibilityHidden(true)
            }
            .multilineTextAlignment(.leading)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Original von \(model.documentDisplayName(document)) anzeigen. \(model.documentSharingLabel(document))")
    }
}
