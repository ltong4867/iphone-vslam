import Foundation
import Combine
import simd

class VSLAMViewModel: ObservableObject {
    @Published var isServerRunning: Bool = false
    @Published var isClientConnected: Bool = false
    @Published var featurePointCount: Int = 0
    @Published var planeCount: Int = 0
    @Published var frameCount: Int = 0
    @Published var currentFPS: Double = 0.0
    @Published var cameraPosition: SIMD3<Float>? = nil
    @Published var serverPort: UInt16 = 8080
    
    @Published var showFeaturePoints: Bool = true
    @Published var showPlanes: Bool = true
    @Published var showCameraPath: Bool = true
    
    // VSLAM data
    var featurePoints: [SIMD3<Float>] = []
    var planes: [PlaneData] = []
    var cameraPath: [SIMD3<Float>] = []
    var cameraTransform: simd_float4x4? = nil
    
    private var networkServer: MacNetworkServer?
    private var fpsTimer: Timer?
    private var lastFrameCount: Int = 0
    private var lastFPSUpdate: Date = Date()
    
    private let dataUpdateSubject = PassthroughSubject<Void, Never>()
    var dataUpdatePublisher: AnyPublisher<Void, Never> {
        dataUpdateSubject.eraseToAnyPublisher()
    }
    
    func startServer() {
        networkServer = MacNetworkServer(port: serverPort)
        networkServer?.startServer { [weak self] success in
            DispatchQueue.main.async {
                self?.isServerRunning = success
            }
        }
        
        networkServer?.onClientConnected = { [weak self] in
            DispatchQueue.main.async {
                self?.isClientConnected = true
            }
        }
        
        networkServer?.onClientDisconnected = { [weak self] in
            DispatchQueue.main.async {
                self?.isClientConnected = false
            }
        }
        
        networkServer?.onFrameDataReceived = { [weak self] data in
            self?.processFrameData(data)
        }
        
        startFPSTimer()
    }
    
    func stopServer() {
        networkServer?.stopServer()
        isServerRunning = false
        isClientConnected = false
        stopFPSTimer()
    }
    
    func clearMap() {
        featurePoints.removeAll()
        planes.removeAll()
        cameraPath.removeAll()
        featurePointCount = 0
        planeCount = 0
        frameCount = 0
        cameraPosition = nil
        dataUpdateSubject.send()
    }
    
    private func startFPSTimer() {
        fpsTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            let now = Date()
            let elapsed = now.timeIntervalSince(self.lastFPSUpdate)
            let frames = self.frameCount - self.lastFrameCount
            self.currentFPS = Double(frames) / elapsed
            self.lastFrameCount = self.frameCount
            self.lastFPSUpdate = now
        }
    }
    
    private func stopFPSTimer() {
        fpsTimer?.invalidate()
        fpsTimer = nil
    }
    
    private func processFrameData(_ data: Data) {
        do {
            guard let json = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any] else {
                return
            }
            
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                
                // Update frame count
                self.frameCount += 1
                
                // Extract camera transform
                if let transformArray = json["transform"] as? [Float], transformArray.count == 16 {
                    let transform = simd_float4x4(
                        SIMD4<Float>(transformArray[0], transformArray[1], transformArray[2], transformArray[3]),
                        SIMD4<Float>(transformArray[4], transformArray[5], transformArray[6], transformArray[7]),
                        SIMD4<Float>(transformArray[8], transformArray[9], transformArray[10], transformArray[11]),
                        SIMD4<Float>(transformArray[12], transformArray[13], transformArray[14], transformArray[15])
                    )
                    
                    self.cameraTransform = transform
                    let position = SIMD3<Float>(transform.columns.3.x, transform.columns.3.y, transform.columns.3.z)
                    self.cameraPosition = position
                    
                    // Add to camera path (limit to last 100 positions)
                    self.cameraPath.append(position)
                    if self.cameraPath.count > 100 {
                        self.cameraPath.removeFirst()
                    }
                }
                
                // Extract feature points
                if let featurePointsArray = json["featurePoints"] as? [[String: Float]] {
                    self.featurePoints = featurePointsArray.compactMap { point in
                        guard let x = point["x"], let y = point["y"], let z = point["z"] else {
                            return nil
                        }
                        return SIMD3<Float>(x, y, z)
                    }
                    self.featurePointCount = self.featurePoints.count
                }
                
                // Extract planes
                if let anchorsArray = json["anchors"] as? [[String: Any]] {
                    self.planes = anchorsArray.compactMap { anchor in
                        guard anchor["type"] as? String == "plane",
                              let identifier = anchor["identifier"] as? String,
                              let transformArray = anchor["transform"] as? [Float],
                              transformArray.count == 16,
                              let centerDict = anchor["center"] as? [String: Float],
                              let extentDict = anchor["extent"] as? [String: Float],
                              let alignment = anchor["alignment"] as? String else {
                            return nil
                        }
                        
                        let transform = simd_float4x4(
                            SIMD4<Float>(transformArray[0], transformArray[1], transformArray[2], transformArray[3]),
                            SIMD4<Float>(transformArray[4], transformArray[5], transformArray[6], transformArray[7]),
                            SIMD4<Float>(transformArray[8], transformArray[9], transformArray[10], transformArray[11]),
                            SIMD4<Float>(transformArray[12], transformArray[13], transformArray[14], transformArray[15])
                        )
                        
                        let center = SIMD3<Float>(centerDict["x"] ?? 0, centerDict["y"] ?? 0, centerDict["z"] ?? 0)
                        let extent = SIMD3<Float>(extentDict["x"] ?? 0, extentDict["y"] ?? 0, extentDict["z"] ?? 0)
                        
                        return PlaneData(
                            identifier: identifier,
                            transform: transform,
                            center: center,
                            extent: extent,
                            isHorizontal: alignment == "horizontal"
                        )
                    }
                    self.planeCount = self.planes.count
                }
                
                // Notify scene to update
                self.dataUpdateSubject.send()
            }
        } catch {
            print("Error processing frame data: \(error)")
        }
    }
    
    func calculateDistance(from point: SIMD3<Float>) -> Float {
        guard let cameraPos = cameraPosition else { return 0.0 }
        let diff = point - cameraPos
        return sqrt(diff.x * diff.x + diff.y * diff.y + diff.z * diff.z)
    }
}

struct PlaneData: Identifiable {
    let id = UUID()
    let identifier: String
    let transform: simd_float4x4
    let center: SIMD3<Float>
    let extent: SIMD3<Float>
    let isHorizontal: Bool
}
