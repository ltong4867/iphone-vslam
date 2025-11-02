import SwiftUI
import RealityKit
import ARKit

struct ARViewContainer: UIViewRepresentable {
    let arViewModel: ARViewModel
    
    func makeUIView(context: Context) -> ARView {
        // Create ARView with minimal initial setup
        let arView = ARView(frame: .zero)
        
        // Defer AR session setup to avoid blocking main thread
        DispatchQueue.main.async {
            arViewModel.setupARView(arView)
        }
        
        return arView
    }
    
    func updateUIView(_ uiView: ARView, context: Context) {}
}
