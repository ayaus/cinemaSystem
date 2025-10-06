import SwiftUI
import FirebaseAuth
import FirebaseFirestore
import FirebaseStorage
import SDWebImageSwiftUI

struct ProfileView: View {
    @Binding var isAuthenticated: Bool

    @State private var isEditingProfile = false
    @State private var username = ""
    @State private var email = ""
    @State private var role = ""
    @State private var avatarURL = ""

    @State private var selectedImage: UIImage?
    @State private var showImagePicker = false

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
            ).ignoresSafeArea()

            VStack(spacing: 30) {
                // 👤 Аватар и имя
                VStack(spacing: 12) {
                    avatarView
                        .onTapGesture {
                            showImagePicker = true
                        }
                        .sheet(isPresented: $showImagePicker, onDismiss: uploadAvatarImage) {
                            ImagePicker(image: $selectedImage)
                        }

                    Text(username.isEmpty ? "Имя не задано" : username)
                        .font(.system(size: 26, weight: .bold, design: .rounded))
                        .foregroundColor(.white)

                    Text(role.capitalized)
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                }
                .padding()
                .background(RoundedRectangle(cornerRadius: 20).fill(Color.white.opacity(0.05)))
                .padding(.horizontal, 20)

                // 📩 Email
                HStack(spacing: 12) {
                    Image(systemName: "envelope")
                        .foregroundColor(.blue)
                        .font(.title2)
                    Text(email)
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.85))
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 15).fill(Color.white.opacity(0.08)))
                .padding(.horizontal)

                // 🔘 Кнопки
                VStack(spacing: 15) {
                    Button(action: {
                        isEditingProfile = true
                    }) {
                        Text("Редактировать профиль")
                            .fontWeight(.bold)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(.ultraThinMaterial)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.white.opacity(0.2)))
                    }

                    Button(action: logout) {
                        Text("Выйти из аккаунта")
                            .fontWeight(.bold)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(LinearGradient(
                                gradient: Gradient(colors: [Color.red, Color.black]),
                                startPoint: .leading,
                                endPoint: .trailing
                            ))
                            .foregroundColor(.white)
                            .cornerRadius(12)
                            .shadow(color: .red.opacity(0.4), radius: 5, x: 0, y: 3)
                    }
                }
                .padding(.horizontal)

                Spacer()
            }
            .padding(.top, 50)
        }
        .sheet(isPresented: $isEditingProfile) {
            EditProfileView(username: $username, email: $email)
        }
        .onAppear(perform: loadProfileFromFirebase)
    }

    private var avatarView: some View {
        Group {
            if let url = URL(string: avatarURL), !avatarURL.isEmpty {
                WebImage(url: url)
                    .resizable()
                    .indicator(.activity) // Показ индикатора загрузки
                    .transition(.fade(duration: 0.3))
                    .scaledToFill()
                    .frame(width: 120, height: 120)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(Color.white.opacity(0.4), lineWidth: 2))
                    .shadow(radius: 5)
            } else if let image = selectedImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 120, height: 120)
                    .clipShape(Circle())
                    .shadow(radius: 5)
            } else {
                Image(systemName: "person.crop.circle.badge.plus")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 120, height: 120)
                    .foregroundColor(.white.opacity(0.8))
                    .shadow(radius: 4)
            }
        }
    }

    func loadProfileFromFirebase() {
        guard let user = Auth.auth().currentUser else { return }
        self.email = user.email ?? "Нет email"
        self.username = user.displayName ?? "Без имени"

        Firestore.firestore().collection("users").document(user.uid).getDocument { doc, error in
            if let doc = doc, doc.exists {
                self.avatarURL = doc.data()?["avatarURL"] as? String ?? ""
                self.role = doc.data()?["role"] as? String ?? "user"
            }
        }
    }

    func uploadAvatarImage() {
        guard let image = selectedImage,
              let uid = Auth.auth().currentUser?.uid,
              let imageData = image.jpegData(compressionQuality: 0.8) else { return }

        let ref = Storage.storage().reference().child("avatars/\(uid).jpg")
        ref.putData(imageData, metadata: nil) { _, error in
            if let error = error {
                print("❌ Ошибка загрузки: \(error.localizedDescription)")
                return
            }

            ref.downloadURL { url, _ in
                guard let url = url else { return }
                Firestore.firestore().collection("users").document(uid).updateData([
                    "avatarURL": url.absoluteString
                ]) { err in
                    if err == nil {
                        self.avatarURL = url.absoluteString
                        print("✅ Аватар обновлён")
                    }
                }
            }
        }
    }

    func logout() {
        do {
            try Auth.auth().signOut()
            isAuthenticated = false
        } catch {
            print("❌ Ошибка выхода: \(error.localizedDescription)")
        }
    }
}

#Preview {
    ProfileView(isAuthenticated: .constant(true))
        .preferredColorScheme(.dark)
}
