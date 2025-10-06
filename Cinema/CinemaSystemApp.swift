import SwiftUI
import FirebaseCore

@main
struct CinemaSystemApp: App {
    @AppStorage("hasShownSplash") private var hasShownSplash = false
    @AppStorage("isAuthenticated") private var isAuthenticated = false
    @AppStorage("isAdmin") private var isAdmin = false
    
    
    
    init() {
        FirebaseApp.configure()
    }
    
    var body: some Scene {
        WindowGroup {
            if !hasShownSplash {
                SplashScreenView(isFinished: $hasShownSplash)
            } else {
                if isAuthenticated {
                    MainView(isAuthenticated: $isAuthenticated, isAdmin: $isAdmin)
                } else {
                    LoginView(isAuthenticated: $isAuthenticated, isAdmin: $isAdmin)
                }
            }
        }
    }
}
