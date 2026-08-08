import SwiftUI
import KTapDomain

struct DetailView: View {
    let item: PhraseItem
    @EnvironmentObject private var viewModel: PhraseViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showBigView: Bool = false
    @State private var showDeleteConfirmation: Bool = false

    var body: some View {
        VStack(spacing: 0) {
            AdBannerView()

            ScrollView {
                VStack(spacing: 24) {
                    heroSection

                    phraseSection

                    actionButtons

                    if !item.examples.isEmpty {
                        examplesSection
                    }
                }
                .padding(20)
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(LocalizedStringKey(item.category))
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color(.systemGroupedBackground), for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    viewModel.toggleFavorite(item)
                } label: {
                    Image(systemName: viewModel.isFavorite(item) ? "heart.fill" : "heart")
                        .foregroundStyle(viewModel.isFavorite(item) ? .pink : .primary)
                        .font(.title3)
                }
                .accessibilityLabel(viewModel.isFavorite(item) ? "Remove from favorites" : "Add to favorites")
            }
            if item.isCustom {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button(role: .destructive) {
                            showDeleteConfirmation = true
                        } label: {
                            Label("Delete Phrase", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .font(.title3)
                    }
                    .accessibilityLabel("More actions")
                }
            }
        }
        .fullScreenCover(isPresented: $showBigView) {
            ShowBigView(item: item)
        }
        .alert("Delete this phrase?", isPresented: $showDeleteConfirmation) {
            Button("Delete", role: .destructive) {
                viewModel.deleteCustomPhrase(item)
                dismiss()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This can't be undone.")
        }
    }

    private var heroSection: some View {
        VStack(spacing: 12) {
            if item.imagePath != nil {
                PhraseIconView(
                    imageName: item.imageName,
                    imagePath: item.imagePath,
                    size: 160,
                    cornerFraction: 0.15
                )
            } else {
                Image(systemName: item.imageName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 96, height: 96)
                    .foregroundStyle(.tint)
                    .padding(24)
                    .background(Color(.secondarySystemBackground), in: Circle())
            }
        }
        .padding(.top, 8)
    }

    private var phraseSection: some View {
        VStack(spacing: 10) {
            Text(item.englishText)
                .font(.title2.weight(.semibold))
                .multilineTextAlignment(.center)

            Text(item.koreanText)
                .font(.system(size: 32, weight: .bold))
                .foregroundStyle(.tint)
                .multilineTextAlignment(.center)

            Text(item.pronunciation)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .italic()
                .multilineTextAlignment(.center)
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 20))
    }

    private var actionButtons: some View {
        HStack(spacing: 12) {
            Button {
                viewModel.speakKorean(item.koreanText)
            } label: {
                Label("Listen", systemImage: "speaker.wave.2.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .buttonStyle(.borderedProminent)
            .tint(.accentColor)

            Button {
                showBigView = true
            } label: {
                Label("Show Big", systemImage: "arrow.up.left.and.arrow.down.right")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .buttonStyle(.bordered)
        }
    }

    private var examplesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Example Sentences")
                .font(.headline)
                .padding(.horizontal, 4)

            VStack(spacing: 10) {
                ForEach(item.examples) { example in
                    ExampleRow(example: example) {
                        viewModel.speakKorean(example.koreanText)
                    }
                }
            }
        }
    }
}

private struct ExampleRow: View {
    let example: ExampleSentence
    let onSpeak: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(example.englishText)
                    .font(.subheadline.weight(.semibold))
                Text(example.koreanText)
                    .font(.body)
                    .foregroundStyle(.tint)
            }
            Spacer()
            Button(action: onSpeak) {
                Image(systemName: "speaker.wave.2.fill")
                    .font(.body)
                    .padding(10)
                    .background(Color(.tertiarySystemBackground), in: Circle())
            }
            .buttonStyle(.plain)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 14))
    }
}

struct ShowBigView: View {
    let item: PhraseItem
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            AdBannerView()

            ZStack {
                Color(.systemBackground)

                VStack(spacing: 28) {
                    Spacer()

                    Text(item.koreanText)
                        .font(.system(size: 64, weight: .bold))
                        .foregroundStyle(.primary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)

                    Text(item.englishText)
                        .font(.title2)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)

                    Spacer()

                    Button {
                        dismiss()
                    } label: {
                        Label("Close", systemImage: "xmark.circle.fill")
                            .font(.headline)
                            .padding(.horizontal, 24)
                            .padding(.vertical, 12)
                            .background(Color(.secondarySystemBackground), in: Capsule())
                    }
                    .buttonStyle(.plain)
                    .padding(.bottom, 20)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            AdBannerView()
        }
    }
}

#Preview {
    NavigationStack {
        DetailView(item: PhraseItem(
            id: "greet_hello",
            category: "Greetings",
            englishText: "Hello",
            koreanText: "안녕하세요",
            pronunciation: "an-nyeong-ha-se-yo",
            imageName: "hand.wave.fill",
            examples: []
        ))
            .environmentObject(PhraseViewModel.preview)
    }
}
