import SwiftUI

struct EvidenceStatusView: View {
    let bundle: BoxEvidenceBundle?
    let error: String?
    let unitId: String

    var body: some View {
        List {
            Section(String(localized: "Unit")) {
                Text(unitId)
                    .font(.caption.monospaced())
            }
            if let error {
                Section {
                    Text(error)
                        .foregroundStyle(.red)
                        .font(.footnote)
                }
            }
            if let bundle {
                Section(String(localized: "Box.com bundle")) {
                    LabeledContent(String(localized: "Status"), value: bundle.status.rawValue)
                    LabeledContent(String(localized: "Documents"), value: "\(bundle.documentCount)")
                    LabeledContent(String(localized: "Updated"), value: bundle.lastUpdated.formatted())
                    if let url = bundle.boxFolderURL {
                        Link(String(localized: "Open folder"), destination: url)
                    }
                }
            } else if error == nil {
                Section {
                    ProgressView(String(localized: "Loading evidence status…"))
                }
            }
        }
        .navigationTitle(String(localized: "Evidence"))
    }
}
