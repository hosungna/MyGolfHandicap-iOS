import SwiftUI

@main
struct MyGolfHandicapApp: App {
    @StateObject private var store = GolfStore()
    @StateObject private var ads = AdsManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .environmentObject(ads)
        }
    }
}
