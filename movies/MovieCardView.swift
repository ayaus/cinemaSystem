import Foundation
import SwiftUI
import SwiftUICore
struct MovieCardView: View {
    let movie: Movie

    var body: some View {
        HStack {
            AsyncImage(url: URL(string: movie.posterURL)) { image in
                image.resizable()
                    .scaledToFill()
            } placeholder: {
                Color.gray.opacity(0.5)
            }
            .frame(width: 100, height: 150)
            .cornerRadius(10)

            VStack(alignment: .leading, spacing: 5) {
                Text(movie.title)
                    .font(.headline)
                    .foregroundColor(.white)
                Text(movie.genre)
                    .foregroundColor(.white.opacity(0.7))
                Text("Расписание: \(movie.schedule.joined(separator: ", "))")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.6))
            }
            Spacer()
        }
        .padding()
        .background(Color.black.opacity(0.7))
        .cornerRadius(10)
        .shadow(color: .black.opacity(0.5), radius: 5, x: 0, y: 5)
    }
}
