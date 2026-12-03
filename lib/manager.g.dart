// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manager.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ManagerStateCWProxy {
  ManagerState locations(Set<Location> locations);

  ManagerState currentLocation(Location? currentLocation);

  ManagerState usedLocations(Set<Location> usedLocations);

  ManagerState correctGuessIds(Set<int> correctGuessIds);

  ManagerState difficulty(Difficulty difficulty);

  ManagerState readingGroups(List<KanaReadingGroup> readingGroups);

  ManagerState selectedReadings(Map<int, String> selectedReadings);

  ManagerState hintUsed(bool hintUsed);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManagerState(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManagerState(...).copyWith(id: 12, name: "My name")
  /// ```
  ManagerState call({
    Set<Location> locations,
    Location? currentLocation,
    Set<Location> usedLocations,
    Set<int> correctGuessIds,
    Difficulty difficulty,
    List<KanaReadingGroup> readingGroups,
    Map<int, String> selectedReadings,
    bool hintUsed,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfManagerState.copyWith(...)` or call `instanceOfManagerState.copyWith.fieldName(value)` for a single field.
class _$ManagerStateCWProxyImpl implements _$ManagerStateCWProxy {
  const _$ManagerStateCWProxyImpl(this._value);

  final ManagerState _value;

  @override
  ManagerState locations(Set<Location> locations) => call(locations: locations);

  @override
  ManagerState currentLocation(Location? currentLocation) =>
      call(currentLocation: currentLocation);

  @override
  ManagerState usedLocations(Set<Location> usedLocations) =>
      call(usedLocations: usedLocations);

  @override
  ManagerState correctGuessIds(Set<int> correctGuessIds) =>
      call(correctGuessIds: correctGuessIds);

  @override
  ManagerState difficulty(Difficulty difficulty) =>
      call(difficulty: difficulty);

  @override
  ManagerState readingGroups(List<KanaReadingGroup> readingGroups) =>
      call(readingGroups: readingGroups);

  @override
  ManagerState selectedReadings(Map<int, String> selectedReadings) =>
      call(selectedReadings: selectedReadings);

  @override
  ManagerState hintUsed(bool hintUsed) => call(hintUsed: hintUsed);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManagerState(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManagerState(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ManagerState call({
    Object? locations = const $CopyWithPlaceholder(),
    Object? currentLocation = const $CopyWithPlaceholder(),
    Object? usedLocations = const $CopyWithPlaceholder(),
    Object? correctGuessIds = const $CopyWithPlaceholder(),
    Object? difficulty = const $CopyWithPlaceholder(),
    Object? readingGroups = const $CopyWithPlaceholder(),
    Object? selectedReadings = const $CopyWithPlaceholder(),
    Object? hintUsed = const $CopyWithPlaceholder(),
  }) {
    return ManagerState(
      locations: locations == const $CopyWithPlaceholder() || locations == null
          ? _value.locations
          // ignore: cast_nullable_to_non_nullable
          : locations as Set<Location>,
      currentLocation: currentLocation == const $CopyWithPlaceholder()
          ? _value.currentLocation
          // ignore: cast_nullable_to_non_nullable
          : currentLocation as Location?,
      usedLocations:
          usedLocations == const $CopyWithPlaceholder() || usedLocations == null
          ? _value.usedLocations
          // ignore: cast_nullable_to_non_nullable
          : usedLocations as Set<Location>,
      correctGuessIds:
          correctGuessIds == const $CopyWithPlaceholder() ||
              correctGuessIds == null
          ? _value.correctGuessIds
          // ignore: cast_nullable_to_non_nullable
          : correctGuessIds as Set<int>,
      difficulty:
          difficulty == const $CopyWithPlaceholder() || difficulty == null
          ? _value.difficulty
          // ignore: cast_nullable_to_non_nullable
          : difficulty as Difficulty,
      readingGroups:
          readingGroups == const $CopyWithPlaceholder() || readingGroups == null
          ? _value.readingGroups
          // ignore: cast_nullable_to_non_nullable
          : readingGroups as List<KanaReadingGroup>,
      selectedReadings:
          selectedReadings == const $CopyWithPlaceholder() ||
              selectedReadings == null
          ? _value.selectedReadings
          // ignore: cast_nullable_to_non_nullable
          : selectedReadings as Map<int, String>,
      hintUsed: hintUsed == const $CopyWithPlaceholder() || hintUsed == null
          ? _value.hintUsed
          // ignore: cast_nullable_to_non_nullable
          : hintUsed as bool,
    );
  }
}

extension $ManagerStateCopyWith on ManagerState {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfManagerState.copyWith(...)` or `instanceOfManagerState.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ManagerStateCWProxy get copyWith => _$ManagerStateCWProxyImpl(this);
}
