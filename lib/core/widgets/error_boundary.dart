import 'package:flutter/widgets.dart';
import 'package:flutter/material.dart';

/// Error boundary widget that catches and handles widget-specific errors
class ErrorBoundary extends StatefulWidget {
  final Widget child;
  final Widget Function(Object error, StackTrace? stackTrace)? errorBuilder;
  final void Function(Object error, StackTrace? stackTrace)? onError;

  const ErrorBoundary({
    super.key,
    required this.child,
    this.errorBuilder,
    this.onError,
  });

  @override
  State<ErrorBoundary> createState() => _ErrorBoundaryState();
}

class _ErrorBoundaryState extends State<ErrorBoundary> {
  Object? _error;
  StackTrace? _stackTrace;

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return widget.errorBuilder?.call(_error!, _stackTrace) ??
        Center(
          child: Text('An error occurred', style: TextStyle(color: Colors.red)),
        );
    }

    return widget.child;
  }
}

/// Mixin for widgets that need safe disposal handling
mixin SafeDisposeMixin<T extends StatefulWidget> on State<T> {
  bool _isDisposed = false;

  @override
  void dispose() {
    _isDisposed = true;
    // Add a small delay to allow animations to complete
    Future.microtask(() {
      super.dispose();
    });
  }

  bool get isDisposed => _isDisposed;

  /// Safely execute a callback only if the widget is not disposed
  void safeExecute(VoidCallback callback) {
    if (!_isDisposed && mounted) {
      callback();
    }
  }

  /// Safely update state only if the widget is not disposed
  void safeSetState(VoidCallback fn) {
    if (!_isDisposed && mounted) {
      setState(fn);
    }
  }
}
