import Foundation
import FirebaseFirestore

class AnnouncementViewModel: ObservableObject {
    @Published var announcements: [Announcement] = []
    private var db = Firestore.firestore()

    init() {
        fetch()
    }

    func fetch() {
        db.collection("announcements")
            .order(by: "title")
            .addSnapshotListener { snapshot, error in
                if let error = error {
                    print("❌ Ошибка: \(error.localizedDescription)")
                    return
                }
                self.announcements = snapshot?.documents.compactMap {
                    try? $0.data(as: Announcement.self)
                } ?? []
            }
    }

    func save(_ announcement: Announcement) {
        do {
            try db.collection("announcements")
                .document(announcement.id ?? UUID().uuidString)
                .setData(from: announcement)
        } catch {
            print("❌ Ошибка сохранения: \(error)")
        }
    }

    func delete(_ announcement: Announcement) {
        if let id = announcement.id {
            db.collection("announcements").document(id).delete()
        }
    }
}
