# iPhone VSLAM - Real-Time Visual SLAM System

A real-time Visual Simultaneous Localization and Mapping (VSLAM) system that captures environment data from an iPhone camera and renders it dynamically on a Mac. The system supports both iPhones with and without LiDAR sensors and provides distance estimation to objects in the environment.

> 📚 **New here?** Check the [Documentation Index](DOCUMENTATION_INDEX.md) for guided navigation through all documentation.

## Quick Links
- 🚀 [Quick Start Guide](SETUP.md) - Get up and running in 5 minutes
- 🔧 [Xcode Setup Guide](XCODE_SETUP.md) - Detailed build instructions
- ❓ [FAQ](FAQ.md) - Answers to 50+ common questions
- 🐛 [Troubleshooting](TROUBLESHOOTING.md) - Solutions to common problems
- 🏗️ [Architecture](ARCHITECTURE.md) - System design and technical details

## Features

- **Real-Time 3D Mapping**: Live visualization of the environment as captured by the iPhone
- **ARKit Integration**: Leverages Apple's ARKit for robust camera tracking and feature detection
- **LiDAR Support**: Automatically uses LiDAR depth data when available (iPhone 12 Pro and later)
- **Visual-Only Mode**: Works with any ARKit-compatible iPhone (iPhone 6s and later)
- **Distance Estimation**: Click on any point in the 3D visualization to measure distance from camera
- **Network Streaming**: Low-latency streaming from iPhone to Mac over local network
- **Feature Point Visualization**: See detected visual features in 3D space
- **Plane Detection**: Automatically detects and visualizes horizontal and vertical surfaces
- **Camera Path Tracking**: Visualize the camera's trajectory through space

## System Requirements

### iPhone App
- iOS 14.0 or later
- iPhone with ARKit support (iPhone 6s or later)
- LiDAR features require iPhone 12 Pro, iPhone 13 Pro, or later

### Mac App
- macOS 11.0 (Big Sur) or later
- Mac with Apple Silicon or Intel processor

## Project Structure

```
iphone-vslam/
├── iPhoneApp/
│   └── iPhoneVSLAM/          # iOS app for camera capture and streaming
│       ├── iPhoneVSLAMApp.swift
│       ├── ContentView.swift
│       ├── ARViewModel.swift
│       ├── ARViewContainer.swift
│       ├── NetworkManager.swift
│       └── Info.plist
├── MacApp/
│   └── MacVSLAM/             # Mac app for receiving and rendering
│       ├── MacVSLAMApp.swift
│       ├── ContentView.swift
│       ├── VSLAMViewModel.swift
│       ├── MacNetworkServer.swift
│       ├── SceneViewContainer.swift
│       └── Info.plist
└── README.md
```

## Installation

### Building the iPhone App

1. Open Xcode on your Mac
2. Create a new iOS App project:
   - Product Name: `iPhoneVSLAM`
   - Interface: SwiftUI
   - Language: Swift
   - Minimum Deployment: iOS 14.0

3. Copy all files from `iPhoneApp/iPhoneVSLAM/` into your Xcode project

4. Configure the project:
   - Select your development team in Signing & Capabilities
   - Add capabilities: "Camera" and "Access WiFi Information"
   - Ensure Info.plist permissions are present

5. Build and run on your iPhone

### Building the Mac App

1. Open Xcode on your Mac
2. Create a new macOS App project:
   - Product Name: `MacVSLAM`
   - Interface: SwiftUI
   - Language: Swift
   - Minimum Deployment: macOS 11.0

3. Copy all files from `MacApp/MacVSLAM/` into your Xcode project

4. Configure network capabilities:
   - In Signing & Capabilities, add "Incoming Connections (Server)"
   - Add "Outgoing Connections (Client)"
   - These are required for the server to bind to port 8080

5. Build and run on your Mac

## Usage

### Step 1: Start the Mac Application

1. Launch the MacVSLAM app on your Mac
2. The server will automatically start listening on port 8080
3. Note your Mac's IP address (System Preferences → Network)

### Step 2: Connect iPhone to Mac

1. Ensure both devices are on the same WiFi network
2. Launch the iPhoneVSLAM app on your iPhone
3. Tap the network icon in the top-right corner
4. Enter your Mac's IP address and port (default: 8080)
5. Tap "Connect"

### Step 3: Start Mapping

1. Once connected, tap the "Stream" button on iPhone
2. Move your iPhone slowly to scan the environment
3. Watch the 3D map build in real-time on your Mac
4. Detected planes will appear as blue (horizontal) or green (vertical) surfaces
5. Yellow points represent visual features detected by the camera

### Step 4: Measure Distances

