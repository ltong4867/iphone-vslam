import Foundation
import Network

class NetworkManager {
    private var connection: NWConnection?
    private let host: String
    private let port: UInt16
    private let queue = DispatchQueue(label: "com.vslam.network")
    
    init(host: String, port: UInt16) {
        self.host = host
        self.port = port
    }
    
    func connect(completion: @escaping (Bool) -> Void) {
        let host = NWEndpoint.Host(host)
        let port = NWEndpoint.Port(rawValue: self.port)!
        
        connection = NWConnection(host: host, port: port, using: .tcp)
        
        connection?.stateUpdateHandler = { [weak self] state in
            switch state {
            case .ready:
                print("Connected to server")
                completion(true)
            case .failed(let error):
                print("Connection failed: \(error)")
                completion(false)
            case .waiting(let error):
                print("Connection waiting: \(error)")
            default:
                break
            }
        }
        
        connection?.start(queue: queue)
    }
    
    func disconnect() {
        connection?.cancel()
        connection = nil
    }
    
    func sendFrameData(_ data: Data) {
        guard let connection = connection, connection.state == .ready else {
            return
        }
        
        // Send data length first (4 bytes)
        var length = UInt32(data.count).bigEndian
        let lengthData = Data(bytes: &length, count: MemoryLayout<UInt32>.size)
        
        connection.send(content: lengthData, completion: .contentProcessed { error in
            if let error = error {
                print("Error sending length: \(error)")
                return
            }
            
            // Then send the actual data
            connection.send(content: data, completion: .contentProcessed { error in
                if let error = error {
                    print("Error sending data: \(error)")
                }
            })
        })
    }
}
