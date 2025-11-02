# Calorie Tracker App

A modern, production-ready calorie tracking application built with SwiftUI and Core Data.

## Features

- **Dashboard View** - Visualize daily progress towards calorie goals
- **Food Diary** - Track meals across breakfast, lunch, dinner, and snacks
- **Food Search** - Search a comprehensive food database
- **Add Custom Foods** - Create entries for custom meals
- **Chart Visualization** - Weekly progress charts
- **Goal Setting** - Customize daily calorie and macro goals
- **Data Persistence** - All data saved locally with Core Data

## Architecture

- **MVVM Pattern** - Clean separation of model, view, and view model
- **Core Data** - Robust data persistence
- **SwiftUI** - Modern declarative UI framework
- **Combine** - Reactive programming for data binding

## UI Design Principles

- Clean, modern interface with intuitive navigation
- Color-coded progress indicators
- Responsive charts for visual data representation
- Contextual feedback and clear information hierarchy

## How to Set Up App Icons and Launch Screen

### App Icons
1. Create app icons in the following sizes:
   - 20x20, 29x29, 40x40, 58x58, 60x60, 76x76, 83.5x83.5, 1024x1024 pixels
2. In Xcode:
   - Select your project in the Project Navigator
   - Select your app target
   - Go to the "General" tab
   - In the "App Icons and Launch Images" section, click on the current app icon
   - Select "Use Asset Catalog" if not already selected
   - Open the AppIcon asset catalog and drag/drop the appropriately sized icons

### Launch Screen
1. In Xcode:
   - Create a new file (File > New > File...)
   - Select "Launch Screen" under User Interface
   - Name it "LaunchScreen.storyboard"
2. Design your launch screen with:
   - App logo/branding in the center
   - App name below the logo
   - Consistent color scheme with your app
3. In the project settings under "General" tab, set "Launch Screen File" to your new storyboard

### Color Scheme
The app currently uses:
- Primary: Blue (`Color.blue`)
- Success: Green (`Color.green`)
- Warning: Red (`Color.red`)
- Background: System background colors
- Text: System primary and secondary colors

### SF Symbols Used
- `house.fill` - Home tab
- `book.fill` - Diary tab
- `plus.circle.fill` - Add tab
- `gearshape.fill` - Settings tab

## App Store Submission Requirements

### Metadata
- App Name: "Calorie Tracker Pro"
- Subtitle: "Track your nutrition with ease"
- Description: A complete calorie tracking solution with intuitive interface and comprehensive features.
- Keywords: calorie, tracker, nutrition, diet, health, fitness
- Support URL: Your support website
- Marketing URL: Your marketing website

### Screenshots
Prepare screenshots for all required device sizes showing:
1. Home dashboard with progress visualization
2. Food diary with sample entries
3. Food search functionality
4. Settings view with goal configuration
5. Chart visualization

### App Privacy
- Data is stored locally on the device
- No personal data is collected or transmitted
- No third-party analytics are used

### Review Notes
- App does not require internet connection
- All functionality works offline
- Data is stored locally on the device