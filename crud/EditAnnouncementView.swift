import SwiftUI

struct EditAnnouncementView: View {
    @Binding var isPresented: Bool
    @State private var title: String
    @State private var description: String
    @State private var imageURL: String
    @State private var category: String

    var announcementID: String?
    var onSave: (Announcement) -> Void

    init(isPresented: Binding<Bool>, announcement: Announcement? = nil, onSave: @escaping (Announcement) -> Void) {
        _title = State(initialValue: announcement?.title ?? "")
        _description = State(initialValue: announcement?.description ?? "")
        _imageURL = State(initialValue: announcement?.imageURL ?? "")
        _category = State(initialValue: announcement?.category ?? "")
        self.announcementID = announcement?.id
        self._isPresented = isPresented
        self.onSave = onSave
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Заголовок") {
                    TextField("Imagine Dragons LIVE", text: $title)
                }
                Section("Описание") {
                    TextEditor(text: $description)
                        .frame(height: 100)
                }
                Section("Ссылка на изображение") {
                    TextField("https://...", text: $imageURL)
                }
                Section("Категория") {
                    TextField("Музыка / Театр / Кино", text: $category)
                }
            }
            .navigationTitle(announcementID == nil ? "Новое объявление" : "Редактировать")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Сохранить") {
                        let new = Announcement(
                            id: announcementID,
                            title: title,
                            description: description,
                            imageURL: imageURL,
                            category: category
                        )
                        onSave(new)
                        isPresented = false
                    }
                }

                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") {
                        isPresented = false
                    }
                }
            }
        }
    }
}
