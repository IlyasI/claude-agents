# iOS Development and Testing on Linux

This guide covers how to develop and test iOS applications on Linux systems, which is essential for the iOS Dusen Builder agent to operate in a Linux environment.

## Overview

While iOS app development traditionally requires macOS and Xcode, the iOS Dusen Builder agent leverages several strategies to enable development and testing on Linux:

1. **Swift on Linux** - Run Swift code and unit tests natively
2. **CI/CD Hybrid Approach** - Use Linux for orchestration, macOS runners for iOS-specific tasks
3. **Remote macOS Access** - Trigger iOS builds and UI tests on macOS machines
4. **Cross-Platform Swift Packages** - Develop shared logic that runs on both platforms

## Swift on Linux Setup

### Install Swift Toolchain

```bash
# Download Swift for Linux (Ubuntu 22.04 example)
wget https://download.swift.org/swift-5.9-release/ubuntu2204/swift-5.9-RELEASE/swift-5.9-RELEASE-ubuntu22.04.tar.gz

# Extract
tar xzf swift-5.9-RELEASE-ubuntu22.04.tar.gz

# Move to /opt
sudo mv swift-5.9-RELEASE-ubuntu22.04 /opt/swift

# Add to PATH
echo 'export PATH=/opt/swift/usr/bin:$PATH' >> ~/.bashrc
source ~/.bashrc

# Verify installation
swift --version
```

### Create Swift Package for Shared Logic

```bash
# Create a Swift package for business logic
mkdir MyiOSAppCore
cd MyiOSAppCore

swift package init --type library

# Package.swift structure
cat > Package.swift << 'EOF'
// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "MyiOSAppCore",
    platforms: [
        .iOS(.v16),
        .macOS(.v13)
    ],
    products: [
        .library(
            name: "MyiOSAppCore",
            targets: ["MyiOSAppCore"]),
    ],
    dependencies: [],
    targets: [
        .target(
            name: "MyiOSAppCore",
            dependencies: []),
        .testTarget(
            name: "MyiOSAppCoreTests",
            dependencies: ["MyiOSAppCore"]),
    ]
)
EOF

# Run tests on Linux
swift test
```

## GitHub Actions CI/CD Setup

Create a hybrid workflow that uses Linux for Swift testing and macOS for iOS-specific tasks:

```yaml
# .github/workflows/ios-ci.yml
name: iOS CI

on:
  push:
    branches: [ main, develop ]
  pull_request:
    branches: [ main, develop ]

jobs:
  # Run Swift unit tests on Linux (faster, cheaper)
  swift-tests-linux:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - name: Setup Swift
        uses: swift-actions/setup-swift@v1
        with:
          swift-version: "5.9"

      - name: Run Swift Tests
        run: |
          cd MyiOSAppCore
          swift test --parallel

      - name: Generate Code Coverage
        run: |
          swift test --enable-code-coverage
          xcrun llvm-cov export -format="lcov" \
            .build/debug/MyiOSAppCorePackageTests.xctest \
            -instr-profile .build/debug/codecov/default.profdata > coverage.lcov

      - name: Upload Coverage
        uses: codecov/codecov-action@v3
        with:
          files: ./coverage.lcov

  # Build and test iOS app on macOS
  ios-build-test:
    runs-on: macos-14  # macOS with Xcode 15+
    needs: swift-tests-linux  # Run after Linux tests pass
    steps:
      - uses: actions/checkout@v4

      - name: Select Xcode
        run: sudo xcode-select -s /Applications/Xcode_15.2.app

      - name: Build iOS App
        run: |
          xcodebuild build \
            -scheme MyiOSApp \
            -destination 'platform=iOS Simulator,name=iPhone 15 Pro' \
            -configuration Debug

      - name: Run UI Tests
        run: |
          xcodebuild test \
            -scheme MyiOSApp \
            -destination 'platform=iOS Simulator,name=iPhone 15 Pro' \
            -enableCodeCoverage YES \
            -resultBundlePath TestResults

      - name: Upload Test Results
        if: always()
        uses: actions/upload-artifact@v3
        with:
          name: test-results
          path: TestResults.xcresult

  # Optional: Deploy to TestFlight
  deploy-testflight:
    runs-on: macos-14
    needs: ios-build-test
    if: github.ref == 'refs/heads/main'
    steps:
      - uses: actions/checkout@v4

      - name: Build and Upload to TestFlight
        env:
          APP_STORE_CONNECT_API_KEY: ${{ secrets.APP_STORE_CONNECT_API_KEY }}
        run: |
          # Build archive
          xcodebuild archive \
            -scheme MyiOSApp \
            -archivePath MyiOSApp.xcarchive \
            -configuration Release

          # Export IPA
          xcodebuild -exportArchive \
            -archivePath MyiOSApp.xcarchive \
            -exportPath . \
            -exportOptionsPlist ExportOptions.plist

          # Upload to TestFlight (using fastlane or xcrun altool)
          xcrun altool --upload-app \
            --type ios \
            --file MyiOSApp.ipa \
            --apiKey $APP_STORE_CONNECT_API_KEY
```

