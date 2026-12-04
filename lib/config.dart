import 'package:flutter_map/flutter_map.dart';

import 'classes.dart';

const Difficulty defaultDifficulty = .medium;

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
  .extraHard => 3,
};

(int, int) kanjiCountForDifficulty(Difficulty difficulty) =>
    switch (difficulty) {
      .easy => (2, 3),
      .medium => (2, 4),
      .hard => (3, 5),
      .extraHard => (5, 7),
    };

int mapInteractionFlagsFor(Difficulty difficulty) => switch (difficulty) {
  .easy =>
    InteractiveFlag.drag |
        InteractiveFlag.flingAnimation |
        InteractiveFlag.pinchZoom |
        InteractiveFlag.doubleTapZoom |
        InteractiveFlag.scrollWheelZoom,
  .medium =>
    InteractiveFlag.pinchZoom |
        InteractiveFlag.doubleTapZoom |
        InteractiveFlag.scrollWheelZoom,
  .hard => InteractiveFlag.doubleTapZoom,
  .extraHard => InteractiveFlag.none,
};
