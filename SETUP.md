# DuckBucks — Xcode Project Setup

## Create the Xcode project

1. Open Xcode → **File > New > Project**
2. Choose **iOS > App**
3. Set:
   - **Product Name:** `DuckBucks`
   - **Bundle Identifier:** `com.duckbucks.app`
   - **Interface:** SwiftUI
   - **Language:** Swift
   - Uncheck CoreData & Tests for now

## Add source files

Delete the generated `ContentView.swift` and `DuckBucksApp.swift`.
Add all files from the `DuckBucks/` folder by dragging them into the Xcode project navigator (keep folder structure).

## Add the Widget Extension

1. **File > New > Target**
2. Choose **Widget Extension**
3. Set:
   - **Product Name:** `DuckBucksWidget`
   - **Bundle Identifier:** `com.duckbucks.app.widget`
   - **Include Configuration Intent:** No
4. Delete the auto-generated widget Swift file and replace with `DuckBucksWidget/DuckBucksWidget.swift`

## Configure App Groups (critical for widget data sharing)

Both the **main app** and **widget extension** need the same App Group.

### Main App target:
1. Select `DuckBucks` target → **Signing & Capabilities**
2. Click **+ Capability** → **App Groups**
3. Add group: `group.com.duckbucks.app`

### Widget target:
1. Select `DuckBucksWidget` target → **Signing & Capabilities**
2. Add the same App Group: `group.com.duckbucks.app`

## Minimum deployment target

Set both targets to **iOS 16.0+** (required for lock screen widgets via `accessoryCircular`, `accessoryRectangular`, `accessoryInline`).

## Widget bundle note

The widget file has `@main` on `DuckBucksWidgetBundle`. Make sure the **main app** target does NOT include `DuckBucksWidget.swift`, and the **widget target** does NOT include `DuckBucksApp.swift`.

## Run it

Build & run on a real device or iOS 16+ simulator. To add the lock screen widget:
- Long-press the lock screen → **Customize** → **Add Widgets**
- Look for **DuckBucks**
