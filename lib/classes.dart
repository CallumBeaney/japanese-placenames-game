import 'package:jp_placenames_game/kanjidict.dart';
import 'package:jp_placenames_game/placenames.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:kana_kit/kana_kit.dart';

part 'classes.g.dart';

const kanaKit = KanaKit(
  config: KanaKitConfig(
    passRomaji: true,
    passKanji: true,
    upcaseKatakana: false,
  ),
);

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

enum Difficulty { easy, medium, hard, extraHard }

int maxReadingsFor(Difficulty difficulty) => switch (difficulty) {
  .easy => 3,
  .medium => 4,
  .hard => 5,
  .extraHard => 6,
};

(int, int) kanjiCountForDifficulty(Difficulty difficulty) =>
    switch (difficulty) {
      .easy => (2, 3),
      .medium => (2, 4),
      .hard => (3, 5),
      .extraHard => (5, 7),
    };

Set<String> readingsFor(String kanji) =>
    kanjiDict[kanji]
        ?.split(',')
        .map((r) => kanaKit.toHiragana(r.split('.').first.replaceAll('-', '')))
        .where((r) => r.isNotEmpty)
        .toSet() ??
    {};

final Set<String> allKanaChunks = placenames
    .expand((e) => e.nameKanaBreakdown.split(','))
    .map(kanaKit.toHiragana)
    .where((s) => s.isNotEmpty)
    .toSet();

class const KanaReadingGroup({
  required final String kanji,
  required final List<String> options,
});

// TODO: possibly refactor to receive the kanji's source location so the correct pronuncation can be guaranteed to be in the selection
Set<String> readingSelection(String kanji, int maxCount) {
  if (kanji.length != 1) return {};

  final readings = readingsFor(kanji);
  final takeCount = maxCount - readings.length;
  if (takeCount <= 0) return readings;

  final randomReadings =
      (allKanaChunks.where((e) => !readings.contains(e)).toList()..shuffle())
          .take(takeCount)
          .toSet();

  return readings.union(randomReadings);
}

List<KanaReadingGroup> buildReadingGroups(
  Location location,
  Difficulty difficulty,
) => [
  for (final kanji in location.nameKanji.split(''))
    KanaReadingGroup(
      kanji: kanji,
      options: readingSelection(kanji, maxReadingsFor(difficulty)).toList()
        ..shuffle(),
    ),
];
