import SwiftUI
import SDWebImageSwiftUI

struct AdminAnnouncementCard: View {
    let announcement: Announcement
    let onEdit: () -> Void
    let onDelete: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            WebImage(url: URL(string: announcement.imageURL))
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(height: 180)
                .clipped()
                .cornerRadius(15, corners: [.topLeft, .topRight])

            VStack(alignment: .leading, spacing: 6) {
                Text(announcement.title)
                    .font(.headline)
                    .foregroundColor(.white)

                Text(announcement.description)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.8))
                    .lineLimit(3)
            }
            .padding(.horizontal)
            .padding(.top, 8)

            Divider().background(Color.white.opacity(0.2))
                .padding(.top, 8)

            HStack(spacing: 16) {
                Spacer()

                Button(action: onEdit) {
                    Label("Редактировать", systemImage: "pencil")
                        .font(.body)
                        .padding(.vertical, 10)
                        .padding(.horizontal, 16)
                        .background(Color.purple)
                        .foregroundColor(.black)
                        .cornerRadius(10)
                }

                Button(action: onDelete) {
                    Label("Удалить", systemImage: "trash")
                        .font(.body)
                        .padding(.vertical, 10)
                        .padding(.horizontal, 16)
                        .background(Color.red)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }

                Spacer()
            }
            .padding(.vertical, 12)
        }
        .background(Color.white.opacity(0.05))
        .cornerRadius(15)
        .shadow(color: .black.opacity(0.3), radius: 6, x: 0, y: 4)
        .padding(.horizontal)
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}
