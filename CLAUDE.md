# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

iOS/iPadOS app (iPhone + iPad) built with SwiftUI, targeting iOS 18.2+. Created with Xcode 16.2, Swift 5.0. No external dependencies.

**Bundle ID:** `com.yespeace.Winamp`

## Build & Test Commands

Build for simulator:
```bash
xcodebuild -project Winamp.xcodeproj -scheme Winamp -sdk iphonesimulator -destination 'platform=iOS Simulator,name=iPhone 16' build
```

Run all tests:
```bash
xcodebuild -project Winamp.xcodeproj -scheme Winamp -sdk iphonesimulator -destination 'platform=iOS Simulator,name=iPhone 16' test
```

Run a single unit test:
```bash
xcodebuild -project Winamp.xcodeproj -scheme Winamp -sdk iphonesimulator -destination 'platform=iOS Simulator,name=iPhone 16' test -only-testing:WinampTests/WinampTests/testName
```

Run a single UI test:
```bash
xcodebuild -project Winamp.xcodeproj -scheme Winamp -sdk iphonesimulator -destination 'platform=iOS Simulator,name=iPhone 16' test -only-testing:WinampUITests/WinampUITests/testName
```

## Project Structure

Three Xcode targets using file-system synchronized groups (no manual file registration in `project.pbxproj`):

- **`Winamp/`** — Main app source. Entry point: `WinampApp.swift` (`@main`). Root view: `ContentView.swift`.
- **`WinampTests/`** — Unit tests using Swift Testing framework (`import Testing`, `@Test` macros, `#expect`).
- **`WinampUITests/`** — UI tests using XCTest (`import XCTest`, `XCUIApplication`).

## Testing Frameworks

- Unit tests use **Swift Testing** (not XCTest) — use `@Test` and `#expect(...)`.
- UI tests use **XCTest** — use `XCTAssert` and `XCUIApplication`.
