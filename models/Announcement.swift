import Foundation
import FirebaseFirestore

struct Announcement: Identifiable, Codable {
    @DocumentID var id: String?
    var title: String
    var description: String
    var imageURL: String
    var category: String
}
