import SwiftUI

/// Placeholder for document upload + third-party age verification partner.
struct AgeVerificationPlaceholderView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(String(localized: "Adult marketplace access"))
                .font(.title2.bold())
            Text(String(localized: "Age verification is required for the adult vertical. Production builds will integrate your compliance vendor and route documents through the authenticated backend — not stored on-device beyond transient upload."))
                .font(.body)
                .foregroundStyle(.secondary)
            Label(String(localized: "No adult content is shown until verification passes."), systemImage: "checkmark.shield.fill")
                .font(.footnote)
            Spacer()
        }
        .padding()
        .navigationTitle(String(localized: "Age gate"))
    }
}
