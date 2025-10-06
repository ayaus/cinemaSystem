import SwiftUICore
import SwiftUI
struct SeatSelectionView: View {
    let selectedTime: String

    @State private var selectedSeats: [String] = []

    let availableSeats = [
        "A1", "A2", "A3", "A4",
        "B1", "B2", "B3", "B4",
        "C1", "C2", "C3", "C4"
    ]

    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [Color.red, Color.black]),
                startPoint: .top,
                endPoint: .bottom
            )
            .edgesIgnoringSafeArea(.all)

            VStack(spacing: 20) {
                Text("Выбор мест")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)

                Text("Время: \(selectedTime)")
                    .font(.headline)
                    .foregroundColor(.white.opacity(0.8))

                ScrollView {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 20) {
                        ForEach(availableSeats, id: \.self) { seat in
                            SeatView(seat: seat, isSelected: selectedSeats.contains(seat)) {
                                if selectedSeats.contains(seat) {
                                    selectedSeats.removeAll { $0 == seat }
                                } else {
                                    selectedSeats.append(seat)
                                }
                            }
                            .frame(width: 50, height: 50) // Явные размеры для мест
                        }
                    }
                    .padding()
                }
                .frame(maxHeight: 400) // Ограничиваем высоту ScrollView

                Button(action: {
                    print("Выбраны места: \(selectedSeats)")
                }) {
                    Text("Подтвердить выбор")
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.red)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                .frame(height: 50) // Явная высота кнопки
                .padding()
            }
            .padding()
        }
    }
}