1. Click on any point in the 3D visualization on Mac
2. The distance from the current camera position will be displayed
3. Distance is shown in meters in the bottom-left status bar

## Technical Details

### iPhone App

The iPhone app uses:
- **ARKit**: For camera tracking, feature point detection, and plane detection
- **RealityKit**: For AR visualization on device
- **ARWorldTrackingConfiguration**: Main configuration for VSLAM
- **SceneReconstruction**: Automatically enabled when LiDAR is available
- **Network Framework**: For TCP streaming to Mac

Data captured per frame:
- Camera transform (4x4 matrix)
- Camera intrinsics (3x3 matrix)
- Feature points (3D positions)
- Detected planes (position, size, orientation)
- Depth data (when LiDAR available)
- Timestamp

### Mac App

The Mac app uses:
- **SceneKit**: For 3D rendering and visualization
- **Network Framework**: For TCP server to receive iPhone data
- **Combine**: For reactive data flow
- **SwiftUI**: For user interface

Visualization features:
- Feature points rendered as small yellow spheres
- Planes rendered as semi-transparent surfaces
- Camera path shown as connected line segments
- Grid floor for spatial reference
- Interactive camera controls (rotate, zoom, pan)

### Network Protocol

The system uses a simple TCP protocol:
1. **Handshake**: iPhone connects to Mac server
2. **Frame Transmission**: For each frame:
   - 4 bytes: Frame data length (UInt32, big-endian)
   - N bytes: JSON-encoded frame data
3. **Frame Rate**: Default 30 FPS (configurable)

### Distance Estimation

Distance calculation uses Euclidean distance:
```
distance = sqrt((x₂-x₁)² + (y₂-y₁)² + (z₂-z₁)²)
```

Where:
- (x₁, y₁, z₁) = Current camera position
- (x₂, y₂, z₂) = Selected point in 3D space

## Troubleshooting

### Build Error: "Multiple commands produce Info.plist"
This is a common Xcode build issue. Quick fix:
1. In Xcode: Select target → Build Phases → Copy Bundle Resources
2. Remove `Info.plist` if it appears in the list
3. Clean build folder (⇧⌘K) and rebuild

📖 **Detailed fix guide**: See [FIX_INFO_PLIST_ERROR.md](FIX_INFO_PLIST_ERROR.md)

### iPhone can't connect to Mac
- Verify both devices are on the same WiFi network
- Check Mac's firewall settings (System Preferences → Security & Privacy → Firewall)
- Try disabling VPN if active
- Verify the IP address and port are correct

### Poor tracking quality
- Ensure good lighting conditions
- Move the iPhone slowly and steadily
- Point at areas with visual texture (avoid blank walls)
- Initialize in an area with clear features

### Low frame rate
- Reduce the number of feature points being sent
- Check network bandwidth
- Close other applications on Mac
- Ensure iPhone is not overheating

### LiDAR not working
- Verify your iPhone model supports LiDAR (iPhone 12 Pro or later)
- Check that scene reconstruction is enabled in code
- Restart both apps

## Advanced Configuration

### Changing Server Port

In Mac app, open Settings and change the port number. Default is 8080.

### Adjusting Frame Rate

In `ARViewModel.swift`, modify the `frameInterval` property:
```swift
private let frameInterval: TimeInterval = 1.0 / 30.0 // 30 FPS
```

### Customizing Visualization

Toggle visibility of different elements:
- Feature Points: Toggle in Mac app sidebar
- Planes: Toggle in Mac app sidebar  
- Camera Path: Toggle in Mac app sidebar

## Performance Tips

1. **Network**: Use 5GHz WiFi for best performance
2. **Lighting**: Well-lit environments provide better tracking
3. **Movement**: Slow, steady movements yield better results
4. **Features**: Textured environments track better than plain surfaces
5. **Distance**: Stay within 10 meters of Mac for reliable connection

## Known Limitations

- No support for multi-device sessions (single iPhone at a time)
- No persistent map saving/loading
- Network streaming requires local WiFi (no internet streaming)
- Maximum effective range depends on WiFi quality
- Frame rate may vary based on scene complexity

## Future Improvements

- [ ] Map persistence (save/load maps)
- [ ] Multi-device support
- [ ] Point cloud export
- [ ] Mesh reconstruction visualization
- [ ] Object detection and labeling
- [ ] AR annotations
- [ ] Cloud streaming support
- [ ] Recording and playback

## License

MIT License - See LICENSE file for details

## Contributing

Contributions are welcome! Please feel free to submit pull requests or open issues for bugs and feature requests.

## Acknowledgments

- Built with Apple's ARKit framework
- Uses SceneKit for 3D rendering
- Network communication via Apple's Network framework