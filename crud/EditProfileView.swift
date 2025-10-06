import SwiftUI
import FirebaseAuth

struct EditProfileView: View {
    @Binding var username: String
    @Binding var email: String

    @State private var showError = false
    @State private var errorMessage = ""

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Личные данные")) {
                    TextField("Имя", text: $username)
                    TextField("Email", text: $email)
                        .keyboardType(.emailAddress)
                }
            }
            .navigationTitle("Редактировать профиль")
            .navigationBarItems(
                leading: Button("Отмена") {
                    dismiss()
                },
                trailing: Button("Сохранить") {
                    updateProfile()
                }
            )
            .alert(isPresented: $showError) {
                Alert(title: Text("Ошибка"), message: Text(errorMessage), dismissButton: .default(Text("Ок")))
            }
        }
    }

    func updateProfile() {
        guard let user = Auth.auth().currentUser else {
            errorMessage = "Пользователь не найден"
            showError = true
            return
        }

        // 🟢 Сначала обновляем displayName
        let changeRequest = user.createProfileChangeRequest()
        changeRequest.displayName = username
        changeRequest.commitChanges { error in
            if let error = error {
                errorMessage = "Ошибка имени: \(error.localizedDescription)"
                showError = true
                return
            }

            // 🟢 Затем обновляем email
            user.updateEmail(to: email) { error in
                if let error = error {
                    errorMessage = "Ошибка email: \(error.localizedDescription)"
                    showError = true
                } else {
                    print("✅ Профиль успешно обновлён")
                    dismiss()
                }
            }
        }
    }
}
