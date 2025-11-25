import 'package:flutter/material.dart';
import '../models/avoid_pollution_game.dart';
import '../models/eco_runner_game.dart';
import '../models/energy_switch_game.dart';
import '../models/footprint_comparison_game.dart';
import '../models/plant_tree_game.dart';
import '../models/trash_maze_game.dart';

// Avoid Pollution Games
final avoidPollutionLevel1 = AvoidPollutionGame(
  instruction: 'تجنب السحب السامة في الغابة!',
  background: 'forest',
  maxDuration: 60,
  pollutionItems: [
    PollutionItem(
        id: '1',
        type: 'smoke',
        icon: Icons.cloud,
        correctBin: 'air'
    ),
    PollutionItem(
        id: '2',
        type: 'chemical',
        icon: Icons.science,
        correctBin: 'hazardous'
    ),
  ],
  collectibles: [
    CollectibleItem(
        id: '1',
        type: 'leaf',
        icon: Icons.eco
    ),
    CollectibleItem(
        id: '2',
        type: 'seed',
        icon: Icons.spa
    ),
  ],
);

// Beach-themed Avoid Pollution Game
final avoidPollutionBeach = AvoidPollutionGame(
  instruction: 'تجنب التلوث البلاستيكي على الشاطئ!',
  background: 'beach',
  maxDuration: 70,
  pollutionItems: [
    PollutionItem(
        id: '1',
        type: 'plastic_bottle',
        icon: Icons.local_drink,
        correctBin: 'plastic'
    ),
    PollutionItem(
        id: '2',
        type: 'fishing_net',
        icon: Icons.filter,
        correctBin: 'hazardous'
    ),
    PollutionItem(
        id: '3',
        type: 'styrofoam',
        icon: Icons.breakfast_dining,
        correctBin: 'plastic'
    ),
  ],
  collectibles: [
    CollectibleItem(
        id: '1',
        type: 'shell',
        icon: Icons.anchor
    ),
    CollectibleItem(
        id: '2',
        type: 'starfish',
        icon: Icons.star
    ),
    CollectibleItem(
        id: '3',
        type: 'pearl',
        icon: Icons.diamond
    ),
  ],
);

// Recycling-themed Avoid Pollution Game (this was missing)
final avoidPollutionLevel2 = AvoidPollutionGame(
  instruction: 'فرز النفايات في مركز التدوير!',
  background: 'recycling',
  maxDuration: 75,
  pollutionItems: [
    PollutionItem(
        id: '1',
        type: 'plastic',
        icon: Icons.local_drink,
        correctBin: 'plastic'
    ),
    PollutionItem(
        id: '2',
        type: 'paper',
        icon: Icons.description,
        correctBin: 'paper'
    ),
    PollutionItem(
        id: '3',
        type: 'glass',
        icon: Icons.wine_bar,
        correctBin: 'glass'
    ),
    PollutionItem(
        id: '4',
        type: 'metal',
        icon: Icons.build,
        correctBin: 'metal'
    ),
  ],
  collectibles: [
    CollectibleItem(
        id: '1',
        type: 'recycle',
        icon: Icons.recycling
    ),
    CollectibleItem(
        id: '2',
        type: 'energy',
        icon: Icons.bolt
    ),
    CollectibleItem(
        id: '3',
        type: 'eco',
        icon: Icons.eco
    ),
  ],
);

// Eco Runner Games
final ecoRunnerLevel1 = EcoRunnerGame(
  instruction: 'اجمع البذور وتجنب العقبات في الغابة!',
  background: 'forest',
  speed: 1.0,
  jumpForce: 15.0,
  maxDuration: 45,
  obstacles: [
    RunnerObstacle(type: 'rock'),
    RunnerObstacle(type: 'log'),
  ],
  collectibles: [
    RunnerCollectible(type: 'seed'),
    RunnerCollectible(type: 'leaf'),
  ],
);

// Beach-themed Eco Runner Game
final ecoRunnerBeach = EcoRunnerGame(
  instruction: 'اجمع القمامة البلاستيكية وتجنب تلوث الشاطئ!',
  background: 'beach',
  speed: 1.2,
  jumpForce: 16.0,
  maxDuration: 50,
  obstacles: [
    RunnerObstacle(type: 'seaweed'),
    RunnerObstacle(type: 'broken_shell'),
    RunnerObstacle(type: 'oil_spill'),
  ],
  collectibles: [
    RunnerCollectible(type: 'plastic_bottle'),
    RunnerCollectible(type: 'soda_can'),
    RunnerCollectible(type: 'fishing_line'),
  ],
);

final ecoRunnerLevel3 = EcoRunnerGame(
  instruction: 'اجمع قطرات الماء في الصحراء!',
  background: 'desert',
  speed: 1.1,
  jumpForce: 14.0,
  maxDuration: 40,
  obstacles: [
    RunnerObstacle(type: 'cactus'),
    RunnerObstacle(type: 'rock'),
  ],
  collectibles: [
    RunnerCollectible(type: 'water'),
    RunnerCollectible(type: 'plant'),
  ],
);

// Energy Switch Games
final energySwitchLevel1 = EnergySwitchGame(
  instruction: 'اختر مصادر الطاقة المتجددة للمصنع!',
  devices: [
    Device(name: 'الطاقة الشمسية', isOn: false),
    Device(name: 'طاقة الرياح', isOn: false),
    Device(name: 'الطاقة الكهرومائية', isOn: false),
  ],
);

final energySwitchLevel2 = EnergySwitchGame(
  instruction: 'ادفع الطاقة في المباني الحضرية!',
  devices: [
    Device(name: 'الألواح الشمسية', isOn: false),
    Device(name: 'توربينات الرياح', isOn: false),
    Device(name: 'الطاقة الجوفية', isOn: false),
  ],
);

// Footprint Comparison Games
final footprintLevel1 = FootprintComparisonGame(
  instruction: 'قارن بصمتك الكربونية في المدينة',
  userFootprint: 8.2,
  averageFootprint: 4.8,
);

final footprintLevel2 = FootprintComparisonGame(
  instruction: 'قارن تأثيرك على البيئة القطبية',
  userFootprint: 6.5,
  averageFootprint: 3.2,
);

// Plant Tree Games
final plantTreeLevel1 = PlantTreeGame(
  instruction: 'ازرع الأشجار لتحسين جودة الهواء في المدينة!',
  treesToPlant: 8,
);

final plantTreeLevel2 = PlantTreeGame(
  instruction: 'ساعد في مكافحة التصحر بزراعة الأشجار!',
  treesToPlant: 10,
);

// Trash Maze Games
final trashMazeLevel1 = TrashMazeGame(
  instruction: 'نظف الشاطئ من النفايات البلاستيكية!',
  mazeLayout: [
    ['S', ' ', 'P', 'B', ' '],
    [' ', 'X', ' ', 'X', 'C'],
    [' ', ' ', 'F', ' ', ' '],
    ['G', 'X', ' ', 'X', ' '],
    [' ', ' ', ' ', ' ', 'E'],
  ],
);

final trashMazeLevel2 = TrashMazeGame(
  instruction: 'أنقذ الحيوانات القطبية من النفايات!',
  mazeLayout: [
    ['S', 'X', ' ', ' ', 'X'],
    [' ', 'X', ' ', 'X', ' '],
    [' ', ' ', 'A', ' ', ' '],
    ['X', ' ', 'X', ' ', 'X'],
    [' ', ' ', ' ', ' ', 'E'],
  ],
);