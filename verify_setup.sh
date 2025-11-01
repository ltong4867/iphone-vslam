#!/bin/bash

# iPhone VSLAM Setup Verification Script
# This script verifies that all necessary files are present

echo "═══════════════════════════════════════════════════"
echo "  iPhone VSLAM Setup Verification"
echo "═══════════════════════════════════════════════════"
echo ""

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

errors=0
warnings=0

# Function to check file existence
check_file() {
    if [ -f "$1" ]; then
        echo -e "${GREEN}✓${NC} Found: $1"
    else
        echo -e "${RED}✗${NC} Missing: $1"
        ((errors++))
    fi
}

# Function to check directory existence
check_dir() {
    if [ -d "$1" ]; then
        echo -e "${GREEN}✓${NC} Found directory: $1"
    else
        echo -e "${RED}✗${NC} Missing directory: $1"
        ((errors++))
    fi
}

echo "Checking project structure..."
echo ""

# Check main directories
echo "Directories:"
check_dir "iPhoneApp/iPhoneVSLAM"
check_dir "MacApp/MacVSLAM"
echo ""

# Check iPhone app files
echo "iPhone App Files:"
check_file "iPhoneApp/iPhoneVSLAM/iPhoneVSLAMApp.swift"
check_file "iPhoneApp/iPhoneVSLAM/ContentView.swift"
check_file "iPhoneApp/iPhoneVSLAM/ARViewModel.swift"
check_file "iPhoneApp/iPhoneVSLAM/ARViewContainer.swift"
check_file "iPhoneApp/iPhoneVSLAM/NetworkManager.swift"
check_file "iPhoneApp/iPhoneVSLAM/Info.plist"
echo ""

# Check Mac app files
echo "Mac App Files:"
check_file "MacApp/MacVSLAM/MacVSLAMApp.swift"
check_file "MacApp/MacVSLAM/ContentView.swift"
check_file "MacApp/MacVSLAM/VSLAMViewModel.swift"
check_file "MacApp/MacVSLAM/MacNetworkServer.swift"
check_file "MacApp/MacVSLAM/SceneViewContainer.swift"
check_file "MacApp/MacVSLAM/Info.plist"
echo ""

# Check documentation
echo "Documentation Files:"
check_file "README.md"
check_file "SETUP.md"
check_file "XCODE_SETUP.md"
check_file "ARCHITECTURE.md"
check_file "VISUAL_GUIDE.md"
check_file "LICENSE"
check_file ".gitignore"
echo ""

# Count Swift files
echo "Code Statistics:"
iphone_swift=$(find iPhoneApp -name "*.swift" 2>/dev/null | wc -l | tr -d ' ')
mac_swift=$(find MacApp -name "*.swift" 2>/dev/null | wc -l | tr -d ' ')
total_swift=$((iphone_swift + mac_swift))

echo "  iPhone Swift files: $iphone_swift"
echo "  Mac Swift files: $mac_swift"
echo "  Total Swift files: $total_swift"
echo ""

# Check for Xcode
echo "Environment Check:"
if command -v xcodebuild &> /dev/null; then
    xcode_version=$(xcodebuild -version | head -n 1)
    echo -e "${GREEN}✓${NC} Xcode found: $xcode_version"
else
    echo -e "${YELLOW}⚠${NC} Xcode not found in PATH"
    echo "  Install Xcode from the Mac App Store"
    ((warnings++))
fi
echo ""

# Check for Swift
if command -v swift &> /dev/null; then
    swift_version=$(swift --version | head -n 1)
    echo -e "${GREEN}✓${NC} Swift found: $swift_version"
else
    echo -e "${YELLOW}⚠${NC} Swift not found in PATH"
    ((warnings++))
fi
echo ""

# Summary
echo "═══════════════════════════════════════════════════"
echo "  Summary"
echo "═══════════════════════════════════════════════════"

if [ $errors -eq 0 ] && [ $warnings -eq 0 ]; then
    echo -e "${GREEN}✓ All checks passed!${NC}"
    echo ""
    echo "Next steps:"
    echo "1. Follow XCODE_SETUP.md to create Xcode projects"
    echo "2. Build iPhone app and install on device"
    echo "3. Build Mac app and run on your Mac"
    echo "4. Connect both apps using SETUP.md guide"
elif [ $errors -eq 0 ]; then
    echo -e "${YELLOW}⚠ Checks passed with $warnings warning(s)${NC}"
    echo ""
    echo "You can proceed, but address the warnings for best results."
else
    echo -e "${RED}✗ Found $errors error(s) and $warnings warning(s)${NC}"
    echo ""
    echo "Please ensure all files are present before proceeding."
    exit 1
fi

echo ""
echo "For help, see:"
echo "  - SETUP.md for quick start"
echo "  - XCODE_SETUP.md for detailed build instructions"
echo "  - README.md for complete documentation"
echo ""
