import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/services/local_db_service.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/chart_error_zone.dart';
import 'features/license/presentation/screens/license_check_screen.dart';
import 'package:shop_managment_system/routes/app_router.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Catch Flutter-level errors
  FlutterError.onError = (details) {
    final exceptionString = details.exception.toString();
    
    // Handle RenderChartFadeTransition disposal errors gracefully
    if (exceptionString.contains('RenderChartFadeTransition') && 
        exceptionString.contains('DISPOSED')) {
      debugPrint('CHART DISPOSAL ERROR: Ignoring disposed render object mutation');
      return; // Suppress this specific error
    }
    
    // Handle any disposed RenderObject mutations
    if (exceptionString.contains('disposed') && 
        exceptionString.contains('RenderObject') &&
        exceptionString.contains('mutated')) {
      debugPrint('RENDER OBJECT DISPOSAL ERROR: Ignoring disposed render object mutation');
      return; // Suppress render object disposal errors
    }
    
    // Handle syncfusion chart errors
    if (exceptionString.contains('syncfusion_flutter_charts') ||
        exceptionString.contains('element_widget.dart')) {
      debugPrint('SYNCFUSSION CHART ERROR: ${details.exception}');
      return; // Suppress syncfusion chart errors
    }
    
    // Handle any chart fade transition errors
    if (exceptionString.contains('ChartFadeTransition') ||
        exceptionString.contains('markNeedsLayout') &&
        exceptionString.contains('DISPOSED')) {
      debugPrint('CHART FADE TRANSITION ERROR: Ignoring disposed chart animation');
      return; // Suppress chart animation errors
    }
    
    FlutterError.presentError(details);
    debugPrint('FLUTTER ERROR: ${details.exception}');
  };

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize Local DB (Hive)
  await LocalDbService.init();

  ChartErrorZone.run(() {
    runApp(
      const ProviderScope(
        child: ShopApp(),
      ),
    );
  });
}

class ShopApp extends ConsumerWidget {
  const ShopApp({super.key});
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    
    return MaterialApp.router(
      title: 'Shop Management System',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: router,
    );
  }
}
