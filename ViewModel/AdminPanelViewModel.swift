import FirebaseFirestore

class AdminViewModel: ObservableObject {
    @Published private(set) var movies: [Movie] = []

    private let db = Firestore.firestore()

    init() {
        listenToMovies()
    }

    func listenToMovies() {
        db.collection("movies")
            .addSnapshotListener { snapshot, error in
                if let error = error {
                    print("❌ Ошибка получения фильмов: \(error.localizedDescription)")
                    return
                }

                guard let documents = snapshot?.documents else {
                    print("Нет фильмов")
                    return
                }

                self.movies = documents.compactMap { doc in
                    try? doc.data(as: Movie.self)
                }
            }
    }

    func addMovie(_ movie: Movie) {
        do {
            _ = try db.collection("movies").addDocument(from: movie)
        } catch {
            print("❌ Ошибка добавления: \(error)")
        }
    }

    func deleteMovie(at index: Int) {
        guard movies.indices.contains(index),
              let id = movies[index].id else { return }

        db.collection("movies").document(id).delete { error in
            if let error = error {
                print("❌ Ошибка удаления: \(error.localizedDescription)")
            }
        }
    }

    func updateMovie(_ updatedMovie: Movie) {
        guard let id = updatedMovie.id else { return }

        do {
            try db.collection("movies").document(id).setData(from: updatedMovie)
        } catch {
            print("❌ Ошибка обновления: \(error)")
        }
    }
}
