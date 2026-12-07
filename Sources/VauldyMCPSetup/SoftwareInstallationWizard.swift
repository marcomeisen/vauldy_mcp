import SwiftUI
import VauldyMCPRuntime

struct SoftwareInstallationWizard: View {
    private enum Phase {
        case review, installing, failed(String), complete(String)
    }

    @ObservedObject var model: SetupModel
    @Environment(\.dismiss) private var dismiss
    @State private var phase: Phase = .review

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Vauldy auf deinem Mac")
                .font(.title.weight(.semibold))
                .accessibilityAddTraits(.isHeader)
            Text("Einmal installieren. Danach wählst du deine Dokumente aus.")
                .foregroundStyle(SetupDesign.secondary)
            Divider()
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    switch phase {
                    case .review:
                        details
                    case .installing:
                        ProgressView("Vauldy wird installiert und auf diesem Mac geprüft …")
                    case .failed(let error):
                        SetupNotice(text: error, warning: true)
                        details
                    case .complete(let version):
                        Label("Vauldy \(version) ist installiert", systemImage: "checkmark.circle.fill")
                            .font(.title2.weight(.semibold))
                            .foregroundStyle(SetupDesign.accent)
                            .accessibilityIdentifier("software-installation-complete")
                        Text("Jetzt kannst du deine Unterlagen hinzufügen. Anschließend wählst du, was ChatGPT lesen darf, und verbindest deinen Chatbot.")
                            .foregroundStyle(SetupDesign.secondary)
                        Text("Die Installation allein gibt keine Dokumente frei und verbindet noch keinen Chatbot.")
                            .font(.callout).foregroundStyle(SetupDesign.secondary)
                    }
                }.frame(maxWidth: .infinity, alignment: .leading).padding(2)
            }
            Divider()
            HStack {
                switch phase {
                case .installing:
                    EmptyView()
                case .complete:
                    Button("Später einrichten") { model.finishInstallation(connectChatbot: false) }
                        .accessibilityIdentifier("software-installation-later")
                    Spacer()
                    Button("Dokumente auswählen") { model.finishInstallation(connectChatbot: true) }
                        .buttonStyle(SetupPrimaryButtonStyle())
                        .keyboardShortcut(.defaultAction)
                        .accessibilityIdentifier("software-installation-connect")
                case .review, .failed:
                    Button("Abbrechen") { dismiss() }
                    Spacer()
                    Button(isRetry ? "Erneut versuchen" : "Installieren", action: install)
                        .buttonStyle(SetupPrimaryButtonStyle())
                        .keyboardShortcut(.defaultAction)
                        .disabled(model.busy)
                        .accessibilityIdentifier("software-installation-confirm")
                }
            }
        }
        .padding(28)
        .frame(width: 620, height: 450)
        .foregroundStyle(SetupDesign.text)
        .background(SetupDesign.paper)
        .tint(SetupDesign.accent)
        .interactiveDismissDisabled(currentStep == 2)
    }

    private var details: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Dokumente und Texterkennung bleiben auf deinem Mac.", systemImage: "internaldrive")
            Label("Du entscheidest später, was dein Chatbot lesen darf.", systemImage: "lock.shield")
            DisclosureGroup("Installationsdetails") {
                VStack(alignment: .leading, spacing: 10) {
                    LabeledContent("Version", value: MCPBuild.version)
                    LabeledContent("Installationsort") {
                        Text(model.installation.root.path.replacingOccurrences(
                            of: FileManager.default.homeDirectoryForCurrentUser.path + "/", with: "~/",
                            options: .anchored))
                            .font(.callout)
                            .multilineTextAlignment(.trailing)
                            .textSelection(.enabled)
                    }
                    Text("Die Software wird aus diesem Paket installiert und mit einem lokalen Starttest geprüft.")
                        .font(.callout).foregroundStyle(SetupDesign.secondary)
                }.padding(.top, 8)
            }
        }
    }

    private var currentStep: Int {
        switch phase {
        case .review, .failed: 1
        case .installing: 2
        case .complete: 3
        }
    }

    private var isRetry: Bool {
        if case .failed = phase { return true }
        return false
    }

    private func install() {
        phase = .installing
        Task {
            do {
                phase = .complete(try await model.installLocalSoftware())
            } catch {
                phase = .failed((error as? LocalizedError)?.errorDescription
                                ?? "Vauldy konnte nicht installiert werden. Prüfe das Paket und versuche es erneut.")
            }
        }
    }
}
