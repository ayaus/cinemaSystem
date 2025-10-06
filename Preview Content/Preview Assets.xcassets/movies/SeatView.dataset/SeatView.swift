import SwiftUICore


struct SeatView: View {
    let seat: String
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Text(seat)
            .fontWeight(.bold)
            .frame(width: 50, height: 50)
            .background(isSelected ? Color.green : Color.gray.opacity(0.6)) // Различие между выбранными и доступными местами
            .foregroundColor(.white)
            .cornerRadius(8)
            .shadow(color: .black.opacity(0.2), radius: 5, x: 0, y: 3)
            .onTapGesture {
                onTap()
            }
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(isSelected ? Color.green : Color.white, lineWidth: 2)
            )
    }
}
