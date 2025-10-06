import Foundation
import FirebaseFirestore

class MoviesViewModel: ObservableObject {
    @Published var movies: [Movie] = []

    private var db = Firestore.firestore()

    init() {
        listenToMovies()
    }

    func listenToMovies() {
        db.collection("movies").addSnapshotListener { snapshot, error in
            if let error = error {
                print("❌ Ошибка загрузки фильмов: \(error.localizedDescription)")
                return
            }

            guard let documents = snapshot?.documents else {
                print("❗️Документы не найдены")
                return
            }

            self.movies = documents.compactMap { doc in
                try? doc.data(as: Movie.self)
            }
        }
    }
}
