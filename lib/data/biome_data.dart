import '../models/biome_model.dart';
import 'game_data.dart';
import '../models/avoid_pollution_game.dart';
import '../models/eco_runner_game.dart';
import '../models/energy_switch_game.dart';
import '../models/footprint_comparison_game.dart';
import '../models/plant_tree_game.dart';
import '../models/trash_maze_game.dart';

final List<Biome> biomes = [
  // ------------------ Forest Biome ------------------
  Biome(
    title: 'الغابة',
    emoji: '🌲',
    description: 'منطقة الغابة الخضراء المليئة بالحياة. تعرف على الأشجار والحيوانات والحفاظ على البيئة.',
    unlocked: true,
    image: 'forest', // Using string identifier instead of asset path
    levels: [
      Level(
        title: 'تجنب التلوث في الغابة',
        unlocked: true,
        targetScore: 200,
        gameType: GameType.avoidPollution,
        gameData: avoidPollutionLevel1,
      ),
      Level(
        title: 'سباق البيئة في الغابة',
        unlocked: true,
        targetScore: 250,
        gameType: GameType.ecoRunner,
        gameData: ecoRunnerLevel1,
      ),
    ],
  ),

  // ------------------ Beach Biome ------------------
  Biome(
    title: 'شاطئ البحر',
    emoji: '🏖️',
    description: 'حماية الشواطئ والبحار من التلوث البلاستيكي.',
    unlocked: true,
    image: 'beach', // Using string identifier instead of asset path
    levels: [
      Level(
        title: 'تنظيف الشاطئ',
        unlocked: true,
        targetScore: 220,
        gameType: GameType.trashMaze,
        gameData: trashMazeLevel1,
      ),
      Level(
        title: 'تجنب تلوث الشاطئ',
        unlocked: true,
        targetScore: 230,
        gameType: GameType.avoidPollution,
        gameData: avoidPollutionBeach,
      ),
      Level(
        title: 'سباق تنظيف الشاطئ',
        unlocked: true,
        targetScore: 280,
        gameType: GameType.ecoRunner,
        gameData: ecoRunnerBeach,
      ),
    ],
  ),

  // ------------------ Recycling Biome ------------------
  Biome(
    title: 'إعادة التدوير',
    emoji: '♻️',
    description: 'تعلم فن إعادة التدوير وكيفية فرز المواد المختلفة.',
    unlocked: true,
    image: 'recycling', // Using string identifier instead of asset path
    levels: [
      Level(
        title: 'تبديل الطاقة',
        unlocked: true,
        targetScore: 250,
        gameType: GameType.energySwitch,
        gameData: energySwitchLevel1,
      ),
      Level(
        title: 'فرز النفايات',
        unlocked: true,
        targetScore: 300,
        gameType: GameType.avoidPollution,
        gameData: avoidPollutionLevel2,
      ),
    ],
  ),

  // ------------------ City Biome ------------------
  Biome(
    title: 'المدينة',
    emoji: '🏙️',
    description: 'تعلم كيف تكون صديقًا للبيئة في المناطق الحضرية.',
    unlocked: true,
    image: 'city', // Using string identifier instead of asset path
    levels: [
      Level(
        title: 'زراعة الأشجار الحضرية',
        unlocked: true,
        targetScore: 180,
        gameType: GameType.plantTree,
        gameData: plantTreeLevel1,
      ),
      Level(
        title: 'حساب البصمة الكربونية',
        unlocked: true,
        targetScore: 200,
        gameType: GameType.footprintComparison,
        gameData: footprintLevel1,
      ),
      Level(
        title: 'إدارة الطاقة في المدينة',
        unlocked: true,
        targetScore: 270,
        gameType: GameType.energySwitch,
        gameData: energySwitchLevel2,
      ),
    ],
  ),

  // ------------------ Arctic Biome ------------------
  Biome(
    title: 'القطب الشمالي',
    emoji: '❄️',
    description: 'حماية البيئة القطبية من التغير المناخي.',
    unlocked: true,
    image: 'arctic', // Using string identifier instead of asset path
    levels: [
      Level(
        title: 'إنقاذ الحيوانات القطبية',
        unlocked: true,
        targetScore: 320,
        gameType: GameType.trashMaze,
        gameData: trashMazeLevel2,
      ),
      Level(
        title: 'مقارنة البصمة القطبية',
        unlocked: true,
        targetScore: 240,
        gameType: GameType.footprintComparison,
        gameData: footprintLevel2,
      ),
    ],
  ),

  // ------------------ Desert Biome ------------------
  Biome(
    title: 'الصحراء',
    emoji: '🏜️',
    description: 'تعلم عن التصحر وطرق الحفاظ على المياه.',
    unlocked: true,
    image: 'desert', // Using string identifier instead of asset path
    levels: [
      Level(
        title: 'مكافحة التصحر',
        unlocked: true,
        targetScore: 190,
        gameType: GameType.plantTree,
        gameData: plantTreeLevel2,
      ),
      Level(
        title: 'سباق الحفاظ على المياه',
        unlocked: true,
        targetScore: 260,
        gameType: GameType.ecoRunner,
        gameData: ecoRunnerLevel3,
      ),
    ],
  ),
];