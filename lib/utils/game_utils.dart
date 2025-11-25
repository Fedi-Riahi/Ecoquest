import 'package:flutter/material.dart';
import '../models/biome_model.dart';

class GameUtils {
  /// Returns a color based on the game type
  static Color getGameColor(GameType type) {
    switch (type) {
      case GameType.avoidPollution:
        return Colors.green; // AvoidPollutionGame
      case GameType.ecoRunner:
        return Colors.orange; // EcoRunnerGame
      case GameType.energySwitch:
        return Colors.yellow; // EnergySwitchGame
      case GameType.footprintComparison:
        return Colors.blue; // FootprintComparisonGame
      case GameType.plantTree:
        return Colors.brown; // PlantTreeGame
      case GameType.trashMaze:
        return Colors.teal; // TrashMazeGame
    }
  }

  /// Builds a level completion dialog with score and next-level option
  static AlertDialog buildCompletionDialog({
    required BuildContext context,
    required Biome biome,
    required Level level,
    required int score,
    required int currentLevelIndex,
    required VoidCallback onNextLevel,
  }) {
    return AlertDialog(
      title: Row(
        children: const [
          Icon(Icons.celebration, color: Colors.amber),
          SizedBox(width: 8),
          Text('🎉 أحسنت!'),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('أكملت "${level.title}"',
              style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Text('نقاطك: $score / ${level.targetScore}'),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
          child: const Text('العودة للرئيسية'),
        ),
        if (currentLevelIndex + 1 < biome.levels.length)
          ElevatedButton(
            onPressed: onNextLevel,
            child: const Text('المستوى التالي'),
          ),
      ],
    );
  }
}
