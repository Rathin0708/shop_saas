#!/usr/bin/env dart

import 'dart:io';
import 'dart:convert';

/// Production build script for Shop Management System
/// 
/// Usage: dart scripts/build_production.dart [platform] [environment]
/// 
/// Platforms: windows, web, android
/// Environments: production, staging
/// 
/// Example: dart scripts/build_production.dart windows production

class ProductionBuilder {
  static const Map<String, String> _buildCommands = {
    'windows': 'flutter build windows --release',
    'web': 'flutter build web --release --web-renderer canvaskit',
    'android': 'flutter build apk --release --split-per-abi',
  };

  static const Map<String, Map<String, String>> _environmentConfigs = {
    'production': {
      'FLUTTER_ENV': 'production',
      'FIREBASE_PROJECT_ID': 'shop-management-saas',
      'API_BASE_URL': 'https://api.shopmanager.com',
    },
    'staging': {
      'FLUTTER_ENV': 'staging',
      'FIREBASE_PROJECT_ID': 'shop-management-staging',
      'API_BASE_URL': 'https://staging-api.shopmanager.com',
    },
  };

  Future<void> build(String platform, String environment) async {
    print('🚀 Starting production build for $platform ($environment)...');
    
    // Validate inputs
    if (!_buildCommands.containsKey(platform)) {
      print('❌ Error: Unsupported platform "$platform"');
      print('Supported platforms: ${_buildCommands.keys.join(', ')}');
      exit(1);
    }

    if (!_environmentConfigs.containsKey(environment)) {
      print('❌ Error: Unsupported environment "$environment"');
      print('Supported environments: ${_environmentConfigs.keys.join(', ')}');
      exit(1);
    }

    try {
      // Set environment variables
      await _setEnvironment(environment);
      
      // Clean previous builds
      await _cleanBuild();
      
      // Run tests
      await _runTests();
      
      // Build the application
      await _executeBuild(platform);
      
      // Verify build output
      await _verifyBuild(platform);
      
      // Generate build report
      await _generateBuildReport(platform, environment);
      
      print('✅ Build completed successfully!');
      print('📁 Output: ${_getOutputDirectory(platform)}');
      
    } catch (e) {
      print('❌ Build failed: $e');
      exit(1);
    }
  }

  Future<void> _setEnvironment(String environment) async {
    print('⚙️  Setting up $environment environment...');
    
    final config = _environmentConfigs[environment]!;
    
    for (final entry in config.entries) {
      await _runCommand('set', [entry.key, entry.value]);
    }
    
    // Create environment-specific configuration file
    final configFile = File('lib/core/config/app_config.dart');
    await configFile.writeAsString('''
// Auto-generated configuration for $environment environment
class AppConfig {
  static const String environment = '$environment';
  static const String firebaseProjectId = '${config['FIREBASE_PROJECT_ID']}';
  static const String apiBaseUrl = '${config['API_BASE_URL']}';
  static const bool isProduction = ${environment == 'production'};
  static const bool isDebug = false;
}
''');
    
    print('✅ Environment configured');
  }

  Future<void> _cleanBuild() async {
    print('🧹 Cleaning previous builds...');
    
    await _runCommand('flutter', ['clean']);
    await _runCommand('flutter', ['pub', 'get']);
    
    print('✅ Build cleaned');
  }

  Future<void> _runTests() async {
    print('🧪 Running tests...');
    
    // Run unit tests
    final unitTestResult = await _runCommand('flutter', ['test']);
    if (unitTestResult.exitCode != 0) {
      throw Exception('Unit tests failed');
    }
    
    // Run integration tests if available
    final integrationTests = Directory('integration_test');
    if (integrationTests.existsSync()) {
      final integrationTestResult = await _runCommand('flutter', ['test', 'integration_test/']);
      if (integrationTestResult.exitCode != 0) {
        throw Exception('Integration tests failed');
      }
    }
    
    print('✅ All tests passed');
  }

