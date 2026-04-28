# Shop Management System

A production-ready Flutter Windows desktop application for SaaS-based Shop Management with Firebase Authentication, Firestore-based license system, and offline-first architecture.

## 🎯 Features

- **Firebase Authentication**: Email/password login with secure session management
- **Firestore License System**: Shop data storage with feature-based access control
- **Offline-First Architecture**: Encrypted local storage using Hive
- **Feature Access Control**: Granular permission system with expiry checking
- **Device Binding**: License validation tied to specific devices
- **Clean Architecture**: Separation of concerns with maintainable code structure
- **Modern UI**: Clean desktop interface with Material Design 3

## 🏗️ Architecture

This project follows Clean Architecture principles:

```
lib/
├── core/                 # Core utilities and services
│   ├── constants/        # App constants
│   ├── errors/          # Custom exceptions
│   ├── services/        # Firebase, Hive, and platform services
│   └── utils/           # Device utilities
├── data/                # Data layer
│   ├── datasources/     # Remote and local data sources
│   ├── models/          # Data models
│   └── repositories/    # Repository implementations
├── domain/              # Business logic
│   ├── entities/        # Domain entities
│   ├── repositories/    # Repository interfaces
│   └── usecases/        # Business use cases
├── presentation/        # UI layer
│   ├── providers/       # Riverpod state management
│   ├── screens/         # App screens
│   └── widgets/         # Reusable widgets
└── features/            # Feature modules
    ├── auth/           # Authentication
    ├── dashboard/      # Main dashboard
    └── license/        # License management
```

## 🔐 Security Features

- **Encrypted Local Storage**: All sensitive data encrypted with AES-256
- **Device Binding**: Licenses tied to specific hardware identifiers
- **Expiry Checking**: Automatic validation of license expiration
- **Feature Access Control**: Logic-level permission enforcement
- **Secure Authentication**: Firebase Auth with proper error handling

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (>= 3.11.5)
- Visual Studio 2022 with Windows development tools
- Firebase project with Authentication and Firestore enabled

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd shop_managment_system
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Firebase**
   - Create a Firebase project at https://console.firebase.google.com
   - Enable Authentication with Email/Password provider
   - Create Firestore database
   - Download `google-services.json` (for Android) or `GoogleService-Info.plist` (for iOS)
   - Run `flutterfire configure` to set up Firebase

4. **Set up Firestore collection**
   Create a `shops` collection with the following structure:
   ```javascript
   {
     email: "user@example.com",
     shopName: "My Shop",
     ownerName: "Owner Name",
     features: ["dashboard", "inventory", "sales"],
     licenseExpiry: "2024-12-31T23:59:59Z",
     deviceId: "unique-device-id",
     isActive: true,
     createdAt: "2024-01-01T00:00:00Z"
   }
   ```

### Running the Application

#### Web (Recommended for Testing)
```bash
flutter run -d web-server --web-port=8080
```

#### Windows Desktop
```bash
flutter run -d windows
```

#### Android
```bash
flutter run -d android
```

## 🧪 Demo Credentials

For testing the demo version (without Firebase):
- **Email**: `test@shop.com`
- **Password**: `test123`

## 📱 Features Available

Based on license permissions:
- **Dashboard**: Overview and analytics
- **Inventory**: Product management
- **Sales**: Transaction processing
- **Reports**: Business reports
- **Customers**: Customer management
- **Suppliers**: Supplier management
- **Settings**: Application configuration

## 🔧 Configuration

### Environment Variables
The app uses Firebase configuration from `firebase_options.dart`. For production, ensure:
- Firebase project is properly configured
- Security rules are set up in Firestore
- Authentication providers are enabled

### License Management
Licenses are managed through Firestore with the following fields:
- `features`: Array of allowed features
- `licenseExpiry`: Expiration timestamp
- `deviceId`: Bound device identifier
- `isActive`: License status

## 🛠️ Development

### Code Generation
```bash
flutter packages pub run build_runner build
```

### Testing
```bash
flutter test
```

### Build for Production
```bash
# Windows
flutter build windows --release

# Web
flutter build web --release

# Android
flutter build apk --release
```

## 📁 Project Structure

Key files and their purposes:

- `lib/main.dart`: Application entry point
- `lib/core/services/`: Core services (Firebase, Hive, etc.)
- `lib/presentation/providers/`: Riverpod state management
- `lib/presentation/screens/`: UI screens
- `lib/domain/usecases/`: Business logic
- `lib/data/repositories/`: Data repository implementations

## 🔒 Security Considerations

- All local data is encrypted using Hive with AES-256
- Device ID is generated using hardware fingerprinting
- Firebase security rules should be properly configured
- API keys are stored securely in Firebase configuration

## 🐛 Troubleshooting

### Windows Build Issues
If you encounter CMake errors with Firebase on Windows:
1. Use the web version for testing: `flutter run -d web-server`
2. Or uncomment Firebase dependencies in `pubspec.yaml` for production builds

### Firebase Connection Issues
1. Verify Firebase project configuration
2. Check internet connectivity
3. Ensure Firebase Authentication is enabled
4. Verify Firestore security rules

### License Validation Issues
1. Check device ID generation
2. Verify license expiry dates
3. Ensure Firestore collection structure is correct

## 📄 License

This project is proprietary software. All rights reserved.

## 🤝 Support

For support and inquiries:
- Email: support@shopmanager.com
- Phone: +1-800-SHOP-HELP

---

**Built with ❤️ using Flutter and Firebase**
