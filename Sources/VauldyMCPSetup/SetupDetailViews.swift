import AppKit
import SwiftUI
import VauldyCore
import VauldyMCPRuntime

struct SetupDocumentsView: View {
    @ObservedObject var model: SetupModel
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SetupDocumentSource(model: model)
            if model.connections.count > 1 { SetupConnectionPicker(model: model) }
            if let profile = model.activeConnection,
               model.vaultURL == LocalDocumentStore.resolvedSnapshotURL(URL(fileURLWithPath: profile.vaultPath)) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(profile.enabled
                        ? "\(SetupText.documents(profile.allowedDocumentIDs.count)) für \(profile.connectionName) freigegeben"
                        : "Dokumentzugriff für \(profile.connectionName) pausiert")
                        .font(SetupDesign.caption)
                        .foregroundStyle(SetupDesign.secondary)
                    Button("Auswahl für \(profile.connectionName) prüfen") { model.startInventoryWorkflow(profile: profile) }
                        .buttonStyle(.borderless)
                }
                .disabled(model.busy || model.importing)
            } else if !model.documents.isEmpty {
                Button("Dokumente mit ChatGPT verwenden") { model.beginSimpleSetup() }
                    .buttonStyle(.borderless)
                    .disabled(model.busy || model.importing)
            }
            SetupDocumentList(model: model)
        }
    }
}

struct SetupDocumentSource: View {
    @ObservedObject var model: SetupModel
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) { sourceActions }.fixedSize(horizontal: true, vertical: false)
                VStack(alignment: .leading, spacing: 10) { sourceActions }
            }
            if model.watchedFolders.contains(where: model.watchNeedsAccess) {
                Button("Ein Ordner braucht erneut Zugriff") { model.navigate(.folders) }
                    .font(SetupDesign.caption).foregroundStyle(SetupDesign.warning)
                    .buttonStyle(.borderless)
            } else if model.watchedFolders.contains(where: \.enabled) && !model.watchRunning {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Neue Dateien aus deinen Ordnern werden gerade nicht übernommen.")
                        .font(SetupDesign.caption).foregroundStyle(SetupDesign.secondary)
                    Button("Ordnerüberwachung fortsetzen") { Task { await model.refreshWatchedFolders(resume: true) } }
                        .buttonStyle(.borderless)
                }
            }
        }.disabled(model.busy || model.importing)
    }

    @ViewBuilder private var sourceActions: some View {
        Button("Dokumente hinzufügen", systemImage: "plus", action: model.chooseDocuments)
            .buttonStyle(SetupPrimaryButtonStyle())
        Menu("Weitere Möglichkeiten") {
            Button("Ordner automatisch beobachten") { model.navigate(.folders) }
            Divider()
            Button("Anderen lokalen Dokumentbestand laden", action: model.openLocalStore)
            Button("Beispieldokument ausprobieren", action: model.useExample)
            Button("Archivdatei auswählen …", action: model.chooseVault)
        }
        .menuStyle(.borderlessButton)
        .fixedSize()
    }
}

struct SetupDocumentList: View {
    static let scrollAnchor = "document-review-list"
    @ObservedObject var model: SetupModel
    @State private var reviewSelection: ReviewSelection?
    private struct ReviewSelection: Identifiable { let id: UUID; var page: Int? = nil; var quote: String? = nil; var focus: LocalDocumentQuality.Focus? = nil }
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(SetupText.documents(model.documents.count))
                .font(.system(size: 13, weight: .semibold))
                .accessibilityIdentifier("document-inventory-total")

