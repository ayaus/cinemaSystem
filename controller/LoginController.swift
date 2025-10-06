import Foundation

class LoginController {
    static let shared = LoginController() 

    private init() {}

    func handleLogin(username: String, password: String) -> (isAuthenticated: Bool, isAdmin: Bool) {
        if UserDefaults.standard.bool(forKey: "isFirstLaunch") == false {
            setupAdminCredentials()
        }

        let adminUsername = UserDefaults.standard.string(forKey: "adminUsername") ?? ""
        let adminPassword = UserDefaults.standard.string(forKey: "adminPassword") ?? ""

        if username == adminUsername && password == adminPassword {
            setUserSession(username: "Администратор", email: "admin@cinema.kz", isAdmin: true)
            return (true, true)
        }

        if let usersData = UserDefaults.standard.dictionary(forKey: "users") as? [String: [String: String]] {
            if let user = usersData[username], user["password"] == password {
                setUserSession(username: username, email: user["email"] ?? "Нет email", isAdmin: false)
                return (true, false)
            }
        }

        return (false, false)
    }

    private func setupAdminCredentials() {
        UserDefaults.standard.set("admin", forKey: "adminUsername")
        UserDefaults.standard.set("admin123", forKey: "adminPassword")
        UserDefaults.standard.set(true, forKey: "isFirstLaunch")
    }

    private func setUserSession(username: String, email: String, isAdmin: Bool) {
        UserDefaults.standard.set(username, forKey: "username")
        UserDefaults.standard.set(email, forKey: "email")
    }
}
