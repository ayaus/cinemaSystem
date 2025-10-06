import SwiftUI
import SDWebImageSwiftUI
import FirebaseFirestore
import FirebaseAuth

struct PaymentView: View {
    let selectedSeats: [String]
    let totalPrice: Int
    let movieTitle: String
    let selectedTime: String
    let ticketType: String
    let posterURL: String

    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.presentationMode) var presentationMode

    @State private var name: String = ""
    @State private var email: String = ""
    @State private var cardNumber: String = ""
    @State private var expiryDate: String = ""
    @State private var cvv: String = ""

    @State private var showSuccessScreen: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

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

            VStack(spacing: 20) {
                Text("Оплата билетов")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)

                movieCard

                paymentForm

                Button(action: validateAndSubmit) {
                    Text("Оплатить")
                        .fontWeight(.semibold)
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
                .padding()
            }
            .padding()
            .navigationDestination(isPresented: $showSuccessScreen) {
                SuccessPaymentView()
            }
        }
        .alert(isPresented: $showAlert) {
            Alert(
                title: Text("Ошибка"),
                message: Text(alertMessage),
                dismissButton: .default(Text("Ок"))
            )
        }
    }

    private var movieCard: some View {
        HStack(alignment: .top, spacing: 16) {
            WebImage(url: URL(string: posterURL))
                .resizable()
                .indicator(.activity)
                .scaledToFill()
                .frame(width: 100, height: 150)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .shadow(color: .black.opacity(0.3), radius: 6, x: 0, y: 4)

            VStack(alignment: .leading, spacing: 8) {
                Text("🎬 \(movieTitle)")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)

                Text("🕒 Время: \(selectedTime)")
                    .foregroundColor(.white.opacity(0.85))
                    .font(.subheadline)

                Text("💺 Места: \(selectedSeats.joined(separator: ", "))")
                    .foregroundColor(.white.opacity(0.85))
                    .font(.subheadline)

                Text("🎟 Тип: \(ticketType)")
                    .foregroundColor(.white.opacity(0.85))
                    .font(.subheadline)

                Text("💰 \(totalPrice) ₸")
                    .font(.headline)
                    .foregroundColor(.green)
                    .bold()
            }
            .padding(.top, 4)

            Spacer()
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
        )
        .padding(.horizontal)
        .shadow(color: .black.opacity(0.25), radius: 10, x: 0, y: 4)
    }


    private var paymentForm: some View {
        VStack(spacing: 15) {
            TextField("Имя и фамилия", text: $name)
                .customTextFieldStyle()
            TextField("Электронная почта", text: $email)
                .customTextFieldStyle()
                .keyboardType(.emailAddress)
            TextField("Номер карты (16 цифр)", text: $cardNumber)
                .customTextFieldStyle()
                .keyboardType(.numberPad)
                .onChange(of: cardNumber) { _, newValue in
                    cardNumber = String(newValue.prefix(16))
                }
            TextField("Срок действия (MM/YY)", text: $expiryDate)
                .customTextFieldStyle()
                .keyboardType(.numbersAndPunctuation)
                .onChange(of: expiryDate) { _, newValue in
                    expiryDate = formatExpiryDate(newValue)
                }
            SecureField("CVV (3 цифры)", text: $cvv)
                .customTextFieldStyle()
                .keyboardType(.numberPad)
                .onChange(of: cvv) { _, newValue in
                    cvv = String(newValue.prefix(3))
                }
        }
    }

    func validateAndSubmit() {
        guard !name.isEmpty else {
            alertMessage = "Введите ваше имя и фамилию."
            showAlert = true
            return
        }

        guard isValidEmail(email) else {
            alertMessage = "Введите корректный email."
            showAlert = true
            return
        }

        guard cardNumber.count == 16, Int(cardNumber) != nil else {
            alertMessage = "Введите корректный номер карты (16 цифр)."
            showAlert = true
            return
        }

        guard isValidExpiryDate(expiryDate) else {
            alertMessage = "Введите корректный срок действия карты (MM/YY)."
            showAlert = true
            return
        }

        guard cvv.count == 3, Int(cvv) != nil else {
            alertMessage = "Введите корректный CVV (3 цифры)."
            showAlert = true
            return
        }

        saveTicketToFirestore()
        showSuccessScreen = true
    }

    func saveTicketToFirestore() {
        guard let user = Auth.auth().currentUser else {
            print("❌ Пользователь не авторизован")
            return
        }

        let ticket = Ticket(
            userId: user.uid,
            movieTitle: movieTitle,
            time: selectedTime,
            selectedSeats: selectedSeats.joined(separator: ", "),
            ticketType: ticketType,
            totalPrice: Double(totalPrice),
            posterURL: posterURL,
            timestamp: Date()        )

        do {
            try Firestore.firestore().collection("tickets").addDocument(from: ticket) { error in
                if let error = error {
                    print("❌ Ошибка сохранения билета: \(error.localizedDescription)")
                } else {
                    print("🎫 Билет успешно сохранён в Firestore")
                }
            }
        } catch {
            print("❌ Ошибка кодирования билета: \(error)")
        }
    }

    func formatExpiryDate(_ input: String) -> String {
        let digits = input.filter { $0.isNumber }
        if digits.count >= 3 {
            let prefix = String(digits.prefix(2))
            let suffix = String(digits.suffix(from: digits.index(digits.startIndex, offsetBy: 2)))
            return "\(prefix)/\(suffix)"
        }
        return digits
    }

    func isValidEmail(_ email: String) -> Bool {
        let emailRegex = "^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$"
        return NSPredicate(format: "SELF MATCHES %@", emailRegex).evaluate(with: email)
    }

    func isValidExpiryDate(_ date: String) -> Bool {
        let components = date.split(separator: "/")
        guard components.count == 2,
              let month = Int(components[0]), let year = Int(components[1]) else { return false }
        return month >= 1 && month <= 12 && year >= 23
    }
}

