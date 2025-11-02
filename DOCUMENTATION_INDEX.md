# Documentation Index

Welcome to the iPhone VSLAM project! This index will help you find the right documentation for your needs.

## 📖 Start Here

New to the project? Start with these documents in order:

1. **[README.md](README.md)** - Project overview, features, and basic usage
2. **[SETUP.md](SETUP.md)** - Quick start guide (5 minutes)
3. **[XCODE_SETUP.md](XCODE_SETUP.md)** - Detailed build instructions (30-45 minutes)

## 📱 For Users

### Getting Started
- **[README.md](README.md)** - Complete overview of features and capabilities
- **[SETUP.md](SETUP.md)** - Quick setup guide for getting apps running
- **[XCODE_SETUP.md](XCODE_SETUP.md)** - Step-by-step Xcode project creation
- **[verify_setup.sh](verify_setup.sh)** - Run this script to verify your setup

### Using the System
- **[VISUAL_GUIDE.md](VISUAL_GUIDE.md)** - UI walkthrough and feature comparison
- **[FAQ.md](FAQ.md)** - 50+ frequently asked questions and answers
- **[TROUBLESHOOTING.md](TROUBLESHOOTING.md)** - Solutions to common problems

## 🔧 For Developers

### Understanding the System
- **[ARCHITECTURE.md](ARCHITECTURE.md)** - System design, data flow, and technical details
- **[PROJECT_SUMMARY.md](PROJECT_SUMMARY.md)** - Complete project overview and statistics

### Code Files

**iPhone App** (`iPhoneApp/iPhoneVSLAM/`):
- `iPhoneVSLAMApp.swift` - App entry point
- `ContentView.swift` - Main UI with AR view and controls
- `ARViewModel.swift` - ARKit session management and data processing
- `ARViewContainer.swift` - SwiftUI wrapper for AR view
- `NetworkManager.swift` - TCP client for streaming to Mac
- `Info.plist` - App configuration and permissions

**Mac App** (`MacApp/MacVSLAM/`):
- `MacVSLAMApp.swift` - App entry point
- `ContentView.swift` - Main UI with 3D view and sidebar
- `VSLAMViewModel.swift` - Data processing and map management
- `MacNetworkServer.swift` - TCP server for receiving data
- `SceneViewContainer.swift` - SceneKit 3D rendering and visualization
- `Info.plist` - App configuration

### Contributing
- **[LICENSE](LICENSE)** - MIT License (open source, free to use)
- Check [PROJECT_SUMMARY.md](PROJECT_SUMMARY.md) for future enhancement ideas

## 📋 Quick Reference

### Common Tasks

| Task | Document | Section |
|------|----------|---------|
| First-time setup | XCODE_SETUP.md | Complete guide |
| Connect iPhone to Mac | SETUP.md | Step 4 |
| Measure distances | VISUAL_GUIDE.md | Distance Measurement |
| Fix connection issues | TROUBLESHOOTING.md | Connection Problems |
| Fix Info.plist build error | FIX_INFO_PLIST_ERROR.md | Step-by-step guide |
| Improve tracking | FAQ.md | Performance and Quality |
| Understand architecture | ARCHITECTURE.md | Overview |
| Check setup | verify_setup.sh | Run script |

### By User Type

**Beginner (New to iOS/Mac development)**:
1. README.md - Understand what it does
2. XCODE_SETUP.md - Follow step-by-step
3. VISUAL_GUIDE.md - See what to expect
4. TROUBLESHOOTING.md - When things go wrong

**Intermediate (Some iOS experience)**:
1. SETUP.md - Quick overview
2. XCODE_SETUP.md - Build instructions
3. README.md - Feature reference
4. FAQ.md - Common questions

**Advanced (Experienced developer)**:
1. ARCHITECTURE.md - System design
2. PROJECT_SUMMARY.md - Technical details
3. Source code - Read the implementation
4. README.md - API/feature reference

**Researcher/Academic**:
1. ARCHITECTURE.md - Technical architecture
2. README.md - Capabilities and limitations
3. Source code - Implementation details
4. PROJECT_SUMMARY.md - Performance metrics

## 📊 Documentation Statistics

| Document | Size | Purpose | Audience |
|----------|------|---------|----------|
| README.md | 8.8 KB | Project overview | Everyone |
| SETUP.md | 3.1 KB | Quick start | Users |
| XCODE_SETUP.md | 7.6 KB | Build guide | Users |
| FIX_INFO_PLIST_ERROR.md | 4.7 KB | Build fix guide | Users |
| ARCHITECTURE.md | 8.7 KB | Technical design | Developers |
| VISUAL_GUIDE.md | 9.7 KB | UI reference | Users |
| FAQ.md | 12.2 KB | Q&A | Everyone |
| TROUBLESHOOTING.md | 9.2 KB | Problem solving | Everyone |
| PROJECT_SUMMARY.md | 8.4 KB | Project overview | Developers |
| LICENSE | 1.1 KB | Legal | Everyone |
| **Total** | **73.5 KB** | Complete docs | All audiences |

