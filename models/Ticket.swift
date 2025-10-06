import Foundation
import FirebaseFirestore

struct Ticket: Identifiable, Codable {
    @DocumentID var id: String?
    var userId: String
    var movieTitle: String
    var time: String
    var selectedSeats: String
    var ticketType: String
    var totalPrice: Double
    var posterURL: String
    var timestamp: Date
}
