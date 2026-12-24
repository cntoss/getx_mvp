/// A single record of this feature.
class NoteModel {
  const NoteModel({
    required this.id,
    required this.title,
    this.description = '',
  });

  factory NoteModel.fromJson(Map<String, dynamic> json) {
    return NoteModel(
      id: json['id'].toString(),
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
    );
  }

  final String id;
  final String title;
  final String description;

  Map<String, dynamic> toJson() {
    return {'id': id, 'title': title, 'description': description};
  }

  NoteModel copyWith({String? id, String? title, String? description}) {
    return NoteModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
    );
  }
}
