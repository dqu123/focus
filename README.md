# Focus - Screen Time Limiting App

An iOS app that uses the Screen Time API to limit app usage with customizable schedules and time limits.

## Features

- **App Selection**: Choose which apps to limit using the FamilyControls framework
- **Time Limits**: Set a maximum time per hour for selected apps (e.g., 1 minute of Instagram per hour)
- **Scheduling**: Create multiple schedules with specific times and days of the week
  - Example: Limit apps from 10:30 AM to 12:00 PM and 1:30 PM to 5:00 PM on weekdays

## Requirements

- iOS 15.0 or later
- Xcode 13.0 or later
- Swift 5.5 or later

## Setup Instructions

### 1. Create Xcode Project

1. Open Xcode
2. Create a new project:
   - Choose "App" template
   - Product Name: `Focus`
   - Interface: SwiftUI
   - Language: Swift
   - Bundle Identifier: `com.yourcompany.Focus` (or your preferred identifier)

### 2. Add Screen Time Capability

1. Select your project in the navigator
2. Select your target
3. Go to "Signing & Capabilities" tab
4. Click "+ Capability"
5. Add "Family Controls" capability
   - This automatically adds the required entitlements

### 3. Copy Source Files

Copy all Swift files from the `Focus/` directory into your Xcode project:
- `FocusApp.swift`
- `ContentView.swift`
- `ScreenTimeManager.swift`
- `Models.swift`
- `AppSelectionView.swift`
- `TimeLimitView.swift`
- `ScheduleEditView.swift`

### 4. Update Info.plist

Make sure your `Info.plist` includes the `NSFamilyControlsUsageDescription` key (already included in the provided Info.plist).

### 5. Build and Run

1. Connect an iOS device (Screen Time API requires a physical device; it doesn't work in the simulator)
2. Select your device as the build destination
3. Build and run the app (⌘R)

## Usage

1. **Authorization**: When you first open the app, you'll need to grant Screen Time permissions. Tap "Request Authorization" and follow the system prompts.

2. **Select Apps**: 
   - Navigate to "Select Apps"
   - Tap "Select Apps" to open the FamilyActivityPicker
   - Choose the apps you want to limit

3. **Set Time Limit**:
   - Go to "Time Limit Per Hour"
   - Set the maximum time allowed per hour using the pickers
   - Example: 1 minute = 1 minute of app usage per hour during active schedules

4. **Create Schedule**:
   - Navigate to "Schedule" section
   - Tap "Add Schedule"
   - Set start and end times
   - Select which days of the week this schedule should apply
   - Save the schedule

5. **Apply Settings**: Tap "Apply Settings" to activate your restrictions.

## How It Works

The app uses the following iOS frameworks:

- **FamilyControls**: Provides authorization and app selection via `FamilyActivityPicker`
- **ManagedSettings**: Applies app blocking and shields during scheduled periods

## Important Notes

⚠️ **Physical Device Required**: The Screen Time API requires a physical iOS device. It will not work in the iOS Simulator.

⚠️ **Per-Hour Limiting**: iOS Screen Time API doesn't directly support per-hour time limits. The current implementation blocks apps during scheduled periods. For true per-hour enforcement, you would need to:
- Use background tasks or notifications to check usage periodically
- Temporarily block/unblock apps based on hourly usage tracking
- Or use MDM (Mobile Device Management) solutions for enterprise environments

## Project Structure

```
Focus/
├── FocusApp.swift          # App entry point
├── ContentView.swift       # Main navigation view
├── ScreenTimeManager.swift # Screen Time API integration
├── Models.swift            # Schedule data model
├── AppSelectionView.swift  # App selection UI
├── TimeLimitView.swift     # Time limit configuration
├── ScheduleEditView.swift  # Schedule creation/editing
└── Info.plist             # App configuration
```

## License

This project is provided as-is for educational purposes.

