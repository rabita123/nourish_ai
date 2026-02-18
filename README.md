# 🥗 NourishAI — Flutter App

**AI-powered meal planner with food scanning, calorie tracking, and personalized plans.**
Works on both **Android** and **iOS**.

---

## ✅ FEATURES

| Feature | Description |
|---|---|
| 📷 Food Scanner | Photo any food/menu → AI gives exact calories + macros instantly |
| 📊 Today Dashboard | Live calorie counter, macro tracking bars, water tracker |
| 🗓 AI Meal Planner | Generate 1–7 day personalized meal plans |
| 🛒 Grocery List | Auto-generated from meal plan, tap to check off |
| 👤 Profile | Enter stats → AI calculates exact calorie/macro goals |
| 💾 Offline Storage | All data saved locally on device |

---

## 🚀 STEP-BY-STEP SETUP

### STEP 1 — Install Flutter (one time only)

**On Mac:**
```bash
# Install via homebrew
brew install --cask flutter

# Or download from: https://flutter.dev/docs/get-started/install/macos
```

**On Windows:**
```
1. Download Flutter from: https://flutter.dev/docs/get-started/install/windows
2. Extract to C:\flutter
3. Add C:\flutter\bin to your PATH environment variable
```

**Verify installation:**
```bash
flutter doctor
```
Fix any issues it shows (you need Android Studio or Xcode).

---

### STEP 2 — Get Your Free API Key

1. Go to **https://console.anthropic.com**
2. Create a free account
3. Click "API Keys" → "Create Key"
4. Copy your key (starts with `sk-ant-...`)

---

### STEP 3 — Add Your API Key to the App

Open this file:
```
nourish_ai/lib/services/ai_service.dart
```

Find this line (line 10):
```dart
static const String _apiKey = 'YOUR_ANTHROPIC_API_KEY_HERE';
```

Replace with your actual key:
```dart
static const String _apiKey = 'sk-ant-api03-YOUR-ACTUAL-KEY';
```

---

### STEP 4 — Install Dependencies

```bash
cd nourish_ai
flutter pub get
```

---

### STEP 5A — Run on Android

**Option A: Physical Android Phone**
1. Enable Developer Options on your phone:
   - Settings → About Phone → Tap "Build Number" 7 times
   - Settings → Developer Options → Enable "USB Debugging"
2. Connect phone via USB
3. Run: `flutter run`

**Option B: Android Emulator**
1. Install Android Studio from https://developer.android.com/studio
2. Open Android Studio → Device Manager → Create Virtual Device
3. Run: `flutter run`

---

### STEP 5B — Run on iPhone (iOS)

**Requires a Mac with Xcode installed.**

1. Install Xcode from Mac App Store (free)
2. Connect your iPhone via USB
3. Open Xcode once and accept license agreements
4. Run:
```bash
cd nourish_ai
flutter run
```
5. On your iPhone: Settings → General → VPN & Device Management → Trust your developer certificate

---

### STEP 6 — Build Release APK (Android — share with anyone)

```bash
flutter build apk --release
```
Your APK is at: `build/outputs/flutter-apk/app-release.apk`
Send this file to anyone with an Android phone to install.

---

### STEP 7 — Build for iOS App Store

```bash
flutter build ipa
```
Then upload with Xcode or Transporter to App Store Connect.

---

## 📁 PROJECT STRUCTURE

```
nourish_ai/
├── lib/
│   ├── main.dart              ← App entry, bottom navigation
│   ├── theme/
│   │   └── app_theme.dart     ← Colors, fonts, button styles
│   ├── models/
│   │   └── models.dart        ← All data classes
│   ├── services/
│   │   ├── ai_service.dart    ← Claude AI API calls
│   │   └── app_state.dart     ← App state + local storage
│   ├── widgets/
│   │   └── widgets.dart       ← Reusable UI components
│   └── screens/
│       ├── today_screen.dart  ← Dashboard
│       ├── scan_screen.dart   ← Food/menu scanner
│       ├── plan_screen.dart   ← Meal plan generator
│       ├── grocery_screen.dart← Grocery checklist
│       ├── profile_screen.dart← User profile & goals
│       └── meal_detail_screen.dart ← Meal details
├── android/
│   └── app/src/main/
│       └── AndroidManifest.xml ← Android permissions
├── ios/
│   └── Runner/
│       └── Info.plist         ← iOS permissions
└── pubspec.yaml               ← Dependencies
```

---

## 💰 HOW TO MONETIZE THIS APP

### Option A: Freemium Subscription
- **Free:** 5 food scans/month, 1-day meal plans
- **Pro $9.99/month:** Unlimited scans, 7-day plans, detailed analytics
- Use: **RevenueCat** (https://revenuecat.com) — free to set up

### Option B: Add In-App Purchases
```dart
// Add to pubspec.yaml:
purchases_flutter: ^6.0.0  // RevenueCat SDK
```

### Option C: Sell as White Label
Build it once, sell branded versions to gyms, dietitians, fitness coaches for $500–$2000 each.

---

## 🛠 CUSTOMIZATION

### Change app name:
- Android: `android/app/src/main/AndroidManifest.xml` → `android:label`
- iOS: `ios/Runner/Info.plist` → `CFBundleDisplayName`

### Change colors:
Edit `lib/theme/app_theme.dart` — all colors are in one place.

### Change calorie calculations:
Edit `lib/models/models.dart` → `UserProfile.calculate()` method.

---

## ❓ TROUBLESHOOTING

**`flutter doctor` shows issues:**
- Install Android Studio for Android development
- Install Xcode (Mac only) for iOS development

**API key error:**
- Make sure key starts with `sk-ant-`
- Check you have API credits at console.anthropic.com

**Camera not working on Android:**
- Make sure you granted camera permission when the app asked
- Check AndroidManifest.xml has camera permission

**Build fails:**
```bash
flutter clean
flutter pub get
flutter run
```

---

## 📞 NEXT STEPS TO LAUNCH

1. ✅ Add your API key
2. ✅ Run `flutter pub get`  
3. ✅ Test on real phone
4. 📲 Upload to Google Play Store ($25 one-time fee)
5. 📱 Upload to Apple App Store ($99/year)
6. 📣 Post on Reddit: r/mealprep, r/loseit, r/fitness
7. 💰 Add RevenueCat subscriptions

**Target audience:** US/UK/Canada/Australia users who care about nutrition.
**Pricing:** $9.99/month Pro plan.
**500 users = $5,000/month revenue.**
