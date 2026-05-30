import SwiftUI

@main
struct NexaCityApp: App {
    @StateObject private var authVM = AuthViewModel()
    @StateObject private var themeManager = ThemeManager()
    
    var body: some Scene {
        WindowGroup {
            if authVM.isLoggedIn {
                MainTabView()
                    .environmentObject(authVM)
                    .environmentObject(themeManager)
                    .preferredColorScheme(themeManager.colorScheme)
            } else {
                LoginView()
                    .environmentObject(authVM)
                    .environmentObject(themeManager)
            }
        }
    }
}
