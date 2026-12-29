import SwiftUI
import UIKit
import GoogleMobileAds

/// SwiftUI wrapper around the Google Mobile Ads `BannerView` (GADBannerView).
struct BannerAdView: UIViewRepresentable {
    let adSize: AdSize
    let adUnitID: String

    func makeUIView(context: Context) -> BannerView {
        let banner = BannerView(adSize: adSize)
        banner.adUnitID = adUnitID
        banner.delegate = context.coordinator
        banner.rootViewController = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first(where: { $0.isKeyWindow })?.rootViewController
        banner.load(Request())
        return banner
    }

    func updateUIView(_ uiView: BannerView, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    final class Coordinator: NSObject, BannerViewDelegate {
        func bannerViewDidReceiveAd(_ bannerView: BannerView) {
            // Banner loaded.
        }

        func bannerView(_ bannerView: BannerView, didFailToReceiveAdWithError error: Error) {
            // No fill or offline: keep the rest of the screen usable.
        }
    }
}

/// Bottom anchored adaptive banner used as the app's banner slot.
struct BannerAdContainer: View {
    let adUnitID: String

    var body: some View {
        let adSize = largeAnchoredAdaptiveBanner(width: UIScreen.main.bounds.width)
        BannerAdView(adSize: adSize, adUnitID: adUnitID)
            .frame(width: adSize.size.width, height: adSize.size.height)
            .frame(maxWidth: .infinity)
            .background(Color(.systemBackground))
    }
}