## Remote macOS Testing

For teams that need to run iOS builds from Linux, you can:

### Option 1: Self-Hosted macOS Runners

```bash
# On your macOS machine, set up a GitHub Actions runner
mkdir actions-runner && cd actions-runner

# Download the runner
curl -o actions-runner-osx-x64-2.311.0.tar.gz \
  -L https://github.com/actions/runner/releases/download/v2.311.0/actions-runner-osx-x64-2.311.0.tar.gz

# Extract
tar xzf actions-runner-osx-x64-2.311.0.tar.gz

# Configure
./config.sh --url https://github.com/your-org/your-repo --token YOUR_TOKEN

# Run as a service
./svc.sh install
./svc.sh start
```

### Option 2: SSH into macOS Build Server

```bash
# From Linux, trigger builds on a macOS machine
ssh mac-build-server "cd ~/ios-projects/MyiOSApp && \
  xcodebuild test \
    -scheme MyiOSApp \
    -destination 'platform=iOS Simulator,name=iPhone 15 Pro'"

# Retrieve test results
scp -r mac-build-server:~/ios-projects/MyiOSApp/TestResults.xcresult ./
```

### Option 3: Cloud-Based macOS Services

Use cloud providers with macOS instances:
- **AWS EC2 Mac Instances** (mac1.metal, mac2.metal)
- **MacStadium** - Dedicated macOS cloud hosting
- **Cirrus CI** - Free macOS CI for open source

```yaml
# Example: Cirrus CI configuration (.cirrus.yml)
macos_task:
  macos_instance:
    image: ghcr.io/cirruslabs/macos-ventura-xcode:latest

  test_script:
    - xcodebuild test -scheme MyiOSApp \
        -destination 'platform=iOS Simulator,name=iPhone 15 Pro'
```

## Development Workflow

### Recommended Structure

```
MyiOSApp/
├── MyiOSApp/                    # iOS app (requires macOS to build)
│   ├── MyiOSAppApp.swift
│   ├── Views/
│   ├── Theme/                   # Dusen Dusen design system
│   └── Info.plist
├── MyiOSAppCore/                # Swift package (works on Linux!)
│   ├── Package.swift
│   ├── Sources/
│   │   └── MyiOSAppCore/
│   │       ├── Models/
│   │       ├── Services/
│   │       └── ViewModels/
│   └── Tests/
│       └── MyiOSAppCoreTests/
├── .github/
│   └── workflows/
│       └── ios-ci.yml
└── README.md
```

### Linux Development Flow

1. **Develop Business Logic on Linux**
   ```bash
   cd MyiOSAppCore

   # Edit models, services, view models
   vim Sources/MyiOSAppCore/Models/User.swift

   # Run tests instantly on Linux
   swift test

   # Watch mode for continuous testing
   while true; do swift test; sleep 1; done
   ```

2. **Commit and Push**
   ```bash
   git add .
   git commit -m "Add user authentication logic"
   git push origin feature/auth
   ```

3. **CI Automatically Tests on macOS**
   - GitHub Actions picks up the push
   - Runs Swift tests on Linux (fast feedback)
   - Builds iOS app on macOS runner
   - Runs UI tests on iOS Simulator
   - Reports results back

4. **Local iOS Testing (if you have macOS access)**
   ```bash
   # SSH into macOS machine
   ssh mac-mini

   # Pull latest changes
   cd ~/MyiOSApp && git pull

   # Open in Xcode
   open MyiOSApp.xcodeproj

   # Or run from command line
   xcodebuild test -scheme MyiOSApp \
     -destination 'platform=iOS Simulator,name=iPhone 15 Pro'
   ```

