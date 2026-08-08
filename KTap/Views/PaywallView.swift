import SwiftUI

struct PaywallView: View {
    @EnvironmentObject private var storeManager: StoreManager
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Spacer()

                VStack(spacing: 12) {
                    Image(systemName: "infinity.circle.fill")
                        .font(.system(size: 72))
                        .foregroundStyle(.tint)

                    Text("Go Unlimited")
                        .font(.largeTitle.bold())

                    Text("Unlock the full K-Tap experience.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                VStack(alignment: .leading, spacing: 16) {
                    FeatureRow(
                        icon: "square.and.pencil",
                        title: "Unlimited custom phrases",
                        subtitle: "Add as many phrases as you need on your trip."
                    )
                    FeatureRow(
                        icon: "eye.slash.fill",
                        title: "No ads",
                        subtitle: "A clean, distraction-free experience."
                    )
                    FeatureRow(
                        icon: "checkmark.seal.fill",
                        title: "One-time purchase",
                        subtitle: "Yours forever. No subscription."
                    )
                }
                .padding(.horizontal, 24)

                Spacer()

                VStack(spacing: 10) {
                    Button {
                        Task { await storeManager.purchase() }
                    } label: {
                        HStack(spacing: 10) {
                            if storeManager.isPurchasing || storeManager.product == nil {
                                ProgressView()
                                    .tint(.white)
                            }
                            Text(buttonTitle)
                                .font(.headline)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.accentColor)
                    .disabled(storeManager.isPurchasing || storeManager.product == nil)

                    Button {
                        Task { await storeManager.restore() }
                    } label: {
                        Text("Restore Purchase")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    .disabled(storeManager.isPurchasing)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Maybe Later") { dismiss() }
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .onChange(of: storeManager.isUnlimited) { _, unlocked in
                if unlocked { dismiss() }
            }
            .alert(
                "Something went wrong",
                isPresented: Binding(
                    get: { storeManager.lastError != nil },
                    set: { if !$0 { storeManager.lastError = nil } }
                ),
                presenting: storeManager.lastError
            ) { _ in
                Button("OK") { storeManager.lastError = nil }
            } message: { error in
                Text(error)
            }
        }
    }

    private var buttonTitle: String {
        if storeManager.product == nil {
            return "Loading…"
        }
        if let price = storeManager.priceText {
            return "Unlock for \(price)"
        }
        return "Unlock"
    }
}

private struct FeatureRow: View {
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(.tint)
                .frame(width: 32)
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

#Preview {
    PaywallView()
        .environmentObject(StoreManager())
}
