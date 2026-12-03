import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'classes.dart';
import 'config.dart';

part 'manager.g.dart';

@CopyWith()
class const ManagerState({
  final Set<Location> locations = const {},
  final Location? currentLocation,
  final Set<Location> usedLocations = const {},
  final Set<int> correctGuessIds = const {},
  final Difficulty difficulty = defaultDifficulty,
  final List<KanaReadingGroup> readingGroups = const [],
  final Map<int, String> selectedReadings = const {},
  final bool hintUsed = false,
}) {
  Set<Location> get correctLocations =>
      usedLocations.where((e) => correctGuessIds.contains(e.code)).toSet();

  int get correctCount => correctGuessIds.length;

  int get incorrectCount {
    final answeredCount =
        usedLocations.length - (currentLocation != null ? 1 : 0);
    return (answeredCount - correctCount).clamp(0, answeredCount);
  }

  bool get canUseHint =>
      difficulty != .hard &&
      difficulty != .extraHard &&
      !hintUsed &&
      readingGroups.length - selectedReadings.length > 1;

  Set<int> nextCorrectGuessIds(bool correct) =>
      correct && currentLocation != null
      ? {...correctGuessIds, currentLocation!.code}
      : correctGuessIds;
}

class Manager extends Cubit<ManagerState> {
  final Set<Location> sourceLocations;

  Manager({required this.sourceLocations}) : super(const ManagerState()) {
    resetLocations();
  }

  Set<Location> validLocationsFor(Difficulty difficulty) {
    final (minKanji, maxKanji) = kanjiCountForDifficulty(difficulty);
    return sourceLocations
        .where(
          (e) =>
              e.nameKanaNotes == null &&
              !e.nameKanji.split('').any(kanaKit.isKana) &&
              e.nameKanji.length >= minKanji &&
              e.nameKanji.length <= maxKanji &&
              e.nameKanaBreakdown
                      .split(',')
                      .where((s) => s.isNotEmpty)
                      .length ==
                  e.nameKanji.length,
        )
        .toSet();
  }

  void resetLocations({Difficulty? difficulty}) {
    final targetDifficulty = difficulty ?? state.difficulty;
    final shuffledLocations = (validLocationsFor(
      targetDifficulty,
    ).toList()..shuffle()).toSet();

    if (shuffledLocations.isEmpty) {
      emit(ManagerState(difficulty: targetDifficulty));
      return;
    }

    final current = shuffledLocations.first;

    emit(
      ManagerState(
        locations: shuffledLocations.skip(1).toSet(),
        currentLocation: current,
        usedLocations: {current},
        difficulty: targetDifficulty,
        readingGroups: buildReadingGroups(current, targetDifficulty),
      ),
    );
  }

  void setDifficulty(Difficulty difficulty) {
    if (difficulty == state.difficulty) return;
    resetLocations(difficulty: difficulty);
  }

  void selectReading(int groupIndex, String reading) {
    emit(
      state.copyWith(
        selectedReadings: {...state.selectedReadings, groupIndex: reading},
      ),
    );
  }

  void useHint() {
    final loc = state.currentLocation;
    if (loc == null || !state.canUseHint) return;

    final expected = loc.nameKanaBreakdown
        .split(',')
        .map(kanaKit.toHiragana)
        .where((s) => s.isNotEmpty)
        .toList();

    final unselected = [
      for (final (i, _) in state.readingGroups.indexed)
        if (!state.selectedReadings.containsKey(i) && i < expected.length) i,
    ];
    if (unselected.length <= 1) return; // dont want them doing 3/4 and then just hacking it with the last one innit

    final targetIndex = (unselected..shuffle()).first;
    emit(
      state.copyWith(
        selectedReadings: {
          ...state.selectedReadings,
          targetIndex: expected[targetIndex],
        },
        hintUsed: true,
      ),
    );
  }

  void nextLocation(bool correct) {
    if (state.locations.isEmpty) {
      resetLocations();
      return;
    }

    final next = state.locations.first;

    emit(
      state.copyWith(
        locations: state.locations.skip(1).toSet(),
        currentLocation: next,
        usedLocations: {...state.usedLocations, next},
        correctGuessIds: state.nextCorrectGuessIds(correct),
        readingGroups: buildReadingGroups(next, state.difficulty),
        selectedReadings: const {},
        hintUsed: false,
      ),
    );
  }

  bool answerCorrect() {
    final loc = state.currentLocation;
    if (loc == null) return false;
    final expected = loc.nameKanaBreakdown
        .split(',')
        .map(kanaKit.toHiragana)
        .where((s) => s.isNotEmpty)
        .toList();
    if (state.selectedReadings.length != expected.length) return false;
    return expected.indexed.every(
      (entry) => state.selectedReadings[entry.$1] == entry.$2,
    );
  }
}