## Tools and Utilities

### Swift Format (works on Linux)

```bash
# Install swift-format
git clone https://github.com/apple/swift-format.git
cd swift-format
swift build -c release
sudo cp .build/release/swift-format /usr/local/bin/

# Format code
swift-format format --in-place --recursive Sources/
```

### SwiftLint (macOS only, but can run via Docker)

```bash
# Run SwiftLint via Docker on Linux
docker run -it --rm -v $(pwd):/workspace \
  norionomura/swiftlint:latest \
  swiftlint lint --path /workspace
```

### Previewing SwiftUI (requires macOS)

For SwiftUI previews, you'll need macOS. However, you can:
- Use CI to generate screenshots
- Set up remote desktop to macOS machine
- Use cloud-based Xcode environments like **Xcode Cloud**

## Testing Strategy for iOS Dusen Builder

The agent follows this testing hierarchy:

### Level 1: Unit Tests (Linux)
- Business logic in Swift packages
- Data models and transformations
- API clients and services
- View model logic
- **Run on**: Linux (fast, local)

### Level 2: Integration Tests (Linux or macOS)
- Cross-platform Swift packages
- API integration tests
- Data persistence tests
- **Run on**: Linux (when possible), macOS (when iOS-specific)

### Level 3: UI Tests (macOS required)
- SwiftUI view rendering
- User interaction flows
- Accessibility testing
- Visual regression tests
- **Run on**: macOS via CI/CD

### Level 4: Device Testing (macOS required)
- Real device testing
- Performance profiling
- TestFlight beta distribution
- **Run on**: macOS with physical devices or cloud device farms

## Example: Testing a Dusen Dusen App

```bash
# On Linux: Test core business logic
cd HabitTrackerCore
swift test

# Sample output:
# Test Suite 'HabitTrackerCoreTests' passed at 2025-10-17 23:45:12.
# Executed 47 tests, with 0 failures (0 unexpected)

# Commit changes
git add .
git commit -m "Add streak calculation logic with tests"
git push

# CI automatically:
# 1. Runs Swift tests on Linux ✓
# 2. Builds iOS app on macOS ✓
# 3. Runs UI tests on simulator ✓
# 4. Generates screenshots ✓
# 5. Deploys to TestFlight (if on main branch) ✓
```

## Limitations and Workarounds

### Limitations
- **No Xcode on Linux**: Cannot build iOS binaries locally
- **No iOS Simulator on Linux**: Cannot run UI tests locally
- **No SwiftUI previews**: Cannot see live UI updates
- **No Interface Builder**: Cannot use .storyboard or .xib files

### Workarounds
1. **Use CI/CD heavily**: Let GitHub Actions handle iOS builds
2. **Maximize Swift package usage**: Test as much as possible on Linux
3. **Remote macOS access**: SSH or remote desktop for occasional needs
4. **Cloud Xcode**: Services like **Codemagic** or **Bitrise** provide macOS environments
5. **SwiftUI code-first**: Avoid Interface Builder, use pure SwiftUI (no visual tools needed)

## iOS Dusen Builder Agent Usage

The agent handles all of this automatically:

```bash
# Activate the agent
/ios-dusen-builder

# Agent prompt:
"Build me a habit tracker app with streak visualization"

# Agent will:
# 1. Create Swift package for core logic
# 2. Set up GitHub Actions workflow
# 3. Implement Dusen Dusen design system
# 4. Write comprehensive tests (runnable on Linux)
# 5. Create iOS app that imports the core package
# 6. Configure CI to build and test on macOS
# 7. Deploy to TestFlight
```

## Resources

- **Swift on Linux**: https://www.swift.org/download/
- **GitHub Actions for iOS**: https://docs.github.com/en/actions/automating-builds-and-tests/building-and-testing-swift
- **AWS EC2 Mac**: https://aws.amazon.com/ec2/instance-types/mac/
- **Fastlane**: https://fastlane.tools/ (automation for iOS deployment)
- **SwiftFormat**: https://github.com/apple/swift-format

---

**The iOS Dusen Builder agent is now ready to develop beautiful iOS apps from Linux!**
