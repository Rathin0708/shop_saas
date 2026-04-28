# Shop Management System - Deployment Guide

## 🚀 Production Deployment Guide

This guide covers the complete deployment process for the Shop Management System across different platforms.

## 📋 Table of Contents

1. [Prerequisites](#prerequisites)
2. [Environment Setup](#environment-setup)
3. [Build Process](#build-process)
4. [Platform-Specific Deployment](#platform-specific-deployment)
5. [CI/CD Pipeline](#cicd-pipeline)
6. [Monitoring and Maintenance](#monitoring-and-maintenance)
7. [Troubleshooting](#troubleshooting)

---

## 🔧 Prerequisites

### Development Environment
- Flutter SDK 3.19.0 or later
- Dart SDK compatible with Flutter version
- Git for version control
- Code editor (VS Code, Android Studio, etc.)

### Platform-Specific Requirements

#### Windows Desktop
- Windows 10/11
- Visual Studio 2019 or later with C++ development tools
- Windows SDK 10.0.19041.0 or later

#### Web Deployment
- Modern web browser
- Web server (Nginx, Apache, or Firebase Hosting)
- SSL certificate for HTTPS

#### Android
- Android SDK 33 or later
- Java 8 or later
- Android Gradle Plugin 7.0 or later

---

## ⚙️ Environment Setup

### 1. Clone Repository
```bash
git clone https://github.com/your-org/shop-management-system.git
cd shop-management-system
```

### 2. Install Dependencies
```bash
flutter pub get
```

### 3. Configure Environment Variables
Create `.env` file in project root:
```env
# Environment
FLUTTER_ENV=production

# Firebase Configuration
FIREBASE_PROJECT_ID=shop-management-saas
FIREBASE_API_KEY=your_api_key
FIREBASE_APP_ID=your_app_id

# API Configuration
API_BASE_URL=https://api.shopmanager.com
API_TIMEOUT=30000

# Security
ENCRYPTION_KEY=your_256_bit_encryption_key
SESSION_TIMEOUT=3600

# Build Configuration
OBFUSCATE_CODE=true
SPLIT_DEBUG_INFO=true
```

### 4. Firebase Setup
```bash
# Install Firebase CLI
npm install -g firebase-tools

# Login to Firebase
firebase login

# Initialize Firebase project
firebase init

# Configure Firebase for web
firebase deploy --only hosting
```

---

## 🏗️ Build Process

### Automated Build Script
Use the provided build script for automated deployment:

```bash
# Build for Windows (production)
dart scripts/build_production.dart windows production

# Build for Web (production)
dart scripts/build_production.dart web production

# Build for Android (production)
dart scripts/build_production.dart android production

# Build for staging environment
dart scripts/build_production.dart web staging
```

### Manual Build Process

#### Windows Build
```bash
# Clean previous builds
flutter clean

# Get dependencies
flutter pub get

# Generate code
flutter packages pub run build_runner build

# Build release version
flutter build windows --release

# Create installer
cd build/windows/runner/Release/
powershell Compress-Archive -Path * -DestinationPath shop_managment_system.zip
```

#### Web Build
```bash
# Clean and prepare
flutter clean
flutter pub get

# Build for web with CanvasKit renderer
flutter build web --release --web-renderer canvaskit

# Verify output
ls build/web/
```

#### Android Build
```bash
# Clean and prepare
flutter clean
flutter pub get

# Build APK with split per ABI
flutter build apk --release --split-per-abi

# Build AAB for Play Store
flutter build appbundle --release
```

---

## 📱 Platform-Specific Deployment

### 🖥️ Windows Deployment

#### Option 1: Direct Distribution
1. Build the application using the build script
2. Create installer using Inno Setup or WiX
3. Sign the executable with code signing certificate
4. Distribute via website or enterprise deployment

#### Option 2: Microsoft Store
1. Create Microsoft Partner Center account
2. Prepare app package with required metadata
3. Submit to Windows Store certification
4. Publish after approval

#### Installer Configuration (Inno Setup)
```iss
[Setup]
AppName=Shop Management System
AppVersion=1.0.0
DefaultDirName={pf}\ShopManagementSystem
DefaultGroupName=Shop Management System
OutputDir=installer
OutputBaseFilename=ShopManagementSystem_Setup

[Files]
Source: "build\windows\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{group}\Shop Management System"; Filename: "{app}\shop_managment_system.exe"
```

### 🌐 Web Deployment

#### Option 1: Firebase Hosting
```bash
# Deploy to Firebase
firebase deploy --only hosting

# Deploy to specific site
firebase deploy --only hosting:shop-manager-web

# Deploy with preview URL
firebase hosting:channel:deploy preview
```

#### Option 2: Traditional Web Server
```bash
# Build the application
flutter build web --release

# Copy files to web server
rsync -av build/web/ user@server:/var/www/shopmanager/

# Configure Nginx
server {
    listen 443 ssl;
    server_name shopmanager.com;
    
    ssl_certificate /path/to/certificate.crt;
    ssl_certificate_key /path/to/private.key;
    
    location / {
        root /var/www/shopmanager;
        try_files $uri $uri/ /index.html;
    }
}
```

#### CDN Configuration (Cloudflare)
```yaml
# _redirects file for Cloudflare Pages
/*    /index.html   200
```

### 📱 Android Deployment

#### Google Play Store
1. Create Google Play Developer account
2. Prepare app listing and assets
3. Generate signed APK/AAB
4. Upload to Google Play Console
5. Submit for review

#### Direct Distribution
```bash
# Sign APK
jarsigner -verbose -sigalg SHA1withRSA -digestalg SHA1 \
  -keystore release.keystore app-release.apk alias

# Verify signature
jarsigner -verify -verbose -certs app-release.apk
```

---

## 🔄 CI/CD Pipeline

### GitHub Actions Configuration
The project includes a comprehensive GitHub Actions workflow (`.github/workflows/build.yml`) that handles:

- **Code Quality**: Analysis, testing, security scanning
- **Multi-Platform Builds**: Windows, Web, Android
- **Automated Testing**: Unit, integration, performance tests
- **Deployment**: Staging and production environments
- **Notifications**: Slack, email notifications

### Pipeline Triggers
- **Push to main**: Automated testing and staging deployment
- **Pull Request**: Testing and code quality checks
- **Release**: Production deployment and release creation

### Environment Variables in GitHub
Set these in GitHub repository settings:
- `FIREBASE_SERVICE_ACCOUNT`: Firebase service account JSON
- `SLACK_WEBHOOK`: Slack notification webhook
- `CODE_SIGNING_CERTIFICATE`: Windows code signing certificate

---

## 📊 Monitoring and Maintenance

### Application Monitoring

#### Firebase Performance Monitoring
```dart
// Enable performance monitoring in production
import 'package:firebase_performance/firebase_performance.dart';

final performance = FirebasePerformance.instance;
await performance.collectionEnabled = true;
```

#### Crash Reporting
```dart
// Enable crash reporting
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);
```

### Logging Configuration
```dart
// Production logging setup
import 'package:logging/logging.dart';

final logger = Logger('ShopManagementSystem');
logger.level = Level.WARNING; // Only warnings and errors in production

// Add custom handler for production logs
logger.onRecord.listen((record) {
  // Send to logging service
  LoggingService.sendLog(record);
});
```

### Health Checks
Create health check endpoints for monitoring:
```dart
// Health check endpoint
app.get('/health', (Request request) {
  return Response.ok({
    'status': 'healthy',
    'timestamp': DateTime.now().toIso8601String(),
    'version': appVersion,
    'environment': environment,
  });
});
```

---

## 🚨 Troubleshooting

### Common Build Issues

#### Windows Build Failures
**Issue**: CMake errors with Firebase
**Solution**: Use mock Firebase service for Windows builds
```bash
# Use demo build for Windows
flutter build windows --debug --no-firebase
```

#### Web Build Issues
**Issue**: CanvasKit renderer not loading
**Solution**: Check web renderer configuration
```bash
# Try different renderer
flutter build web --release --web-renderer html
```

#### Android Build Issues
**Issue**: Gradle sync failures
**Solution**: Update Gradle and Android versions
```bash
# Update Gradle wrapper
cd android
./gradlew wrapper --gradle-version=7.6.1
```

### Deployment Issues

#### Firebase Hosting Deployment
**Issue**: Permission denied
**Solution**: Check Firebase authentication
```bash
# Re-authenticate Firebase
firebase logout
firebase login
```

#### SSL Certificate Issues
**Issue**: Certificate not trusted
**Solution**: Use Let's Encrypt or trusted CA
```bash
# Generate SSL certificate
certbot --nginx -d shopmanager.com
```

### Performance Issues

#### Slow Application Startup
**Solution**: Enable lazy loading and optimize assets
```dart
// Lazy loading for heavy modules
LazyLoadModule(
  module: () => import('./heavy_module.dart'),
)
```

#### Memory Usage
**Solution**: Implement proper memory management
```dart
// Dispose resources properly
@override
void dispose() {
  controller.dispose();
  subscription.cancel();
  super.dispose();
}
```

---

## 📋 Deployment Checklist

### Pre-Deployment Checklist
- [ ] All tests passing (unit, integration, widget)
- [ ] Code analysis complete with no critical issues
- [ ] Security scan passed
- [ ] Performance benchmarks met
- [ ] Documentation updated
- [ ] Environment variables configured
- [ ] Backup strategy in place
- [ ] Rollback plan prepared

### Post-Deployment Checklist
- [ ] Application accessible and functional
- [ ] Monitoring and logging active
- [ ] Performance metrics within acceptable range
- [ ] User feedback collected
- [ ] Error rates monitored
- [ ] Security patches applied if needed

---

## 🔄 Rollback Procedures

### Emergency Rollback
```bash
# Web rollback
firebase hosting:rollback

# Windows rollback
# Deploy previous version from backup
cp backup/shop_managment_system.exe current/

# Android rollback
# Upload previous APK to Play Store
```

### Database Rollback
```bash
# Firestore rollback
firebase firestore:backups:schedule backup_id --restore
```

---

## 📞 Support and Maintenance

### Monitoring Dashboard
Set up monitoring dashboards for:
- Application performance
- Error rates
- User activity
- Resource utilization

### Alert Configuration
Configure alerts for:
- High error rates
- Performance degradation
- Security incidents
- Resource exhaustion

### Maintenance Schedule
- **Daily**: Monitor logs and performance
- **Weekly**: Review security updates
- **Monthly**: Apply patches and updates
- **Quarterly**: Performance optimization
- **Annually**: Security audit and assessment

---

## 🔐 Security Considerations

### Production Security
- Enable code obfuscation
- Use HTTPS for all communications
- Implement proper authentication
- Regular security audits
- Keep dependencies updated

### Data Protection
- Encrypt sensitive data at rest
- Use secure transmission protocols
- Implement proper access controls
- Regular data backups
- Compliance with regulations (GDPR, CCPA)

---

**Version: 1.0.0**  
**Last Updated: April 2026**  
**© 2026 Shop Management System. All rights reserved.**
