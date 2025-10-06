import SwiftUICore
struct RootView: View {
    @State private var isAuthenticated = false
    @State private var isAdmin = false
    
    var body: some View {
        if isAuthenticated {
            MainView(isAuthenticated: $isAuthenticated, isAdmin: $isAdmin)
        } else {
            LoginView(isAuthenticated: $isAuthenticated, isAdmin: $isAdmin) 
        }
    }
}
