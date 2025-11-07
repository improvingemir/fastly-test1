# Weather Notifier - iOS App Setup Guide

## 📱 Complete iOS Weather App with Daily Notifications

This is a **production-ready** iOS weather application that provides:
- ☀️ Real-time weather updates based on current location
- 📍 Location-based weather forecasting
- 🔔 Daily notifications at user-specified times
- 👕 Smart clothing recommendations
- 🌡️ 5-day weather forecast
- 🔒 Secure with proper privacy permissions
- 💻 Mac Catalyst support for testing on MacBook

---

## 🚀 Quick Start Guide

### Prerequisites

1. **Mac with macOS** (required for iOS development)
2. **Xcode 14.0 or later** ([Download from App Store](https://apps.apple.com/app/xcode/id497799835))
3. **OpenWeatherMap API Key** (free - see below)

### Step 1: Get Your Free Weather API Key

1. Go to [OpenWeatherMap](https://openweathermap.org/api)
2. Click "Sign Up" and create a free account
3. Verify your email
4. Go to "API Keys" section in your account
5. Copy your API key (it looks like: `a1b2c3d4e5f6g7h8i9j0k1l2m3n4o5p6`)

### Step 2: Open Project in Xcode

```bash
# Navigate to the project directory
cd /workspace

# Open the Xcode project
open WeatherNotifier.xcodeproj
```

### Step 3: Add Your API Key

1. In Xcode, open `WeatherNotifier/Services/WeatherService.swift`
2. Find line 20:
   ```swift
   private let apiKey = "YOUR_API_KEY_HERE"
   ```
3. Replace `YOUR_API_KEY_HERE` with your actual API key:
   ```swift
   private let apiKey = "a1b2c3d4e5f6g7h8i9j0k1l2m3n4o5p6"
   ```
4. Save the file (⌘+S)

### Step 4: Configure Signing

1. In Xcode, select the **WeatherNotifier** project in the navigator
2. Select the **WeatherNotifier** target
3. Go to **Signing & Capabilities** tab
4. Select your **Team** (or click "Add Account" to add your Apple ID)
5. The bundle identifier `com.weathernotifier.app` will be automatically configured

### Step 5: Run on Simulator or Device

#### Option A: Run on iOS Simulator (Recommended for Testing)
1. In Xcode, select a simulator (e.g., "iPhone 15 Pro")
2. Click the **Play** button (▶️) or press ⌘+R
3. The app will build and launch in the simulator

#### Option B: Run on Your iPhone
1. Connect your iPhone to your Mac via USB
2. Trust the computer if prompted on your iPhone
3. In Xcode, select your iPhone from the device list
4. Click the **Play** button (▶️) or press ⌘+R
5. If you see a "Developer Mode" alert, enable it in Settings

#### Option C: Run on MacBook (Mac Catalyst)
1. In Xcode, go to the device selector
2. Choose **My Mac (Designed for iPad)**
3. Click the **Play** button (▶️) or press ⌘+R
4. The app will run natively on your MacBook!

---

## 📖 How to Use the App

### First Launch

1. **Location Permission**: The app will ask for location access
   - Select "Allow While Using App" or "Allow Once"
   - This is required to get weather for your location

2. **Notification Permission**: The app will ask to send notifications
   - Select "Allow" to receive daily weather updates

### Main Features

#### 🌤️ Current Weather
- View current temperature, conditions, and weather emoji
- See "feels like" temperature, humidity, and wind speed
- Automatically updates when you open the app

#### 👔 Smart Clothing Recommendations
- Get personalized clothing suggestions based on:
  - Temperature (Fahrenheit)
  - Weather conditions (rain, snow, etc.)
  - Wind speed
- See recommended outfit and accessories
- Helpful advice for what to wear

#### 📅 5-Day Forecast
- Scroll through the 5-day weather forecast
- See high/low temperatures for each day
- Visual weather icons for quick understanding

#### ⚙️ Settings (Tap gear icon)
- **Enable/Disable Notifications**: Toggle daily weather alerts
- **Set Notification Time**: Choose when you want your daily notification
- **Test Notification**: Send a test notification immediately
- **View Location Status**: Check location permissions
- **App Information**: Version and API provider details

### Daily Notifications

Once enabled, you'll receive a notification at your chosen time with:
- Tomorrow's weather condition and temperature
- Weather emoji (☀️🌧️❄️☁️)
- Personalized clothing advice
- List of recommended accessories
- Helpful tips (e.g., "Don't forget your umbrella!")

---

## 🔒 Security & Privacy Features

### Production-Ready Security

✅ **Location Privacy**
- Uses "When In Use" authorization (most privacy-friendly)
- Clear usage descriptions in Info.plist
- Location only requested when needed

✅ **HTTPS Only**
- App Transport Security (ATS) enabled
- Forces TLS 1.2 minimum for all connections
- No insecure HTTP requests allowed

✅ **Data Storage**
- User preferences stored locally using UserDefaults
- No sensitive data sent to external servers
- Only shares location with OpenWeatherMap API

✅ **Background Safety**
- Proper background mode configuration
- Location updates only when necessary
- Battery-efficient implementation

---

## 🏗️ Project Structure

```
WeatherNotifier/
├── WeatherNotifierApp.swift          # App entry point
├── Info.plist                        # Privacy permissions & config
├── Models/
│   ├── WeatherData.swift            # Weather data models
│   └── ClothingRecommendation.swift # Clothing logic
├── Services/
│   ├── WeatherService.swift         # Weather API integration
│   ├── LocationManager.swift        # Location services
│   └── NotificationManager.swift    # Notification scheduling
├── Views/
│   ├── ContentView.swift           # Main weather display
│   └── SettingsView.swift          # Settings screen
└── Assets.xcassets/                # App icons & colors
```

---

## 🎨 Features Breakdown

### 1. Weather Service (`WeatherService.swift`)
- Fetches current weather from OpenWeatherMap API
- Gets 5-day forecast
- Processes weather data for tomorrow's notifications
- Error handling and loading states
- Uses async/await for modern Swift concurrency

### 2. Location Manager (`LocationManager.swift`)
- Secure CoreLocation integration
- Authorization status tracking
- Location updates with proper error handling
- Privacy-first implementation

### 3. Notification Manager (`NotificationManager.swift`)
- Daily notification scheduling
- User-configurable notification time
- Rich notifications with weather details
- Test notification feature
- Background task registration

### 4. Clothing Recommendations (`ClothingRecommendation.swift`)
- Temperature-based outfit suggestions
- Weather condition modifiers (rain, snow, wind)
- Accessory recommendations
- Contextual advice

### 5. Modern UI (`ContentView.swift` & `SettingsView.swift`)
- Beautiful gradient backgrounds
- SwiftUI for modern, responsive design
- Smooth animations and transitions
- Dark mode support (automatic)
- iPad and Mac Catalyst support

---

## 🧪 Testing Checklist

### Basic Functionality
- [ ] App launches without crashes
- [ ] Location permission requested
- [ ] Weather data loads correctly
- [ ] Temperature displays in Fahrenheit
- [ ] Clothing recommendations appear
- [ ] 5-day forecast shows correctly

### Notifications
- [ ] Notification permission requested
- [ ] Can enable/disable notifications in Settings
- [ ] Can set notification time
- [ ] Test notification works
- [ ] Daily notification arrives at scheduled time

### Edge Cases
- [ ] App handles no internet connection gracefully
- [ ] App handles location permission denial
- [ ] App handles invalid API key
- [ ] App works in different weather conditions
- [ ] App works in different locations

---

## 🛠️ Customization Options

### Change Temperature Units to Celsius

In `WeatherService.swift`, line 34-35:
```swift
// Change this:
let urlString = "\(baseURL)/weather?lat=\(latitude)&lon=\(longitude)&appid=\(apiKey)&units=imperial"

// To this:
let urlString = "\(baseURL)/weather?lat=\(latitude)&lon=\(longitude)&appid=\(apiKey)&units=metric"
```

Then update temperature display in `WeatherData.swift` to show °C instead of °F.

### Change App Color Scheme

Edit `Assets.xcassets/AccentColor.colorset/Contents.json` to change the accent color.

### Modify Clothing Recommendations

Edit the temperature ranges and recommendations in `ClothingRecommendation.swift` (lines 20-70).

### Change Bundle Identifier

In Xcode project settings, update the bundle identifier from `com.weathernotifier.app` to your preferred identifier.

---

## 🐛 Troubleshooting

### "Invalid API Key" Error
- Make sure you added your API key to `WeatherService.swift`
- Verify your API key is active on OpenWeatherMap
- New API keys can take up to 2 hours to activate

### Location Not Working
- Check if location services are enabled in device settings
- Ensure you granted location permission to the app
- Try restarting the app

### Notifications Not Showing
- Check notification permission in device Settings
- Ensure notifications are enabled in app Settings
- Test with "Send Test Notification" button
- New notification permissions may require app restart

### Build Errors
- Make sure you're using Xcode 14.0 or later
- Clean build folder: Product → Clean Build Folder (⌘+Shift+K)
- Restart Xcode
- Check that all Swift files are included in the target

### App Crashes on Launch
- Check Xcode console for error messages
- Verify Info.plist privacy descriptions are present
- Ensure all required files are in the project

---

## 📱 Supported Platforms

- ✅ iOS 16.0 or later
- ✅ iPadOS 16.0 or later
- ✅ macOS 13.0 or later (via Mac Catalyst)
- ✅ iPhone (all models iOS 16+)
- ✅ iPad (all models iPadOS 16+)
- ✅ Mac with Apple Silicon or Intel

---

## 🔄 App Store Submission (Optional)

If you want to publish this app to the App Store:

1. **Create App Store Connect Account**
   - Requires Apple Developer Program membership ($99/year)
   - Create app listing at [App Store Connect](https://appstoreconnect.apple.com)

2. **Prepare App Store Assets**
   - App icon (1024x1024)
   - Screenshots for different device sizes
   - App description and keywords
   - Privacy policy URL

3. **Archive and Submit**
   - In Xcode: Product → Archive
   - Upload to App Store Connect
   - Submit for review

4. **Privacy Requirements**
   - This app already includes all required privacy descriptions
   - You'll need to declare data collection practices in App Store Connect

---

## 📚 Additional Resources

### Documentation
- [OpenWeatherMap API Docs](https://openweathermap.org/api)
- [Apple Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/)
- [SwiftUI Documentation](https://developer.apple.com/documentation/swiftui/)
- [CoreLocation Framework](https://developer.apple.com/documentation/corelocation)
- [UserNotifications Framework](https://developer.apple.com/documentation/usernotifications)

### Learning Resources
- [Swift Programming Language](https://docs.swift.org/swift-book/)
- [iOS Development Tutorials](https://developer.apple.com/tutorials/app-dev-training)

---

## 🤝 Support

### Need Help?

1. Check the Troubleshooting section above
2. Review Xcode console for detailed error messages
3. Verify all setup steps were completed correctly
4. Test with a different device or simulator

---

## 📄 License & Attribution

### OpenWeatherMap
This app uses the OpenWeatherMap API for weather data. Free tier includes:
- Current weather
- 5-day / 3-hour forecast
- 1,000 API calls per day
- Non-commercial use

### Code
This app is provided as-is for educational and personal use.

---

## ✅ Setup Complete!

Your Weather Notifier app is ready to use. Enjoy accurate weather forecasts with personalized clothing recommendations! 🎉

**Quick Start Reminder:**
1. Add your API key to `WeatherService.swift`
2. Open project in Xcode
3. Select a simulator or device
4. Press ⌘+R to run
5. Allow location and notification permissions
6. Set your notification time in Settings

Stay prepared for any weather! ☀️🌧️❄️
