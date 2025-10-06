import SwiftUI

struct AddEditMovieView: View {
    @Binding var isPresented: Bool
    @State private var title: String
    @State private var genre: String
    @State private var posterURL: String
    @State private var schedule: String
    @State private var trailerID: String
    var movieID: String?    
    var onSave: (Movie) -> Void
    
    init(isPresented: Binding<Bool>, movie: Movie?, onSave: @escaping (Movie) -> Void) {
        self._isPresented = isPresented
        self.onSave = onSave
        self.movieID = movie?.id
        _title = State(initialValue: movie?.title ?? "")
        _genre = State(initialValue: movie?.genre ?? "")
        _posterURL = State(initialValue: movie?.posterURL ?? "")
        _schedule = State(initialValue: movie?.schedule.joined(separator: ", ") ?? "")
        _trailerID = State(initialValue: movie?.trailerID ?? "")
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Информация о фильме")) {
                    TextField("Название", text: $title)
                    TextField("Жанр", text: $genre)
                    TextField("URL постера", text: $posterURL)
                }
                
                Section(header: Text("Расписание (через запятую)")) {
                    TextField("Напр.: 12:00, 15:30", text: $schedule)
                }
                
                Section(header: Text("ID трейлера (YouTube)")) {
                    TextField("ID трейлера", text: $trailerID)
                }
            }
            .navigationTitle(movieID == nil ? "Добавить фильм" : "Редактировать фильм")
            .navigationBarItems(
                leading: Button("Отмена") {
                    isPresented = false
                },
                trailing: Button("Сохранить") {
                    saveMovie()
                }
            )
        }
    }
    
    func saveMovie() {
        guard !title.isEmpty, !genre.isEmpty, !posterURL.isEmpty else {
            print("❌ Пожалуйста, заполните все поля.")
            return
        }

        guard let url = URL(string: posterURL), UIApplication.shared.canOpenURL(url) else {
            print("❌ Неверный URL постера.")
            return
        }

        let movie = Movie(
            id: movieID,
            title: title,
            genre: genre,
            posterURL: url.absoluteString,
            schedule: schedule.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) },
            trailerID: trailerID.isEmpty ? nil : trailerID
        )
        
        onSave(movie)
        isPresented = false
    }
}
