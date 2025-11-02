# Troubleshooting Guide

Quick solutions to common problems.

## Connection Problems

### Problem: iPhone can't connect to Mac

**Check:**
1. ✅ Both devices on same WiFi network?
2. ✅ Correct IP address entered?
3. ✅ Mac firewall not blocking port 8080?
4. ✅ VPN disabled on both devices?

**Solutions:**
```bash
# On Mac, find IP address:
ifconfig | grep "inet " | grep -v 127.0.0.1

# Check if port 8080 is in use:
lsof -i :8080

# Test Mac firewall:
System Preferences → Security & Privacy → Firewall
```

### Problem: "Connection failed" message

**Try:**
1. Restart both apps
2. Toggle WiFi off/on on both devices
3. Try a different port (change in Mac settings)
4. Check if other devices can reach the Mac
5. Temporarily disable Mac firewall for testing

---

## Tracking Problems

### Problem: "Limited: Insufficient Features"

**Cause:** Not enough visual texture in view

**Solutions:**
- Point camera at textured surfaces (posters, books, furniture)
- Avoid blank walls
- Improve lighting
- Move to a different area

### Problem: "Limited: Excessive Motion"

**Cause:** Moving iPhone too quickly

**Solutions:**
- Slow down movement
- Hold iPhone steady
- Reduce rotation speed
- Pause briefly between movements

### Problem: Tracking keeps getting lost

**Solutions:**
1. Initialize in well-lit area with features
2. Move slowly and smoothly
3. Keep some features in view continuously
4. Return to previously mapped areas
5. Press Reset button and start fresh

---

## Performance Problems

### Problem: Low frame rate (< 15 FPS)

**iPhone side:**
- Close background apps
- Check iPhone isn't overheating
- Reduce scene complexity

**Mac side:**
- Close other applications
- Toggle off unneeded visualizations
- Check Activity Monitor for CPU/GPU usage

**Network:**
- Use 5GHz WiFi instead of 2.4GHz
- Move closer to WiFi router
- Reduce distance between devices
- Check for network congestion

### Problem: Laggy or jerky visualization

**Solutions:**
1. Improve WiFi signal strength
2. Check Mac CPU usage (Activity Monitor)
3. Reduce number of feature points being sent
4. Toggle off camera path visualization
5. Clear map and start fresh

---

## Build Problems

### Problem: "Multiple commands produce Info.plist"

**Full Error:**
```
Multiple commands produce '/path/to/DerivedData/.../Info.plist'
Target 'iPhoneVSLAM' has copy command from '..../Info.plist' to '..../Info.plist'
Target 'iPhoneVSLAM' has process command with output '..../Info.plist'
```

**Cause:** Info.plist is being both processed automatically by Xcode AND copied as a resource, causing a conflict.

**Solution:**
1. In Xcode, select the project in navigator
2. Select the **iPhoneVSLAM** (or **MacVSLAM**) target
3. Go to **Build Phases** tab
4. Expand **Copy Bundle Resources** section
5. Look for `Info.plist` in the list
6. If found, select `Info.plist` and click the **-** (minus) button to remove it
7. Clean build folder: **Product → Clean Build Folder** (⇧⌘K)
8. Rebuild the project

**Explanation:** Xcode automatically processes Info.plist files and embeds them in the app bundle. If Info.plist is also added to "Copy Bundle Resources", it creates a conflict where two build commands try to produce the same output file. The solution is to ensure Info.plist is NOT in the Copy Bundle Resources phase.

### Problem: "No such module 'RealityKit'"

**For iPhone:**
```
Target → General → Deployment Info
Set minimum: iOS 14.0
```

### Problem: "Cannot find 'SCNView' in scope"

**For Mac:**
```
Target → Build Phases → Link Binary With Libraries
Add: SceneKit.framework
```

### Problem: Code signing error

**Solutions:**
1. Select your Team in Signing & Capabilities
2. Check "Automatically manage signing"
3. Ensure valid provisioning profile
4. Try cleaning build folder (⇧⌘K)

