import SwiftUI
import SDWebImageSwiftUI
import FirebaseAuth


struct AdminTabView: View {
    var body: some View {
        TabView {
            AdminMoviesView()
                .tabItem {
                    Label("Фильмы", systemImage: "film")
                }

            AdminAnnouncementsView()
                .tabItem {
                    Label("Объявления", systemImage: "megaphone")
                }
        }
    }
}

struct AdminMoviesView: View {

    @StateObject private var viewModel = AdminViewModel()
    @State private var isAddingMovie = false
    @State private var editingMovieIndex: Int? = nil

    @AppStorage("isAuthenticated") var isAuthenticated: Bool = true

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
                    if let user = Auth.auth().currentUser {
                        HStack {
                            Image(systemName: "person.crop.circle")
                            Text(user.email ?? "Неизвестный пользователь")
                        }
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.8))
                        .padding(.top)
                    }

                    if viewModel.movies.isEmpty {
                        Text("Нет доступных фильмов")
                            .foregroundColor(.white.opacity(0.7))
                            .padding()
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 12) {
                                ForEach(Array(viewModel.movies.enumerated()), id: \.element.id) { index, movie in
                                    MovieRowView(movie: movie, onEdit: {
                                        editingMovieIndex = index
                                    }, onDelete: {
                                        viewModel.deleteMovie(at: index)
                                    })
                                }
                            }
                            .padding(.bottom, 10)
                        }
                    }

                    Button(action: {
                        isAddingMovie = true
                    }) {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("Добавить фильм")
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
                .padding(.top)
            }
            .navigationTitle("Админ-панель")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        do {
                            try Auth.auth().signOut()
                            isAuthenticated = false
                        } catch {
                            print("Ошибка выхода: \(error.localizedDescription)")
                        }
                    } label: {
                        Label("Выйти", systemImage: "rectangle.portrait.and.arrow.right")
                            .foregroundColor(.red)
                    }
                }
            }
            // Добавление фильма
            .sheet(isPresented: $isAddingMovie) {
                AddEditMovieView(isPresented: $isAddingMovie, movie: nil) { newMovie in
                    viewModel.addMovie(newMovie)
                }
            }
            // Редактирование
            .sheet(isPresented: Binding(
                get: { editingMovieIndex != nil },
                set: { if !$0 { editingMovieIndex = nil } }
            )) {
                if let index = editingMovieIndex {
                    AddEditMovieView(
                        isPresented: .constant(true),
                        movie: viewModel.movies[index]
                    ) { updatedMovie in
                        viewModel.updateMovie(updatedMovie)
                        editingMovieIndex = nil
                    }
                }
            }
        }
    }
}

struct MovieRowView: View {
    let movie: Movie
    var onEdit: () -> Void
    var onDelete: () -> Void

    var body: some View {
        HStack(spacing: 16) {
            WebImage(url: URL(string: movie.posterURL))
                .resizable()
                .indicator(.activity)
                .scaledToFill()
                .frame(width: 80, height: 100)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .shadow(radius: 4)

            VStack(alignment: .leading, spacing: 6) {
                Text(movie.title)
                    .font(.headline)
                    .foregroundColor(.white)

                Text(movie.genre)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.7))
                    .lineLimit(1)
            }

            Spacer()

            VStack(spacing: 12) {
                Button(action: onEdit) {
                    Image(systemName: "pencil")
                        .foregroundColor(.blue)
                }

                Button(action: onDelete) {
                    Image(systemName: "trash")
                        .foregroundColor(.red)
                }
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.3), radius: 5, x: 0, y: 3)
        .padding(.horizontal)
    }
}
#Preview {
    ZStack {
        AngularGradient(
            gradient: Gradient(colors: [
                .black,
                Color(red: 0.3, green: 0.1, blue: 0.7),
                Color(red: 0.05, green: 0.05, blue: 0.15),
                .black
            ]),
            center: .center
        ).ignoresSafeArea()

        MovieRowView(
            movie: Movie(
                id: UUID().uuidString,
                title: "Oppenheimer",
                genre: "История, Драма, Триллер",
                posterURL: "https://upload.wikimedia.org/wikipedia/ru/7/7c/Oppenheimer_2023.jpg",
                schedule: ["15:00", "19:30"],
                trailerID: nil
            ),
            onEdit: {},
            onDelete: {}
        )
    }
    .preferredColorScheme(.dark)
}
