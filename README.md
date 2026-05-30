# AEGIS 2.0 — Android Emergency App with GIS

A production-ready Flutter mobile app prototype for reporting and managing emergency incidents with real-time GIS mapping.

---

## Tech Stack

| Layer | Technology |
|---|---|
| Framework | Flutter 3.x (Dart) |
| Architecture | MVVM + Repository Pattern |
| State Management | Provider |
| Auth | Firebase Authentication (Email/Password) |
| Database | Cloud Firestore |
| File Storage | Firebase Storage |
| Mapping | Google Maps Flutter |
| Location | Geolocator + Geocoding |
| Image | image_picker |

---

## Project Structure

```
lib/
├── main.dart                        # App entry point, MultiProvider setup
├── navigation/
│   └── app_router.dart              # Named route definitions
├── data/
│   ├── models/
│   │   ├── user_model.dart          # UserModel with fromJson/toJson/copyWith
│   │   └── emergency_report_model.dart
│   ├── repositories/
│   │   ├── auth_repository.dart     # Firebase Auth + Firestore user ops
│   │   └── report_repository.dart  # Firestore report CRUD + Storage upload
│   └── services/
│       └── firebase_service.dart   # Singleton Firebase instance wrapper
├── viewmodels/
│   ├── auth_viewmodel.dart          # Auth state (login, register, logout)
│   ├── report_viewmodel.dart        # Report submission and listing
│   └── map_viewmodel.dart           # Map markers and report loading
└── ui/
    ├── splash_screen.dart
    ├── auth/
    │   ├── login_screen.dart
    │   └── register_screen.dart
    ├── citizen/
    │   ├── citizen_home_screen.dart
    │   ├── emergency_report_screen.dart
    │   ├── my_reports_screen.dart
    │   └── report_details_screen.dart
    ├── admin/
    │   └── admin_dashboard_screen.dart
    ├── map/
    │   └── map_screen.dart
    └── widgets/
        ├── status_badge.dart
        ├── emergency_type_card.dart
        └── report_card.dart
```

---

## Setup Instructions

### 1. Prerequisites

- Flutter SDK >= 3.0.0 (https://flutter.dev/docs/get-started/install)
- Android Studio or VS Code with Flutter extension
- Firebase account (https://console.firebase.google.com/)
- Google Cloud Console account (for Maps API key)

### 2. Clone and Install Dependencies

```bash
git clone <repo-url>
cd aegis-2.0-mobile
flutter pub get
```

### 3. Firebase Project Setup

1. Go to https://console.firebase.google.com/
2. Create a new project named "AEGIS 2.0" (or any name)
3. **Enable Authentication:**
   - Go to Authentication → Sign-in method
   - Enable **Email/Password** provider
4. **Enable Cloud Firestore:**
   - Go to Firestore Database → Create database
   - Start in **test mode** for development (apply security rules later)
5. **Enable Firebase Storage:**
   - Go to Storage → Get started
   - Start in test mode

### 4. Android Configuration (google-services.json)

1. In Firebase Console → Project Settings → General
2. Click "Add app" → Android
3. Enter package name: `com.example.aegis_mobile`
4. Download `google-services.json`
5. Replace `android/app/google-services.json` with the downloaded file

### 5. Google Maps API Key (Android)

1. Go to https://console.cloud.google.com/
2. Enable the **Maps SDK for Android** API
3. Create an API key
4. Open `android/app/build.gradle` and replace `YOUR_GOOGLE_MAPS_API_KEY`:
   ```gradle
   manifestPlaceholders += [mapsApiKey: "YOUR_ACTUAL_API_KEY_HERE"]
   ```

### 6. iOS Configuration (optional)

1. In Firebase Console → Project Settings → Add app → iOS
2. Enter bundle ID: `com.example.aegisMobile`
3. Download `GoogleService-Info.plist`
4. Place in `ios/Runner/GoogleService-Info.plist`
5. Add Maps API key to `ios/Runner/AppDelegate.swift`:
   ```swift
   import GoogleMaps
   GMSServices.provideAPIKey("YOUR_GOOGLE_MAPS_API_KEY")
   ```

---

## Running the App

```bash
# Run on connected Android device or emulator
flutter run

# Build APK
flutter build apk --release

# Build App Bundle (for Play Store)
flutter build appbundle --release
```

---

## User Roles

| Role | Access | Navigation |
|---|---|---|
| `citizen` | Submit reports, view own reports, view map | CitizenHomeScreen |
| `admin` | View all reports, update status, admin dashboard | AdminDashboardScreen |
| `responder` | View all reports, update status, admin dashboard | AdminDashboardScreen |

To set a user as admin, manually update their Firestore document:
```
users/{uid} → role: "admin"
```

---

## Emergency Types

| Type | Icon |
|---|---|
| Medical Emergency | local_hospital |
| Fire Incident | local_fire_department |
| Road Accident | car_crash |
| Crime / Security | security |
| Natural Disaster | storm |
| Road Obstruction | warning |
| Other Emergency | emergency |

---

## Report Status Values

| Status | Color | Meaning |
|---|---|---|
| Pending | Orange | Newly submitted, awaiting review |
| Verified | Blue | Confirmed by authority |
| Responding | Red | First responders dispatched |
| Resolved | Green | Incident resolved |
| Rejected | Gray | Report rejected (duplicate, false alarm) |

---

## Firestore Security Rules

Apply these rules in Firebase Console → Firestore → Rules:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    // Users can read/write their own profile
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
      allow read: if request.auth != null &&
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['admin', 'responder'];
    }

    // Emergency reports
    match /emergency_reports/{reportId} {
      // Anyone authenticated can create a report
      allow create: if request.auth != null;
      // Reporter can read their own report
      allow read: if request.auth != null &&
        (resource.data.reporterUid == request.auth.uid ||
         get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['admin', 'responder']);
      // Only admin/responder can update status
      allow update: if request.auth != null &&
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['admin', 'responder'];
    }
  }
}
```

---

## Firebase Storage Rules

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /report_images/{imageId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.resource.size < 5 * 1024 * 1024;
    }
  }
}
```

---

## Design System

| Token | Value |
|---|---|
| Primary | `#0A1628` (Dark Navy) |
| Emergency | `#D32F2F` (Red) |
| Secondary | `#00BCD4` (Cyan) |
| Background | `#F5F5F5` (Light Gray) |
| Surface | `#FFFFFF` (White) |

---

## Known Limitations (Prototype)

- iOS has not been fully configured (requires Xcode + Apple Developer account)
- Google Maps requires a valid API key with billing enabled
- For production, replace test Firebase security rules with the rules above
- Image compression is basic (JPEG 80% quality, max 1280px)
- Background location is declared but not used in MVP

---

## Future Features (Planned)

- **Hazard Detection Support** — AI/ML-based analysis of report images
- **Internet-Based Controller** — IoT integration for remote emergency response systems
- **Push Notifications** — Real-time alerts for responders
- **Analytics Dashboard** — Heatmaps, trends, response time metrics
- **Offline Mode** — Report caching for low-connectivity areas
