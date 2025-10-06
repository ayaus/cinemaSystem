import SwiftUI
import FirebaseFirestore
import SDWebImageSwiftUI

struct AdminAnnouncementsView: View {
    @State private var announcements: [Announcement] = []
    @State private var isAdding = false
    @State private var editingAnnouncement: Announcement?

    var body: some View {
        NavigationView {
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

                VStack(spacing: 16) {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(announcements) { announcement in
                                AdminAnnouncementCard(
                                    announcement: announcement,
                                    onEdit: {
                                        editingAnnouncement = announcement
                                    },
                                    onDelete: {
                                        deleteAnnouncement(announcement)
                                    }
                                )
                            }
                        }
                        .padding(.vertical)
                    }

                    // Кнопка "Добавить"
                    Button(action: {
                        isAdding = true
                    }) {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("Добавить объявление")
                                .fontWeight(.semibold)
                        }
                        .padding()
                        .frame(maxWidth: .infinity)
                        .foregroundColor(.white)
                        .background(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.purple, Color.blue]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(12)
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("Объявления")
            .onAppear(perform: fetchAnnouncements)
            .sheet(isPresented: $isAdding) {
                EditAnnouncementView(isPresented: $isAdding) { newAnnouncement in
                    addAnnouncement(newAnnouncement)
                }
            }
            .sheet(item: $editingAnnouncement) { announcement in
                EditAnnouncementView(
                    isPresented: .constant(true),
                    announcement: announcement
                ) { updated in
                    updateAnnouncement(updated)
                }
            }
        }
    }


    func fetchAnnouncements() {
        Firestore.firestore().collection("announcements").getDocuments { snapshot, error in
            if let docs = snapshot?.documents {
                self.announcements = docs.compactMap { try? $0.data(as: Announcement.self) }
            }
        }
    }

    func addAnnouncement(_ announcement: Announcement) {
        do {
            _ = try Firestore.firestore()
                .collection("announcements")
                .addDocument(from: announcement)
            fetchAnnouncements()
        } catch {
            print("❌ Ошибка добавления: \(error)")
        }
    }

    func updateAnnouncement(_ announcement: Announcement) {
        guard let id = announcement.id else { return }
        do {
            try Firestore.firestore()
                .collection("announcements")
                .document(id)
                .setData(from: announcement)
            fetchAnnouncements()
        } catch {
            print("❌ Ошибка обновления: \(error)")
        }
    }

    func deleteAnnouncement(_ announcement: Announcement) {
        guard let id = announcement.id else { return }
        Firestore.firestore()
            .collection("announcements")
            .document(id)
            .delete { error in
                if let error = error {
                    print("❌ Ошибка удаления: \(error)")
                } else {
                    fetchAnnouncements()
                }
            }
    }
}
