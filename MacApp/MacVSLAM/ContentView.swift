import SwiftUI

struct ContentView: View {
    @StateObject private var vslamViewModel = VSLAMViewModel()
    @State private var showingSettings = false
    @State private var selectedPoint: SIMD3<Float>? = nil
    @State private var distanceToPoint: Float? = nil
    
    var body: some View {
        HSplitView {
            // 3D View
            VStack(spacing: 0) {
                // Toolbar
                HStack {
                    Text("VSLAM Renderer")
                        .font(.title2)
                        .bold()
                    
                    Spacer()
                    
                    Button(action: {
                        showingSettings.toggle()
                    }) {
                        Image(systemName: "gear")
                    }
                }
                .padding()
                .background(Color(NSColor.windowBackgroundColor))
                
                // 3D Scene View
                SceneViewContainer(vslamViewModel: vslamViewModel, selectedPoint: $selectedPoint, distanceToPoint: $distanceToPoint)
                    .frame(minWidth: 400, minHeight: 400)
                
                // Status bar
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Circle()
                                .fill(vslamViewModel.isServerRunning ? Color.green : Color.red)
                                .frame(width: 10, height: 10)
                            Text(vslamViewModel.isServerRunning ? "Server Running" : "Server Stopped")
                                .font(.caption)
                        }
                        
                        if vslamViewModel.isClientConnected {
                            HStack {
                                Circle()
                                    .fill(Color.blue)
                                    .frame(width: 10, height: 10)
                                Text("iPhone Connected")
                                    .font(.caption)
                            }
                        }
                        
                        Text("FPS: \(vslamViewModel.currentFPS, specifier: "%.1f")")
                            .font(.caption)
                        
                        if let distance = distanceToPoint {
                            Text("Distance: \(distance, specifier: "%.2f") m")
                                .font(.caption)
                                .foregroundColor(.blue)
                        }
                    }
                    
                    Spacer()
                    
                    Button(action: {
                        vslamViewModel.clearMap()
                    }) {
                        Label("Clear Map", systemImage: "trash")
                    }
                    .buttonStyle(.bordered)
                }
                .padding()
                .background(Color(NSColor.windowBackgroundColor))
            }
            
            // Side panel
            VStack(alignment: .leading, spacing: 16) {
                Text("Map Statistics")
                    .font(.headline)
                
                Divider()
                
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Feature Points:")
                        Spacer()
                        Text("\(vslamViewModel.featurePointCount)")
                            .bold()
                    }
                    
                    HStack {
                        Text("Planes Detected:")
                        Spacer()
                        Text("\(vslamViewModel.planeCount)")
                            .bold()
                    }
                    
                    HStack {
                        Text("Frames Received:")
                        Spacer()
                        Text("\(vslamViewModel.frameCount)")
                            .bold()
                    }
                }
                
                Divider()
                
                Text("Camera Position")
                    .font(.headline)
                
                if let position = vslamViewModel.cameraPosition {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("X: \(position.x, specifier: "%.2f") m")
                        Text("Y: \(position.y, specifier: "%.2f") m")
                        Text("Z: \(position.z, specifier: "%.2f") m")
                    }
                    .font(.system(.body, design: .monospaced))
                } else {
                    Text("No data")
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                VStack(spacing: 8) {
                    Toggle("Show Feature Points", isOn: $vslamViewModel.showFeaturePoints)
                    Toggle("Show Planes", isOn: $vslamViewModel.showPlanes)
                    Toggle("Show Camera Path", isOn: $vslamViewModel.showCameraPath)
                }
                
                Divider()
                
                if vslamViewModel.isServerRunning {
                    Button(action: {
                        vslamViewModel.stopServer()
                    }) {
                        Label("Stop Server", systemImage: "stop.circle")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.red)
                } else {
                    Button(action: {
                        vslamViewModel.startServer()
                    }) {
                        Label("Start Server", systemImage: "play.circle")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .padding()
            .frame(width: 250)
        }
        .sheet(isPresented: $showingSettings) {
            SettingsView(vslamViewModel: vslamViewModel)
        }
        .onAppear {
            vslamViewModel.startServer()
        }
        .onDisappear {
            vslamViewModel.stopServer()
        }
    }
}

struct SettingsView: View {
    @ObservedObject var vslamViewModel: VSLAMViewModel
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        VStack(spacing: 16) {
            Text("Server Settings")
                .font(.title2)
                .bold()
            
            Form {
                TextField("Port:", value: $vslamViewModel.serverPort, format: .number)
                    .frame(width: 200)
            }
            .padding()
            
            HStack {
                Button("Cancel") {
                    dismiss()
                }
                .keyboardShortcut(.cancelAction)
                
                Button("Apply") {
                    vslamViewModel.stopServer()
                    vslamViewModel.startServer()
                    dismiss()
                }
                .keyboardShortcut(.defaultAction)
            }
        }
        .padding()
        .frame(width: 300)
    }
}

#Preview {
    ContentView()
}
