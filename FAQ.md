# Frequently Asked Questions (FAQ)

## General Questions

### Q: What is VSLAM?
**A:** VSLAM (Visual Simultaneous Localization and Mapping) is a technology that allows a device to build a map of an unknown environment while simultaneously tracking its position within that map, using only visual sensors (cameras) and optionally depth sensors (LiDAR).

### Q: Do I need an iPhone with LiDAR to use this?
**A:** No! The system works with any iPhone that supports ARKit (iPhone 6s or later). However, iPhones with LiDAR (iPhone 12 Pro and later) provide enhanced accuracy and better performance in low-light conditions.

### Q: Can I use this over the internet?
**A:** Not currently. Both devices must be on the same local WiFi network. Internet streaming is not supported in this version.

### Q: Is this free to use?
**A:** Yes! This project is open-source and released under the MIT License. You're free to use, modify, and distribute it.

---

## Setup and Installation

### Q: What are the minimum requirements?
**A:** 
- iPhone: iOS 14.0+, ARKit-compatible device
- Mac: macOS 11.0+ (Big Sur or later)
- Xcode: 13.0 or later
- Same WiFi network for both devices

### Q: How do I install this on my devices?
**A:** Follow the detailed steps in `XCODE_SETUP.md`. You'll need to:
1. Create Xcode projects for both iPhone and Mac
2. Copy the Swift source files
3. Configure signing with your Apple Developer account
4. Build and run on your devices

### Q: Do I need a paid Apple Developer account?
**A:** No, a free Apple Developer account is sufficient for personal development and testing on your own devices.

### Q: The iPhone app won't install. What should I do?
**A:** 
1. Check that you've selected a valid Team in Signing & Capabilities
2. Trust your developer certificate on iPhone: Settings → General → VPN & Device Management
3. Ensure your device is registered in your Apple Developer account
4. Try cleaning the build folder (⇧⌘K) and rebuilding

### Q: I get "Multiple commands produce Info.plist" error when building. How do I fix it?
**A:** This occurs when Info.plist is accidentally added to the Copy Bundle Resources build phase. To fix:
1. In Xcode, select your project in the navigator
2. Select the target (iPhoneVSLAM or MacVSLAM)
3. Go to **Build Phases** tab
4. Expand **Copy Bundle Resources**
5. If you see `Info.plist` listed, select it and click the **-** (minus) button to remove it
6. Clean build folder (⇧⌘K) and rebuild

Info.plist should NOT be in Copy Bundle Resources because Xcode automatically processes it. Having it in both places causes a conflict.

---

## Connection Issues

### Q: The iPhone can't connect to the Mac. Help!
**A:** Check these common issues:
1. **Same Network**: Ensure both devices are on the same WiFi network
2. **IP Address**: Verify you're using the correct Mac IP address
3. **Firewall**: Check Mac's firewall settings (System Preferences → Security & Privacy → Firewall)
4. **Port**: Default is 8080; ensure nothing else is using this port
5. **VPN**: Disable VPN if active on either device

### Q: How do I find my Mac's IP address?
**A:** Several methods:
- System Preferences → Network → Select active connection
- Terminal: `ifconfig | grep "inet " | grep -v 127.0.0.1`
- The IP will look like 192.168.x.x or 10.0.x.x

### Q: What if my WiFi network has AP isolation enabled?
**A:** AP (Access Point) isolation prevents devices from communicating with each other. You'll need to:
- Disable AP isolation in your router settings, OR
- Use a different network, OR
- Connect both devices via USB to your Mac and use a USB networking solution

### Q: Can I use a different port instead of 8080?
**A:** Yes! In the Mac app, tap the Settings icon and change the port. Make sure to use the same port when connecting from the iPhone.

---

## Performance and Quality

### Q: The frame rate is very low. How can I improve it?
**A:**
1. **Use 5GHz WiFi**: Much faster than 2.4GHz
2. **Reduce Distance**: Stay within 10 meters of the Mac
3. **Close Other Apps**: Free up resources on both devices
4. **Check Network**: Ensure strong WiFi signal
5. **Reduce Scene Complexity**: Fewer features to track

### Q: The tracking is poor. What's wrong?
**A:**
1. **Lighting**: Ensure good, even lighting
2. **Movement**: Move slowly and steadily
3. **Features**: Point at textured surfaces (not blank walls)
4. **Initialization**: Start in a well-lit area with clear features

### Q: How accurate are the distance measurements?
**A:**
- **With LiDAR**: ±1-2 cm at 5 meters
- **Without LiDAR**: ±5-10 cm at 5 meters
- Accuracy decreases with distance and poor tracking conditions

