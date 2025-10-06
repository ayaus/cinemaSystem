import SwiftUI
import SDWebImageSwiftUI

struct MoviesView: View {
    @Binding var tickets: [Ticket]
    @StateObject private var viewModel = MoviesViewModel()
    @State private var selectedGenre: String = "Все"
    @State private var searchText: String = ""
    @State private var currentIndex: Int = 0


    var genres: [String] {
        let allGenres = viewModel.movies.flatMap { $0.genre.components(separatedBy: ", ") }
        return ["Все"] + Array(Set(allGenres)).sorted()
    }

    var filteredMovies: [Movie] {
        viewModel.movies.filter { movie in
            (selectedGenre == "Все" || movie.genre.contains(selectedGenre)) &&
            (searchText.isEmpty || movie.title.lowercased().contains(searchText.lowercased()))
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {

                    // 🏙 Заголовок
                    Text("Фильмы сегодня")
                        .font(.largeTitle)
                        .bold()
                        .padding(.horizontal)

                    // 🔍 Поиск
                    TextField("Поиск фильмов...", text: $searchText)
                        .padding(10)
                        .background(Color.white.opacity(0.15))
                        .cornerRadius(10)
                        .foregroundColor(.white)
                        .padding(.horizontal)
                    
                    // 🎬 Автоскроллируемый баннер
                    TabView(selection: $currentIndex) {
                        ForEach(Array(filteredMovies.prefix(5).enumerated()), id: \.offset) { index, movie in
                            ZStack(alignment: .bottomLeading) {
                                WebImage(url: URL(string: movie.posterURL))
                                    .resizable()
                                    .indicator(.activity)
                                    .scaledToFill()
                                    .frame(height: 420)
                                    .clipped()
                                    .cornerRadius(20)
                                    .padding(.horizontal)

                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Уже в кино")
                                        .font(.headline)
                                        .foregroundColor(.white)

                                    Text(movie.title)
                                        .font(.title)
                                        .bold()
                                        .foregroundColor(.white)

                                    NavigationLink(destination: MovieDetailView(tickets: $tickets, movie: movie)) {
                                        Text("Купить билет")
                                            .fontWeight(.semibold)
                                            .padding(.vertical, 8)
                                            .padding(.horizontal, 20)
                                            .background(Color.white)
                                            .foregroundColor(.black)
                                            .cornerRadius(10)
                                    }
                                }
                                .padding()
                                .background(
                                    LinearGradient(
                                        gradient: Gradient(colors: [.black.opacity(0.6), .clear]),
                                        startPoint: .bottom,
                                        endPoint: .top
                                    )
                                    .cornerRadius(20)
                                )
                                .padding(.horizontal)
                                .padding(.bottom, 20)
                            }
                            .tag(index)
                        }
                    }
                    .frame(height: 420)
                    .tabViewStyle(PageTabViewStyle(indexDisplayMode: .always))
                    .onReceive(Timer.publish(every: 4, on: .main, in: .common).autoconnect()) { _ in
                        withAnimation {
                            currentIndex = (currentIndex + 1) % max(filteredMovies.prefix(5).count, 1)
                        }
                    }

                    // 🎬 Главный баннер
                

                    // 📂 Категории жанров
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(genres, id: \.self) { genre in
                                Button(action: {
                                    selectedGenre = genre
                                }) {
                                    Text(genre)
                                        .font(.subheadline)
                                        .padding(.vertical, 6)
                                        .padding(.horizontal, 14)
                                        .background(selectedGenre == genre ? Color.blue : Color.white.opacity(0.1))
                                        .foregroundColor(.white)
                                        .cornerRadius(10)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 10)
                                                .stroke(Color.white.opacity(0.3), lineWidth: 1)
                                        )
                                }
                            }
                        }
                        .padding(.horizontal)
                    }

                    // 🧱 Grid с отфильтрованными фильмами
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 20) {
                        ForEach(filteredMovies) { movie in
                            NavigationLink(destination: MovieDetailView(tickets: $tickets, movie: movie)) {
                                VStack(alignment: .leading, spacing: 4) {
                                    WebImage(url: URL(string: movie.posterURL))
                                        .resizable()
                                        .indicator(.activity)
                                        .scaledToFill()
                                        .frame(height: 230)
                                        .clipped()
                                        .cornerRadius(12)

                                    Text(movie.title)
                                        .font(.caption)
                                        .foregroundColor(.white)
                                        .lineLimit(2)
                                }
                                .padding(.horizontal, 4)
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 40)
                }
                .padding(.top)
            }
            .background(
                AngularGradient(
                    gradient: Gradient(colors: [
                        .black,
                        Color(red: 0.6, green: 0.5, blue: 0.8),
                        Color(red: 0.3, green: 0.05, blue: 0.3),
                        .black
                    ]),
                    center: .center
                )
                .ignoresSafeArea()
            )


            .navigationTitle("")
            .navigationBarHidden(true)
        }
    }
}


#Preview {
    MoviesView(tickets: .constant([]))
        .preferredColorScheme(.dark)
}
