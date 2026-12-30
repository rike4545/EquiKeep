import SwiftUI

enum AffiliateResources {
    static let horseSuppliesURL = URL(string: "https://amzn.to/3ZZW1Im")!
}

struct HorseSuppliesAffiliateRow: View {
    var body: some View {
        Link(destination: AffiliateResources.horseSuppliesURL) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Paid link")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Text("Horse supplies")
                    .font(.headline)
                    .foregroundStyle(.primary)
                Text("Tack, grooming, barn, and training gear picks.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text("As an Amazon Associate I earn from qualifying purchases.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Paid link. Horse supplies. As an Amazon Associate I earn from qualifying purchases.")
    }
}
