import SwiftUI
import FirebaseFirestore

struct AddAnnouncementView: View {
    @Environment(\.dismiss) var dismiss
    @State private var title = ""
    @State private var description = ""
    @State private var imageURL = ""
    @State private var category = ""
    @State private var showingAlert = false
    @State private var alertMessage = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    Group {
                        TextField("Заголовок", text: $title)
                        TextField("Описание", text: $description)
                        TextField("URL изображения", text: $imageURL)
                        TextField("Категория (музыка, театр...)", text: $category)
                    }
                    .padding()
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(10)
                    .foregroundColor(.white)
                    .textInputAutocapitalization(.never)

                    Button(action: saveAnnouncement) {
                        Text("Сохранить")
                            .fontWeight(.bold)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.green)
                            .foregroundColor(.black)
                            .cornerRadius(12)
                    }
                }
                .padding()
            }
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [Color.black, Color.gray.opacity(0.9)]),
                    startPoint: .top,
                    endPoint: .bottom
                ).ignoresSafeArea()
            )
            .navigationTitle("Новое объявление")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Отмена") {
                        dismiss()
                    }
                }
            }
            .alert("Ошибка", isPresented: $showingAlert, actions: {
                Button("OK", role: .cancel) {}
            }, message: {
                Text(alertMessage)
            })
        }
    }

    func saveAnnouncement() {
        guard !title.isEmpty, !description.isEmpty, !imageURL.isEmpty, !category.isEmpty else {
            alertMessage = "Пожалуйста, заполните все поля"
            showingAlert = true
            return
        }

        let data: [String: Any] = [
            "title": title,
            "description": description,
            "imageURL": imageURL,
            "category": category,
            "timestamp": Timestamp()
        ]

        Firestore.firestore().collection("announcements").addDocument(data: data) { error in
            if let error = error {
                alertMessage = "Ошибка: \(error.localizedDescription)"
                showingAlert = true
            } else {
                dismiss()
            }
        }
    }
}
