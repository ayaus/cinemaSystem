import SwiftUI

struct SeatSelectionView: View {
    let movieTitle: String
    let selectedTime: String
    let posterURL: String

    @State private var selectedSeats: [String] = []
    @State private var ticketType: TicketType = .regular
    @State private var ticketPrices: [TicketType: Int] = [
        .regular: 500,
        .vip: 1000,
        .child: 300
    ]
    @State private var navigateToPayment: Bool = false

    var totalPrice: Int {
        (ticketPrices[ticketType] ?? 0) * selectedSeats.count
    }

    var body: some View {
        NavigationStack {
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
                .edgesIgnoringSafeArea(.all)

                VStack(spacing: 20) {
                    VStack {
                        AsyncImage(url: URL(string: posterURL)) { image in
                            image
                                .resizable()
                                .scaledToFill()
                                .frame(width: 150, height: 200)
                                .cornerRadius(12)
                                .shadow(color: .white.opacity(0.4), radius: 10, x: 0, y: 5)
                        } placeholder: {
                            ProgressView()
                        }

                        Text(movieTitle)
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)

                        Text("Время: \(selectedTime)")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.7))
                    }
                    .padding(.top, 20)

                    
                    VStack(spacing: 15) {
                        Text("Общая стоимость:")
                            .font(.title2)
                            .foregroundColor(.white.opacity(0.8))

                        Text("\(totalPrice)₸")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.blue)

                        Picker("Тип билета", selection: $ticketType) {
                            ForEach(TicketType.allCases, id: \.self) { type in
                                Text(type.rawValue).tag(type)
                            }
                        }
                        .pickerStyle(SegmentedPickerStyle())
                        .padding()
                        .background(Color.white.opacity(0.2))
                        .cornerRadius(10)
                    }
                    .padding(.horizontal)

                    ScrollView {
                        VStack(spacing: 20) {
                            ForEach(["A", "B", "C"], id: \.self) { row in
                                HStack(spacing: 15) {
                                    Text("Ряд \(row):")
                                        .font(.headline)
                                        .foregroundColor(.white)

                                    ForEach(1...6, id: \.self) { seatNumber in
                                        let seatName = "\(row)\(seatNumber)"
                                        Button(action: {
                                            toggleSeatSelection(seat: seatName)
                                        }) {
                                            Text(seatName)
                                                .frame(width: 30, height: 30)
                                                .background(selectedSeats.contains(seatName) ? Color.blue : Color.white.opacity(0.3))
                                                .foregroundColor(selectedSeats.contains(seatName) ? .white : .black)
                                                .cornerRadius(8)
                                                .shadow(color: .black.opacity(0.5), radius: 4, x: 0, y: 2)
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .padding(.horizontal)
                    .frame(maxHeight: 300)

                    Button(action: {
                        navigateToPayment = true
                    }) {
                        Text("Перейти к оплате")
                            .fontWeight(.bold)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                LinearGradient(
                                    gradient: Gradient(colors: [Color.blue, Color.black]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .foregroundColor(.white)
                            .cornerRadius(10)
                            .shadow(color: .blue.opacity(0.6), radius: 5, x: 0, y: 3)
                    }
                    .padding(.horizontal)
                }
                .padding(.bottom, 20)
            }
            .navigationDestination(isPresented: $navigateToPayment) {
                PaymentView(
                    selectedSeats: selectedSeats,
                    totalPrice: totalPrice,
                    movieTitle: movieTitle,
                    selectedTime: selectedTime,
                    ticketType: ticketType.rawValue,
                    posterURL: posterURL
                )
            }
        }
    }

    func toggleSeatSelection(seat: String) {
        if let index = selectedSeats.firstIndex(of: seat) {
            selectedSeats.remove(at: index)
        } else {
            selectedSeats.append(seat)
        }
    }
}

enum TicketType: String, CaseIterable {
    case regular = "Обычный"
    case vip = "VIP"
    case child = "Детский"
}

