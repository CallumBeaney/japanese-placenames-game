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

int minRandomReadingsFor(Difficulty difficulty) => switch (difficulty) {
  .easy => 0,
  .medium => 1,
  .hard => 2,
  .extraHard => 2,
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

// We want to ensure the same number of readings for each kanji.
// So add the correct answer, then others for that kanji, and then top up with random ones.
Set<String> readingSelection(
  String kanji,
  String correctReading,
  Difficulty difficulty,
) {
  final maxCount = maxReadingsFor(difficulty);

  final selected = {correctReading};

  final altReadingsCount =
      maxCount - (selected.length + minRandomReadingsFor(difficulty));
  if (altReadingsCount > 0) {
    final dictReadings =
        (readingsFor(kanji).where((e) => !selected.contains(e)).toList()
              ..shuffle())
            .take(altReadingsCount);
    selected.addAll(dictReadings);
  }

  if (selected.length < maxCount) {
    final randomReadings =
        (allKanaChunks.where((e) => !selected.contains(e)).toList()..shuffle())
            .take(maxCount - selected.length);
    selected.addAll(randomReadings);
  }

  return selected;
}

List<KanaReadingGroup> buildReadingGroups(
  Location location,
  Difficulty difficulty,
) {
  final kanjis = location.nameKanji.split('');
  final kanaChunks = location.nameKanaBreakdown
      .split(',')
      .map(kanaKit.toHiragana)
      .where((s) => s.isNotEmpty)
      .toList();

  return [
    for (final (index, kanji) in kanjis.indexed)
      KanaReadingGroup(
        kanji: kanji,
        options: readingSelection(
          kanji,
          index < kanaChunks.length ? kanaChunks[index] : '',
          difficulty,
        ).toList()..shuffle(),
      ),
  ];
}
