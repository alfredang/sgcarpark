<div align="center">

# SG Carpark

[![Swift](https://img.shields.io/badge/Swift-5.9+-F05138?logo=swift&logoColor=white)](https://swift.org)
[![iOS](https://img.shields.io/badge/iOS-17.0+-000000?logo=apple&logoColor=white)](https://developer.apple.com/ios/)
[![SwiftUI](https://img.shields.io/badge/SwiftUI-MapKit-0A84FF?logo=apple&logoColor=white)](https://developer.apple.com/xcode/swiftui/)
[![XcodeGen](https://img.shields.io/badge/XcodeGen-project.yml-147EFB)](https://github.com/yonaskolb/XcodeGen)
[![License](https://img.shields.io/badge/license-Proprietary-lightgrey)](#license)

**Native iOS carpark availability map for Singapore drivers.**

[Report Bug](https://github.com/alfredang/sgcarparkapp/issues) · [Request Feature](https://github.com/alfredang/sgcarparkapp/issues)

</div>

## Screenshot

![SG Carpark screenshot](screenshots/sgcarpark-home.png)

## About

SG Carpark is a native SwiftUI iOS app that displays Singapore carpark availability on an interactive Apple Map. It fetches live availability from LTA DataMall, supports place search, highlights nearby parking, and opens Apple Maps directions from the selected carpark.

## Features

- Live carpark availability pins from LTA DataMall `CarParkAvailabilityv2`
- Apple Map interface with compass, scale, pitch, and user-location controls
- Search by postal code, mall, street, or place using `MKLocalSearch`
- Nearest carpark selection with when-in-use location permission
- Availability overview with total available lots and visible carpark count
- Bottom detail panel with lot count, agency, lot type, distance, and directions
- Full iPhone and iPad app icon asset catalog

## Tech Stack

| Layer | Technology |
| --- | --- |
| App | Swift, SwiftUI |
| Maps & Location | MapKit, CoreLocation |
| Networking | URLSession, async/await |
| Data Source | LTA DataMall CarParkAvailabilityv2 |
| Project Generation | XcodeGen |
| Platform | iOS 17.0+ |

## Architecture

```text
SG Carpark
├── SwiftUI App Entry
│   └── CarparkMapView
├── Presentation
│   ├── SearchBar
│   ├── OverviewStrip
│   ├── CarparkPin
│   └── BottomCarparkPanel
├── State & Coordination
│   └── CarparkMapViewModel
├── Services
│   ├── LTAClient
│   ├── SearchService
│   └── LocationService
└── Models
    ├── Carpark
    └── LTAResponse
```

## Project Structure

```text
.
├── project.yml
├── SGCarpark.xcodeproj
├── sgcarpark
│   ├── Models
│   ├── Services
│   ├── ViewModels
│   ├── Views
│   ├── Resources
│   ├── Info.plist
│   └── SGCarparkApp.swift
├── screenshots
│   └── sgcarpark-home.png
├── AppStore
│   ├── metadata.md
│   └── screenshots
└── scripts
```

## Getting Started

### Prerequisites

- macOS with Xcode installed
- iOS 17.0+ simulator or device
- [XcodeGen](https://github.com/yonaskolb/XcodeGen)
- LTA DataMall account key

### Setup

```sh
git clone https://github.com/alfredang/sgcarparkapp.git
cd sgcarpark
xcodegen generate
```

Set the LTA account key as a build setting before running the app:

```sh
export LTA_ACCOUNT_KEY="your-lta-datamall-account-key"
xcodebuild \
  -project SGCarpark.xcodeproj \
  -scheme SGCarpark \
  -destination 'platform=iOS Simulator,name=iPhone 17,OS=26.5' \
  LTA_ACCOUNT_KEY="$LTA_ACCOUNT_KEY" \
  build
```

You can also set `LTA_ACCOUNT_KEY` in Xcode under the target build settings for local development.

## App Store Preparation

Before archiving for App Store Connect:

1. Set `DEVELOPMENT_TEAM` in `project.yml` or in Xcode Signing & Capabilities.
2. Confirm the bundle identifier, display name, version, and build number.
3. Regenerate the project with `xcodegen generate`.
4. Archive from Xcode using Any iOS Device.
5. Complete App Privacy answers for location usage and network calls.

The app requests location only to find nearby carparks. The location purpose string is defined in `sgcarpark/Info.plist`.

## Security

`LTA_ACCOUNT_KEY` is intentionally blank in `project.yml` so credentials are not committed. For production, consider moving LTA calls behind a small backend proxy because account keys embedded in iOS app bundles can be extracted.

## Developed By

Tertiary Infotech Academy Pte. Ltd.

## License

Proprietary. All rights reserved.
