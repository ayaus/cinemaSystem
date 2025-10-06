import SwiftUI
import FirebaseAuth
import FirebaseFirestore
import SDWebImageSwiftUI
import ARKit
import RealityKit

struct TicketsView: View {
    @State private var tickets: [Ticket] = []
    @State private var showAR = false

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
            .edgesIgnoringSafeArea(.all)

            VStack {
                Text("Мои билеты")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .padding(.top, 20)

                if tickets.isEmpty {
                    VStack(spacing: 10) {
                        Image(systemName: "ticket.fill")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 80, height: 80)
                            .foregroundColor(.gray.opacity(0.7))

                        Text("У вас пока нет билетов.")
                            .font(.headline)
                            .foregroundColor(.white.opacity(0.7))
                    }
                    .padding(.top, 50)
                } else {
                    ScrollView {
                        VStack(spacing: 15) {
                            ForEach(tickets) { ticket in
                                TicketCardView(ticket: ticket)
                            }
                        }
                        .padding()
                    }

                    Button(action: {
                        showAR.toggle()
                    }) {
                        Text("Посмотреть 3D зал")
                            .font(.headline)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                    }
                    .padding(.bottom, 20)
                }
            }
        }
        .sheet(isPresented: $showAR) {
            ARViewContainer().edgesIgnoringSafeArea(.all)
        }
        .onAppear(perform: fetchTickets)
    }

    func fetchTickets() {
        guard let uid = Auth.auth().currentUser?.uid else {
            print("❌ Пользователь не авторизован")
            return
        }

        Firestore.firestore()
            .collection("tickets")
            .whereField("userId", isEqualTo: uid)
            .order(by: "timestamp", descending: true)
            .getDocuments { snapshot, error in
                if let error = error {
                    print("❌ Ошибка загрузки билетов: \(error.localizedDescription)")
                    return
                }

                self.tickets = snapshot?.documents.compactMap { doc in
                    try? doc.data(as: Ticket.self)
                } ?? []
            }
    }
}

struct TicketCardView: View {
    let ticket: Ticket

    var body: some View {
        HStack(spacing: 12) {
            WebImage(url: URL(string: ticket.posterURL))
                .resizable()
                .indicator(.activity)
                .scaledToFill()
                .frame(width: 90, height: 130)
                .clipped()
                .cornerRadius(12)
                .shadow(radius: 4)

            VStack(alignment: .leading, spacing: 6) {
                Text(ticket.movieTitle)
                    .font(.headline)
                    .foregroundColor(.white)

                HStack(spacing: 8) {
                    Image(systemName: "clock")
                        .foregroundColor(.gray)
                    Text(ticket.time)
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.9))
                }

                HStack(spacing: 8) {
                    Image(systemName: "chair.fill")
                        .foregroundColor(.gray)
                    Text(ticket.selectedSeats)
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.9))
                }

                HStack(spacing: 8) {
                    Image(systemName: "ticket.fill")
                        .foregroundColor(.gray)
                    Text(ticket.ticketType)
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.9))
                }

                Text("\(ticket.totalPrice, specifier: "%.0f") ₸")
                    .font(.headline)
                    .bold()
                    .foregroundColor(.green)
                    .padding(.top, 4)
            }

            Spacer()
        }
        .padding()
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.4), radius: 6, x: 0, y: 4)
        .padding(.horizontal)
    }
}

#Preview {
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

        TicketCardView(ticket: MockTicket.sample)
            .padding()
    }
    .preferredColorScheme(.dark)
}

struct MockTicket {
    static let sample = Ticket(
        id: "1",
        userId: "u123",
        movieTitle: "Дюна: Часть 2",
        time: "19:00",
        selectedSeats: "A1, A2",
        ticketType: "VIP",
        totalPrice: 4000,
        posterURL: "https://upload.wikimedia.org/wikipedia/en/2/2b/Dune_Part_Two_poster.jpg",
        timestamp: Date()
    )
}
