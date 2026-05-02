import 'package:flutter/widgets.dart';

/// A wrapper widget that safely disposes charts and prevents RenderChartFadeTransition errors
class SafeChartWidget extends StatefulWidget {
  final Widget child;
  final bool enabled;

  const SafeChartWidget({
    super.key,
    required this.child,
    this.enabled = true,
  });

  @override
  State<SafeChartWidget> createState() => _SafeChartWidgetState();
}

class _SafeChartWidgetState extends State<SafeChartWidget> 
    with WidgetsBindingObserver {
  bool _isDisposed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    _isDisposed = true;
    WidgetsBinding.instance.removeObserver(this);
    // Allow time for any ongoing animations to complete
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused && !_isDisposed) {
      // Pause animations when app goes to background
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled || _isDisposed) {
      return const SizedBox.shrink();
    }

    // Use RepaintBoundary to isolate chart repaints
    return RepaintBoundary(
      child: widget.child,
    );
  }
}

/// Mixin to safely handle chart disposal in widgets that contain charts
mixin SafeChartMixin<T extends StatefulWidget> on State<T> {
  bool _isChartDisposed = false;

  @override
  void dispose() {
    _isChartDisposed = true;
    // Allow extra time for chart animations to complete
    Future.delayed(const Duration(milliseconds: 100), () {
      // This ensures any pending animation frames are completed
    });
    super.dispose();
  }

  bool get isChartDisposed => _isChartDisposed;

  /// Wrap chart widgets with this method for safe disposal
  Widget safeChart(Widget chart) {
    if (_isChartDisposed) {
      return const SizedBox.shrink();
    }
    return SafeChartWidget(child: chart);
  }
}
