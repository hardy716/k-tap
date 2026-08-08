import SwiftUI
import KTapDomain

struct PhraseIconView: View {
    let imageName: String
    let imagePath: String?
    let size: CGFloat
    var cornerFraction: CGFloat = 0.22

    var body: some View {
        if let path = imagePath, let uiImage = ImageStore.load(path) {
            Image(uiImage: uiImage)
                .resizable()
                .scaledToFill()
                .frame(width: size, height: size)
                .clipShape(RoundedRectangle(cornerRadius: size * cornerFraction, style: .continuous))
        } else {
            Image(systemName: imageName)
                .resizable()
                .scaledToFit()
                .frame(width: size, height: size)
                .foregroundStyle(.tint)
        }
    }
}