### Problem: "Untrusted Developer" on iPhone

**Solution:**
```
iPhone Settings → General → VPN & Device Management
→ Select your profile → Trust
```

---

## Runtime Problems

### Problem: Mac app shows "Server Stopped" or "Operation not permitted" error

**Error in Console:**
```
nw_listener_socket_inbox_create_socket bind(5, ::.8080) tcp failed [1: Operation not permitted]
Sandbox is preventing this process from reading networkd settings file
```

**Cause:** Missing network entitlements in Mac app.

**Solution:**
1. In Xcode, select **MacVSLAM** target
2. Go to **Signing & Capabilities** tab
3. Click **+ Capability**
4. Add **"Incoming Connections (Server)"**
5. Add **"Outgoing Connections (Client)"**
6. Clean build folder (⇧⌘K) and rebuild
7. If still failing, try disabling App Sandbox for development

**Alternative:** If using App Sandbox, add network entitlements to your `.entitlements` file:
```xml
<key>com.apple.security.network.server</key>
<true/>
<key>com.apple.security.network.client</key>
<true/>
```

### Problem: iPhone app doesn't request camera permission

**Symptoms:**
- No camera permission prompt appears
- Black screen or no AR view
- No console output

**Solutions:**
1. Verify camera capability is added:
   - Target → Signing & Capabilities → **"Camera"** capability
2. Delete app from device and reinstall (fresh install triggers permission prompt)
3. Manually enable in device Settings:
   - Settings → Privacy & Security → Camera → Enable for iPhoneVSLAM
4. Check Info.plist has `NSCameraUsageDescription` key
5. Restart device if permission system is stuck

### Problem: App crashes on launch

**Check Xcode Console for errors:**

Common causes:
- Missing files in target
- Info.plist permissions missing
- Wrong deployment target
- Memory issues

**Solutions:**
1. Verify all Swift files are added to target
2. Check Info.plist has camera/network permissions
3. Clean build folder and rebuild
4. Check device has enough free storage

### Problem: Black screen on iPhone app

**Causes:**
- Camera permission denied
- ARKit initialization failed
- Device doesn't support ARKit

**Solutions:**
1. Check Settings → Privacy → Camera → Allow app
2. Restart iPhone
3. Verify device supports ARKit (iPhone 6s+)

### Problem: Empty 3D view on Mac

**Causes:**
- No data received from iPhone
- Network not connected
- SceneKit not rendering

**Solutions:**
1. Verify "iPhone Connected" status
2. Check "Frames Received" counter increases
3. Toggle feature points visibility
4. Try clicking in 3D view to ensure rendering works

---

## Data Quality Problems

### Problem: No feature points visible

**Causes:**
- No data being received
- Feature points toggled off
- iPhone not streaming

**Solutions:**
1. Check "Stream" button is pressed on iPhone
2. Verify "Frames Received" counter increasing
3. Toggle "Show Feature Points" on Mac
4. Point iPhone at textured surfaces

### Problem: Planes not detected

**Causes:**
- No flat surfaces in view
- Moving too fast
- Insufficient features

**Solutions:**
1. Point directly at floor or table
2. Hold steady for 2-5 seconds
3. Ensure surface has visual texture
4. Move slowly over the surface
5. Toggle "Show Planes" to verify visibility

### Problem: Distance measurements seem wrong

**Causes:**
- Poor tracking quality
- Incorrect camera position
- Accumulated tracking drift

**Solutions:**
1. Verify "Tracking: Normal" status
2. Take measurements from multiple angles
3. Reset tracking to clear drift
4. Map the full path to object
5. Use LiDAR device if available

---

## Network Diagnostics

### Check connectivity from Mac:

```bash
# Check what's listening on port 8080
lsof -i :8080

# Check firewall status
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate

# List firewall exceptions
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --listapps
```

### Check connectivity from iPhone:

