import 'package:json_annotation/json_annotation.dart';

part 'note.g.dart';

@JsonSerializable()
class Note {
  final int? id;
  final String title;
  final String rawText;
  final String? aiSummary;
  final String? imagePath;
  final DateTime createdAt;
  final bool isStarred;

  Note({
    this.id,
    required this.title,
    required this.rawText,
    this.aiSummary,
    this.imagePath,
    required this.createdAt,
    this.isStarred = false,
  });

  factory Note.fromJson(Map<String, dynamic> json) => _$NoteFromJson(json);

  Map<String, dynamic> toJson() => _$NoteToJson(this);
}

