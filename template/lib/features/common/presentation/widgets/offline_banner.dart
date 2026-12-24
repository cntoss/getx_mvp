import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:getx_mvp_template/core/services/connectivity_service.dart';

/// Shows a strip above [child] while the device is offline.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<ConnectivityService>()) return child;
    final service = Get.find<ConnectivityService>();
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Obx(() {
          if (service.isOnline.value) return const SizedBox.shrink();
          return Material(
            color: scheme.error,
            child: SafeArea(
              bottom: false,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(8),
                child: Text(
                  'No internet connection',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: scheme.onError),
                ),
              ),
            ),
          );
        }),
        Expanded(child: child),
      ],
    );
  }
}