## 🔍 Find Information By Topic

### Setup & Installation
- Initial setup → XCODE_SETUP.md
- Requirements → README.md (System Requirements)
- Verify installation → verify_setup.sh
- Quick start → SETUP.md

### Connection & Network
- Connection guide → SETUP.md (Step 2-3)
- Connection problems → TROUBLESHOOTING.md (Connection Problems)
- Network protocol → ARCHITECTURE.md (Network Protocol)
- Find IP address → FAQ.md (Connection Issues)

### Features & Usage
- Feature overview → README.md (Features)
- UI guide → VISUAL_GUIDE.md
- Distance measurement → README.md (Usage, Step 4)
- Visualization options → VISUAL_GUIDE.md (Visualization Elements)

### Performance
- Optimization tips → README.md (Performance Tips)
- FPS issues → TROUBLESHOOTING.md (Performance Problems)
- Quality settings → FAQ.md (Performance and Quality)
- Bandwidth usage → ARCHITECTURE.md (Performance Characteristics)

### Technical Details
- System architecture → ARCHITECTURE.md
- Data structures → ARCHITECTURE.md (Data Structures)
- Code organization → PROJECT_SUMMARY.md
- Coordinate system → ARCHITECTURE.md (Coordinate Systems)

### Troubleshooting
- Connection issues → TROUBLESHOOTING.md (Connection Problems)
- Tracking problems → TROUBLESHOOTING.md (Tracking Problems)
- Build errors → TROUBLESHOOTING.md (Build Problems)
- Info.plist conflict → FIX_INFO_PLIST_ERROR.md (Step-by-step fix)
- Runtime issues → TROUBLESHOOTING.md (Runtime Problems)

### Advanced Topics
- Extending the system → ARCHITECTURE.md (Extensibility Points)
- Future features → PROJECT_SUMMARY.md (Future Enhancements)
- Contributing → PROJECT_SUMMARY.md (Contributing)
- Security → ARCHITECTURE.md (Security Considerations)

## 📞 Support & Help

### Self-Service (Fastest)
1. Check **FAQ.md** for your question (50+ Q&As)
2. Review **TROUBLESHOOTING.md** for your issue
3. Run **verify_setup.sh** to check installation
4. Search documentation (Ctrl+F / Cmd+F)

### Community Support
1. Check GitHub Issues for similar problems
2. Submit new issue with details (see PROJECT_SUMMARY.md)
3. Include device info, OS versions, and error messages

### What to Include When Asking for Help
- Device models (iPhone and Mac)
- OS versions (iOS and macOS)
- Xcode version
- What you were trying to do
- What actually happened
- Error messages or screenshots
- Console logs if available

## 🎯 Learning Paths

### Path 1: Get It Running (1-2 hours)
1. Read README.md (10 min)
2. Follow XCODE_SETUP.md (45 min)
3. Review SETUP.md (5 min)
4. Test the system (30 min)

### Path 2: Understand How It Works (2-3 hours)
1. Complete Path 1
2. Read ARCHITECTURE.md (30 min)
3. Review source code (60 min)
4. Experiment with settings (30 min)

### Path 3: Become an Expert (5-10 hours)
1. Complete Paths 1 & 2
2. Read all documentation (2 hours)
3. Study source code in depth (3 hours)
4. Build custom features (4+ hours)

### Path 4: Contribute to Project (Ongoing)
1. Complete Path 3
2. Review PROJECT_SUMMARY.md for ideas
3. Fork repository
4. Make improvements
5. Submit pull requests

## 🌟 Tips for Best Results

1. **Read in order**: Start with README, then SETUP, then dive deeper
2. **Use verification**: Run verify_setup.sh before asking for help
3. **Check FAQ first**: Most questions already answered
4. **Search docs**: Use Ctrl+F to find specific topics
5. **Follow examples**: Code examples in docs are tested and work
6. **Be patient**: First-time setup takes time, but gets faster

## 📝 Documentation Maintenance

All documentation is in Markdown format and can be viewed:
- On GitHub with formatting
- In any text editor
- In Markdown preview tools
- In IDEs with Markdown support

To update documentation:
1. Edit .md files
2. Preview changes
3. Test any code examples
4. Commit with clear message

## 🚀 Next Steps

Ready to get started? Here's your path:

1. **New User** → Start with [README.md](README.md)
2. **Building Apps** → Go to [XCODE_SETUP.md](XCODE_SETUP.md)
3. **Having Issues** → Check [TROUBLESHOOTING.md](TROUBLESHOOTING.md)
4. **Want to Learn More** → Read [ARCHITECTURE.md](ARCHITECTURE.md)
5. **General Questions** → Browse [FAQ.md](FAQ.md)

---

**Questions?** Check [FAQ.md](FAQ.md) or [TROUBLESHOOTING.md](TROUBLESHOOTING.md)

**Ready to build?** Start with [XCODE_SETUP.md](XCODE_SETUP.md)

**Want to understand the system?** Read [ARCHITECTURE.md](ARCHITECTURE.md)

Happy mapping! 🌍📱💻
