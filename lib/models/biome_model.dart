enum GameType {
  quiz,
  dragDrop,
  sorting,
  recycling,
  cleanUp,
  puzzle,
  memory,
  tapSequence,
  ecoCalculator,
  waterConservation,
  energySaver,
  plantGrowth
}

class Level {
  final String title;
  bool unlocked; // تغيير إلى mutable
  final GameType gameType;
  final dynamic gameData;
  final int targetScore;

  Level({
    required this.title,
    required this.unlocked,
    required this.gameType,
    required this.gameData,
    required this.targetScore,
  });

  // دالة لفتح المستوى
  void unlock() {
    unlocked = true;
  }
}

class Biome {
  final String title;
  final String emoji;
  final String description;
  final bool unlocked;
  final List<Level> levels;
  final String image;

  Biome({
    required this.title,
    required this.emoji,
    required this.description,
    required this.unlocked,
    required this.levels,
    required this.image,
  });

  // دالة لفتح المستوى التالي في المنطقة
  void unlockNextLevel(int completedLevelIndex) {
    if (completedLevelIndex + 1 < levels.length) {
      levels[completedLevelIndex + 1].unlock();
    }
  }

  // دالة للتحقق إذا كانت كل المستويات مكتملة
  bool get allLevelsCompleted {
    return levels.every((level) => level.unlocked);
  }
}

class Question {
  final String question;
  final List<String> options;
  final int correctAnswerIndex;
  final String explanation;

  Question({
    required this.question,
    required this.options,
    required this.correctAnswerIndex,
    required this.explanation,
  });
}

// لعبة فرز النفايات
class SortingGame {
  final String instruction;
  final List<WasteItem> items;
  final List<String> categories;

  SortingGame({
    required this.instruction,
    required this.items,
    required this.categories,
  });
}

class WasteItem {
  final String id;
  final String label;
  final String image;
  final String correctCategory;

  WasteItem({
    required this.id,
    required this.label,
    required this.image,
    required this.correctCategory,
  });
}

// لعبة تنظيف البيئة
class CleanUpGame {
  final String instruction;
  final List<TrashItem> trashItems;
  final String background;

  CleanUpGame({
    required this.instruction,
    required this.trashItems,
    required this.background,
  });
}

class TrashItem {
  final String id;
  final String type;
  final String image;
  final String correctBin;

  TrashItem({
    required this.id,
    required this.type,
    required this.image,
    required this.correctBin,
  });
}

// لعبة إعادة التدوير
class RecyclingGame {
  final String instruction;
  final List<RecyclableItem> items;
  final List<RecyclingBin> bins;

  RecyclingGame({
    required this.instruction,
    required this.items,
    required this.bins,
  });
}

class RecyclableItem {
  final String id;
  final String label;
  final String image;
  final String material;

  RecyclableItem({
    required this.id,
    required this.label,
    required this.image,
    required this.material,
  });
}

class RecyclingBin {
  final String id;
  final String type;
  final String color;
  final String material;

  RecyclingBin({
    required this.id,
    required this.type,
    required this.color,
    required this.material,
  });
}

// نموذج جديد للعبة الذاكرة
class MemoryGame {
  final String instruction;
  final List<MemoryCard> cards;

  MemoryGame({
    required this.instruction,
    required this.cards,
  });
}

class MemoryCard {
  final String id;
  final String frontImage;
  final String backImage;
  final String pairId;

  MemoryCard({
    required this.id,
    required this.frontImage,
    required this.backImage,
    required this.pairId,
  });
}

// نموذج لعبة تسلسل النقر
class TapSequenceGame {
  final String instruction;
  final List<SequenceStep> steps;
  final String successMessage;

  TapSequenceGame({
    required this.instruction,
    required this.steps,
    required this.successMessage,
  });
}

class SequenceStep {
  final String id;
  final String image;
  final String description;
  final int order;

  SequenceStep({
    required this.id,
    required this.image,
    required this.description,
    required this.order,
  });
}

// نموذج لعبة حاسبة التوفير البيئي
class EcoCalculatorGame {
  final String instruction;
  final List<EcoScenario> scenarios;

  EcoCalculatorGame({
    required this.instruction,
    required this.scenarios,
  });
}

class EcoScenario {
  final String id;
  final String scenario;
  final String question;
  final Map<String, int> options; // الخيار وكمية التوفير
  final String correctAnswer;
  final String explanation;

  EcoScenario({
    required this.id,
    required this.scenario,
    required this.question,
    required this.options,
    required this.correctAnswer,
    required this.explanation,
  });
}

// نموذج لعبة توفير المياه
class WaterConservationGame {
  final String instruction;
  final List<WaterActivity> activities;
  final int dailyWaterGoal;

  WaterConservationGame({
    required this.instruction,
    required this.activities,
    required this.dailyWaterGoal,
  });
}

class WaterActivity {
  final String id;
  final String activity;
  final String image;
  final int waterUsage;
  final int waterSaving;

  WaterActivity({
    required this.id,
    required this.activity,
    required this.image,
    required this.waterUsage,
    required this.waterSaving,
  });
}

// نموذج لعبة توفير الطاقة
class EnergySaverGame {
  final String instruction;
  final List<EnergyDevice> devices;
  final int energyGoal;

  EnergySaverGame({
    required this.instruction,
    required this.devices,
    required this.energyGoal,
  });
}

class EnergyDevice {
  final String id;
  final String device;
  final String image;
  final int energyUsage;
  final int energySaving;

  EnergyDevice({
    required this.id,
    required this.device,
    required this.image,
    required this.energyUsage,
    required this.energySaving,
  });
}

// نموذج لعبة زراعة النباتات
class PlantGrowthGame {
  final String instruction;
  final List<PlantStage> stages;
  final int growthTime;

  PlantGrowthGame({
    required this.instruction,
    required this.stages,
    required this.growthTime,
  });
}

class PlantStage {
  final String id;
  final String stage;
  final String image;
  final String action;
  final String description;

  PlantStage({
    required this.id,
    required this.stage,
    required this.image,
    required this.action,
    required this.description,
  });
}