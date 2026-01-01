# VarnitMap

VarnitMap is a Flutter application that integrates Google Maps features such as location tracking, search places, and route display.

## Setup Instructions

### Prerequisites
- Flutter SDK installed (3.35.2)
- Android Studio 
- A Google Cloud Project with the following APIs enabled:
  - Maps SDK for Android
  - Maps SDK for iOS
  - Places API (New)

### Google API Keys

1. **App Configuration**:
   Open `lib/constant/app_config.dart` and replace the value of `googleMapApikey` with your own API key:
   ```dart
   class AppConfig {
     static const String googleMapApikey = 'YOUR_KEY';
   }
   ```

2. **Android**:
   Open `android/app/src/main/AndroidManifest.xml` and replace the value in the `meta-data` tag with your own API key:
   ```xml
   <meta-data
       android:name="com.google.android.geo.API_KEY"
       android:value="YOUR_KEY"/>
   ```

3. **iOS**:
   Open `ios/Runner/AppDelegate.swift` and replace `YOUR_KEY` with your API key:
   ```swift
   GMSServices.provideAPIKey("YOUR_KEY")
   ```

### Installation
1. Clone the repository.
2. Run `flutter pub get` to install dependencies.
3. Run the app using `flutter run`.

## Package Dependencies

The project relies on several key packages (see `pubspec.yaml` for versions):

- **google_maps_flutter**: For displaying Google Maps.
- **google_places_flutter**: For Google Places autocomplete search.
- **geolocator**: To access the device's current location.
- **geocoding**: For translating coordinates to addresses and vice versa.
- **permission_handler**: For managing runtime permissions.
- **get**: For state management,snackbar and navigation.
- **http**: For making network requests.
- **flutter_polyline_points**: To draw routes (polylines) on the map.
- **connectivity_plus**: To monitor network connectivity.

## Approach

- **Location Management**: helper methods in `location_helper.dart` handle permission requests and retrieve the current user location.
- **UI & State**: The app uses `GetX` for state management,snackbar and navigation.
- **Maps Integration**: Google Maps is embedded to show the user's position, markers, and routes.
- **Connectivity**: Network connectivity checks are integrated to ensure the app handles offline states gracefully.
