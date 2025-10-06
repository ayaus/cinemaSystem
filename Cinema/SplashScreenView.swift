import SwiftUI

struct SplashScreenView: View {
    @Binding var isFinished: Bool
    @State private var lightX: CGFloat = -300
    @State private var textOpacity: Double = 0
    @State private var textGlow: Bool = false

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            Circle()
                .fill(
                    RadialGradient(
                        gradient: Gradient(colors: [Color.white.opacity(0.9), Color.clear]),
                        center: .center,
                        startRadius: 0,
                        endRadius: 250
                    )
                )
                .frame(width: 500, height: 500)
                .offset(x: lightX)
                .blendMode(.screen)
                .blur(radius: 10)
                .animation(.easeInOut(duration: 2.5), value: lightX)

            Text("CINEMA SYSTEM")
                .font(.system(size: 36, weight: .heavy, design: .rounded))
                .foregroundColor(.white)
                .opacity(textOpacity)
                .shadow(color: textGlow ? Color.white.opacity(0.8) : Color.white.opacity(0.3), radius: 20, x: 0, y: 0)
                .animation(.easeInOut(duration: 1.0), value: textGlow) // ❗️без repeatForever
        }
        .onAppear {
            withAnimation {
                lightX = 0
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                withAnimation(.easeIn(duration: 1.2)) {
                    textOpacity = 1.0
                    textGlow = true
                }
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 3.5) {
                print("✅ Завершение splash → переход")
                isFinished = true
            }
        }
    }
}
