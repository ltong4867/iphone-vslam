# System Architecture

## Overview

The iPhone VSLAM system consists of two main applications that communicate over a local network to perform real-time Visual SLAM (Simultaneous Localization and Mapping).

## High-Level Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                         iPhone Device                           │
│  ┌───────────────────────────────────────────────────────────┐  │
│  │                    iPhoneVSLAM App                        │  │
│  │                                                           │  │
│  │  ┌─────────────┐   ┌──────────────┐   ┌──────────────┐  │  │
│  │  │   ARKit     │──▶│  ARViewModel │──▶│   Network    │  │  │
│  │  │   Camera    │   │              │   │   Manager    │  │  │
│  │  │   LiDAR     │   │  - Feature   │   │              │  │  │
│  │  │   Tracking  │   │    Extract   │   │  TCP Client  │  │  │
│  │  │             │   │  - Transform │   │              │  │  │
│  │  └─────────────┘   └──────────────┘   └──────────────┘  │  │
│  │                                               │           │  │
│  └───────────────────────────────────────────────┼───────────┘  │
└─────────────────────────────────────────────────┼───────────────┘
                                                   │
                                          WiFi Network (TCP)
                                                   │
┌─────────────────────────────────────────────────┼───────────────┐
│                          Mac Computer           │               │
│  ┌───────────────────────────────────────────────┼───────────┐  │
│  │                   MacVSLAM App                │           │  │
│  │                                               ▼           │  │
│  │  ┌──────────────┐   ┌──────────────┐   ┌─────────────┐  │  │
│  │  │   Network    │──▶│   VSLAM      │──▶│  SceneKit   │  │  │
│  │  │   Server     │   │   ViewModel  │   │  Renderer   │  │  │
│  │  │              │   │              │   │             │  │  │
│  │  │  TCP Server  │   │  - Process   │   │  - Feature  │  │  │
│  │  │  Port 8080   │   │    Frames    │   │    Points   │  │  │
│  │  │              │   │  - Build Map │   │  - Planes   │  │  │
│  │  │              │   │  - Track Cam │   │  - Camera   │  │  │
│  │  └──────────────┘   └──────────────┘   └─────────────┘  │  │
│  │                                                           │  │
│  └───────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────┘
```

## Data Flow

### 1. Capture Phase (iPhone)

```
iPhone Camera/Sensors
        │
        ▼
   ARKit Framework
        │
        ├──▶ Camera Transform (4x4 matrix)
        ├──▶ Feature Points (3D positions)
        ├──▶ Plane Anchors (detected surfaces)
        ├──▶ Depth Data (if LiDAR available)
        └──▶ Camera Intrinsics
        │
        ▼
   ARViewModel
   (Processing & Packaging)
        │
        ▼
   JSON Serialization
        │
        ▼
   NetworkManager
   (TCP Transmission)
```

### 2. Network Transfer

```
iPhone                          Mac
   │                             │
   │  1. TCP Connect             │
   │─────────────────────────────▶│
   │                             │
   │  2. Frame Data Length (4B)  │
   │─────────────────────────────▶│
   │                             │
   │  3. JSON Frame Data         │
   │─────────────────────────────▶│
   │                             │
   │  (Repeat for each frame)    │
   │                             │
```

### 3. Rendering Phase (Mac)

```
MacNetworkServer
        │
        ▼
Receive & Parse JSON
        │
        ▼
VSLAMViewModel
   (State Management)
        │
        ├──▶ Update Feature Points Array
        ├──▶ Update Planes Array
        ├──▶ Update Camera Path
        └──▶ Calculate Statistics
        │
        ▼
SceneViewContainer
   (3D Visualization)
        │
        ├──▶ Render Feature Points (Spheres)
        ├──▶ Render Planes (Semi-transparent)
        ├──▶ Render Camera Path (Lines)
        └──▶ Enable Distance Measurement
        │
        ▼
SceneKit Scene
   (Display on Screen)
