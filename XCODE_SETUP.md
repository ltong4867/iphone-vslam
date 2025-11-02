# Building the Projects in Xcode

This guide provides detailed steps for creating Xcode projects and integrating the source files.

## Part 1: iPhone App Project

### Step 1: Create New iOS Project

1. Launch Xcode
2. Select **File → New → Project** (⌘⇧N)
3. Choose **iOS** tab at the top
4. Select **App** template
5. Click **Next**

### Step 2: Configure Project

Enter the following details:
- **Product Name**: `iPhoneVSLAM`
- **Team**: Select your development team
- **Organization Identifier**: Use your identifier (e.g., `com.yourname`)
- **Bundle Identifier**: Will be auto-generated
- **Interface**: **SwiftUI**
- **Language**: **Swift**
- **Storage**: None (uncheck Core Data and CloudKit)

Click **Next** and choose a location (not inside the cloned repo).

### Step 3: Configure Deployment Target

1. Select the project in the navigator
2. Select the **iPhoneVSLAM** target
3. In **General** tab:
   - Set **Minimum Deployments** to **iOS 14.0**

### Step 4: Add Source Files

1. In Xcode, delete the auto-generated `ContentView.swift` file
2. Right-click on the `iPhoneVSLAM` folder in the navigator
3. Select **Add Files to "iPhoneVSLAM"...**
4. Navigate to your cloned repo: `iphone-vslam/iPhoneApp/iPhoneVSLAM/`
5. Select all `.swift` files:
   - iPhoneVSLAMApp.swift
   - ContentView.swift
   - ARViewModel.swift
   - ARViewContainer.swift
   - NetworkManager.swift
6. Make sure **"Copy items if needed"** is checked
7. Click **Add**

### Step 5: Update Info.plist

1. In the Project navigator, find `Info.plist`
2. Right-click and choose **Open As → Source Code**
3. Replace entire contents with `Info.plist` from `iPhoneApp/iPhoneVSLAM/Info.plist`
4. Save the file

**Important: Verify Info.plist Build Settings**

To avoid "Multiple commands produce Info.plist" error:

1. Select the project in navigator
2. Select **iPhoneVSLAM** target
3. Go to **Build Phases** tab
4. Expand **Copy Bundle Resources**
5. **If you see `Info.plist` listed**, select it and click the **-** (minus) button to remove it
6. Info.plist should NOT be in Copy Bundle Resources (Xcode handles it automatically)

### Step 6: Add Required Capabilities

The iPhone app requires camera and network access:

1. Select the project in navigator
2. Select **iPhoneVSLAM** target
3. Go to **Signing & Capabilities** tab
4. Click **+ Capability** and add:
   - **"Camera"** - Required for AR tracking
   - **"Access WiFi Information"** - Required for network discovery

**Note:** The Info.plist already includes usage description strings (`NSCameraUsageDescription` and `NSLocalNetworkUsageDescription`). These will be shown to users when permission is requested.

### Step 7: Configure Signing

1. In **Signing & Capabilities**:
   - Check **"Automatically manage signing"**
   - Select your **Team**
   - Xcode will generate a provisioning profile

### Step 8: Build and Run

1. Connect your iPhone via USB cable
2. Unlock your iPhone and trust the computer if prompted
3. In Xcode, select your iPhone from the device dropdown
4. Click the **Run** button (▶) or press ⌘R
5. On first run, you may need to trust the developer certificate on your iPhone:
   - Settings → General → VPN & Device Management → Trust

---

## Part 2: Mac App Project

### Step 1: Create New macOS Project

1. In Xcode, select **File → New → Project** (⌘⇧N)
2. Choose **macOS** tab at the top
3. Select **App** template
4. Click **Next**

### Step 2: Configure Project

Enter the following details:
- **Product Name**: `MacVSLAM`
- **Team**: Select your development team
- **Organization Identifier**: Use your identifier
- **Bundle Identifier**: Will be auto-generated
- **Interface**: **SwiftUI**
- **Language**: **Swift**
- **Storage**: None (uncheck Core Data and CloudKit)

Click **Next** and choose a location.

### Step 3: Configure Deployment Target

1. Select the project in the navigator
2. Select the **MacVSLAM** target
3. In **General** tab:
   - Set **Minimum Deployments** to **macOS 11.0**

### Step 4: Add Source Files

1. Delete the auto-generated `ContentView.swift` file
2. Right-click on the `MacVSLAM` folder
3. Select **Add Files to "MacVSLAM"...**
4. Navigate to: `iphone-vslam/MacApp/MacVSLAM/`
5. Select all `.swift` files:
   - MacVSLAMApp.swift
   - ContentView.swift
   - VSLAMViewModel.swift
   - MacNetworkServer.swift
   - SceneViewContainer.swift
6. Check **"Copy items if needed"**
7. Click **Add**

### Step 5: Update Info.plist

