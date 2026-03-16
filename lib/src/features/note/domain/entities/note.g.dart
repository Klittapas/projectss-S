// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'note.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Note _$NoteFromJson(Map<String, dynamic> json) => Note(
  id: (json['id'] as num?)?.toInt(),
  title: json['title'] as String,
  rawText: json['rawText'] as String,
  aiSummary: json['aiSummary'] as String?,
  imagePath: json['imagePath'] as String?,
  createdAt: DateTime.parse(json['createdAt'] as String),
  isStarred: json['isStarred'] as bool? ?? false,
);

Map<String, dynamic> _$NoteToJson(Note instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'rawText': instance.rawText,
  'aiSummary': instance.aiSummary,
  'imagePath': instance.imagePath,
  'createdAt': instance.createdAt.toIso8601String(),
  'isStarred': instance.isStarred,
};
