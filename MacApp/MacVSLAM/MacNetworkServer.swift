import Foundation
import Network

class MacNetworkServer {
    private var listener: NWListener?
    private var connection: NWConnection?
    private let port: UInt16
    private let queue = DispatchQueue(label: "com.vslam.macserver")
    
    var onClientConnected: (() -> Void)?
    var onClientDisconnected: (() -> Void)?
    var onFrameDataReceived: ((Data) -> Void)?
    
    init(port: UInt16) {
        self.port = port
    }
    
    func startServer(completion: @escaping (Bool) -> Void) {
        do {
            let port = NWEndpoint.Port(rawValue: self.port)!
            listener = try NWListener(using: .tcp, on: port)
            
            listener?.stateUpdateHandler = { state in
                switch state {
                case .ready:
                    print("Server listening on port \(self.port)")
                    completion(true)
                case .failed(let error):
                    print("Server failed: \(error)")
                    completion(false)
                default:
                    break
                }
            }
            
            listener?.newConnectionHandler = { [weak self] newConnection in
                print("New connection received")
                self?.connection?.cancel()
                self?.connection = newConnection
                self?.setupConnection(newConnection)
            }
            
            listener?.start(queue: queue)
        } catch {
            print("Failed to create listener: \(error)")
            completion(false)
        }
    }
    
    func stopServer() {
        connection?.cancel()
        listener?.cancel()
        connection = nil
        listener = nil
    }
    
    private func setupConnection(_ connection: NWConnection) {
        connection.stateUpdateHandler = { [weak self] state in
            switch state {
            case .ready:
                print("Client connected")
                self?.onClientConnected?()
                self?.receiveData(on: connection)
            case .failed(let error):
                print("Connection failed: \(error)")
                self?.onClientDisconnected?()
            case .cancelled:
                print("Connection cancelled")
                self?.onClientDisconnected?()
            default:
                break
            }
        }
        
        connection.start(queue: queue)
    }
    
    private func receiveData(on connection: NWConnection) {
        // First, receive the length (4 bytes)
        connection.receive(minimumIncompleteLength: 4, maximumLength: 4) { [weak self] data, _, isComplete, error in
            if let error = error {
                print("Error receiving length: \(error)")
                return
            }
            
            guard let data = data, data.count == 4 else {
                if !isComplete {
                    self?.receiveData(on: connection)
                }
                return
            }
            
            // Parse length
            let length = data.withUnsafeBytes { $0.load(as: UInt32.self).bigEndian }
            
            // Receive the actual data
            connection.receive(minimumIncompleteLength: Int(length), maximumLength: Int(length)) { [weak self] frameData, _, isComplete, error in
                if let error = error {
                    print("Error receiving data: \(error)")
                    return
                }
                
                if let frameData = frameData {
                    self?.onFrameDataReceived?(frameData)
                }
                
                // Continue receiving
                if !isComplete {
                    self?.receiveData(on: connection)
                }
            }
        }
    }
}