### Q: Why do I see fewer feature points than expected?
**A:** Feature points depend on:
- Scene texture (more texture = more features)
- Lighting conditions
- Camera capabilities
- ARKit's feature detection algorithms
- With/without LiDAR

---

## Usage Questions

### Q: How do I measure the distance to an object?
**A:**
1. Use iPhone to map the environment including the object
2. On Mac, click directly on the object in the 3D view
3. The distance appears in the status bar at the bottom

### Q: Can I save the map for later?
**A:** Not in the current version. Map persistence (save/load) is a planned future feature.

### Q: Can I export the 3D data?
**A:** Not currently. Point cloud export is planned for a future release.

### Q: Can I use multiple iPhones simultaneously?
**A:** Not in the current version. Only one iPhone can connect at a time.

### Q: The camera path is getting cluttered. Can I clear it?
**A:** Yes! Use the "Clear Map" button in the Mac app to remove all accumulated data and start fresh.

### Q: Can I take screenshots of the 3D visualization?
**A:** Yes! Use macOS's standard screenshot tools (⌘⇧3 for full screen or ⌘⇧4 for selection).

---

## Technical Questions

### Q: What data is being transmitted?
**A:** Each frame includes:
- Camera position and orientation (4x4 transform matrix)
- Camera intrinsics (focal length, optical center)
- Feature points (3D positions)
- Detected planes (position, size, orientation)
- Depth data flag (LiDAR availability)
- Timestamp

### Q: Is the data encrypted?
**A:** No. Data is sent over plain TCP. Since it's on a local network and contains no sensitive information, encryption was not implemented. If you need encryption, consider implementing TLS.

### Q: How much bandwidth does this use?
**A:** Typically 1-5 MB/s, depending on scene complexity. With many features, it can peak at 10 MB/s.

### Q: What coordinate system is used?
**A:** ARKit world coordinates:
- Origin: First tracked position
- X-axis: Right, Y-axis: Up, Z-axis: Forward (negative)
- Units: Meters

### Q: Why Swift instead of other languages?
**A:** Swift is the native language for iOS and macOS development, providing:
- Best performance with ARKit and SceneKit
- Direct access to Apple frameworks
- Type safety and modern language features
- Native UI integration with SwiftUI

### Q: Can I port this to Android or Windows?
**A:** The iPhone app requires ARKit (Apple-exclusive). However, you could:
- Port the Mac receiver to Windows/Linux
- Create an Android client using ARCore
- Use cross-platform 3D rendering (Unity, Unreal Engine)

---

## Troubleshooting

### Q: The app crashes on launch. What should I check?
**A:**
1. Check Xcode console for error messages
2. Verify all source files are added to the target
3. Ensure Info.plist has required permissions
4. Check minimum deployment target is correct
5. Clean build folder and rebuild

### Q: "Cannot find module 'RealityKit'" error
**A:** Ensure:
- Deployment target is iOS 14.0 or later
- You're building for a real device (not simulator for some features)
- The module is correctly imported

### Q: Feature points appear but planes don't
**A:**
- Point at flat surfaces (floor, walls, tables)
- Move the iPhone slowly over the surface
- Plane detection can take 2-5 seconds
- Ensure good lighting and texture

### Q: The Mac app shows "Server Running" but iPhone can't connect
**A:**
1. Verify the IP address is correct
2. Check Mac firewall settings
3. Try pinging the Mac from another device
4. Restart both apps
5. Try a different port

### Q: Getting "Address already in use" error on Mac
**A:** Another application is using port 8080:
- Change the port in Mac app settings
- Find and close the conflicting app
- Wait a minute and try again

---

## Features and Capabilities

### Q: What's the maximum range?
**A:** 
- **ARKit tracking**: Up to ~100 meters in good conditions
- **Network streaming**: Depends on WiFi (typically 10-30 meters)
- **Practical use**: 5-15 meters for best results

### Q: Can this work outdoors?
**A:** Yes! ARKit works outdoors. However:
- Needs sufficient visual features (avoid featureless areas)
- Strong sunlight may affect screen visibility
- WiFi range may be limited
- Best results in structured environments

### Q: Does this work in the dark?
**A:**
- **With LiDAR**: Moderate performance in low light
- **Without LiDAR**: Poor performance, needs good lighting
- Infrared illumination can help

### Q: Can I add custom annotations or markers?
**A:** Not in the current version. This would be a great enhancement!