Unfortunately, iOS doesn't provide easy network diagnostics. Try:
1. Use a network utility app from App Store
2. Try connecting to other services on the same Mac
3. Verify WiFi connection is strong (Settings → WiFi)

---

## Environment-Specific Issues

### Problem: Works poorly indoors

**Solutions:**
- Improve lighting
- Add lamps for even illumination
- Point at furniture/decorations (texture)
- Avoid large blank walls
- Try different rooms

### Problem: Works poorly outdoors

**Solutions:**
- Avoid featureless areas (sky, flat ground)
- Use structured environments (buildings, trees)
- Check screen visibility in bright sun
- Verify WiFi range is sufficient
- Be aware of changing lighting

### Problem: Works poorly in low light

**With LiDAR:**
- Performance should be acceptable
- May need minimal ambient light

**Without LiDAR:**
- Add lighting (performance depends on visual features)
- Use flash/torch if needed
- Consider waiting for better lighting

---

## Data Issues

### Problem: Feature count very low (< 100)

**Causes:**
- Textureless environment
- Poor lighting
- Camera issue

**Solutions:**
1. Move to area with more visual detail
2. Improve lighting
3. Clean camera lens
4. Restart app

### Problem: High feature count but poor tracking

**Causes:**
- Features are unreliable (shadows, reflections)
- Moving too fast
- Features too far away

**Solutions:**
1. Avoid shiny/reflective surfaces
2. Slow down movement
3. Stay within 5 meters of features
4. Use closer objects for initialization

---

## macOS-Specific Issues

### Problem: "Address already in use" error

**Find what's using the port:**
```bash
lsof -i :8080
```

**Solutions:**
1. Close the conflicting application
2. Change port in Mac app settings
3. Kill the process: `kill -9 <PID>`

### Problem: Firewall blocking connections

**Allow MacVSLAM through firewall:**
```bash
# Check firewall status
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate

# Add app to firewall (after first run)
System Preferences → Security & Privacy → Firewall → Firewall Options
→ Add MacVSLAM
```

---

## iOS-Specific Issues

### Problem: ARKit not available

**Check:**
- Device is iPhone 6s or later
- iOS version is 11.0 or later
- ARKit capability in Info.plist

### Problem: LiDAR not detected

**Verify:**
- Device is iPhone 12 Pro or later
- Scene reconstruction enabled in code
- Correct ARWorldTrackingConfiguration

---

## Getting More Help

If problems persist:

1. **Run verification script:**
   ```bash
   ./verify_setup.sh
   ```

2. **Check logs:**
   - Xcode console when running from Xcode
   - Device logs: Window → Devices and Simulators

3. **Review documentation:**
   - README.md
   - XCODE_SETUP.md
   - FAQ.md

4. **Report issue:**
   - Include device models and OS versions
   - Describe problem and steps to reproduce
   - Share console error messages
   - Take screenshots if applicable

5. **Submit on GitHub:**
   - Check existing issues first
   - Provide detailed information
   - Be respectful and patient

---

## Quick Checklist

Before asking for help, verify:

- [ ] Followed XCODE_SETUP.md exactly
- [ ] Both devices on same WiFi network
- [ ] Correct IP address and port
- [ ] Camera permission granted
- [ ] Mac firewall configured
- [ ] Apps built without errors
- [ ] Ran ./verify_setup.sh successfully
- [ ] Checked FAQ.md for similar issues
- [ ] Reviewed error messages in console

---

## Emergency Reset

If all else fails, nuclear option:

**iPhone:**
1. Delete app from device
2. Clean build folder in Xcode (⇧⌘K)
3. Rebuild and reinstall
4. Grant all permissions when prompted

**Mac:**
1. Quit app
2. Delete app from Applications
3. Clean build folder (⇧⌘K)
4. Rebuild and run
5. Allow through firewall when prompted

**Network:**
1. Restart WiFi router
2. Forget and rejoin WiFi on both devices
3. Verify same network with same credentials

---

Most issues can be resolved by carefully reviewing the setup documentation and checking the basics: same network, correct IP, firewall settings, and app permissions.