            if let imported = model.shownImportDocumentIDs {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Importauswahl · \(SetupText.documents(imported.count))").font(.callout.weight(.medium))
                    Button("Alle Dokumente wieder anzeigen") { model.shownImportDocumentIDs = nil }
                        .buttonStyle(.borderless)
                }
            }
            VStack(alignment: .leading, spacing: 10) {
                TextField("Dokumente suchen", text: $model.documentSearch).textFieldStyle(.roundedBorder)
                Picker("Filter", selection: $model.documentFilter) {
                    ForEach(SetupDocumentFilter.allCases, id: \.self) { Text($0.title).tag($0) }
                }.fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: 280, alignment: .leading)
            }
            if !model.showingSetup && model.isLocalVault {
                DisclosureGroup("Text erneut lesen", isExpanded: $model.showOCROptions) {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Button("Treffer auswählen (\(model.visibleOCRDocumentIDs.count))") { model.ocrSelected.formUnion(model.visibleOCRDocumentIDs) }
                                .disabled(model.visibleOCRDocumentIDs.isSubset(of: model.ocrSelected))
                                .help("Wählt alle Treffer der aktuellen Suche und Filter zum erneuten Lesen aus, auch unterhalb des sichtbaren Fensterausschnitts.")
                            Button("Auswahl aufheben") { model.ocrSelected.removeAll() }.disabled(model.ocrSelected.isEmpty)
                        }
                        Text("\(model.selectedOCRDocuments.count) zum erneuten Lesen ausgewählt").font(.callout).foregroundStyle(.secondary)
                        Button("Ausgewählten Text erneut lesen", systemImage: "arrow.clockwise", action: model.retrySelectedOCR)
                            .disabled(model.selectedOCRDocuments.isEmpty)
                            .help("Optional bei fehlendem oder fehlerhaftem Text. Ein Hinweis zur Basisanalyse allein erfordert keinen neuen Textlauf.")
                            .accessibilityIdentifier("batch-ocr-start")
                    }.disabled(model.busy || model.importing)
                    let visibleIDs = Set(model.filteredDocuments.map(\.id))
                    let hidden = model.ocrSelected.subtracting(visibleIDs).count
                    Text(hidden > 0 ? "\(hidden) ausgewählte Dokumente außerhalb des Filters werden ebenfalls gelesen." : "Erneut lesen ist optional und fügt keine Dokumente hinzu. Bestehende Belegzeilen und Chatbot-Freigaben bleiben erhalten.")
                        .font(.caption).foregroundStyle(.secondary)
                }.padding(.bottom, 4)
            }
            if model.filteredDocuments.count != model.documents.count {
                Text("\(model.filteredDocuments.count) von \(model.documents.count) angezeigt")
                    .font(.caption).foregroundStyle(.secondary)
            }
            if model.filteredDocuments.isEmpty {
                ContentUnavailableView(model.documents.isEmpty ? "Noch keine Dokumente" : "Keine passenden Dokumente", systemImage: "doc.text.magnifyingglass", description: Text(model.documents.isEmpty ? "Füge PDFs, Bilder oder EML-Dateien hinzu." : "Ändere Suche oder Filter."))
                    .frame(maxWidth: .infinity, minHeight: 160)
            } else {
                LazyVStack(spacing: 0) {
                    ForEach(model.filteredDocuments, id: \.id) { document in
                        documentRow(document)
                        Divider().overlay(SetupDesign.line)
                    }
                }.setupPanel()
            }
        }.id(Self.scrollAnchor)
            .sheet(item: $reviewSelection) { item in
                SetupQualityReviewView(model: model, documentID: item.id, reportID: nil, initialPage: item.page, initialQuote: item.quote, initialFocus: item.focus)
            }
    }

    private func documentRow(_ document: VaultDocument) -> some View {
        HStack(alignment: .top, spacing: 12) {
            if model.showOCROptions && !model.showingSetup && model.isLocalVault {
                Toggle("\(model.documentDisplayName(document)) für Texterkennung auswählen", isOn: Binding(get: { model.ocrSelected.contains(document.id) }, set: { value in
                    if value { model.ocrSelected.insert(document.id) } else { model.ocrSelected.remove(document.id) }
                })).labelsHidden()
                    .accessibilityLabel("\(model.documentDisplayName(document)) für Texterkennung auswählen")
                    .disabled(model.busy || model.importing || (!model.canRetryOCR(document) && !model.ocrSelected.contains(document.id)))
            }
            Image(systemName: "doc.text")
                .foregroundStyle(SetupDesign.secondary)
                .padding(.top, 3)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 10) {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .top, spacing: 18) {
                        documentHeading(document)
                        Spacer(minLength: 4)
                        originalButton(document)
                    }.fixedSize(horizontal: true, vertical: false)
                    VStack(alignment: .leading, spacing: 10) {
                        documentHeading(document)
                        originalButton(document)
                    }
                }
                documentWarning(document)
                DisclosureGroup("Details und Fundstellen") {
                    documentDetails(document).padding(.top, 10)
                }
                .font(SetupDesign.caption)
                .foregroundStyle(SetupDesign.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(16)
    }

    private func documentHeading(_ document: VaultDocument) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(model.documentDisplayName(document))
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(SetupDesign.text)
                .fixedSize(horizontal: false, vertical: true)
                .help(document.sourceName)
            Text((model.usesFilenameInsteadOfGeneratedTitle(document) ? "Dateiname · " : "") + sharingLabel(document))
                .font(SetupDesign.caption)
                .foregroundStyle(SetupDesign.secondary)
        }
    }

    private func sharingLabel(_ document: VaultDocument) -> String {
        if let profile = model.activeConnection, !profile.enabled,
           model.vaultURL == LocalDocumentStore.resolvedSnapshotURL(URL(fileURLWithPath: profile.vaultPath)),
           profile.allowedDocumentIDs.contains(document.id) {
            return "Freigabe für \(profile.connectionName) pausiert"
        }
        return model.documentSharingLabel(document)
    }

    @ViewBuilder private func originalButton(_ document: VaultDocument) -> some View {
        if model.isLocalVault {
            Button("Original anzeigen") { model.preview(document) }
                .font(SetupDesign.caption)
                .buttonStyle(.borderless)
                .accessibilityLabel("Original von \(model.documentDisplayName(document)) anzeigen")
        }
    }

    @ViewBuilder private func documentWarning(_ document: VaultDocument) -> some View {
        let guidance = SetupDocumentGuidance(document)
        if document.localImport?.originalState == .changed || document.localImport?.originalState == .unavailable {
            Label(guidance.textStatus, systemImage: "exclamationmark.circle")
                .font(SetupDesign.caption)
                .foregroundStyle(SetupDesign.warning)
        } else if let review = LocalDocumentReview(document), review.quality.requiresCoverageAttention {
            Label(review.quality.headline, systemImage: "exclamationmark.circle")
                .font(SetupDesign.caption)
                .foregroundStyle(SetupDesign.warning)
                .accessibilityLabel("Prüfhinweis: \(review.quality.headline)")
                .accessibilityIdentifier("document-quality-summary")
        } else if guidance.needsTextReview {
            Label("Textstellen bitte prüfen", systemImage: "exclamationmark.circle")
                .font(SetupDesign.caption)
                .foregroundStyle(SetupDesign.warning)
        } else if guidance.nextStep != nil {
            Label(guidance.textStatus, systemImage: "info.circle")
                .font(SetupDesign.caption)
                .foregroundStyle(SetupDesign.secondary)
        }
    }

    private func documentDetails(_ document: VaultDocument) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            if model.usesFilenameInsteadOfGeneratedTitle(document) {
                Text("Angezeigt wird der Dateiname. Eine automatische Überschrift ist noch nicht belegt.")
            }
            Text("Originaldatei: \(document.sourceName)").textSelection(.enabled)
            if let title = LocalDocumentName(document).automaticTitle { Text("Automatischer Titel: \(title)") }
            if let title = document.manualTitle { Text("Eigene Bezeichnung: \(title)") }
            if model.isLocalVault {
                Button("Titel neu bestimmen") { model.regenerateTitle(document) }
                    .disabled(model.busy || model.importing || [.queued, .recognizing].contains(document.localImport?.state))
                    .help("Bestimmt den automatischen Titel aus dem gespeicherten Text. Eigene Titel, Belegzeilen und Chatbot-Freigaben bleiben erhalten.")
                    .accessibilityIdentifier("document-retitle")
                if document.manualTitle != nil {
                    Button("Automatischen Titel verwenden") { model.regenerateTitle(document, replaceManualTitle: true) }
                        .disabled(model.busy || model.importing || [.queued, .recognizing].contains(document.localImport?.state)
                            || document.localImport?.originalState == .changed)
                        .help("Ersetzt deine eigene Bezeichnung ausdrücklich durch den Titel aus den gespeicherten Belegen. Original, Fundstellen und Freigaben bleiben erhalten.")
                        .accessibilityIdentifier("document-use-automatic-title")
                }
            }
            if let metadata = document.localImport {
                Text((document.pageCount.map { SetupText.pages($0) } ?? "Seitenzahl offen") + " · " + (metadata.originalReference == nil ? "Lokale Kopie" : "Originalverweis"))
            } else {
                Text(model.importLabel(document, compact: true))
            }
            Text(SetupText.importTimestamp(document.importedAt))
                .help("Zeitpunkt des Imports in diesen Bestand, angezeigt in der lokalen Mac-Zeitzone. Kein Dokumentdatum und kein Zeitpunkt eines späteren OCR-Laufs.")
                .accessibilityIdentifier("document-import-timestamp")
            if let step = SetupDocumentGuidance(document).nextStep { Text(step) }
            if model.isLocalVault, let review = LocalDocumentReview(document) {
                SetupDocumentQualityView(quality: review.quality, documentName: model.documentDisplayName(document)) { focus in
                    reviewSelection = .init(id: document.id, page: focus.page, quote: focus.quote, focus: focus)
                }
                if let state = document.localImport?.state, ![.queued, .recognizing].contains(state) {
                    Button("Fundstellen ansehen") { reviewSelection = .init(id: document.id) }
                        .help("Vergleicht Original und gespeicherten Text. Startet keine Texterkennung.")
                        .accessibilityLabel("Fundstellen für \(model.documentDisplayName(document)) ansehen")
                        .accessibilityIdentifier("document-text-review")
                }
            }
            SetupDocumentAnalysisView(document: document, openEvidence: model.isLocalVault ? { field in
                reviewSelection = .init(id: document.id, page: field.page, quote: field.quote)
            } : nil)
        }
        .font(SetupDesign.caption)
    }
}

