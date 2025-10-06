import SwiftUI


struct AnnouncementsView: View {
    @StateObject private var viewModel = AnnouncementViewModel()

    var categories: [String] {
        Array(Set(viewModel.announcements.map { $0.category })).sorted()
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 30) {
                    ForEach(categories, id: \.self) { category in
                        VStack(alignment: .leading, spacing: 10) {
                            Text("📍 \(category)")
                                .font(.title3)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                                .padding(.horizontal)

                            ForEach(viewModel.announcements.filter { $0.category == category }) { item in
                                NavigationLink(destination: AnnouncementDetailView(announcement: item)) {
                                    AnnouncementCard(announcement: item)
                                }
                            }
                        }
                    }
                }
                .padding(.top)
            }
            .navigationTitle("🎫 Объявления")
            .background(
                AngularGradient(
                    gradient: Gradient(colors: [
                        .black,
                        Color(red: 0.6, green: 0.5, blue: 0.8),
                        Color(red: 0.3, green: 0.05, blue: 0.3),
                        .black
                    ]),
                    center: .center
                ).ignoresSafeArea()
            )
        }
    }
}

struct AnnouncementCard: View {
    let announcement: Announcement

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            AsyncImage(url: URL(string: announcement.imageURL)) { image in
                image
                    .resizable()
                    .scaledToFill()
            } placeholder: {
                Rectangle()
                    .fill(Color.gray.opacity(0.3))
            }
            .frame(height: 200)
            .cornerRadius(20)
            .overlay(
                LinearGradient(
                    gradient: Gradient(colors: [.clear, .black.opacity(0.8)]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .cornerRadius(20)
            )

            VStack(alignment: .leading, spacing: 6) {
                Text(announcement.title)
                    .font(.headline)
                    .foregroundColor(.white)

                Text(announcement.description)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.8))
                    .lineLimit(2)
            }
            .padding()
        }
        .padding(.horizontal)
    }
}
