import SwiftUI

struct ComplianceBanner: View {
    let user: User

    var body: some View {
        if !user.complianceFlags.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                Label(String(localized: "Compliance hold"), systemImage: "exclamationmark.triangle.fill")
                    .font(.headline)
                Text(String(localized: "Some actions may be restricted pending review. This is a non-custodial network; contact support through official channels only."))
                    .font(.footnote)
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.orange.opacity(0.15))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }
}
