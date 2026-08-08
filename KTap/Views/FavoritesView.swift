import SwiftUI
import KTapDomain

struct FavoritesView: View {
    @EnvironmentObject private var viewModel: PhraseViewModel

    private let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                AdBannerView()

                if viewModel.favoriteItems.isEmpty {
                    EmptyFavoritesView()
                } else {
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 16) {
                            ForEach(viewModel.favoriteItems) { item in
                                NavigationLink(value: item) {
                                    GridCardView(
                                        item: item,
                                        isImageMode: viewModel.isImageMode,
                                        isFavorite: true
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(16)
                    }
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Favorites")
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
        }
    }
}

private struct EmptyFavoritesView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "heart.slash")
                .font(.system(size: 56))
                .foregroundStyle(.secondary)
            Text("No favorites yet")
                .font(.title3.weight(.semibold))
            Text("Tap the heart on any phrase to save it here.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGroupedBackground))
    }
}

#Preview {
    FavoritesView()
        .environmentObject(PhraseViewModel.preview)
        .environmentObject(StoreManager())
}