```

## Component Details

### iPhone App Components

#### ARViewModel
- **Responsibility**: Manages AR session and data extraction
- **Key Features**:
  - Initializes ARKit with appropriate configuration
  - Detects LiDAR availability
  - Extracts feature points, planes, and camera data
  - Throttles frame rate to 30 FPS
  - Handles connection state

#### NetworkManager
- **Responsibility**: Network communication to Mac
- **Key Features**:
  - Establishes TCP connection
  - Sends frame data with length prefix
  - Handles connection errors
  - Non-blocking asynchronous I/O

#### ARViewContainer
- **Responsibility**: UIKit/SwiftUI bridge for AR view
- **Key Features**:
  - Wraps ARView for SwiftUI
  - Manages AR session lifecycle

### Mac App Components

#### VSLAMViewModel
- **Responsibility**: VSLAM data management and processing
- **Key Features**:
  - Maintains map state (features, planes, camera path)
  - Processes incoming frame data
  - Calculates statistics (FPS, counts)
  - Distance calculation
  - Publisher for view updates

#### MacNetworkServer
- **Responsibility**: Network server for receiving data
- **Key Features**:
  - TCP server on configurable port
  - Handles client connections
  - Receives length-prefixed messages
  - Continuous frame reception
  - Connection state callbacks

#### SceneViewContainer
- **Responsibility**: 3D visualization and rendering
- **Key Features**:
  - SceneKit scene management
  - Dynamic node creation/updates
  - Interactive camera controls
  - Click-to-measure functionality
  - Visual styling (colors, materials)

## Data Structures

### Frame Data (JSON)
```json
{
  "timestamp": 1234567890.123,
  "transform": [16 floats],         // Camera 4x4 transform matrix
  "intrinsics": [9 floats],         // Camera 3x3 intrinsics
  "imageResolution": {
    "width": 1920,
    "height": 1440
  },
  "featurePoints": [                // Array of 3D points
    {"x": 0.1, "y": 0.2, "z": -0.5},
    ...
  ],
  "anchors": [                      // Detected planes
    {
      "type": "plane",
      "identifier": "uuid-string",
      "transform": [16 floats],
      "center": {"x": 0, "y": 0, "z": 0},
      "extent": {"x": 1, "y": 0, "z": 1},
      "alignment": "horizontal"
    },
    ...
  ],
  "hasDepth": true                  // LiDAR availability flag
}
```

## Performance Characteristics

### Frame Rate
- **Target**: 30 FPS
- **Throttling**: On iPhone to reduce network load
- **Actual**: Depends on network latency and scene complexity

### Network Bandwidth
- **Typical**: 1-5 MB/s depending on scene complexity
- **Peak**: Up to 10 MB/s with many features
- **Latency**: 10-50ms on local WiFi

### Rendering Performance
- **Feature Points**: Instanced rendering for efficiency
- **Update Rate**: Real-time with scene updates
- **Scene Complexity**: Handles 1000+ feature points smoothly

## Technology Stack

### iPhone (iOS)
- **Language**: Swift 5.5+
- **Frameworks**:
  - ARKit (VSLAM and tracking)
  - RealityKit (AR visualization)
  - SwiftUI (UI)
  - Network (TCP communication)
  - Combine (Reactive programming)

### Mac (macOS)
- **Language**: Swift 5.5+
- **Frameworks**:
  - SceneKit (3D rendering)
  - SwiftUI (UI)
  - Network (TCP server)
  - Combine (Reactive programming)

## Coordinate Systems

### ARKit World Coordinates
- **Origin**: First tracked position
- **X-axis**: Right
- **Y-axis**: Up
- **Z-axis**: Toward user (negative is forward)
- **Units**: Meters

### SceneKit Coordinates
- **Matches ARKit**: Direct mapping
- **Camera**: Positioned above origin looking down
- **Grid**: XZ plane at Y=0

## Distance Calculation

Distance estimation uses 3D Euclidean distance:

```
Given:
- Camera position: C = (cx, cy, cz)
- Selected point: P = (px, py, pz)

Distance = √[(px-cx)² + (py-cy)² + (pz-cz)²]
```

Units are in meters, matching ARKit's coordinate system.

## Security Considerations

- **Local Network Only**: No internet communication
- **Unencrypted**: Data sent over plain TCP (acceptable for local network)
- **No Authentication**: Any device can connect to server
- **Privacy**: Camera data stays on local network

## Extensibility Points

The architecture supports future enhancements:

1. **Persistent Storage**: Save/load maps to disk
2. **Multi-Client**: Support multiple iPhones simultaneously
3. **Cloud Sync**: Upload maps to cloud storage
4. **Mesh Reconstruction**: Add mesh generation from depth data
5. **Object Recognition**: Integrate ML models for object detection
6. **Compression**: Add data compression for lower bandwidth
7. **Encryption**: Add TLS for secure communication
