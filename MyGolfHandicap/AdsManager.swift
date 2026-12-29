import Foundation
import AppTrackingTransparency
import GoogleMobileAds

/// Requests App Tracking Transparency authorization, then initializes the Google Mobile Ads SDK.
/// The banner is only loaded after this flow finishes (so personalized ads are never requested
/// before the user has answered the ATT prompt).
final class AdsManager: ObservableObject {
    /// AdMob (hosungna.cpa@gmail.com / pub-2947983745736162) — iOS app "My Golf Handicap".
    static let admobAppID = "ca-app-pub-2947983745736162~1270062946"
    /// AdMob iOS Banner ad unit "My Golf Handicap iOS Banner".
    static let bannerUnitID = "ca-app-pub-2947983745736162/3678256946"

    @Published var isReady = false
    private var didStart = false

    func start() {
        guard !didStart else { return }
        didStart = true
        ATTrackingManager.requestTrackingAuthorization { [weak self] _ in
            DispatchQueue.main.async {
                MobileAds.shared.start()
                self?.isReady = true
            }
        }
    }
}
