# Mango Guard 🌿🥭

An offline-first mobile application for detecting diseases in mango leaves and fruits using machine learning. Built for farmers, students, and agricultural researchers to help protect mango crops.

## Features

### 📱 Core Pages
- **Dashboard**: Main landing page with quick scan options and recent scan history
- **Scan Results**: Detailed analysis of scanned images with disease information and treatment recommendations
- **Scan History**: View all previous scans with the ability to delete entries
- **Language Selection**: Multi-language support (English, Spanish, Hindi)
- **Offline Functionality**: All processing happens locally on the device

### 🎨 Design Features
- Agricultural-themed UI with green, yellow, and white color scheme
- Clean, modern, and beginner-friendly interface
- Responsive design that works on all screen sizes
- Intuitive navigation for users of all technical backgrounds

### 🛠️ Technical Features
- TensorFlow Lite integration for on-device ML inference
- Image picking from camera or gallery
- Local storage using SharedPreferences for scan history
- Multi-language localization support
- Provider state management

## Project Structure

```
lib/
├── constants/          # App constants, colors, strings, disease data
├── models/            # Data models (ScanHistory)
├── providers/         # State management (ScanProvider)
├── screens/           # App screens/pages
│   ├── dashboard_page.dart
│   ├── scan_results_page.dart
│   ├── history_page.dart
│   └── choose_language_page.dart
├── services/          # Business logic services
│   └── localization_service.dart
├── widgets/          # Reusable widgets
└── main.dart         # App entry point

assets/
├── models/           # TFLite model files
├── images/           # App images and resources
└── icons/           # App icons
```

## Getting Started

### Prerequisites
- Flutter SDK (3.11.1 or higher)
- Dart SDK
- Android Studio / VS Code
- A physical device or emulator for testing

### Installation

1. Clone the repository
```bash
git clone <repository-url>
cd mangoguard
```

2. Install dependencies
```bash
flutter pub get
```

3. Run the app
```bash
flutter run
```

### Adding the ML Model
To complete the offline disease detection functionality:
1. Place your trained TFLite model in `assets/models/mango_disease_model.tflite`
2. Update the model loading logic in the scan results page
3. Ensure your model supports the disease classes defined in `app_constants.dart`

## Supported Diseases

### Leaf Diseases
- Healthy
- Anthracnose
- Bacterial Canker
- Cutting Weevil
- Die Back
- Gall Midge
- Powdery Mildew
- Sooty Mould

### Fruit Diseases
- Healthy
- Anthracnose
- Black Rot
- Stem End Rot

## Color Palette
- Primary Green: `#4CAF50` (represents plant health)
- Dark Green: `#2E7D32`
- Yellow: `#FFC107` (represents mangoes)
- White/Off-white: Clean backgrounds
- Error Red: `#E53935` (for high severity issues)

## Dependencies Used
- `provider`: State management
- `image_picker`: Camera and gallery access
- `tflite_flutter`: TensorFlow Lite integration
- `shared_preferences`: Local storage
- `uuid`: Generate unique IDs
- `path_provider`: File path handling
- `google_fonts`: Beautiful typography

## Future Enhancements
- PDF report generation
- Share functionality for scan results
- Push notifications for disease prevention tips
- Weather integration
- Community forum for farmers
- More language support

## Contributing
Contributions are welcome! Please read our contributing guidelines and submit pull requests.

## License
This project is licensed under the MIT License.