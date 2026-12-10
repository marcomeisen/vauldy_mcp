import SwiftUI
import VauldyMCPRuntime

/// A visible way out when the login still refers to an unavailable grant.
/// Reset and choosing a replacement are separate, explicit native actions.
struct SetupRelayRecoveryView: View {
    @ObservedObject var model: SetupModel
    @State private var confirmReconnect = false
    @State private var reconnectProfileID: UUID?
    @State private var selectedProfileID: UUID?
    private var savedLogin: Bool { model.relayState.paired || model.relayState.pairID != nil }

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            HStack {
                Text("ChatGPT verbinden").font(SetupDesign.title)
                Spacer()
                Button("Schließen") { model.showingRelayRecovery = false }
                    .disabled(model.busy)
            }
            Divider()
            if savedLogin {
                Text("Die gespeicherte Anmeldung braucht eine neue Dokumentauswahl.")
                    .font(.headline)
                Text("Die bisher zugeordnete Freigabe ist nicht mehr verfügbar. Deshalb kann der Mac die Verbindung nicht starten.")
                    .foregroundStyle(SetupDesign.secondary)
                Text("1. Trenne die bisherige Anmeldung.\n2. Wähle eine gespeicherte Dokumentauswahl oder lege eine neue an.\n3. Melde dich erneut im Browser an und öffne danach ChatGPT.")
                    .fixedSize(horizontal: false, vertical: true)
                if model.relayState.supportsScopedDisconnect {
                    Button("Anmeldung erneuern") {
                        reconnectProfileID = model.relayState.profileID
                        confirmReconnect = true
                    }
                    .buttonStyle(SetupPrimaryButtonStyle())
                    .disabled(model.busy || model.relayRefreshing)
                    .accessibilityIdentifier("relay-recovery-reset")
                } else {
                    Text("Aktualisiere zuerst die Vauldy-Programme auf diesem Mac. Danach kannst du die gespeicherte Anmeldung gezielt erneuern.")
                        .foregroundStyle(SetupDesign.secondary)
                    Button("Software aktualisieren", action: model.updateSoftware)
                        .buttonStyle(SetupPrimaryButtonStyle()).disabled(model.busy)
                    Button("Status nach der Aktualisierung prüfen") {
                        Task { await model.refreshRelay(explicit: true) }
                    }.disabled(model.busy || model.relayRefreshing)
                }
                Text("Deine Dokumente und andere gespeicherte Freigaben bleiben erhalten.")
                    .font(.callout).foregroundStyle(SetupDesign.secondary)
            } else {
                Text("Welche Dokumentauswahl möchtest du verwenden?").font(.headline)
                Text("Du kannst eine bereits bestätigte Auswahl verwenden. Erst die anschließende Anmeldung verbindet sie mit ChatGPT.")
                    .foregroundStyle(SetupDesign.secondary)
                if !model.relayConnectionChoices.isEmpty {
                    Picker("Gespeicherte Auswahl", selection: $selectedProfileID) {
                        Text("Bitte auswählen").tag(nil as UUID?)
                        ForEach(model.relayConnectionChoices, id: \.connectionID) { profile in
                            Text("\(profile.connectionName) · \(SetupText.documents(profile.allowedDocumentIDs.count))")
                                .tag(profile.connectionID as UUID?)
                        }
                    }
                    Button("Mit dieser Auswahl fortfahren") {
                        if let id = selectedProfileID { model.chooseRelayRecoveryProfile(id) }
                    }
                    .buttonStyle(SetupPrimaryButtonStyle())
                    .disabled(selectedProfileID == nil || model.busy || model.importing)
                    .accessibilityIdentifier("relay-recovery-choose")
                }
                Button("Dokumentauswahl neu festlegen", action: model.createRelayRecoverySelection)
                    .buttonStyle(SetupSecondaryButtonStyle())
                    .disabled(model.busy || model.importing)
            }
            if model.busy { ProgressView("Verbindung wird vorbereitet …") }
            if !model.relayError.isEmpty { SetupNotice(text: model.relayError, warning: true) }
            if model.failure && !model.message.isEmpty { SetupNotice(text: model.message, warning: true) }
            if !model.managementError.isEmpty { SetupNotice(text: model.managementError, warning: true) }
        }
        .padding(28)
        .frame(minWidth: 580, idealWidth: 680, minHeight: 420)
        .foregroundStyle(SetupDesign.text)
        .background(SetupDesign.paper)
        .tint(SetupDesign.accent)
        .interactiveDismissDisabled(model.busy)
        .confirmationDialog("Gespeicherte ChatGPT-Anmeldung erneuern?", isPresented: $confirmReconnect, titleVisibility: .visible) {
            Button("Bisherige Anmeldung trennen", role: .destructive) {
                model.reconnectRelay(expectedProfileID: reconnectProfileID)
            }
            Button("Abbrechen", role: .cancel) { }
        } message: {
            Text("Der Gerätezugriff der bisherigen Anmeldung wird widerrufen. Danach wählst du die gewünschte Dokumentfreigabe und meldest dich neu an. Deine Dokumente werden nicht gelöscht.")
        }
    }
}
