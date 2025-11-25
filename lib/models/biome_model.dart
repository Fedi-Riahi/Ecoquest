enum GameType {
  avoidPollution,
  ecoRunner,
  energySwitch,
  footprintComparison,
  plantTree,
  trashMaze,
}

class Biome {
  final String title;
  final String emoji;
  final String description;
  final bool unlocked;
  final String image;
  final List<Level> levels;

  Biome({
    required this.title,
    required this.emoji,
    required this.description,
    required this.unlocked,
    required this.image,
    required this.levels,
  });

  void unlockNextLevel(int currentIndex) {
    if (currentIndex + 1 < levels.length) {
      levels[currentIndex + 1].unlocked = true;
    }
  }
}

class Level {
  final String title;
  bool unlocked;
  final GameType gameType;
  final int targetScore;
  final dynamic gameData;

  Level({
    required this.title,
    required this.unlocked,
    required this.gameType,
    required this.targetScore,
    required this.gameData,
  });
}
