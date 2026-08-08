import SwiftUI
import KTapDomain

struct GridCardView: View {
    let item: PhraseItem
    let isImageMode: Bool
    let isFavorite: Bool

    var body: some View {
        ZStack(alignment: .topTrailing) {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color(.secondarySystemBackground))
                .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 2)

            VStack(spacing: 12) {
                if isImageMode {
                    PhraseIconView(
                        imageName: item.imageName,
                        imagePath: item.imagePath,
                        size: 64
                    )
                    .padding(.top, 8)

                    Text(item.englishText)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.primary)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.85)
                        .padding(.horizontal, 8)
                } else {
                    Text(item.englishText)
                        .font(.headline)
                        .foregroundStyle(.primary)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)

                    Text(item.koreanText)
                        .font(.title3.weight(.bold))
                        .foregroundStyle(.tint)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                        .padding(.horizontal, 8)
                }

                Text(LocalizedStringKey(item.category))
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color(.tertiarySystemBackground), in: Capsule())
            }
            .padding(.vertical, 16)
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            if isFavorite {
                Image(systemName: "heart.fill")
                    .foregroundStyle(.pink)
                    .font(.caption)
                    .padding(10)
            }
        }
        .frame(height: 170)
        .contentShape(Rectangle())
    }
}

#Preview {
    GridCardView(
        item: PhraseItem(
            id: "greet_hello",
            category: "Greetings",
            englishText: "Hello",
            koreanText: "안녕하세요",
            pronunciation: "an-nyeong-ha-se-yo",
            imageName: "hand.wave.fill",
            examples: []
        ),
        isImageMode: true,
        isFavorite: true
    )
    .padding()
}
