# Quick Setup Guide

## Prerequisites
- Mac running macOS 11.0 or later
- iPhone running iOS 14.0 or later with ARKit support
- Xcode 13.0 or later
- Both devices on the same WiFi network

## Setup Steps

### 1. Clone the Repository
```bash
git clone https://github.com/ltong4867/iphone-vslam.git
cd iphone-vslam
```

### 2. Build iPhone App

1. Open Xcode
2. File → New → Project
3. Choose "iOS App"
4. Configure:
   - Product Name: `iPhoneVSLAM`
   - Interface: SwiftUI
   - Language: Swift
   - Minimum iOS: 14.0

5. Copy all Swift files from `iPhoneApp/iPhoneVSLAM/` to your project:
   - iPhoneVSLAMApp.swift
   - ContentView.swift
   - ARViewModel.swift
   - ARViewContainer.swift
   - NetworkManager.swift

6. Replace Info.plist with the one from `iPhoneApp/iPhoneVSLAM/Info.plist`

7. In Project Settings:
   - Select your Team in "Signing & Capabilities"
   - Add capability: "Access WiFi Information"

8. Connect your iPhone via cable
9. Select your iPhone as the build target
10. Click Run (⌘R)

### 3. Build Mac App

1. In Xcode, File → New → Project
2. Choose "macOS App"
3. Configure:
   - Product Name: `MacVSLAM`
   - Interface: SwiftUI
   - Language: Swift
   - Minimum macOS: 11.0

4. Copy all Swift files from `MacApp/MacVSLAM/` to your project:
   - MacVSLAMApp.swift
   - ContentView.swift
   - VSLAMViewModel.swift
   - MacNetworkServer.swift
   - SceneViewContainer.swift

5. Replace Info.plist with the one from `MacApp/MacVSLAM/Info.plist`

6. Select "My Mac" as the build target
7. Click Run (⌘R)

### 4. Connect and Use

1. Start the Mac app - it will show "Server Running"

2. Find your Mac's IP address:
   - Open System Preferences → Network
   - Note the IP address (e.g., 192.168.1.100)

3. On iPhone app:
   - Tap the network icon (top right)
   - Enter Mac's IP address
   - Enter port: 8080
   - Tap "Connect"

4. Start scanning:
   - Tap "Stream" button
   - Move iPhone slowly to map the environment
   - Watch the 3D visualization appear on Mac

5. Measure distances:
   - Click any point in the Mac 3D view
   - Distance will display in the status bar

## Tips for Best Results

1. **Good Lighting**: Ensure the area is well-lit
2. **Slow Movement**: Move the iPhone slowly and steadily
3. **Textured Surfaces**: Point at areas with visual detail
4. **Stable WiFi**: Use 5GHz WiFi for best performance
5. **Initialize First**: Let the app track the environment before moving

## Troubleshooting

**Can't connect?**
- Ensure both devices are on the same WiFi
- Check Mac firewall settings
- Verify IP address is correct

**Poor tracking?**
- Improve lighting
- Move slower
- Point at textured surfaces
- Reset tracking with the Reset button

**Low FPS?**
- Check WiFi signal strength
- Close other apps
- Reduce distance between devices

## Next Steps

Once connected and mapping:
- Toggle feature points, planes, and camera path in Mac app sidebar
- Click on points to measure distances
- Use the Reset button to start a new map
- Use Clear Map to remove all accumulated data

Enjoy mapping your environment in 3D!
