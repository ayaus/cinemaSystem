import SwiftUI
import SDWebImageSwiftUI
import WebKit

struct MovieDetailView: View {
    @Binding var tickets: [Ticket]
    let movie: Movie

    var body: some View {
        ZStack {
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

            ScrollView {
                VStack(spacing: 24) {
                    posterBanner
                    movieHeader
                    trailerSection
                    scheduleSection
                }
                .padding(.top, 20)
            }
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Постер с тенью
    private var posterBanner: some View {
        ZStack(alignment: .bottomLeading) {
            WebImage(url: URL(string: movie.posterURL))
                .resizable()
                .indicator(.activity)
                .scaledToFill()
                .frame(height: 380)
                .clipped()
                .cornerRadius(20)
                .padding(.horizontal)
                .shadow(color: .black.opacity(0.5), radius: 12, x: 0, y: 6)

            LinearGradient(
                gradient: Gradient(colors: [.black.opacity(0.7), .clear]),
                startPoint: .bottom,
                endPoint: .top
            )
            .frame(height: 120)
            .cornerRadius(20)
            .padding(.horizontal)

            Text(movie.title)
                .font(.title)
                .bold()
                .foregroundColor(.white)
                .padding()
        }
    }

    // MARK: - Информация о фильме
    private var movieHeader: some View {
        VStack(spacing: 6) {
            Text(movie.genre)
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.7))
                .italic()

            Divider()
                .background(Color.white.opacity(0.5))
        }
        .padding(.horizontal)
    }

    // MARK: - Трейлер
    private var trailerSection: some View {
        VStack(spacing: 10) {
            Text("Трейлер")
                .font(.headline)
                .foregroundColor(.white)

            if let trailerID = movie.trailerID {
                YouTubePlayerView(videoID: trailerID)
                    .frame(height: 200)
                    .cornerRadius(12)
                    .shadow(color: .red.opacity(0.5), radius: 10, x: 0, y: 5)
                    .padding(.horizontal)
            } else {
                Text("Трейлер недоступен")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.6))
            }

            Divider()
                .background(Color.white.opacity(0.5))
        }
        .padding(.top, 10)
    }

    // MARK: - Расписание
    private var scheduleSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Расписание сеансов")
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .padding(.horizontal)

            ForEach(movie.schedule, id: \.self) { time in
                NavigationLink(
                    destination: SeatSelectionView(
                        movieTitle: movie.title,
                        selectedTime: time,
                        posterURL: movie.posterURL
                    )
                    .environment(\.managedObjectContext, PersistenceController.shared.container.viewContext)
                ) {
                    HStack(spacing: 12) {
                        Image(systemName: "clock.fill")
                            .foregroundColor(.red)
                            .font(.title3)

                        Text(time)
                            .fontWeight(.semibold)
                            .foregroundColor(.black)
                            .padding(.vertical, 10)
                            .frame(maxWidth: .infinity)
                            .background(Color.white.opacity(0.95))
                            .cornerRadius(12)
                            .shadow(color: .black.opacity(0.3), radius: 6, x: 0, y: 4)
                    }
                    .padding(.horizontal)
                }
            }
        }
        .padding(.vertical)
        .background(Color.white.opacity(0.05))
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 5)
        .padding(.horizontal)
    }
}
#Preview {
    MovieDetailView(
        tickets: .constant([]),
        movie: Movie(
            id: UUID().uuidString,
            title: "Интерстеллар",
            genre: "Фантастика, Драма",
            posterURL: "https://upload.wikimedia.org/wikipedia/en/b/bc/Interstellar_film_poster.jpg",
            schedule: ["12:00", "15:30", "19:00"],
            trailerID: "zSWdZVtXT7E"
        )
    )
    .preferredColorScheme(.dark)
}
