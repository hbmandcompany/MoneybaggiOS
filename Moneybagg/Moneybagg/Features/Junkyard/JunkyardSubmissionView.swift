import SwiftUI
import PhotosUI

struct JunkyardSubmissionView: View {
    @Bindable var container: ServiceContainer
    @State private var title = ""
    @State private var details = ""
    @State private var picks: [PhotosPickerItem] = []
    @State private var loadedImages: [Data] = []
    @State private var appraisal: Appraisal?
    @State private var error: String?
    @State private var busy = false

    var body: some View {
        Form {
            Section(String(localized: "Item")) {
                TextField(String(localized: "Title"), text: $title)
                TextField(String(localized: "Description / condition"), text: $details, axis: .vertical)
                    .lineLimit(3 ... 6)
            }
            Section(String(localized: "Photos")) {
                PhotosPicker(selection: $picks, maxSelectionCount: 8, matching: .images) {
                    Label(String(localized: "Add angles"), systemImage: "camera")
                }
                Text(String(localized: "Images are compressed; metadata stripping should run server-side on upload in production."))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Section {
                Button(String(localized: "Request advisory appraisal")) {
                    Task { await submit() }
                }
                .disabled(busy || title.isEmpty || loadedImages.isEmpty)
            }
            if let appraisal {
                Section(String(localized: "Advisory valuation (not a bid)")) {
                    if let low = appraisal.advisoryLowUSD, let high = appraisal.advisoryHighUSD {
                        Text(String(localized: "USD range (advisory): \(NSDecimalNumber(decimal: low).stringValue) – \(NSDecimalNumber(decimal: high).stringValue)"))
                    }
                    Text(appraisal.rationaleSummary)
                        .font(.footnote)
                }
            }
            if let error {
                Text(error)
                    .foregroundStyle(.red)
                    .font(.footnote)
            }
        }
        .navigationTitle(String(localized: "Appraisal"))
        .onChange(of: picks) { _, newItems in
            Task { await loadPhotos(from: newItems) }
        }
    }

    private func loadPhotos(from items: [PhotosPickerItem]) async {
        var data: [Data] = []
        for item in items {
            if let d = try? await item.loadTransferable(type: Data.self) {
                data.append(d)
            }
        }
        loadedImages = data
    }

    private func submit() async {
        busy = true
        error = nil
        defer { busy = false }
        do {
            let submission = AppraisalSubmission(title: title, description: details, photoData: loadedImages)
            appraisal = try await container.appraisal.submitAppraisal(submission)
        } catch {
            self.error = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
        }
    }
}
