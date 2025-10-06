
import SwiftUI

struct AnnouncementDetailView: View {
    let announcement: Announcement

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                AsyncImage(url: URL(string: announcement.imageURL)) { image in
                    image
                        .resizable()
                        .scaledToFill()
                } placeholder: {
                    Color.gray.opacity(0.3)
                }
                .frame(height: 250)
                .clipped()
                .cornerRadius(20)
                .shadow(radius: 8)

                Text(announcement.title)
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)

                Text(announcement.description)
                    .font(.body)
                    .foregroundColor(.white.opacity(0.9))
            }
            .padding()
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
        .navigationTitle("Подробнее")
        .navigationBarTitleDisplayMode(.inline)
    }
}
