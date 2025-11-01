import SwiftUI
import SceneKit
import Combine

struct SceneViewContainer: NSViewRepresentable {
    @ObservedObject var vslamViewModel: VSLAMViewModel
    @Binding var selectedPoint: SIMD3<Float>?
    @Binding var distanceToPoint: Float?
    
    func makeNSView(context: Context) -> SCNView {
        let sceneView = SCNView()
        sceneView.scene = SCNScene()
        sceneView.allowsCameraControl = true
        sceneView.autoenablesDefaultLighting = true
        sceneView.backgroundColor = NSColor.black
        
        // Setup camera
        let cameraNode = SCNNode()
        cameraNode.camera = SCNCamera()
        cameraNode.position = SCNVector3(0, 2, 5)
        cameraNode.look(at: SCNVector3(0, 0, 0))
        sceneView.scene?.rootNode.addChildNode(cameraNode)
        
        // Setup grid
        let gridNode = createGrid()
        sceneView.scene?.rootNode.addChildNode(gridNode)
        
        // Add tap gesture recognizer for distance measurement
        let tapGesture = NSClickGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleTap(_:)))
        sceneView.addGestureRecognizer(tapGesture)
        
        context.coordinator.sceneView = sceneView
        context.coordinator.setupSubscription()
        
        return sceneView
    }
    
    func updateNSView(_ nsView: SCNView, context: Context) {
        // Updates are handled through the subscription
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    private func createGrid() -> SCNNode {
        let gridNode = SCNNode()
        let gridSize: Float = 10.0
        let gridStep: Float = 0.5
        
        let gridGeometry = SCNGeometry.lineGrid(size: gridSize, step: gridStep)
        let gridMaterial = SCNMaterial()
        gridMaterial.diffuse.contents = NSColor.gray.withAlphaComponent(0.3)
        gridGeometry.materials = [gridMaterial]
        
        let grid = SCNNode(geometry: gridGeometry)
        grid.position = SCNVector3(0, 0, 0)
        gridNode.addChildNode(grid)
        
        return gridNode
    }
    
    class Coordinator: NSObject {
        var parent: SceneViewContainer
        var sceneView: SCNView?
        private var cancellables = Set<AnyCancellable>()
        
        private var featurePointsNode: SCNNode?
        private var planesNode: SCNNode?
        private var cameraPathNode: SCNNode?
        
        init(_ parent: SceneViewContainer) {
            self.parent = parent
        }
        
        func setupSubscription() {
            parent.vslamViewModel.dataUpdatePublisher
                .receive(on: DispatchQueue.main)
                .sink { [weak self] _ in
                    self?.updateScene()
                }
                .store(in: &cancellables)
        }
        
        func updateScene() {
            guard let scene = sceneView?.scene else { return }
            
            // Remove old nodes
            featurePointsNode?.removeFromParentNode()
            planesNode?.removeFromParentNode()
            cameraPathNode?.removeFromParentNode()
            
            // Add feature points
            if parent.vslamViewModel.showFeaturePoints {
                let newFeaturePointsNode = createFeaturePointsNode(parent.vslamViewModel.featurePoints)
                featurePointsNode = newFeaturePointsNode
                scene.rootNode.addChildNode(newFeaturePointsNode)
            }
            
            // Add planes
            if parent.vslamViewModel.showPlanes {
                let newPlanesNode = createPlanesNode(parent.vslamViewModel.planes)
                planesNode = newPlanesNode
                scene.rootNode.addChildNode(newPlanesNode)
            }
            
            // Add camera path
            if parent.vslamViewModel.showCameraPath {
                let newCameraPathNode = createCameraPathNode(parent.vslamViewModel.cameraPath)
                cameraPathNode = newCameraPathNode
                scene.rootNode.addChildNode(newCameraPathNode)
            }
        }
        
        private func createFeaturePointsNode(_ points: [SIMD3<Float>]) -> SCNNode {
            let node = SCNNode()
            
            for point in points {
                let sphere = SCNSphere(radius: 0.01)
                let material = SCNMaterial()
                material.diffuse.contents = NSColor.yellow
                sphere.materials = [material]
                
                let pointNode = SCNNode(geometry: sphere)
                pointNode.position = SCNVector3(point.x, point.y, point.z)
                node.addChildNode(pointNode)
            }
            
            return node
        }
        
        private func createPlanesNode(_ planes: [PlaneData]) -> SCNNode {
            let node = SCNNode()
            
            for plane in planes {
                let planeGeometry = SCNPlane(width: CGFloat(plane.extent.x), height: CGFloat(plane.extent.z))
                let material = SCNMaterial()
                material.diffuse.contents = plane.isHorizontal ? NSColor.blue.withAlphaComponent(0.3) : NSColor.green.withAlphaComponent(0.3)
                material.isDoubleSided = true
                planeGeometry.materials = [material]
                
                let planeNode = SCNNode(geometry: planeGeometry)
                
                // Apply transform
                let transform = plane.transform
                let position = SCNVector3(transform.columns.3.x, transform.columns.3.y, transform.columns.3.z)
                planeNode.position = position
                
                // Apply rotation
                if plane.isHorizontal {
                    planeNode.eulerAngles = SCNVector3(-Float.pi / 2, 0, 0)
                }
                
                node.addChildNode(planeNode)
            }
            
            return node
        }
        
        private func createCameraPathNode(_ path: [SIMD3<Float>]) -> SCNNode {
            let node = SCNNode()
            
            guard path.count > 1 else { return node }
            
            // Create line segments
            for i in 0..<(path.count - 1) {
                let start = path[i]
                let end = path[i + 1]
                
                let line = createLine(from: SCNVector3(start.x, start.y, start.z),
                                     to: SCNVector3(end.x, end.y, end.z))
                node.addChildNode(line)
            }
            
            // Add camera indicator at current position
            if let currentPos = path.last {
                let camera = SCNPyramid(width: 0.1, height: 0.1, length: 0.15)
                let material = SCNMaterial()
                material.diffuse.contents = NSColor.red
                camera.materials = [material]
                
                let cameraNode = SCNNode(geometry: camera)
                cameraNode.position = SCNVector3(currentPos.x, currentPos.y, currentPos.z)
                node.addChildNode(cameraNode)
            }
            
            return node
        }
        
        private func createLine(from start: SCNVector3, to end: SCNVector3) -> SCNNode {
            let vertices: [SCNVector3] = [start, end]
            let indices: [Int32] = [0, 1]
            
            let source = SCNGeometrySource(vertices: vertices)
            let element = SCNGeometryElement(indices: indices, primitiveType: .line)
            
            let geometry = SCNGeometry(sources: [source], elements: [element])
            let material = SCNMaterial()
            material.diffuse.contents = NSColor.cyan
            geometry.materials = [material]
            
            return SCNNode(geometry: geometry)
        }
        
        @objc func handleTap(_ gestureRecognizer: NSClickGestureRecognizer) {
            guard let sceneView = sceneView else { return }
            
            let location = gestureRecognizer.location(in: sceneView)
            let hitResults = sceneView.hitTest(location, options: [:])
            
            if let hit = hitResults.first {
                let point = hit.worldCoordinates
                let simdPoint = SIMD3<Float>(Float(point.x), Float(point.y), Float(point.z))
                parent.selectedPoint = simdPoint
                
                let distance = parent.vslamViewModel.calculateDistance(from: simdPoint)
                parent.distanceToPoint = distance
            }
        }
    }
}

// Extension to create grid geometry
extension SCNGeometry {
    static func lineGrid(size: Float, step: Float) -> SCNGeometry {
        var vertices: [SCNVector3] = []
        var indices: [Int32] = []
        
        let halfSize = size / 2
        var index: Int32 = 0
        
        // Lines parallel to X axis
        var z = -halfSize
        while z <= halfSize {
            vertices.append(SCNVector3(-halfSize, 0, z))
            vertices.append(SCNVector3(halfSize, 0, z))
            indices.append(index)
            indices.append(index + 1)
            index += 2
            z += step
        }
        
        // Lines parallel to Z axis
        var x = -halfSize
        while x <= halfSize {
            vertices.append(SCNVector3(x, 0, -halfSize))
            vertices.append(SCNVector3(x, 0, halfSize))
            indices.append(index)
            indices.append(index + 1)
            index += 2
            x += step
        }
        
        let source = SCNGeometrySource(vertices: vertices)
        let element = SCNGeometryElement(indices: indices, primitiveType: .line)
        
        return SCNGeometry(sources: [source], elements: [element])
    }
}
