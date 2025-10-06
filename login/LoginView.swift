import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct LoginView: View {
    @Binding var isAuthenticated: Bool
    @Binding var isAdmin: Bool

    @State private var showingAlert = false
    @State private var alertMessage = ""
    @State private var username = ""
    @State private var password = ""
    @State private var isRegistering = false
    @State private var animateFields = false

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

            if isRegistering {
                RegisterView(isRegistering: $isRegistering)
                    .transition(.move(edge: .trailing))
                    .animation(.easeInOut(duration: 0.5), value: isRegistering)
            } else {
                VStack {
                    Spacer()

                    VStack(spacing: 30) {
                        Text("LOGIN")
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .shadow(color: .white.opacity(0.5), radius: 10, x: 0, y: 5)

                        VStack(spacing: 20) {
                            TextField("Email", text: $username)
                                .modifier(ThickAuthFieldStyle())

                            SecureField("Пароль", text: $password)
                                .modifier(ThickAuthFieldStyle())

                            Button(action: handleLogin) {
                                Text("Войти")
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
                        .offset(y: animateFields ? 0 : 100)
                        .opacity(animateFields ? 1 : 0)
                        .animation(.easeOut(duration: 0.8), value: animateFields)

                        Button(action: { withAnimation { isRegistering = true } }) {
                            Text("Нет аккаунта? Зарегистрируйтесь")
                                .font(.subheadline)
                                .foregroundColor(.white)
                                .underline()
                        }
                    }

                    Spacer()
                }
                .alert(isPresented: $showingAlert) {
                    Alert(title: Text("Ошибка"), message: Text(alertMessage), dismissButton: .default(Text("Ок")))
                }
                .onAppear {
                    animateFields = true
                }
            }
        }
    }

    func handleLogin() {
        Auth.auth().signIn(withEmail: username, password: password) { result, error in
            if let error = error {
                print("Ошибка входа: \(error.localizedDescription)")
                alertMessage = "Неверный логин или пароль"
                showingAlert = true
                return
            }

            guard let uid = result?.user.uid else {
                alertMessage = "Не удалось получить uid пользователя"
                showingAlert = true
                return
            }

            Firestore.firestore().collection("users").document(uid).getDocument { document, error in
                if let document = document, document.exists {
                    let role = document.data()?["role"] as? String ?? "user"
                    isAdmin = (role == "admin")
                    isAuthenticated = true
                } else {
                    alertMessage = "Пользователь не найден в базе"
                    showingAlert = true
                }
            }
        }
    }
}


#Preview {
    LoginView(isAuthenticated: .constant(false), isAdmin: .constant(false))
        .preferredColorScheme(.dark)
}
