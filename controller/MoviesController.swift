import Foundation

class MoviesController {
    static let shared = MoviesController()

    private init() {}

    func loadMovies() -> [Movie] {
        if let data = UserDefaults.standard.data(forKey: "movies"),
           let decoded = try? JSONDecoder().decode([Movie].self, from: data) {
            return decoded
        }
        return []
    }

    func saveMovies(_ movies: [Movie]) {
        if let data = try? JSONEncoder().encode(movies) {
            UserDefaults.standard.set(data, forKey: "movies")
            NotificationCenter.default.post(name: Notification.Name("MoviesUpdated"), object: nil) 
        }
    }
}