struct SetupFoldersView: View {
    @ObservedObject var model: SetupModel
    @State private var removeCandidate: LocalWatchedFolder?
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Wähle, ob Vauldy einen Ordner einmal liest oder künftig neue Dateien erkennt. Neue Dokumente bleiben für Chatbots gesperrt, bis du sie ausdrücklich freigibst.")
                .foregroundStyle(.secondary)
            VStack(alignment: .leading, spacing: 8) {
                Text("Einmaliger Import").font(.headline)
                Button("Ordner einmal importieren …", action: model.chooseFolderImport)
                    .buttonStyle(SetupPrimaryButtonStyle())
                Text("Vauldy durchsucht die gewählten Ordner einmal und verknüpft die Originale.").font(.caption).foregroundStyle(.secondary)
            }.disabled(model.busy || model.importing)
            Divider()
            VStack(alignment: .leading, spacing: 8) {
                Text("Automatische Ordnerüberwachung").font(.headline)
                VStack(alignment: .leading, spacing: 10) {
                    Button("Ordner zur Überwachung hinzufügen …", systemImage: "folder.badge.plus") { model.chooseWatchedFolders() }
                    Toggle("Unterordner einbeziehen", isOn: $model.watchRecursive).help("Gilt für neu hinzugefügte Ordner.")
                }
            }.disabled(model.busy || model.importing)
            Text("PDFs, Bilder und EML-Dateien erscheinen automatisch unter „Dokumente“. Anhänge aus E-Mails werden separat übernommen. Verschobene, gelöschte oder geänderte Originale können einen erneuten Zugriff erfordern. Neue Dokumente bleiben bis zu deiner ausdrücklichen Freigabe für Chatbots gesperrt.").foregroundStyle(.secondary)
            VStack(alignment: .leading, spacing: 10) {
                Button("Bestehende Kopien prüfen …", action: model.inspectOriginalMigration)
                Button("Originalzugriff prüfen", action: model.checkOriginals)
            }.disabled(model.busy || model.importing)
            if model.watchedFolders.isEmpty { ContentUnavailableView("Noch keine beobachteten Ordner", systemImage: "folder", description: Text("Du kannst einen oder mehrere Ordner hinzufügen.")) }
            ForEach(model.watchedFolders, id: \.id) { folder in
                VStack(alignment: .leading, spacing: 12) {
                    Label(URL(fileURLWithPath: folder.path).lastPathComponent, systemImage: "folder").font(.headline)
                    Text(model.watchLabel(folder)).font(.callout)
                    VStack(alignment: .leading, spacing: 10) {
                        if model.watchNeedsAccess(folder) {
                            Button("Ordner erneut auswählen …") { model.chooseWatchedFolders(reselecting: folder) }
                        }
                        Button(folder.enabled ? "Pausieren" : "Fortsetzen") { model.changeWatchedFolder(folder) }
                        Button("Entfernen", role: .destructive) { removeCandidate = folder }
                    }
                    Text(folder.recursive ? "Mit Unterordnern" : "Ohne Unterordner").font(.caption).foregroundStyle(.secondary)
                    DisclosureGroup("Speicherort") {
                        Text(folder.path).font(SetupDesign.caption).foregroundStyle(SetupDesign.secondary).textSelection(.enabled)
                    }.font(SetupDesign.caption)
                }.padding(18).frame(maxWidth: .infinity, alignment: .leading).setupPanel()
            }
            if !model.watchFailure.isEmpty { SetupNotice(text: model.watchFailure, warning: true) }
            if model.watchedFolders.contains(where: \.enabled) && !model.watchRunning {
                Button("Ordnerüberwachung starten") { Task { await model.refreshWatchedFolders(resume: true) } }
            }
            Text("Beim Pausieren werden bereits gestartete Importe abgeschlossen. Entfernen eines Ordners löscht keine importierten Dokumente.").font(.callout).foregroundStyle(.secondary)
        }
        .foregroundStyle(SetupDesign.text)
        .confirmationDialog("Ordnerüberwachung entfernen?", isPresented: Binding(get: { removeCandidate != nil }, set: { if !$0 { removeCandidate = nil } }), titleVisibility: .visible) {
            if let folder = removeCandidate {
                Button("Ordner entfernen", role: .destructive) { model.changeWatchedFolder(folder, remove: true); removeCandidate = nil }
            }
            Button("Behalten", role: .cancel) { removeCandidate = nil }
        } message: {
            if let folder = removeCandidate {
                Text("„\(URL(fileURLWithPath: folder.path).lastPathComponent)“ wird nicht mehr überwacht. Bereits importierte Dokumente und Originaldateien bleiben erhalten.")
            }
        }
    }
}