struct SuccessPaymentView: View {
    @Environment(\.presentationMode) var presentationMode

    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [Color(.darkGray), Color(.black)]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .edgesIgnoringSafeArea(.all)

            VStack(spacing: 40) {
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.2))
                        .frame(width: 150, height: 150)
                    Image(systemName: "checkmark.circle.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 120, height: 120)
                        .foregroundColor(.white)
                        .shadow(color: .white.opacity(0.8), radius: 10, x: 0, y: 5)
                }

                VStack(spacing: 10) {
                    Text("Поздравляем!")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.white)

                    Text("Оплата прошла успешно!")
                        .font(.headline)
                        .foregroundColor(.white.opacity(0.9))
                        .multilineTextAlignment(.center)
                }

                HStack(spacing: 20) {
                    Button(action: {
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        HStack {
                            Image(systemName: "arrow.backward")
                                .font(.headline)
                            Text("Назад")
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.white.opacity(0.9))
                        .foregroundColor(.blue)
                        .cornerRadius(12)
                        .shadow(color: .black.opacity(0.2), radius: 5, x: 0, y: 3)
                    }

                    NavigationLink(destination: TicketsView()) {
                        HStack {
                            Text("Мои билеты")
                                .fontWeight(.semibold)
                            Image(systemName: "ticket")
                                .font(.headline)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                        .shadow(color: .black.opacity(0.2), radius: 5, x: 0, y: 3)
                    }
                }
                .padding(.horizontal)
            }
            .padding()
        }
    }
}

// MARK: - Стилизация TextField
extension View {
    func customTextFieldStyle() -> some View {
        self
            .padding()
            .background(Color.white.opacity(0.9))
            .cornerRadius(8)
            .shadow(color: Color.black.opacity(0.2), radius: 5, x: 0, y: 5)
            .padding(.horizontal)
    }
}
