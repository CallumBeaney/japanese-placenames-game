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

  void resetLocations() {
    final shuffledLocations =
        (sourceLocations.where((e) => e.nameKanaNotes == null).toList()
              ..shuffle())
            .toSet();

    if (shuffledLocations.isEmpty) {
      emit(const LocationState());
      return;
    }

    final current = shuffledLocations.first;

    emit(
      LocationState(
        locations: shuffledLocations.skip(1).toSet(),
        currentLocation: current,
        usedLocations: {current},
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
      ),
    );
  }
}
