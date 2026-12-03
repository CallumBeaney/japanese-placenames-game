import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'classes.dart';

part 'location_cubit.g.dart';

@CopyWith()
class const LocationState({
  final Set<Location> locations = const {},
  final Location? currentLocation,
  final Set<Location> usedLocations = const {},
  final Set<int> correctGuessIds = const {},
  final Difficulty difficulty = .extraHard,
  final List<KanaReadingGroup> readingGroups = const [],
  final Map<int, String> selectedReadings = const {},
}) {
  Set<Location> get correctLocations =>
      usedLocations.where((e) => correctGuessIds.contains(e.code)).toSet();

  Set<int> nextCorrectGuessIds(bool correct) =>
      correct && currentLocation != null
      ? {...correctGuessIds, currentLocation!.code}
      : correctGuessIds;
}

class LocationCubit extends Cubit<LocationState> {
  final Set<Location> sourceLocations;

  LocationCubit({required this.sourceLocations})
    : super(const LocationState()) {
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
      emit(LocationState(difficulty: targetDifficulty));
      return;
    }

    final current = shuffledLocations.first;

    emit(
      LocationState(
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
      ),
    );
  }

  bool answerCorrect() => state.selectedReadings.values.every(
    (reading) =>
        state.currentLocation?.nameKanaBreakdown.split(',').contains(reading) ??
        false,
  );
}
