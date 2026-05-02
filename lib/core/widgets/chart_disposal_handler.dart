import 'package:flutter/widgets.dart';

/// A widget that specifically handles chart disposal by intercepting
/// render object mutations during disposal
class ChartDisposalHandler extends StatefulWidget {
  final Widget child;

  const ChartDisposalHandler({
    super.key,
    required this.child,
  });

  @override
  State<ChartDisposalHandler> createState() => _ChartDisposalHandlerState();
}

class _ChartDisposalHandlerState extends State<ChartDisposalHandler> {
  bool _isDisposed = false;

  @override
  void dispose() {
    _isDisposed = true;
    // Add a delay to allow animations to complete before actual disposal
    WidgetsBinding.instance.addPostFrameCallback((_) {
      super.dispose();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isDisposed) {
      return const SizedBox.shrink();
    }
    
    return widget.child;
  }
}

/// A more aggressive approach to prevent chart disposal errors
/// by wrapping potentially problematic widgets
class SafeChartContainer extends StatelessWidget {
  final Widget child;
  final bool enabled;

  const SafeChartContainer({
    super.key,
    required this.child,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    if (!enabled) {
      return child;
    }

    return ChartDisposalHandler(
      child: RepaintBoundary(
        child: child,
      ),
    );
  }
}
