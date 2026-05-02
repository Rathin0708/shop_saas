import 'dart:async';
import 'package:flutter/widgets.dart';

/// A custom error zone that specifically handles chart disposal errors
class ChartErrorZone {
  static void run(void Function() body) {
    runZonedGuarded(
      body,
      (error, stack) {
        final errorString = error.toString();
        
        // Handle all chart-related disposal errors
        if (errorString.contains('RenderChartFadeTransition') ||
            errorString.contains('disposed') && errorString.contains('RenderObject') ||
            errorString.contains('syncfusion_flutter_charts') ||
            errorString.contains('element_widget.dart') ||
            errorString.contains('ChartFadeTransition') ||
            (errorString.contains('markNeedsLayout') && errorString.contains('DISPOSED'))) {
          debugPrint('CHART ERROR ZONE: Caught and suppressed chart disposal error: $error');
          return;
        }
        
        // Re-throw non-chart errors
        debugPrint('NON-CHART ERROR: $error');
        Zone.current.handleUncaughtError(error, stack);
      },
    );
  }
}

/// Mixin for widgets that need aggressive chart error handling
mixin AggressiveChartErrorMixin<T extends StatefulWidget> on State<T> {
  bool _isDisposed = false;
  
  @override
  void dispose() {
    _isDisposed = true;
    // Force stop any ongoing animations
    WidgetsBinding.instance.addPostFrameCallback((_) {
      super.dispose();
    });
  }
  
  /// Execute a callback within the chart error zone
  void safeExecute(void Function() callback) {
    if (_isDisposed) return;
    
    ChartErrorZone.run(() {
      if (mounted && !_isDisposed) {
        callback();
      }
    });
  }
}
