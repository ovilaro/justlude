import MosaicCore
import SwiftUI

/// Settings (IOS8a): appearance, About and Data. The sync section arrives with
/// IOS10; the danger zone with IOS8b (docs/ios-plan.md §9.7).
struct SettingsView: View {
    @Environment(SettingsStore.self) private var settings
    @State private var model: SettingsDataViewModel
    @State private var document: CollectionExportDocument?
    @State private var showingExporter = false
    @State private var showingImporter = false
    @State private var showingImportConfirmation = false
    @State private var exportCounts: (count: Int, deleted: Int)?
    @State private var notice: SettingsNotice?

    @MainActor
    init(transfer: any CollectionTransferring) {
        _model = State(initialValue: SettingsDataViewModel(transfer: transfer))
    }

    var body: some View {
        @Bindable var settings = settings

        NavigationStack {
            Form {
                Section(Strings.appearance) {
                    Picker(Strings.theme, selection: $settings.theme) {
                        ForEach(ThemePreference.allCases, id: \.self) { preference in
                            Text(Strings.themeName(preference)).tag(preference)
                        }
                    }
                    .pickerStyle(.segmented)
                    .accessibilityIdentifier("settings.theme")
                }

                Section(Strings.about) {
                    NavigationLink {
                        AboutView()
                    } label: {
                        LabeledContent(Strings.aboutApp, value: AppInfo.version)
                    }
                    .accessibilityIdentifier("settings.about")
                }

                Section {
                    Button {
                        Task { await beginExport() }
                    } label: {
                        Label(Strings.exportCollection, systemImage: "square.and.arrow.up")
                    }
                    .accessibilityIdentifier("settings.export")

                    Button {
                        showingImporter = true
                    } label: {
                        Label(Strings.importCollection, systemImage: "square.and.arrow.down")
                    }
                    .accessibilityIdentifier("settings.import")
                } header: {
                    Text(Strings.data)
                } footer: {
                    Text(Strings.dataFooter)
                }
            }
            .disabled(model.isBusy)
            .navigationTitle(Strings.settings)
        }
        .fileExporter(
            isPresented: $showingExporter,
            document: document,
            contentType: .json,
            defaultFilename: "Recreatium Collection"
        ) { result in
            exportCompleted(result)
        }
        .fileImporter(
            isPresented: $showingImporter,
            allowedContentTypes: [.json]
        ) { result in
            importSelected(result)
        }
        .confirmationDialog(
            Strings.importTitle,
            isPresented: $showingImportConfirmation,
            titleVisibility: .visible,
            presenting: model.pendingSummary
        ) { _ in
            Button(Strings.replace, role: .destructive) {
                Task { await confirmImport() }
            }
            Button(Strings.cancel, role: .cancel) {
                model.cancelImport()
            }
        } message: { summary in
            if let file = model.pendingImport {
                Text(
                    Strings.importMessage(
                        summary,
                        itemCount: file.items.count,
                        deletedCount: file.deletedCount
                    )
                )
            }
        }
        .alert(
            notice?.title ?? "",
            isPresented: Binding(
                get: { notice != nil },
                set: { if !$0 { notice = nil } }
            )
        ) {
            Button(Strings.ok, role: .cancel) { notice = nil }
        } message: {
            Text(notice?.message ?? "")
        }
    }

    // MARK: Export

    private func beginExport() async {
        switch await model.prepareExport() {
        case .success(let prepared):
            exportCounts = (prepared.itemCount, prepared.deletedCount)
            document = CollectionExportDocument(data: prepared.data)
            showingExporter = true
        case .failure(let failure):
            notice = notice(for: failure)
        }
    }

    private func exportCompleted(_ result: Result<URL, any Error>) {
        defer {
            exportCounts = nil
            document = nil
        }

        switch result {
        case .success:
            guard let exportCounts else { return }
            notice = SettingsNotice(
                title: Strings.exportCompleteTitle,
                message: Strings.exportCompleteMessage(
                    exportCounts.count,
                    exportCounts.deleted
                )
            )
        case .failure(let error):
            guard !isFilePickerCancellation(error) else { return }
            notice = SettingsNotice(
                title: Strings.exportFailedTitle,
                message: Strings.exportFailedMessage
            )
        }
    }

    // MARK: Import

    private func importSelected(_ result: Result<URL, any Error>) {
        switch result {
        case .success(let url):
            Task { await beginImport(url: url) }
        case .failure(let error):
            // The picker/sandbox error happens before the file is read: it is
            // never reported as an invalid collection file (December review F-3).
            notice = importPickerFailureNotice(for: error)
        }
    }

    private func beginImport(url: URL) async {
        let accessing = url.startAccessingSecurityScopedResource()
        defer {
            if accessing { url.stopAccessingSecurityScopedResource() }
        }

        let data: Data
        do {
            data = try await readSelectedFile(at: url)
        } catch {
            notice = SettingsNotice(
                title: Strings.importFailedTitle,
                message: Strings.importReadFailedMessage
            )
            return
        }

        switch await model.prepareImport(data: data) {
        case .success:
            showingImportConfirmation = true
        case .failure(let failure):
            notice = notice(for: failure)
        }
    }

    private func confirmImport() async {
        switch await model.confirmImport() {
        case .success(let summary):
            notice = SettingsNotice(
                title: Strings.importCompleteTitle,
                message: Strings.importCompleteMessage(summary)
            )
        case .failure(let failure):
            notice = notice(for: failure)
        }
    }

    // MARK: Copy

    private func notice(for failure: SettingsDataViewModel.Failure) -> SettingsNotice {
        switch failure {
        case .export:
            SettingsNotice(title: Strings.exportFailedTitle, message: Strings.exportFailedMessage)
        case .emptyExport:
            SettingsNotice(title: Strings.exportEmptyTitle, message: Strings.exportEmptyMessage)
        case .invalidFile:
            SettingsNotice(title: Strings.importFailedTitle, message: Strings.importInvalidFileMessage)
        case .emptyFile:
            SettingsNotice(title: Strings.importEmptyTitle, message: Strings.importEmptyMessage)
        case .futureVersion:
            SettingsNotice(
                title: Strings.importFailedTitle,
                message: Strings.importFutureVersionMessage
            )
        case .store:
            SettingsNotice(title: Strings.importFailedTitle, message: Strings.importStoreFailedMessage)
        }
    }
}

/// The alert a Settings operation shows.
struct SettingsNotice: Equatable {
    var title: String
    var message: String
}

/// Maps a `.fileImporter` failure to its notice: a cancellation shows nothing,
/// anything else is a picker or sandbox failure before the file was read, so it
/// gets the "couldn't open" copy instead of the invalid-file notice.
func importPickerFailureNotice(for error: any Error) -> SettingsNotice? {
    guard !isFilePickerCancellation(error) else { return nil }
    return SettingsNotice(
        title: Strings.importFailedTitle,
        message: Strings.importOpenFailedMessage
    )
}

/// File pickers and document sheets report a user cancel as `CocoaError.userCancelled`.
func isFilePickerCancellation(_ error: any Error) -> Bool {
    (error as? CocoaError)?.code == .userCancelled
}

/// Reads a user-selected file off the main actor: a large backup must not block
/// the UI while the document sheet dismisses.
private func readSelectedFile(at url: URL) async throws -> Data {
    try await Task.detached(priority: .userInitiated) {
        try Data(contentsOf: url)
    }.value
}
