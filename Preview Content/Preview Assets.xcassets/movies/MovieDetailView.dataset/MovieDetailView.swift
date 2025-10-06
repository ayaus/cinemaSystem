import SwiftUI
import SDWebImageSwiftUI

import SwiftUI
import SDWebImageSwiftUI

struct MovieDetailView: View {
    let movie: Movie

    // Индивидуальное расписание для каждого фильма
    var schedule: [String] {
        switch movie.title {
        case "Интерстеллар":
            return ["12:00 - Кинотеатр 1", "15:00 - Кинотеатр 2", "18:00 - Кинотеатр 3"]
        case "Темный рыцарь":
            return ["13:00 - Кинотеатр 3", "16:00 - Кинотеатр 1", "19:00 - Кинотеатр 2"]
        case "Начало":
            return ["11:00 - Кинотеатр 2", "14:00 - Кинотеатр 3", "17:00 - Кинотеатр 1"]
        case "Аватар":
            return ["10:00 - Кинотеатр 1", "13:00 - Кинотеатр 2", "16:00 - Кинотеатр 3"]
        default:
            return ["12:00 - Кинотеатр 1", "15:00 - Кинотеатр 2", "18:00 - Кинотеатр 3"]
        }
    }

    var body: some View {
        ZStack {
            // Градиентный фон
            LinearGradient(
                gradient: Gradient(colors: [Color.black, Color.red]),
                startPoint: .top,
                endPoint: .bottom
            )
            .edgesIgnoringSafeArea(.all)

            VStack(spacing: 20) {
                WebImage(url: URL(string: movie.posterURL))
                    .resizable()
                    .indicator(.activity)
                    .scaledToFit()
                    .frame(height: 200)
                    .cornerRadius(10)

                Text(movie.title)
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)

                Text(movie.genre)
                    .foregroundColor(.white.opacity(0.8))
                    .italic()

                Divider()
                    .background(Color.white)

                Text("Расписание и кинотеатры")
                    .font(.headline)
                    .foregroundColor(.white)

                List(schedule, id: \.self) { time in
                    NavigationLink(destination: SeatSelectionView(selectedTime: time)) {
                        Text(time)
                            .foregroundColor(.black) // Белый текст плохо читается на фоне List
                            .padding()
                            .background(Color.white.opacity(0.9)) // Фон для улучшения читаемости
                            .cornerRadius(8)
                    }
                    .listRowBackground(Color.clear) // Убирает стандартный фон строки
                }
                .listStyle(PlainListStyle())
                .frame(maxHeight: 300) // Ограничение высоты списка
                .cornerRadius(15)
                .shadow(color: .black.opacity(0.5), radius: 10, x: 0, y: 5)
            }
            .padding()
        }
        .navigationTitle("Детали")
        .navigationBarTitleDisplayMode(.inline)
    }
}
