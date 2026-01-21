import SwiftUI
import FamilyControls

@main
struct FocusApp: App {
    @StateObject private var screenTimeManager = ScreenTimeManager()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(screenTimeManager)
                .onAppear {
                    screenTimeManager.requestAuthorization()
                }
        }
    }
}

