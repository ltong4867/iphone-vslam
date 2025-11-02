import SwiftUI

struct ContentView: View {
    @StateObject private var arViewModel = ARViewModel()
    @State private var showingConnectionSheet = false
    
    var body: some View {
        ZStack {
            ARViewContainer(arViewModel: arViewModel)
                .edgesIgnoringSafeArea(.all)
            
            // Loading indicator while AR initializes
            if !arViewModel.isARSessionReady {
                VStack(spacing: 20) {
                    ProgressView()
                        .scaleEffect(1.5)
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    Text("Initializing AR Session...")
                        .font(.headline)
                        .foregroundColor(.white)
                    Text(arViewModel.statusText)
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.8))
                }
                .padding(40)
                .background(Color.black.opacity(0.7))
                .cornerRadius(20)
            }
            
            VStack {
                // Status bar at top
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("VSLAM Status")
                            .font(.headline)
                            .foregroundColor(.white)
                        Text(arViewModel.statusText)
                            .font(.caption)
                            .foregroundColor(.white)
                        if arViewModel.isConnected {
                            Text("Connected to Mac")
                                .font(.caption)
                                .foregroundColor(.green)
                        } else {
                            Text("Not connected")
                                .font(.caption)
                                .foregroundColor(.red)
                        }
                    }
                    Spacer()
                    Button(action: {
                        showingConnectionSheet = true
                    }) {
                        Image(systemName: "network")
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.blue.opacity(0.7))
                            .clipShape(Circle())
                    }
                    .disabled(!arViewModel.isARSessionReady)
                    .opacity(arViewModel.isARSessionReady ? 1.0 : 0.5)
                }
                .padding()
                .background(Color.black.opacity(0.5))
                
                Spacer()
                
                // Controls at bottom
                HStack(spacing: 20) {
                    Button(action: {
                        arViewModel.resetTracking()
                    }) {
                        VStack {
                            Image(systemName: "arrow.counterclockwise")
                                .font(.title)
                            Text("Reset")
                                .font(.caption)
                        }
                        .foregroundColor(.white)
                        .padding()
                        .background(Color.black.opacity(0.7))
                        .cornerRadius(10)
                    }
                    .disabled(!arViewModel.isARSessionReady)
                    .opacity(arViewModel.isARSessionReady ? 1.0 : 0.5)
                    
                    Button(action: {
                        arViewModel.toggleStreaming()
                    }) {
                        VStack {
                            Image(systemName: arViewModel.isStreaming ? "pause.circle.fill" : "play.circle.fill")
                                .font(.title)
                            Text(arViewModel.isStreaming ? "Pause" : "Stream")
                                .font(.caption)
                        }
                        .foregroundColor(.white)
                        .padding()
                        .background(arViewModel.isStreaming ? Color.orange.opacity(0.7) : Color.green.opacity(0.7))
                        .cornerRadius(10)
                    }
                    .disabled(!arViewModel.isARSessionReady)
                    .opacity(arViewModel.isARSessionReady ? 1.0 : 0.5)
                }
                .padding()
            }
        }
        .sheet(isPresented: $showingConnectionSheet) {
            ConnectionView(arViewModel: arViewModel)
        }
    }
}

struct ConnectionView: View {
    @ObservedObject var arViewModel: ARViewModel
    @Environment(\.dismiss) var dismiss
    @State private var serverIP: String = "192.168.1.100"
    @State private var serverPort: String = "8080"
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Server Connection")) {
                    TextField("Server IP", text: $serverIP)
                        .keyboardType(.decimalPad)
                    TextField("Port", text: $serverPort)
                        .keyboardType(.numberPad)
                }
                
                Section {
                    Button(action: {
                        if let port = UInt16(serverPort) {
                            arViewModel.connect(to: serverIP, port: port)
                            dismiss()
                        }
                    }) {
                        Text("Connect")
                            .frame(maxWidth: .infinity)
                            .foregroundColor(.blue)
                    }
                    
                    if arViewModel.isConnected {
                        Button(action: {
                            arViewModel.disconnect()
                            dismiss()
                        }) {
                            Text("Disconnect")
                                .frame(maxWidth: .infinity)
                                .foregroundColor(.red)
                        }
                    }
                }
                
                Section(header: Text("Device Info")) {
                    Text("LiDAR Available: \(arViewModel.hasLiDAR ? "Yes" : "No")")
                    Text("Tracking State: \(arViewModel.trackingStateDescription)")
                }
            }
            .navigationTitle("Connection Settings")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
