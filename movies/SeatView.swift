import SwiftUICore
import SwiftUI

struct SeatView: View {
    let seat: String
    let isSelected: Bool
    let isOccupied: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(seat)
                .font(.caption)
                .fontWeight(.bold)
                .foregroundColor(isOccupied ? .white : (isSelected ? .white : .black))
                .frame(width: 40, height: 40)
                .background(isOccupied ? Color.gray : (isSelected ? Color.green : Color.white))
                .cornerRadius(8)
        }
        .disabled(isOccupied) 
    }
}
