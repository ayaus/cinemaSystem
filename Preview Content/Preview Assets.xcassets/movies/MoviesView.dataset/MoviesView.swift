import SwiftUI
import SDWebImageSwiftUI

struct MoviesView: View {
    let movies = [
        Movie(title: "Интерстеллар", genre: "Научная фантастика", posterURL: "https://ir-3.ozone.ru/s3/multimedia-p/c1000/6173994253.jpg"),
        Movie(title: "Темный рыцарь", genre: "Экшен", posterURL: "https://image.tmdb.org/t/p/w500/qJ2tW6WMUDux911r6m7haRef0WH.jpg"),
        Movie(title: "Начало", genre: "Триллер", posterURL: "https://image.tmdb.org/t/p/w500/edv5CZvWj09upOsy2Y6IwDhK8bt.jpg"),
        Movie(title: "Аватар", genre: "Фантастика", posterURL: "https://image.tmdb.org/t/p/w500/kmcqlZGaSh20zpTbuoF0Cdn07dT.jpg"),
        Movie(title: "Джокер", genre: "Драма", posterURL: "https://image.tmdb.org/t/p/w500/udDclJoHjfjb8Ekgsd4FDteOkCU.jpg"),
        Movie(title: "Паразиты", genre: "Триллер", posterURL: "https://image.tmdb.org/t/p/w500/7IiTTgloJzvGI1TAYymCfbfl3vT.jpg"),
        Movie(title: "Гарри Поттер", genre: "Фэнтези", posterURL: "https://image.tmdb.org/t/p/w500/qhPtAc1TKbMPqNvcdXSOn9Bn7hZ.jpg"),
        Movie(title: "Форрест Гамп", genre: "Драма", posterURL: "https://image.tmdb.org/t/p/w500/saHP97rTPS5eLmrLQEcANmKrsFl.jpg"),
        Movie(title: "Славные парни", genre: "Криминал", posterURL: "https://image.tmdb.org/t/p/w500/pwpGfTImTGifEGgLb3s6LRPd4I6.jpg")
    ]

    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible())
    ]

    var body: some View {
        NavigationView {
            ZStack {
                // Градиентный фон
                LinearGradient(
                    gradient: Gradient(colors: [Color.black, Color.red]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .edgesIgnoringSafeArea(.all)

                VStack {
                    Text("Расписание фильмов")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .padding()
                        .background(
                            Color.black.opacity(0.7) // Фон текста
                                .cornerRadius(10)
                        )
                        .padding(.top, 10) // Отступ сверху

                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 20) {
                            ForEach(movies) { movie in
                                NavigationLink(destination: MovieDetailView(movie: movie)) {
                                    ZStack {
                                        // Фон карточки
                                        LinearGradient(
                                            gradient: Gradient(colors: [Color.gray.opacity(0.5), Color.black.opacity(0.7)]),
                                            startPoint: .top,
                                            endPoint: .bottom
                                        )
                                        .cornerRadius(20)
                                        .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 5)

                                        VStack {
                                            WebImage(url: URL(string: movie.posterURL))
                                                .resizable()
                                                .indicator(.activity) // Индикатор загрузки
                                                .scaledToFit()
                                                .frame(height: 180)
                                                .cornerRadius(15)

                                            VStack(spacing: 5) {
                                                Text(movie.title)
                                                    .font(.headline)
                                                    .fontWeight(.bold)
                                                    .foregroundColor(.white)
                                                    .lineLimit(1)

                                                Text(movie.genre)
                                                    .font(.subheadline)
                                                    .foregroundColor(.white.opacity(0.8))
                                            }
                                            .padding(.top, 10)
                                        }
                                        .padding()
                                    }
                                    .frame(height: 300)
                                }
                            }
                        }
                        .padding()
                    }
                }
            }
        }
    }
}
