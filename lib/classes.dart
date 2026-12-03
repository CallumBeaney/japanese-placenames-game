import 'package:json_annotation/json_annotation.dart';

part 'classes.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class const Location({
  required final int code,
  required final String nameKanji,
  final String? nameKana,
  required final String nameKanaBreakdown,
  final String? nameKanaNotes,
  required final String nameRomaji,
  required final String prefectureKanji,
  required final String prefectureKana,
  required final String prefectureKanaBreakdown,
  required final String prefectureRomaji,
  required final double latitude,
  required final double longitude,
}) {
  factory Location.fromJson(Map<String, dynamic> json) =>
      _$LocationFromJson(json);
}