1. Find `Info.plist` in Project navigator
2. Right-click and choose **Open As → Source Code**
3. Replace contents with `Info.plist` from `MacApp/MacVSLAM/Info.plist`
4. Save the file

**Important: Verify Info.plist Build Settings**

To avoid "Multiple commands produce Info.plist" error:

1. Select the project in navigator
2. Select **MacVSLAM** target
3. Go to **Build Phases** tab
4. Expand **Copy Bundle Resources**
5. **If you see `Info.plist` listed**, select it and click the **-** (minus) button to remove it
6. Info.plist should NOT be in Copy Bundle Resources (Xcode handles it automatically)

### Step 6: Configure Signing and Network Capabilities

1. Select the project in navigator
2. Select **MacVSLAM** target
3. Go to **Signing & Capabilities** tab:
   - Check **"Automatically manage signing"**
   - Select your **Team**

**Important: Add Network Capabilities**

The Mac app needs network entitlements to act as a server:

1. In **Signing & Capabilities** tab, click **+ Capability**
2. Add **"Incoming Connections (Server)"**
3. Add **"Outgoing Connections (Client)"** (for future features)

Without these capabilities, you'll see "Operation not permitted" errors when the app tries to bind to port 8080.

**Note:** If you're using App Sandbox, these capabilities will be added as entitlements. If the app still can't bind to the port, you may need to:
- Disable App Sandbox temporarily for development, OR
- Add a network exception in your entitlements file

### Step 7: Configure Firewall (Important!)

The Mac needs to accept incoming connections:

1. Open **System Preferences**
2. Go to **Security & Privacy**
3. Select **Firewall** tab
4. Click the lock to make changes
5. Click **Firewall Options**
6. Ensure **"Block all incoming connections"** is NOT checked
7. You can either:
   - Turn off firewall (least secure)
   - Add MacVSLAM to allowed apps after first run

### Step 8: Build and Run

1. In Xcode, select **My Mac** from the device dropdown
2. Click the **Run** button (▶) or press ⌘R
3. The app should launch and show "Server Running"

---

## Part 3: Network Setup

### Find Your Mac's IP Address

**Method 1: System Preferences**
1. Open **System Preferences**
2. Click **Network**
3. Select your active connection (WiFi or Ethernet)
4. Your IP address is shown (e.g., 192.168.1.100)

**Method 2: Terminal**
```bash
ifconfig | grep "inet " | grep -v 127.0.0.1
```

**Method 3: In the Mac app**
The server runs on `0.0.0.0:8080`, which means it accepts connections on all network interfaces.

### Verify Both Devices on Same Network

**iPhone:**
1. Settings → WiFi
2. Tap the (i) icon next to your WiFi network
3. Note the IP address (should be 192.168.x.x)

**Mac:**
1. Should have similar IP range as iPhone
2. First three numbers should match (e.g., both 192.168.1.x)

---

## Part 4: Testing the Connection

### On Mac:
1. Launch MacVSLAM
2. Verify "Server Running" appears in the status
3. Note that it's listening on port 8080

### On iPhone:
1. Launch iPhoneVSLAM
2. Tap the **network icon** (top-right)
3. Enter Mac's IP address (e.g., `192.168.1.100`)
4. Enter port: `8080`
5. Tap **Connect**
6. You should see "Connected to Mac" appear

### Start Mapping:
1. Tap the **Stream** button on iPhone
2. Move iPhone slowly around the room
3. Watch the 3D visualization build on Mac
4. Click any point on Mac to measure distance

---

## Troubleshooting

### "No such module 'RealityKit'" error on iPhone
- Ensure deployment target is iOS 14.0 or later
- RealityKit is only available on iOS 13.0+

### "Cannot find type 'SCNView' in scope" on Mac
- SceneKit should be automatically linked
- If not, add it manually: Target → Build Phases → Link Binary With Libraries → Add SceneKit.framework

### Connection fails
1. **Check WiFi**: Both devices must be on same network
2. **Check Firewall**: Mac firewall may be blocking connections
3. **Check IP**: Ensure IP address is correct
4. **Check Port**: Default is 8080, verify it's not in use
5. **Restart**: Try restarting both apps

### "Untrusted Developer" on iPhone
- Go to Settings → General → VPN & Device Management
- Tap your developer profile
- Tap "Trust"

### Build fails with signing errors
- Ensure you have a valid Apple Developer account
- Select your team in Signing & Capabilities
- Try "Clean Build Folder" (⇧⌘K) and rebuild

### App crashes on launch
- Check the console for error messages
- Verify all source files are properly added to target
- Ensure Info.plist has required permissions

---

## Next Steps

Once both apps are running and connected:

1. **Test Feature Detection**: Move iPhone slowly and watch points appear
2. **Test Plane Detection**: Point at floor or walls to detect surfaces
3. **Test Distance Measurement**: Click points on Mac to measure distances
4. **Test LiDAR**: If available, you should see enhanced depth data
5. **Experiment with Settings**: Toggle feature points, planes, and camera path visibility

Enjoy your VSLAM system!
