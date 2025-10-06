import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct RegisterView: View {
    @Binding var isRegistering: Bool
    @State private var username: String = ""
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var confirmPassword: String = ""
    @State private var showingAlert: Bool = false
    @State private var alertMessage: String = ""

    var body: some View {
        ZStack {
            AngularGradient(
                gradient: Gradient(colors: [
                    .black,
                    Color(red: 0.6, green: 0.5, blue: 0.8),
                    Color(red: 0.3, green: 0.05, blue: 0.3),
                    .black
                ]),
                center: .center
            )
                .ignoresSafeArea()

            GeometryReader { geometry in
                VStack(spacing: 30) {
                    Text("Register")
                        .font(.system(size: 34, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .shadow(color: .white.opacity(0.5), radius: 10, x: 0, y: 5)

                    VStack(spacing: 20) {
                        TextField("Логин", text: $username)
                            .thickAuthField()

                        TextField("Email", text: $email)
                            .keyboardType(.emailAddress)
                            .autocapitalization(.none)
                            .disableAutocorrection(true)
                            .thickAuthField()

                        SecureField("Пароль", text: $password)
                            .thickAuthField()

                        SecureField("Подтвердите пароль", text: $confirmPassword)
                            .thickAuthField()

                        Button(action: handleRegistration) {
                            Text("Зарегистрироваться")
                                .fontWeight(.bold)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(
                                    LinearGradient(
                                        gradient: Gradient(colors: [Color.black, Color.purple]),
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .foregroundColor(.white)
                                .cornerRadius(12)
                                
                        }
                    }
                    .padding()
                    .cornerRadius(20)
                    .shadow(color: .black.opacity(0.3), radius: 12, x: 0, y: 5)
                    .padding(.horizontal, 30)

                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.5)) {
                            isRegistering = false
                        }
                    }) {
                        Text("Уже есть аккаунт? Войти")
                            .font(.subheadline)
                            .foregroundColor(.white)
                            .underline()
                    }
                }
                .frame(width: geometry.size.width)
                .frame(minHeight: geometry.size.height)
                .contentShape(Rectangle())
                .padding()
            }
        }
        .alert(isPresented: $showingAlert) {
            Alert(
                title: Text("Ошибка"),
                message: Text(alertMessage),
                dismissButton: .default(Text("Ок"))
            )
        }
    }

    func handleRegistration() {
        guard !username.isEmpty, !email.isEmpty, !password.isEmpty else {
            alertMessage = "Пожалуйста, заполните все поля."
            showingAlert = true
            return
        }

        guard password == confirmPassword else {
            alertMessage = "Пароли не совпадают."
            showingAlert = true
            return
        }

        Auth.auth().createUser(withEmail: email, password: password) { result, error in
            if let error = error {
                alertMessage = "Ошибка: \(error.localizedDescription)"
                showingAlert = true
                return
            }

            guard let user = result?.user else { return }

            let changeRequest = user.createProfileChangeRequest()
            changeRequest.displayName = username
            changeRequest.commitChanges(completion: nil)

            let db = Firestore.firestore()
            db.collection("users").document(user.uid).setData([
                "email": email,
                "role": "user",
                "displayName": username
            ]) { error in
                if let error = error {
                    print("Ошибка Firestore: \(error.localizedDescription)")
                } else {
                    print("Пользователь добавлен в Firestore")
                }
                isRegistering = false
            }
        }
    }
}

#Preview {
    RegisterView(isRegistering: .constant(true))
        .preferredColorScheme(.dark)
}
