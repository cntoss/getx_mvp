import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Loading overlay, dialogs and snackbars.
class DialogHelper {
  const DialogHelper._();

  static bool _loadingShown = false;

  static void showLoading() {
    if (_loadingShown || Get.context == null) return;
    _loadingShown = true;
    Get.dialog<void>(
      const PopScope(
        canPop: false,
        child: Center(child: CircularProgressIndicator()),
      ),
      barrierDismissible: false,
    );
  }

  static void hideLoading() {
    if (!_loadingShown) return;
    _loadingShown = false;
    if (Get.isDialogOpen ?? false) Get.back<void>();
  }

  static void showSnackBar(String message) {
    final context = Get.context;
    if (context == null) return;
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  static Future<void> showErrorDialog({
    String title = 'Error',
    required String description,
  }) async {
    if (Get.context == null) return;
    await Get.dialog<void>(
      AlertDialog(
        title: Text(title),
        content: Text(description),
        actions: [
          TextButton(
            onPressed: () => Get.back<void>(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  static Future<bool> showConfirmationDialog({
    required String title,
    required String description,
    String confirmLabel = 'Yes',
    String cancelLabel = 'No',
  }) async {
    if (Get.context == null) return false;
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: Text(title),
        content: Text(description),
        actions: [
          TextButton(
            onPressed: () => Get.back<bool>(result: false),
            child: Text(cancelLabel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(64, 40)),
            onPressed: () => Get.back<bool>(result: true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }
}
