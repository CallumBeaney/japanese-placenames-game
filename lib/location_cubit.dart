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
  final Difficulty difficulty = .medium,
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

  Set<Location> get validLocations {
    final (minKanji, maxKanji) = kanjiCountForDifficulty(state.difficulty);
    return sourceLocations
        .where(
          (e) =>
              e.nameKanaNotes == null &&
              !e.nameKanji.split('').any(kanaKit.isKana) &&
              e.nameKanji.length >= minKanji &&
              e.nameKanji.length <= maxKanji,
        )
        .toSet();
  }

  void resetLocations() {
    final shuffledLocations = (validLocations.toList()..shuffle()).toSet();

    if (shuffledLocations.isEmpty) {
      emit(LocationState(difficulty: state.difficulty));
      return;
    }

    final current = shuffledLocations.first;

    emit(
      LocationState(
        locations: shuffledLocations.skip(1).toSet(),
        currentLocation: current,
        usedLocations: {current},
        difficulty: state.difficulty,
        readingGroups: buildReadingGroups(current, state.difficulty),
      ),
    );
  }

  void setDifficulty(Difficulty difficulty) {
    final current = state.currentLocation;
    emit(
      state.copyWith(
        difficulty: difficulty,
        readingGroups: current == null
            ? const []
            : buildReadingGroups(current, difficulty),
        selectedReadings: const {},
      ),
    );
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
}
