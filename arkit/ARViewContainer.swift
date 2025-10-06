import SwiftUI
import RealityKit
import ARKit

struct ARViewContainer: UIViewRepresentable {
    func makeUIView(context: Context) -> ARView {
        let arView = ARView(frame: .zero)
        arView.automaticallyConfigureSession = true

        let config = ARWorldTrackingConfiguration()
        config.planeDetection = [.horizontal]
        config.environmentTexturing = .automatic
        arView.session.run(config)

        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            do {
                let cinemaModel = try ModelEntity.load(named: "CinemaHall")
                cinemaModel.setScale(SIMD3<Float>(repeating: 0.01), relativeTo: nil) // Масштаб под AR
                cinemaModel.position = [0, 0, -0.5] // Позиция чуть впереди

                let anchor = AnchorEntity(plane: .horizontal)
                anchor.addChild(cinemaModel)
                arView.scene.anchors.append(anchor)

                print("✅ Кинозал добавлен в сцену")
            } catch {
                print("❌ Ошибка загрузки модели: \(error)")
            }
        }

        return arView
    }

    func updateUIView(_ uiView: ARView, context: Context) {}
}
