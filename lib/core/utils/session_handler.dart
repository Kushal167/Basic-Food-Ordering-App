import 'package:flutter/material.dart';

import 'navigation_service.dart';

class SessionHandler {
  static bool _isShowing = false;

  static Future<void> onSessionExpired({
    required Future<void> Function() onConfirmed,
  }) async {
    // Several requests can fail at once (loadTableOrders runs two with
    // Future.wait), so make sure only one dialog is ever shown.
    if (_isShowing) return;

    final context = navigatorKey.currentContext;
    if (context == null) return;

    _isShowing = true;
    try {
      await showDialog(
        context: context,
        barrierDismissible: false, // tapping outside does nothing
        builder: (ctx) => PopScope(
          canPop: false, // the back button does nothing
          child: AlertDialog(
            title: const Text('Session Expired'),
            content: const Text(
              'Your session has expired. Please log in again.',
            ),
            actions: [
              ElevatedButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Log In'),
              ),
            ],
          ),
        ),
      );

      // Close every screen on top of AuthGate (OrderScreen, MenuScreen...)
      navigatorKey.currentState?.popUntil((route) => route.isFirst);

      // Clear token and reset auth. AuthGate then shows LoginScreen.
      await onConfirmed();

      // Remove any leftover error snackbar so it doesn't show on the login screen
      final ctx = navigatorKey.currentContext;
      if (ctx != null) ScaffoldMessenger.maybeOf(ctx)?.clearSnackBars();
    } finally {
      _isShowing = false;
    }
  }
}
