import Foundation
import FirebaseFirestore

struct Movie: Identifiable, Codable {
    @DocumentID var id: String?
    var title: String
    var genre: String
    var posterURL: String
    var schedule: [String]
    var trailerID: String?
}