struct SetupSettingsView: View {
    @ObservedObject var model: SetupModel
    @State private var confirmRollback = false
    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            VStack(spacing: 10) {
                settingsDestination("Verbindungen", detail: "ChatGPT und andere Assistenten verwalten.", symbol: "bubble.left.and.bubble.right", section: .connections)
                settingsDestination("Ordner", detail: "Neue Dokumente automatisch übernehmen.", symbol: "folder", section: .folders)
            }

            software

            DisclosureGroup("Menüleiste") {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Verbindung und Dokumentzugriff direkt in der Menüleiste ansehen.")
                        .foregroundStyle(SetupDesign.secondary)
                    Button("Statusanzeige öffnen", action: model.showStatusMenu)
                    if !model.statusMenuFailure.isEmpty { SetupNotice(text: model.statusMenuFailure, warning: true) }
                    Text("„Statusanzeige beenden“ schließt nur die Anzeige. Die Verbindung und laufende Importe bleiben bestehen.")
                        .font(SetupDesign.caption).foregroundStyle(SetupDesign.secondary)
                }.padding(.top, 12)
            }

            DisclosureGroup("Speicher und Datenschutz") {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Dein Assistent kann aufbereiteten Text aus den ausdrücklich freigegebenen Dokumenten abrufen. Persönliche Angaben können enthalten sein. Originale und Texterkennung bleiben auf deinem Mac.")
                        .foregroundStyle(SetupDesign.secondary)
                    Button("Lokalen Vauldy-Ordner öffnen") { NSWorkspace.shared.open(model.installation.root) }
                    DisclosureGroup("Erweiterte Verwaltung") {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(model.installation.root.path).font(SetupDesign.caption).textSelection(.enabled)
                            Button("Importdienst nach laufendem Auftrag beenden", action: model.stopWorker)
                            Text("Damit wird auch die Ordnerüberwachung angehalten. Du kannst sie unter „Einstellungen → Ordner“ wieder starten.")
                                .font(SetupDesign.caption).foregroundStyle(SetupDesign.secondary)
                        }.padding(.top, 8)
                    }
                }.padding(.top, 12)
            }
        }
        .foregroundStyle(SetupDesign.text)
        .confirmationDialog("Vorherigen Programmsatz aktivieren?", isPresented: $confirmRollback) {
            Button("Vorversion aktivieren", action: model.rollbackSoftware)
            Button("Abbrechen", role: .cancel) { }
        }
    }

    private func settingsDestination(_ title: String, detail: String, symbol: String, section: MCPSetupSection) -> some View {
        Button { model.navigate(section) } label: {
            HStack(spacing: 13) {
                Image(systemName: symbol)
                    .font(.system(size: 18))
                    .foregroundStyle(SetupDesign.accent)
                    .frame(width: 30)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 5) {
                    Text(title).font(.system(size: 14, weight: .medium))
                    Text(detail).font(SetupDesign.caption).foregroundStyle(SetupDesign.secondary)
                }
                Spacer(minLength: 10)
                Image(systemName: "chevron.right").font(.caption).foregroundStyle(SetupDesign.secondary)
                    .accessibilityHidden(true)
            }
            .multilineTextAlignment(.leading)
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(.plain)
        .setupPanel()
    }

    private var software: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Vauldy auf diesem Mac").font(.system(size: 14, weight: .semibold))
            Text(softwareSummary).font(SetupDesign.body).foregroundStyle(SetupDesign.secondary)
            if model.software?.state == .notInstalled {
                Button("Installation starten") { model.showingInstallation = true }
                    .buttonStyle(SetupPrimaryButtonStyle()).disabled(model.busy)
            } else if model.software?.state == .updateAvailable {
                Button("Software aktualisieren", action: model.updateSoftware)
                    .buttonStyle(SetupPrimaryButtonStyle()).disabled(model.busy)
            }

            DisclosureGroup("Version und technische Angaben") {
                VStack(alignment: .leading, spacing: 12) {
                    LabeledContent("Diese App", value: MCPBuild.version)
                    LabeledContent("Installierter Dienst", value: model.software?.installedVersion ?? "Noch nicht verifiziert")
                    VStack(alignment: .leading, spacing: 7) {
                        Text("Kennung dieser App: \(MCPBuildIdentity.running ?? "Unbekannt")")
                        Text("Mitgelieferter Dienst: \(model.software?.availableBuildID ?? "Noch nicht geprüft")")
                        Text("Installierter Dienst: \(model.software?.installedBuildID ?? "Unbekannt / älteres Paket")")
                    }.font(SetupDesign.caption).textSelection(.enabled)
                    LabeledContent("Dokumentspeicher", value: model.localStore.storageKind == "sqlite" ? "Lokale Datenbank" : "Lokale Dokumentdatei")
                    Button("Erneut prüfen") { model.software = nil; Task { await model.refreshManagement(checkBindings: true) } }
                        .disabled(model.busy)
                    if model.software?.canRollback == true {
                        Button("Vorversion wiederherstellen") { confirmRollback = true }.disabled(model.busy)
                    }
                    Text("Bereits laufende Dienste verwenden ihre bisherige Version bis zum nächsten Start durch den Chatbot. Freigaben und pausierte Zugriffe bleiben erhalten.")
                        .font(SetupDesign.caption).foregroundStyle(SetupDesign.secondary)
                }.padding(.top, 12)
            }.font(SetupDesign.caption)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .setupPanel()
    }

    private var softwareSummary: String {
        switch model.software?.state {
        case .current: "Die installierten Programme entsprechen dieser App."
        case .notInstalled: "Einmal einrichten, anschließend deine Dokumente verwenden."
        case .updateAvailable: "Eine Aktualisierung aus dieser App ist verfügbar. Deine Dokumente und Freigaben bleiben erhalten."
        case nil: "Der installierte Softwarestand wird geprüft."
        }
    }
}

