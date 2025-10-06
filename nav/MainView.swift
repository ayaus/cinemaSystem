import SwiftUI

struct MainView: View {
    @Binding var isAuthenticated: Bool
    @Binding var isAdmin: Bool
    @State private var tickets: [Ticket] = []
    @State private var movies: [Movie] = []

    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [Color(.darkGray), Color(.black)]),
                startPoint: .top,
                endPoint: .bottom
            )
            .edgesIgnoringSafeArea(.all)

            TabView {
                MoviesView(tickets: $tickets)
                    .tabItem {
                        Label("Расписание", systemImage: "film")
                    }

                if isAdmin {
                    AdminTabView()
                        .tabItem {
                            Label("Админ", systemImage: "person.3")
                        }
                }
                AnnouncementsView()
                    .tabItem {
                        Label("Объявления", systemImage: "megaphone")
                    }

                TicketsView()
                    .tabItem {
                        Label("Мои билеты", systemImage: "ticket")
                    }
                    .environment(\.managedObjectContext, PersistenceController.shared.container.viewContext)

                ProfileView(isAuthenticated: $isAuthenticated)
                    .tabItem {
                        Label("Профиль", systemImage: "person.circle")
                    }

            }
        }
        .onAppear(perform: loadMovies)
    }

    func loadMovies() {
        if let data = UserDefaults.standard.data(forKey: "movies"),
           let decoded = try? JSONDecoder().decode([Movie].self, from: data) {
            movies = decoded
            print("Фильмы загружены в MainView: \(movies)")
        }
    }
}
