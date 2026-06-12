# Route Forecast App

A Flutter-based application that provides weather forecasts along a travel route. This app helps travelers plan their journeys by visualizing weather conditions at various points between their origin and destination.

## 🚀 Features

- **Route Calculation**: Uses OSRM (Open Source Routing Machine) to calculate the best driving route between two locations.
- **Weather-on-the-Way**: Fetches real-time weather data from Open-Meteo for multiple points along the route.
- **Interactive Map**: Displays the route polyline and weather markers using `flutter_map` (OpenStreetMap).
- **No API Keys Required**: Uses free, public APIs (Open-Meteo and OSRM) so you can run it immediately without complex setup.
- **Web Support**: Fully compatible with Flutter Web.

## 🛠️ Project Structure

```text
lib/
├── models/            # Data models for weather and app themes
├── screens/           # UI screens (Home and Route Forecast)
│   └── route_forecast_screen.dart  # Main feature screen
├── services/          # API services
│   ├── route_service.dart          # OSRM Routing logic
│   ├── open_meteo_service.dart     # Weather fetching logic
│   └── weather_provider.dart       # State management for weather
├── widgets/           # Reusable UI components
└── main.dart          # Entry point of the application
```

## 📦 Dependencies

- `flutter_map`: For displaying OpenStreetMap.
- `latlong2`: For coordinate handling.
- `http`: For API requests.
- `flutter_polyline_points`: For decoding route polylines.
- `provider`: For state management.

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (>= 3.0.0)
- Google Chrome (for web) or an Emulator/Physical device.

### Installation

1. Clone the repository:
   ```bash
   git clone <your-repo-url>
   ```
2. Navigate to the project directory:
   ```bash
   cd weather_app
   ```
3. Get dependencies:
   ```bash
   flutter pub get
   ```

### Running the App

To run the app on web:
```bash
flutter run -d chrome --web-renderer html
```

## 🌐 APIs Used

- **Weather**: [Open-Meteo](https://open-meteo.com/) (Free, no key required).
- **Routing**: [OSRM](http://project-osrm.org/) (Free, no key required).
- **Geocoding**: [Nominatim](https://nominatim.org/) (OpenStreetMap geocoding).

---
Developed with ❤️ using Flutter.
