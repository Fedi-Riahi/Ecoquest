import 'package:flutter/material.dart';
import '../models/biome_model.dart';
import '../widgets/avoid_pollution_game_widget.dart';
import '../widgets/eco_runner_game_widget.dart';
import '../widgets/energy_switch_game_widget.dart';
import '../widgets/footprint_comparison_game_widget.dart';
import '../widgets/plant_tree_game_widget.dart';
import '../widgets/trash_maze_game_widget.dart';

import '../models/avoid_pollution_game.dart';
import '../models/eco_runner_game.dart';
import '../models/energy_switch_game.dart';
import '../models/footprint_comparison_game.dart';
import '../models/plant_tree_game.dart';
import '../models/trash_maze_game.dart';

class GameScreen extends StatelessWidget {
  final Biome biome;
  final int levelIndex;

  const GameScreen({
    super.key,
    required this.biome,
    required this.levelIndex, required Level level,
  });

  @override
  Widget build(BuildContext context) {
    final Level level = biome.levels[levelIndex];
    late final Widget gameWidget;

    switch (level.gameType) {
      case GameType.avoidPollution:
        gameWidget = AvoidPollutionGameWidget(
          game: level.gameData as AvoidPollutionGame,
        );
        break;

      case GameType.ecoRunner:
        gameWidget = EcoRunnerGameWidget(
          game: level.gameData as EcoRunnerGame,
        );
        break;

      case GameType.energySwitch:
        gameWidget = EnergySwitchGameWidget(
          game: level.gameData as EnergySwitchGame,
        );
        break;

      case GameType.footprintComparison:
        gameWidget = FootprintComparisonGameWidget(
          game: level.gameData as FootprintComparisonGame,
        );
        break;

      case GameType.plantTree:
        gameWidget = PlantTreeGameWidget(
          game: level.gameData as PlantTreeGame,
        );
        break;

      case GameType.trashMaze:
        gameWidget = TrashMazeGameWidget(
          game: level.gameData as TrashMazeGame,
        );
        break;
    }

    return Scaffold(
      appBar: AppBar(title: Text(level.title)),
      body: gameWidget,
    );
  }
}
