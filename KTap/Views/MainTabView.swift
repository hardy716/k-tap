import SwiftUI

struct MainTabView: View {
    @EnvironmentObject private var viewModel: PhraseViewModel

    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "square.grid.2x2.fill")
                }

            FavoritesView()
                .tabItem {
                    Label("Favorites", systemImage: "heart.fill")
                }

            MyPhrasesView()
                .tabItem {
                    Label("Custom", systemImage: "person.crop.circle.fill")
                }
        }
        .tint(.accentColor)
    }
}

#Preview {
    MainTabView()
        .environmentObject(PhraseViewModel.preview)
}
