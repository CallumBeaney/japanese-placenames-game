// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'classes.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Location _$LocationFromJson(Map<String, dynamic> json) => Location(
  code: (json['code'] as num).toInt(),
  nameKanji: json['name_kanji'] as String,
  nameKana: json['name_kana'] as String?,
  nameKanaBreakdown: json['name_kana_breakdown'] as String,
  nameKanaNotes: json['name_kana_notes'] as String?,
  nameRomaji: json['name_romaji'] as String,
  prefectureKanji: json['prefecture_kanji'] as String,
  prefectureKana: json['prefecture_kana'] as String,
  prefectureKanaBreakdown: json['prefecture_kana_breakdown'] as String,
  prefectureRomaji: json['prefecture_romaji'] as String,
  latitude: (json['latitude'] as num).toDouble(),
  longitude: (json['longitude'] as num).toDouble(),
);

Map<String, dynamic> _$LocationToJson(Location instance) => <String, dynamic>{
  'code': instance.code,
  'name_kanji': instance.nameKanji,
  'name_kana': instance.nameKana,
  'name_kana_breakdown': instance.nameKanaBreakdown,
  'name_kana_notes': instance.nameKanaNotes,
  'name_romaji': instance.nameRomaji,
  'prefecture_kanji': instance.prefectureKanji,
  'prefecture_kana': instance.prefectureKana,
  'prefecture_kana_breakdown': instance.prefectureKanaBreakdown,
  'prefecture_romaji': instance.prefectureRomaji,
  'latitude': instance.latitude,
  'longitude': instance.longitude,
};
