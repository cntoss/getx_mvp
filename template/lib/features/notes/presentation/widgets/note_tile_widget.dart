import 'package:flutter/material.dart';
import 'package:getx_mvp_template/features/notes/data/model/note_model.dart';

/// One row of the list.
class NoteTileWidget extends StatelessWidget {
  const NoteTileWidget({required this.record, this.onTap, super.key});

  final NoteModel record;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(record.title),
      subtitle: record.description.isEmpty
          ? null
          : Text(
              record.description,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
