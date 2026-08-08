import SwiftUI
import UIKit
import GoogleMobileAds

struct AdBannerView: View {
    /// Ad Unit ID is injected via Info.plist (`GADAdUnitIDBanner`), which
    /// is populated from `Config/App.xcconfig` (safe defaults: Google test
    /// IDs) or the local, gitignored `Config/Secrets.xcconfig` (production).
    static let adUnitID: String = {
        (Bundle.main.object(forInfoDictionaryKey: "GADAdUnitIDBanner") as? String)
            ?? "ca-app-pub-3940256099942544/2934735716" // Google test banner fallback
    }()

    @EnvironmentObject private var storeManager: StoreManager

    var body: some View {
        if !storeManager.isUnlimited {
            GeometryReader { proxy in
                BannerContainer(width: proxy.size.width)
            }
            .frame(height: 50)
        }
    }
}

private struct BannerContainer: UIViewControllerRepresentable {
    let width: CGFloat

    func makeUIViewController(context: Context) -> BannerHostingController {
        let controller = BannerHostingController()
        controller.load(width: width, adUnitID: AdBannerView.adUnitID)
        return controller
    }

    func updateUIViewController(_ uiViewController: BannerHostingController, context: Context) {
        uiViewController.load(width: width, adUnitID: AdBannerView.adUnitID)
    }
}

final class BannerHostingController: UIViewController {
    private var bannerView: GADBannerView?
    private var loadedWidth: CGFloat = 0

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear
    }

    func load(width: CGFloat, adUnitID: String) {
        guard width > 0, abs(width - loadedWidth) > 1 || bannerView == nil else { return }
        loadedWidth = width

        bannerView?.removeFromSuperview()

        let adSize = GADCurrentOrientationAnchoredAdaptiveBannerAdSizeWithWidth(width)
        let banner = GADBannerView(adSize: adSize)
        banner.adUnitID = adUnitID
        banner.rootViewController = self
        banner.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(banner)
        NSLayoutConstraint.activate([
            banner.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            banner.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
        banner.load(GADRequest())
        bannerView = banner
    }
}
