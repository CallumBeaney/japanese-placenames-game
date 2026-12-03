// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'location_cubit.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LocationStateCWProxy {
  LocationState locations(Set<Location> locations);

  LocationState currentLocation(Location? currentLocation);

  LocationState usedLocations(Set<Location> usedLocations);

  LocationState correctGuessIds(Set<int> correctGuessIds);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `LocationState(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// LocationState(...).copyWith(id: 12, name: "My name")
  /// ```
  LocationState call({
    Set<Location> locations,
    Location? currentLocation,
    Set<Location> usedLocations,
    Set<int> correctGuessIds,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfLocationState.copyWith(...)` or call `instanceOfLocationState.copyWith.fieldName(value)` for a single field.
class _$LocationStateCWProxyImpl implements _$LocationStateCWProxy {
  const _$LocationStateCWProxyImpl(this._value);

  final LocationState _value;

  @override
  LocationState locations(Set<Location> locations) =>
      call(locations: locations);

  @override
  LocationState currentLocation(Location? currentLocation) =>
      call(currentLocation: currentLocation);

  @override
  LocationState usedLocations(Set<Location> usedLocations) =>
      call(usedLocations: usedLocations);

  @override
  LocationState correctGuessIds(Set<int> correctGuessIds) =>
      call(correctGuessIds: correctGuessIds);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `LocationState(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// LocationState(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  LocationState call({
    Object? locations = const $CopyWithPlaceholder(),
    Object? currentLocation = const $CopyWithPlaceholder(),
    Object? usedLocations = const $CopyWithPlaceholder(),
    Object? correctGuessIds = const $CopyWithPlaceholder(),
  }) {
    return LocationState(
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
    );
  }
}

extension $LocationStateCopyWith on LocationState {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfLocationState.copyWith(...)` or `instanceOfLocationState.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LocationStateCWProxy get copyWith => _$LocationStateCWProxyImpl(this);
}
