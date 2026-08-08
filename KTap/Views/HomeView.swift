import SwiftUI
import KTapDomain

struct HomeView: View {
    @EnvironmentObject private var viewModel: PhraseViewModel
    @State private var selectedCategory: String?

    private let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]

    private var filteredItems: [PhraseItem] {
        viewModel.items(in: selectedCategory)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                CategoryFilterBar(
                    categories: viewModel.categories,
                    selection: $selectedCategory
                )

                AdBannerView()

                ScrollView {
                    LazyVGrid(columns: columns, spacing: 16) {
                        ForEach(filteredItems) { item in
                            NavigationLink(value: item) {
                                GridCardView(
                                    item: item,
                                    isImageMode: viewModel.isImageMode,
                                    isFavorite: viewModel.isFavorite(item)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(16)
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("K-Tap")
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

struct CategoryFilterBar: View {
    let categories: [String]
    @Binding var selection: String?

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                CategoryChip(title: "All", isSelected: selection == nil) {
                    selection = nil
                }
                ForEach(categories, id: \.self) { category in
                    CategoryChip(title: category, isSelected: selection == category) {
                        selection = category
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
        }
        .background(Color(.systemGroupedBackground))
    }
}

private struct CategoryChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(LocalizedStringKey(title))
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(isSelected ? Color.white : Color.primary)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(
                    Capsule().fill(isSelected ? Color.accentColor : Color(.secondarySystemBackground))
                )
        }
        .buttonStyle(.plain)
        .animation(.easeInOut(duration: 0.15), value: isSelected)
    }
}

struct ModeToggleButton: View {
    @EnvironmentObject private var viewModel: PhraseViewModel

    var body: some View {
        Button {
            viewModel.toggleMode()
        } label: {
            Image(systemName: viewModel.isImageMode ? "textformat" : "photo")
                .font(.system(size: 15, weight: .bold))
                .accessibilityLabel(viewModel.isImageMode ? "Switch to Text Mode" : "Switch to Image Mode")
        }
        .buttonStyle(.borderedProminent)
        .buttonBorderShape(.circle)
        .tint(.accentColor)
    }
}

#Preview {
    HomeView()
        .environmentObject(PhraseViewModel.preview)
}
