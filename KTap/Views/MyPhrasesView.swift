import SwiftUI
import KTapDomain

struct MyPhrasesView: View {
    @EnvironmentObject private var viewModel: PhraseViewModel
    @EnvironmentObject private var storeManager: StoreManager
    @State private var showingAdd = false
    @State private var showingPaywall = false
    @State private var showingPrivacy = false

    private let privacyURL = URL(string: "https://k-tap-privacy.web.app/privacy-policy.html")!

    private let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                HStack(spacing: 12) {
                    Text("Custom")
                        .font(.largeTitle.bold())
                    Button {
                        showingPrivacy = true
                    } label: {
                        Image(systemName: "hand.raised.fill")
                            .font(.title3)
                            .foregroundStyle(.secondary)
                    }
                    .accessibilityLabel("Privacy Policy")
                    Button {
                        handleAddTap()
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundStyle(.tint)
                    }
                    .accessibilityLabel("Add phrase")
                    Spacer()
                    if !storeManager.isUnlimited {
                        Text("\(viewModel.customPhrases.count)/\(viewModel.freeCustomLimit)")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Color(.tertiarySystemBackground), in: Capsule())
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 4)

                AdBannerView()

                if viewModel.customPhrases.isEmpty {
                    EmptyCustomView { showingAdd = true }
                } else {
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 16) {
                            ForEach(viewModel.customPhrases) { item in
                                NavigationLink(value: item) {
                                    GridCardView(
                                        item: item,
                                        isImageMode: viewModel.isImageMode,
                                        isFavorite: viewModel.isFavorite(item)
                                    )
                                }
                                .buttonStyle(.plain)
                                .contextMenu {
                                    Button(role: .destructive) {
                                        viewModel.deleteCustomPhrase(item)
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                            }
                        }
                        .padding(16)
                    }
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(for: PhraseItem.self) { item in
                DetailView(item: item)
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    LanguageSelector()
                }
                ToolbarItem(placement: .topBarTrailing) {
                    ModeToggleButton()
                }
            }
            .sheet(isPresented: $showingAdd) {
                AddPhraseView()
                    .environmentObject(viewModel)
            }
            .sheet(isPresented: $showingPaywall) {
                PaywallView()
                    .environmentObject(storeManager)
            }
            .sheet(isPresented: $showingPrivacy) {
                SafariView(url: privacyURL)
                    .ignoresSafeArea()
            }
        }
    }

    private func handleAddTap() {
        if storeManager.isUnlimited || !viewModel.hasReachedFreeCustomLimit {
            showingAdd = true
        } else {
            showingPaywall = true
        }
    }
}

private struct EmptyCustomView: View {
    let onAdd: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "square.and.pencil")
                .font(.system(size: 56))
                .foregroundStyle(.secondary)
            Text("No custom phrases yet")
                .font(.title3.weight(.semibold))
            Text("Add phrases you use often on your trip.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            Button(action: onAdd) {
                Label("Add Phrase", systemImage: "plus")
                    .font(.headline)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(Color.accentColor, in: Capsule())
                    .foregroundStyle(.white)
            }
            .padding(.top, 8)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGroupedBackground))
    }
}

#Preview {
    MyPhrasesView()
        .environmentObject(PhraseViewModel.preview)
        .environmentObject(StoreManager())
}