struct SetupDiagnosisView: View {
    @ObservedObject var model: SetupModel
    let profileID: UUID
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Verbindung prüfen").font(.title2.weight(.semibold))
            ScrollView {
            VStack(alignment: .leading, spacing: 16) {
            if let profile = model.connections.first(where: { $0.connectionID == profileID }) {
                Text(profile.connectionName).font(.headline)
                Label(model.state(for: profile).serverLabel, systemImage: "network")
                Label(model.state(for: profile).accessLabel, systemImage: "lock.shield")
                Text(model.state(for: profile).explanation).font(.callout)
                ForEach(Array(model.state(for: profile).matchingServers.enumerated()), id: \.offset) { _, instance in
                    Text("Laufender Server: " + (instance.version ?? "Unbekannt") + " · " + (instance.buildID ?? "Build unbekannt")).font(.caption)
                }
                Text("Externe Chatverbindung: Durch diesen Test nicht bestätigt. Bei erfolgreichem lokalen Test die Verbindung und Werkzeugfreigabe im Chatbot prüfen.").foregroundStyle(.secondary)
                Label(model.bindingLabel(profile), systemImage: "link")
                Divider()
                if model.probing.contains(profileID) { ProgressView("Lokaler MCP-Protokolltest läuft …") }
                if let result = model.probeResults[profileID] {
                    Label(result.summary, systemImage: result.compatible ? "checkmark.circle" : "exclamationmark.triangle")
                        .foregroundStyle(result.compatible ? SetupDesign.accent : SetupDesign.warning)
                    LabeledContent("Server", value: result.serverVersion)
                    LabeledContent("Geprüfter Build", value: result.serverBuildID ?? "Unbekannt / älterer Server")
                    Text("Werkzeuge (\(result.discoveredTools.count)): " + result.discoveredTools.joined(separator: ", ")).font(.caption).textSelection(.enabled)
                    Text(result.nextStep).font(.callout)
                    Text("\(SetupText.documents(result.grantedDocuments)) im Test zugänglich · \(result.completedAt.formatted(date: .omitted, time: .standard))").font(.callout)
                }
                if let error = model.probeErrors[profileID] { SetupNotice(text: error, warning: true) }
                Text("Der Test startet einen eigenen lokalen Prüfprozess und liest keine Dokumentinhalte. Er bestätigt keine Verbindung oder Cloud-Anfrage deines Chatbots.").foregroundStyle(.secondary)
                VStack(alignment: .leading, spacing: 10) {
                    Button("Erneut testen") { model.checkConnection(profile, present: false) }.disabled(model.probing.contains(profileID))
                    if model.client(for: profile) != nil && model.bindings[profileID] != .registered {
                        Button("Im Chatbot eintragen") { model.reconnect(profile) }.disabled(!profile.enabled)
                    }
                    Button("Konfiguration kopieren") { model.copyConfiguration(for: profile) }
                }
                Text("Wenn ein älterer Server läuft: Starte die Vauldy-Verbindung in der MCP-Verwaltung deines Chatbots neu.").font(.callout).foregroundStyle(.secondary)
            } else { Text("Diese Verbindung ist nicht mehr vorhanden.") }
            }
            }
            HStack { Spacer(); Button("Schließen") { dismiss() }.keyboardShortcut(.defaultAction) }
        }.padding(28)
            .frame(minWidth: 520, idealWidth: 680, minHeight: 480, idealHeight: 640)
            .background(SetupDesign.paper)
    }
}