---

## Privacy and Security

### Q: Is my camera data sent anywhere besides my Mac?
**A:** No! All data stays on your local network. Nothing is sent to the internet or any cloud service.

### Q: Can others see my data?
**A:** Only devices on your local network could potentially intercept the data (if they're actively monitoring network traffic). Use a private WiFi network.

### Q: What permissions does the app need?
**A:**
- **iPhone App:**
  - **Camera**: Required for ARKit and VSLAM
  - **Local Network**: Required to connect to Mac
  - Both are clearly disclosed in the app
- **Mac App:**
  - **Incoming Network Connections**: Required to run the server on port 8080
  - **Outgoing Network Connections**: For future features
  - These must be added in Xcode under Signing & Capabilities

### Q: The Mac app says "Server Stopped" and won't start. What's wrong?
**A:** The Mac app needs network entitlements:
1. In Xcode, select MacVSLAM target
2. Go to Signing & Capabilities
3. Add "Incoming Connections (Server)" capability
4. Add "Outgoing Connections (Client)" capability
5. Rebuild the app

Without these, macOS sandbox prevents the app from binding to port 8080.

### Q: iPhone app doesn't ask for camera permission. How do I fix it?
**A:**
1. Ensure "Camera" capability is added in Xcode (target → Signing & Capabilities)
2. Delete the app and reinstall (triggers fresh permission prompt)
3. Or manually enable: Settings → Privacy & Security → Camera → iPhoneVSLAM
4. Restart the device if permissions seem stuck

---

## Development and Contributing

### Q: Can I modify the code?
**A:** Yes! It's open-source under the MIT License. Feel free to modify, enhance, and share.

### Q: How can I contribute?
**A:** 
1. Fork the repository
2. Make your changes
3. Test thoroughly
4. Submit a pull request
5. Include clear documentation

### Q: What are the planned future features?
**A:**
- Map persistence (save/load)
- Multi-device support
- Point cloud export
- Mesh reconstruction visualization
- Object detection and labeling
- AR annotations
- Cloud streaming

### Q: Can I use this in a commercial project?
**A:** Yes! The MIT License allows commercial use. However:
- Include the license and copyright notice
- No warranty is provided
- Check Apple's ARKit terms of use

---

## Getting Help

### Q: I still have issues. Where can I get help?
**A:**
1. Re-read the documentation (especially XCODE_SETUP.md)
2. Check the repository's Issues page
3. Run the verification script: `./verify_setup.sh`
4. Review the VISUAL_GUIDE.md for expected behavior
5. Submit a detailed issue on GitHub

### Q: How do I report a bug?
**A:** Submit an issue on GitHub including:
- Device models (iPhone and Mac)
- iOS and macOS versions
- Xcode version
- Detailed description of the problem
- Steps to reproduce
- Screenshots if applicable
- Console error messages

### Q: Where can I see example results?
**A:** Check the VISUAL_GUIDE.md for interface mockups and expected visualizations.

---

## Best Practices

### Q: What's the best way to map a room?
**A:**
1. Start in a corner with good lighting
2. Initialize tracking (wait for "Normal" status)
3. Slowly pan left to right
4. Move to different positions in the room
5. Point at all surfaces (floor, walls, ceiling)
6. Overlap your coverage for better results

### Q: Tips for best distance accuracy?
**A:**
1. Ensure strong tracking ("Normal" status)
2. Map the entire path to the object
3. Take measurement from multiple angles
4. Average multiple measurements
5. Use LiDAR-equipped device if available

### Q: How to optimize performance?
**A:**
1. **Network**: Use 5GHz WiFi, stay close to router
2. **Movement**: Slow, steady camera motion
3. **Environment**: Good lighting, textured surfaces
4. **Devices**: Close unnecessary apps
5. **Settings**: Toggle off unneeded visualizations

---

## Comparison

### Q: How does this compare to professional SLAM systems?
**A:** This is a development/demonstration tool:
- **Pros**: Easy to use, real-time, leverages ARKit, free
- **Cons**: Limited accuracy, no loop closure, no map persistence
- **Professional systems**: Higher accuracy, robust, more features, expensive

### Q: ARKit vs other SLAM solutions?
**A:**
- **ARKit**: Apple devices only, easy to use, hardware-accelerated
- **ARCore**: Android, similar capabilities
- **ORB-SLAM**: Research-grade, cross-platform, more complex
- **RTAB-Map**: Versatile, loop closure, heavier

---

For additional questions not covered here, please refer to the documentation or submit an issue on GitHub.
