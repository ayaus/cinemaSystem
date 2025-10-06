import Foundation

class RegisterController {
    static let shared = RegisterController()

    private init() {}

    func registerUser(username: String, email: String, password: String, confirmPassword: String) -> String? {
        guard !username.isEmpty, !email.isEmpty, !password.isEmpty, !confirmPassword.isEmpty else {
            return "Заполните все поля"
        }

        guard isValidEmail(email) else {
            return "Введите корректный email"
        }

        guard password == confirmPassword else {
            return "Пароли не совпадают"
        }

        var usersData = UserDefaults.standard.dictionary(forKey: "users") as? [String: [String: String]] ?? [:]

        if usersData[username] != nil {
            return "Пользователь с таким логином уже существует"
        }

        usersData[username] = ["email": email, "password": password]
        UserDefaults.standard.set(usersData, forKey: "users")

        return nil 
    }

    private func isValidEmail(_ email: String) -> Bool {
        let emailRegex = "^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$"
        return NSPredicate(format: "SELF MATCHES %@", emailRegex).evaluate(with: email)
    }
}
