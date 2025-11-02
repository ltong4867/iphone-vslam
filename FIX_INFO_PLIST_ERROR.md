# Fix: Multiple Commands Produce Info.plist Error

## The Problem

When building your iOS or macOS app in Xcode, you may encounter this error:

```
Multiple commands produce '/path/to/DerivedData/.../Info.plist'

Target 'iPhoneVSLAM' (project 'iPhoneVSLAM') has copy command from 
'/path/to/Info.plist' to '/path/to/App/Info.plist'

Target 'iPhoneVSLAM' (project 'iPhoneVSLAM') has process command with output 
'/path/to/App/Info.plist'
```

## Why This Happens

This error occurs when Xcode's build system tries to produce the same `Info.plist` file through two different build commands:

1. **Process Command**: Xcode automatically processes Info.plist files and includes them in the app bundle (this is the correct behavior)
2. **Copy Command**: Info.plist was manually added to the "Copy Bundle Resources" build phase (this causes the conflict)

When both commands try to output to the same location, Xcode doesn't know which one to use, resulting in a build failure.

## The Solution

Follow these steps to fix the issue:

### Step 1: Open Build Phases

1. Open your project in Xcode
2. In the Project navigator (left sidebar), click on the project name at the top
3. Select the target that's failing to build (e.g., `iPhoneVSLAM` or `MacVSLAM`)
4. Click on the **Build Phases** tab at the top

### Step 2: Remove Info.plist from Copy Bundle Resources

1. In the Build Phases tab, find the **Copy Bundle Resources** section
2. Click the disclosure triangle to expand it if it's collapsed
3. Look through the list of files for `Info.plist`
4. If you find `Info.plist` in the list:
   - Click on it to select it
   - Click the **-** (minus) button below the list to remove it
5. The Info.plist entry should now be removed from Copy Bundle Resources

### Step 3: Clean and Rebuild

1. From the menu bar, select **Product → Clean Build Folder** (or press ⇧⌘K)
2. Wait for the clean operation to complete
3. Select **Product → Build** (or press ⌘B) to rebuild the project
4. The error should now be resolved!

## Visual Guide

```
Xcode Navigator → Select Project → Select Target → Build Phases Tab

Copy Bundle Resources:
  ├── Assets.xcassets
  ├── LaunchScreen.storyboard
  └── Info.plist  ← Remove this if present!
      [- button]  ← Click here
```

## Why Info.plist Should NOT Be in Copy Bundle Resources

- **Xcode Handles It Automatically**: Modern Xcode versions (Xcode 12+) automatically process and embed Info.plist files
- **Build Settings Control It**: The `INFOPLIST_FILE` build setting tells Xcode where to find the Info.plist
- **Automatic Processing**: Xcode expands build setting variables (like `$(EXECUTABLE_NAME)`) and validates the plist format
- **No Manual Copy Needed**: You should never manually add Info.plist to Copy Bundle Resources

## How to Prevent This Issue

When setting up a new project or adding files:

1. **Don't Copy Info.plist as a Resource**: When adding files to your project, make sure Info.plist is not checked in the target membership for Copy Bundle Resources
2. **Use Xcode's Default Setup**: Let Xcode manage Info.plist through its default build configuration
3. **Check Build Phases After Cloning**: If you clone a project that has this issue, check Build Phases immediately

## Alternative: Using Generated Info.plist

In newer Xcode versions (13+), you can also use a generated Info.plist:

1. Go to **Build Settings** tab
2. Search for `Generate Info.plist File`
3. Set it to **Yes**
4. Remove or rename your custom Info.plist file
5. Configure app settings directly in the target's Info tab

This approach eliminates the separate Info.plist file entirely, preventing this issue.

## Related Issues

If you're still having build problems after fixing this, check:

- **Duplicate File References**: Make sure Info.plist isn't referenced multiple times in the project
- **Build Settings**: Verify `INFOPLIST_FILE` setting points to the correct path
- **Target Membership**: Ensure Info.plist has the correct target membership set (just the main target, not test targets)

## Additional Resources

- See [XCODE_SETUP.md](XCODE_SETUP.md) for complete project setup instructions
- See [TROUBLESHOOTING.md](TROUBLESHOOTING.md) for other common build issues
- See [FAQ.md](FAQ.md) for frequently asked questions

## Summary

**Quick Fix Checklist:**
- [ ] Open Xcode project
- [ ] Select target in navigator
- [ ] Go to Build Phases tab
- [ ] Expand Copy Bundle Resources
- [ ] Remove Info.plist if present
- [ ] Clean build folder (⇧⌘K)
- [ ] Rebuild project (⌘B)
- [ ] ✅ Build succeeds!

This issue is very common and easy to fix once you know what to look for. The key is remembering that Info.plist should be processed by Xcode's build system, not manually copied as a resource file.
