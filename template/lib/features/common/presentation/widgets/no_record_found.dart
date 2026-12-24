import 'package:flutter/material.dart';

/// Empty state for a list with no data.
class NoRecordFound extends StatelessWidget {
  const NoRecordFound({this.message = 'Nothing here yet', super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.inbox_outlined,
            size: 48,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 12),
          Text(message),
        ],
      ),
    );
  }
}
