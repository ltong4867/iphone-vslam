import Foundation
import ARKit
import RealityKit
import Combine

class ARViewModel: NSObject, ObservableObject {
    @Published var statusText: String = "Initializing..."
    @Published var isConnected: Bool = false
    @Published var isStreaming: Bool = false
    @Published var hasLiDAR: Bool = false
    @Published var trackingStateDescription: String = "Unknown"
    @Published var isARSessionReady: Bool = false
    
    private var arView: ARView?
    private var arSession: ARSession?
    private var networkManager: NetworkManager?
    private var lastFrameTime: TimeInterval = 0
    private let frameInterval: TimeInterval = 1.0 / 30.0 // 30 FPS
    
    override init() {
        super.init()
        checkLiDARAvailability()
    }
    
    func setupARView(_ arView: ARView) {
        self.arView = arView
        self.arSession = arView.session
        arView.session.delegate = self
        
        // Start AR session asynchronously to avoid blocking UI
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            
            // Configure AR session
            let configuration = ARWorldTrackingConfiguration()
            
            // Enable scene depth if LiDAR is available
            if ARWorldTrackingConfiguration.supportsSceneReconstruction(.mesh) {
                configuration.sceneReconstruction = .mesh
                DispatchQueue.main.async {
                    self.hasLiDAR = true
                    self.statusText = "LiDAR enabled"
                }
            } else {
                DispatchQueue.main.async {
                    self.hasLiDAR = false
                    self.statusText = "Visual tracking only"
                }
            }
            
            // Enable plane detection
            configuration.planeDetection = [.horizontal, .vertical]
            
            // Run the session
            arView.session.run(configuration)
            
            // Update UI on main thread
            DispatchQueue.main.async {
                self.isARSessionReady = true
                self.statusText = self.hasLiDAR ? "Ready with LiDAR" : "Ready"
            }
        }
    }
    
    func checkLiDARAvailability() {
        hasLiDAR = ARWorldTrackingConfiguration.supportsSceneReconstruction(.mesh)
    }
    
    func connect(to host: String, port: UInt16) {
        networkManager = NetworkManager(host: host, port: port)
        networkManager?.connect { [weak self] success in
            DispatchQueue.main.async {
                self?.isConnected = success
                if success {
                    self?.statusText = "Connected to Mac"
                    self?.isStreaming = true
                } else {
                    self?.statusText = "Connection failed"
                }
            }
        }
    }
    
    func disconnect() {
        networkManager?.disconnect()
        isConnected = false
        isStreaming = false
        statusText = "Disconnected"
    }
    
    func toggleStreaming() {
        isStreaming.toggle()
        statusText = isStreaming ? "Streaming active" : "Streaming paused"
    }
    
    func resetTracking() {
        guard let arView = arView else { return }
        let configuration = ARWorldTrackingConfiguration()
        
        if hasLiDAR {
            configuration.sceneReconstruction = .mesh
        }
        
        configuration.planeDetection = [.horizontal, .vertical]
        arView.session.run(configuration, options: [.resetTracking, .removeExistingAnchors])
        statusText = "Tracking reset"
    }
}

// MARK: - ARSessionDelegate
extension ARViewModel: ARSessionDelegate {
    func session(_ session: ARSession, didUpdate frame: ARFrame) {
        let currentTime = frame.timestamp
        
        // Throttle frame rate
        guard currentTime - lastFrameTime >= frameInterval else { return }
        lastFrameTime = currentTime
        
        // Update tracking state only if changed to avoid unnecessary UI updates
        let newTrackingState = getTrackingStateDescription(frame.camera.trackingState)
        if newTrackingState != trackingStateDescription {
            DispatchQueue.main.async { [weak self] in
                self?.trackingStateDescription = newTrackingState
            }
        }
        
        // Only process and send frame data if actually streaming and connected
        guard isStreaming, isConnected, let networkManager = networkManager else { return }
        
        // Extract frame data synchronously (ARFrame is not thread-safe)
        // but do JSON serialization on background thread to avoid blocking
        let frameData = prepareFrameData(frame)
        
        // Send data on background thread
        DispatchQueue.global(qos: .userInitiated).async {
            networkManager.sendFrameData(frameData)
        }
    }
    
    private func getTrackingStateDescription(_ state: ARCamera.TrackingState) -> String {
        switch state {
        case .normal:
            return "Normal"
        case .notAvailable:
            return "Not Available"
        case .limited(let reason):
            switch reason {
            case .excessiveMotion:
                return "Limited: Excessive Motion"
            case .insufficientFeatures:
                return "Limited: Insufficient Features"
            case .initializing:
                return "Initializing"
            case .relocalizing:
                return "Relocalizing"
            @unknown default:
                return "Limited: Unknown"
            }
        }
    }
    
    private func prepareFrameData(_ frame: ARFrame) -> Data {
        var dataDict: [String: Any] = [:]
        
        // Camera transform
        let transform = frame.camera.transform
        dataDict["transform"] = [
            transform.columns.0,
            transform.columns.1,
            transform.columns.2,
            transform.columns.3
        ].flatMap { [$0.x, $0.y, $0.z, $0.w] }
        
        // Camera intrinsics
        let intrinsics = frame.camera.intrinsics
        dataDict["intrinsics"] = [
            intrinsics.columns.0,
            intrinsics.columns.1,
            intrinsics.columns.2
        ].flatMap { [$0.x, $0.y, $0.z] }
        
        // Image resolution
        dataDict["imageResolution"] = [
            "width": frame.camera.imageResolution.width,
            "height": frame.camera.imageResolution.height
        ]
        
        // Feature points
        if let rawFeaturePoints = frame.rawFeaturePoints {
            let points = rawFeaturePoints.points.map { point in
                ["x": point.x, "y": point.y, "z": point.z]
            }
            dataDict["featurePoints"] = points
        }
        
        // Depth data if available (LiDAR)
        if let depthData = frame.sceneDepth {
            dataDict["hasDepth"] = true
            // In a real implementation, we'd compress and send depth map
            // For now, just include a flag
        } else {
            dataDict["hasDepth"] = false
        }
        
        // Anchors (planes)
        let anchors = frame.anchors.compactMap { anchor -> [String: Any]? in
            if let planeAnchor = anchor as? ARPlaneAnchor {
                return [
                    "type": "plane",
                    "identifier": planeAnchor.identifier.uuidString,
                    "transform": [
                        planeAnchor.transform.columns.0,
                        planeAnchor.transform.columns.1,
                        planeAnchor.transform.columns.2,
                        planeAnchor.transform.columns.3
                    ].flatMap { [$0.x, $0.y, $0.z, $0.w] },
                    "center": ["x": planeAnchor.center.x, "y": planeAnchor.center.y, "z": planeAnchor.center.z],
                    "extent": ["x": planeAnchor.extent.x, "y": planeAnchor.extent.y, "z": planeAnchor.extent.z],
                    "alignment": planeAnchor.alignment == .horizontal ? "horizontal" : "vertical"
                ]
            }
            return nil
        }
        dataDict["anchors"] = anchors
        
        // Timestamp
        dataDict["timestamp"] = frame.timestamp
        
        // Convert to JSON data
        do {
            let jsonData = try JSONSerialization.data(withJSONObject: dataDict, options: [])
            return jsonData
        } catch {
            print("Error serializing frame data: \(error)")
            return Data()
        }
    }
}