  Future<void> _executeBuild(String platform) async {
    print('🔨 Building $platform application...');
    
    final command = _buildCommands[platform]!;
    final result = await _runCommand('bash', ['-c', command]);
    
    if (result.exitCode != 0) {
      throw Exception('Build command failed with exit code ${result.exitCode}');
    }
    
    print('✅ $platform build completed');
  }

  Future<void> _verifyBuild(String platform) async {
    print('🔍 Verifying build output...');
    
    final outputDir = Directory(_getOutputDirectory(platform));
    if (!outputDir.existsSync()) {
      throw Exception('Build output directory not found: ${outputDir.path}');
    }
    
    // Platform-specific verification
    switch (platform) {
      case 'windows':
        final exeFile = File('${outputDir.path}/shop_managment_system.exe');
        if (!exeFile.existsSync()) {
          throw Exception('Windows executable not found');
        }
        break;
        
      case 'web':
        final indexFile = File('${outputDir.path}/index.html');
        if (!indexFile.existsSync()) {
          throw Exception('Web index file not found');
        }
        break;
        
      case 'android':
        final apkFiles = await outputDir
            .list()
            .where((entity) => entity.path.endsWith('.apk'))
            .toList();
        if (apkFiles.isEmpty) {
          throw Exception('Android APK files not found');
        }
        break;
    }
    
    print('✅ Build verification passed');
  }

  Future<void> _generateBuildReport(String platform, String environment) async {
    print('📊 Generating build report...');
    
    final report = {
      'timestamp': DateTime.now().toIso8601String(),
      'platform': platform,
      'environment': environment,
      'flutter_version': await _getFlutterVersion(),
      'build_output': _getOutputDirectory(platform),
      'file_size': await _getBuildSize(platform),
      'checksum': await _generateChecksum(platform),
    };
    
    final reportFile = File('build/reports/build_${platform}_$environment.json');
    await reportFile.create(recursive: true);
    await reportFile.writeAsString(JsonEncoder.withIndent('  ').convert(report));
    
    print('✅ Build report generated: ${reportFile.path}');
  }

  Future<ProcessResult> _runCommand(String command, List<String> args) async {
    print('🔧 Running: $command ${args.join(' ')}');
    
    final result = await Process.run(command, args);
    
    if (result.stdout.isNotEmpty) {
      print(result.stdout);
    }
    
    if (result.stderr.isNotEmpty) {
      print('STDERR: ${result.stderr}');
    }
    
    return result;
  }

  String _getOutputDirectory(String platform) {
    switch (platform) {
      case 'windows':
        return 'build/windows/runner/Release';
      case 'web':
        return 'build/web';
      case 'android':
        return 'build/app/outputs/flutter-apk';
      default:
        throw ArgumentError('Unknown platform: $platform');
    }
  }

  Future<String> _getFlutterVersion() async {
    final result = await _runCommand('flutter', ['--version']);
    return result.stdout.trim();
  }

  Future<String> _getBuildSize(String platform) async {
    final outputDir = Directory(_getOutputDirectory(platform));
    final size = await outputDir.stat();
    return '${(size.size / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  Future<String> _generateChecksum(String platform) async {
    // Simple checksum generation (in production, use proper cryptographic hash)
    final outputDir = Directory(_getOutputDirectory(platform));
    final files = await outputDir.list().toList();
    final fileNames = files.map((f) => f.path).join('');
    return fileNames.hashCode.toString();
  }
}

void main(List<String> arguments) async {
  if (arguments.length != 2) {
    print('Usage: dart scripts/build_production.dart [platform] [environment]');
    print('');
    print('Platforms: ${ProductionBuilder._buildCommands.keys.join(', ')}');
    print('Environments: ${ProductionBuilder._environmentConfigs.keys.join(', ')}');
    print('');
    print('Example: dart scripts/build_production.dart windows production');
    exit(1);
  }

  final platform = arguments[0];
  final environment = arguments[1];

  final builder = ProductionBuilder();
  await builder.build(platform, environment);
}
