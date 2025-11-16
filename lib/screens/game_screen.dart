import 'package:flutter/material.dart';
import '../models/biome_model.dart';
import '../data/biome_data.dart';

class GameScreen extends StatefulWidget {
  final Biome biome;
  final Level level;

  const GameScreen({
    super.key,
    required this.biome,
    required this.level,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  int score = 0;
  bool gameCompleted = false;
  Map<String, String> draggedItems = {}; // لتتبع العناصر المسحوبة
  Map<String, bool> correctlyPlacedItems = {}; // لتتبع العناصر الموضوعة بشكل صحيح
  Map<String, bool> incorrectlyPlacedItems = {}; // لتتبع العناصر الموضوعة بشكل خاطئ

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.biome.emoji} ${widget.level.title}'),
        backgroundColor: _getGameColor(),
        foregroundColor: Colors.white,
        elevation: 2,
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                const Icon(Icons.eco, size: 20),
                const SizedBox(width: 4),
                Text(
                  '$score',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '/${widget.level.targetScore}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              _getGameColor().withOpacity(0.1),
              _getGameColor().withOpacity(0.05),
              Colors.white,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: _buildGameContent(),
      ),
    );
  }

  Widget _buildGameContent() {
    switch (widget.level.gameType) {
      case GameType.quiz:
        return _buildQuizGame();
      case GameType.dragDrop:
      case GameType.cleanUp:
        return _buildCleanUpGame();
      case GameType.sorting:
        return _buildSortingGame();
      case GameType.recycling:
        return _buildRecyclingGame();
      case GameType.puzzle:
        return _buildPuzzleGame();
      default:
        return _buildQuizGame();
    }
  }

  // لعبة الأسئلة
  Widget _buildQuizGame() {
    final questions = widget.level.gameData as List<Question>;

    return QuizGameWidget(
      questions: questions,
      onGameCompleted: (finalScore) {
        setState(() {
          score = finalScore;
          if (score >= widget.level.targetScore && !gameCompleted) {
            gameCompleted = true;
            _showCompletionDialog();
          }
        });
      },
    );
  }

  // لعبة التنظيف والسحب والإفلات
  Widget _buildCleanUpGame() {
    final gameData = widget.level.gameData as CleanUpGame;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // التعليمات والنقاط
          Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(Icons.help_outline, color: _getGameColor()),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          gameData.instruction,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: correctlyPlacedItems.length / gameData.trashItems.length,
                    backgroundColor: Colors.grey[300],
                    color: Colors.green,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${correctlyPlacedItems.length}/${gameData.trashItems.length} نظفت',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // منطقة اللعبة
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _getGameColor(), width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // العنوان
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _getGameColor(),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(14),
                        topRight: Radius.circular(14),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.park, color: Colors.white),
                        const SizedBox(width: 8),
                        Text(
                          gameData.background == 'park'
                              ? 'الحديقة العامة'
                              : gameData.background == 'beach'
                              ? 'شاطئ البحر'
                              : 'ساحة المدرسة',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // النفايات - تحديث مهم هنا
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: GridView.builder(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: 1.0,
                        ),
                        itemCount: gameData.trashItems.length,
                        itemBuilder: (context, index) {
                          final trash = gameData.trashItems[index];

                          // إذا كان العنصر موضوعة بشكل صحيح، نخفيه
                          if (correctlyPlacedItems[trash.id] == true) {
                            return const SizedBox.shrink(); // عنصر مخفي
                          }

                          return Draggable<String>(
                            data: trash.id,
                            feedback: Material(
                              child: Container(
                                width: 80,
                                height: 80,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.3),
                                      blurRadius: 8,
                                      offset: const Offset(2, 4),
                                    ),
                                  ],
                                  border: Border.all(color: _getGameColor(), width: 2),
                                ),
                                child: Center(
                                  child: Text(
                                    trash.image,
                                    style: const TextStyle(fontSize: 30),
                                  ),
                                ),
                              ),
                            ),
                            childWhenDragging: Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: Colors.grey[300],
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: _getGameColor()),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    trash.image,
                                    style: const TextStyle(fontSize: 24),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    trash.type,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  // سلة المهملات - تحديث onAccept
                  Container(
                    margin: const EdgeInsets.all(16),
                    child: DragTarget<String>(
                      builder: (context, candidateData, rejectedData) {
                        return Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: Colors.green[100],
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Colors.green,
                              width: 3,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 6,
                                offset: const Offset(2, 3),
                              ),
                            ],
                          ),
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('🗑️', style: TextStyle(fontSize: 40)),
                              SizedBox(height: 8),
                              Text(
                                'سلة المهملات',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                      onWillAccept: (data) {
                        // التحقق إذا كان العنصر تم وضعه مسبقاً
                        return correctlyPlacedItems[data] != true;
                      },
                      onAccept: (data) {
                        setState(() {
                          // وضع العنصر كموضوع بشكل صحيح
                          correctlyPlacedItems[data] = true;
                          score += 50;

                          // التحقق إذا تم تنظيف كل النفايات
                          if (correctlyPlacedItems.length == gameData.trashItems.length && !gameCompleted) {
                            gameCompleted = true;
                            _showCompletionDialog();
                          }
                        });

                        // إظهار رسالة نجاح
                        final trashItem = gameData.trashItems.firstWhere((item) => item.id == data);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              '🎉 أحسنت! نظفت ${trashItem.type}',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            backgroundColor: Colors.green,
                            duration: const Duration(seconds: 1),
                          ),
                        );
                      },
                      onLeave: (data) {
                        // يمكن إضافة تأثير عندما يترك المستخدم العنصر فوق الهدف
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // لعبة الفرز
  Widget _buildSortingGame() {
    final gameData = widget.level.gameData as SortingGame;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // التعليمات والتقدم
          Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(Icons.sort, color: _getGameColor()),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          gameData.instruction,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: correctlyPlacedItems.length / gameData.items.length,
                    backgroundColor: Colors.grey[300],
                    color: Colors.green,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${correctlyPlacedItems.length}/${gameData.items.length} صنفت',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // فئات الفرز
          SizedBox(
            height: 120,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: gameData.categories.length,
              itemBuilder: (context, index) {
                final category = gameData.categories[index];
                return Container(
                  width: 120,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  child: DragTarget<String>(
                    builder: (context, candidateData, rejectedData) {
                      return Container(
                        decoration: BoxDecoration(
                          color: _getCategoryColor(category),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: _getGameColor(), width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 6,
                              offset: const Offset(2, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _getCategoryEmoji(category),
                              style: const TextStyle(fontSize: 30),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _getCategoryName(category),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            // عرض عدد العناصر المصنفة بشكل صحيح في هذه الفئة
                            if (correctlyPlacedItems.isNotEmpty)
                              Text(
                                '${_getCorrectItemsInCategory(category, gameData).length}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                    onWillAccept: (data) {
                      // التحقق إذا كان العنصر تم وضعه مسبقاً
                      return correctlyPlacedItems[data] != true;
                    },
                    onAccept: (data) {
                      final item = gameData.items.firstWhere((item) => item.id == data);
                      if (item.correctCategory == category) {
                        setState(() {
                          correctlyPlacedItems[data] = true;
                          score += 50;

                          // التحقق إذا تم تصنيف كل العناصر
                          if (correctlyPlacedItems.length == gameData.items.length && !gameCompleted) {
                            gameCompleted = true;
                            _showCompletionDialog();
                          }
                        });

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('🎉 صحيح! ${item.label} → ${_getCategoryName(category)}'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      } else {
                        setState(() {
                          incorrectlyPlacedItems[data] = true;
                        });

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('❌ حاول مرة أخرى! ${item.label} لا ينتمي إلى ${_getCategoryName(category)}'),
                            backgroundColor: Colors.red,
                          ),
                        );

                        // إعادة العنصر بعد ثانيتين إذا وضع بشكل خاطئ
                        Future.delayed(const Duration(seconds: 2), () {
                          if (mounted) {
                            setState(() {
                              incorrectlyPlacedItems.remove(data);
                            });
                          }
                        });
                      }
                    },
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 30),

          // العناصر للفرز - تحديث مهم هنا
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.5,
              ),
              itemCount: gameData.items.length,
              itemBuilder: (context, index) {
                final item = gameData.items[index];

                // إذا كان العنصر موضوعة بشكل صحيح، نخفيه
                if (correctlyPlacedItems[item.id] == true) {
                  return const SizedBox.shrink(); // عنصر مخفي
                }

                // إذا كان العنصر موضوعة بشكل خاطئ، نعطيه مظهراً مختلفاً
                final isIncorrectlyPlaced = incorrectlyPlacedItems[item.id] == true;

                return Draggable<String>(
                  data: item.id,
                  feedback: Material(
                    child: Container(
                      width: 140,
                      height: 80,
                      decoration: BoxDecoration(
                        color: isIncorrectlyPlaced ? Colors.red[100] : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(2, 4),
                          ),
                        ],
                        border: Border.all(
                          color: isIncorrectlyPlaced ? Colors.red : _getGameColor(),
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(item.image, style: const TextStyle(fontSize: 24)),
                            const SizedBox(height: 4),
                            Text(
                              item.label,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isIncorrectlyPlaced ? Colors.red[50] : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isIncorrectlyPlaced ? Colors.red : _getGameColor(),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 4,
                          offset: const Offset(1, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(item.image, style: const TextStyle(fontSize: 30)),
                        const SizedBox(height: 8),
                        Text(
                          item.label,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (isIncorrectlyPlaced)
                          const Text(
                            '✗',
                            style: TextStyle(
                              fontSize: 20,
                              color: Colors.red,
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
  // دالة مساعدة للحصول على العناصر المصنفة بشكل صحيح في فئة معينة
  List<String> _getCorrectItemsInCategory(String category, SortingGame gameData) {
    return correctlyPlacedItems.entries
        .where((entry) => entry.value == true)
        .map((entry) => entry.key)
        .where((itemId) {
      final item = gameData.items.firstWhere((item) => item.id == itemId);
      return item.correctCategory == category;
    })
        .toList();
  }

  // لعبة إعادة التدوير
  Widget _buildRecyclingGame() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.recycling, size: 80, color: Colors.green),
          SizedBox(height: 20),
          Text(
            'لعبة إعادة التدوير قريباً!',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 10),
          Text(
            'نعمل على تطوير هذه الميزة',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  // لعبة Puzzle
  Widget _buildPuzzleGame() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.extension, size: 80, color: Colors.green),
          SizedBox(height: 20),
          Text(
            'لعبة Puzzle قريباً!',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 10),
          Text(
            'نعمل على تطوير هذه الميزة',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  // إظهار رسالة الإكمال
  void _showCompletionDialog() {
    // البحث عن المستوى الحالي في القائمة
    int currentLevelIndex = widget.biome.levels.indexOf(widget.level);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.celebration, color: Colors.amber),
            const SizedBox(width: 8),
            Text(_getCompletionTitle()),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'أكملت "${widget.level.title}"',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildScoreStats(),
            const SizedBox(height: 16),
            _buildUnlockMessage(currentLevelIndex),
            const SizedBox(height: 16),
            const Text(
              'أنت بطل حماية البيئة! 🌍',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.popUntil(context, (route) => route.isFirst);
            },
            child: const Text('العودة للرئيسية'),
          ),
          if (_hasNextLevel(currentLevelIndex))
            ElevatedButton(
              onPressed: () {
                _goToNextLevel(context, currentLevelIndex);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
              ),
              child: const Text('المستوى التالي'),
            ),
        ],
      ),
    );
  }

  // الحصول على عنوان الإكمال
  String _getCompletionTitle() {
    if (score >= widget.level.targetScore * 1.5) {
      return '🎉 مذهل!';
    } else if (score >= widget.level.targetScore) {
      return '🎉 أحسنت!';
    } else {
      return '👍 جيد جداً!';
    }
  }

  // بناء إحصائيات النقاط
  Widget _buildScoreStats() {
    return Column(
      children: [
        Text('نقاطك: $score', style: const TextStyle(fontSize: 16)),
        Text('الهدف: ${widget.level.targetScore}', style: const TextStyle(fontSize: 16)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: _getScoreColor(),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            _getScoreMessage(),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }

  // الحصول على لون النقاط
  Color _getScoreColor() {
    if (score >= widget.level.targetScore * 1.5) return Colors.purple;
    if (score >= widget.level.targetScore) return Colors.green;
    return Colors.orange;
  }

  // الحصول على رسالة النقاط
  String _getScoreMessage() {
    if (score >= widget.level.targetScore * 1.5) return '⭐ أداء متميز!';
    if (score >= widget.level.targetScore) return '🎉 تجاوزت الهدف!';
    return '👍 وصلت للهدف!';
  }

  // بناء رسالة الفتح
  Widget _buildUnlockMessage(int currentLevelIndex) {
    bool hasNextLevel = _hasNextLevel(currentLevelIndex);
    bool hasNextBiome = _hasNextBiome();

    if (hasNextLevel) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.green[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.green),
        ),
        child: Row(
          children: [
            const Icon(Icons.lock_open, color: Colors.green),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'تم فتح: ${widget.biome.levels[currentLevelIndex + 1].title}',
                style: const TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      );
    } else if (hasNextBiome) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.blue[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.blue),
        ),
        child: Row(
          children: [
            const Icon(Icons.flag, color: Colors.blue),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'أنهيت كل مستويات ${widget.biome.title}!',
                style: const TextStyle(
                  color: Colors.blue,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox();
  }

  // التحقق إذا كان هناك مستوى تالي
  bool _hasNextLevel(int currentLevelIndex) {
    return currentLevelIndex + 1 < widget.biome.levels.length;
  }

  // التحقق إذا كان هناك منطقة تالية
  bool _hasNextBiome() {
    // TODO: سنضيف هذا لاحقاً
    return false;
  }

  // الذهاب للمستوى التالي
  void _goToNextLevel(BuildContext context, int currentLevelIndex) {
    // فتح المستوى التالي
    if (_hasNextLevel(currentLevelIndex)) {
      widget.biome.levels[currentLevelIndex + 1].unlocked = true;
    }

    // الانتقال للمستوى التالي
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => GameScreen(
          biome: widget.biome,
          level: widget.biome.levels[currentLevelIndex + 1],
        ),
      ),
          (route) => route.isFirst,
    );
  }

  // الحصول على لون اللعبة
  Color _getGameColor() {
    switch (widget.level.gameType) {
      case GameType.quiz:
        return Colors.blue;
      case GameType.dragDrop:
      case GameType.cleanUp:
        return Colors.green;
      case GameType.sorting:
        return Colors.orange;
      case GameType.recycling:
        return Colors.purple;
      case GameType.puzzle:
        return Colors.pink;
      default:
        return Colors.green;
    }
  }

  // الحصول على لون الفئة
  Color _getCategoryColor(String category) {
    if (category.contains('♻️')) return Colors.green;
    if (category.contains('🍎')) return Colors.brown;
    if (category.contains('🗑️')) return Colors.grey;
    return _getGameColor();
  }

  // الحصول على إيموجي الفئة
  String _getCategoryEmoji(String category) {
    if (category.contains('♻️')) return '♻️';
    if (category.contains('🍎')) return '🍎';
    if (category.contains('🗑️')) return '🗑️';
    return '📦';
  }

  // الحصول على اسم الفئة
  String _getCategoryName(String category) {
    if (category.contains('♻️')) return 'قابل لإعادة التدوير';
    if (category.contains('🍎')) return 'عضوي';
    if (category.contains('🗑️')) return 'عام';
    return category;
  }
}

// مكون لعبة الأسئلة المنفصل
class QuizGameWidget extends StatefulWidget {
  final List<Question> questions;
  final Function(int) onGameCompleted;

  const QuizGameWidget({
    super.key,
    required this.questions,
    required this.onGameCompleted,
  });

  @override
  State<QuizGameWidget> createState() => _QuizGameWidgetState();
}

class _QuizGameWidgetState extends State<QuizGameWidget> {
  int currentQuestionIndex = 0;
  int score = 0;
  int? selectedAnswerIndex;
  bool showExplanation = false;

  Question get currentQuestion => widget.questions[currentQuestionIndex];

  void answerQuestion(int answerIndex) {
    if (showExplanation) return;

    setState(() {
      selectedAnswerIndex = answerIndex;
      showExplanation = true;

      if (answerIndex == currentQuestion.correctAnswerIndex) {
        score += 50;
      }
    });
  }

  void nextQuestion() {
    setState(() {
      if (currentQuestionIndex < widget.questions.length - 1) {
        currentQuestionIndex++;
        selectedAnswerIndex = null;
        showExplanation = false;
      } else {
        widget.onGameCompleted(score);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // مؤشر التقدم
          LinearProgressIndicator(
            value: (currentQuestionIndex + 1) / widget.questions.length,
            backgroundColor: Colors.grey[300],
            color: Colors.green,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 10),
          Text(
            'سؤال ${currentQuestionIndex + 1} من ${widget.questions.length}',
            style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 20),

          // بطاقة السؤال
          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  // السؤال
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.blue),
                    ),
                    child: Text(
                      currentQuestion.question,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // الخيارات
                  ...currentQuestion.options.asMap().entries.map((entry) {
                    final index = entry.key;
                    final option = entry.value;
                    final isCorrect = index == currentQuestion.correctAnswerIndex;
                    final isSelected = index == selectedAnswerIndex;

                    Color? cardColor;
                    IconData? icon;
                    Color? iconColor;

                    if (showExplanation) {
                      if (isCorrect) {
                        cardColor = Colors.green[50];
                        icon = Icons.check_circle;
                        iconColor = Colors.green;
                      } else if (isSelected) {
                        cardColor = Colors.red[50];
                        icon = Icons.cancel;
                        iconColor = Colors.red;
                      }
                    }

                    return Card(
                      color: cardColor,
                      elevation: 2,
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: isSelected ? Colors.blue : Colors.grey[300]!,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: ListTile(
                        leading: icon != null
                            ? Icon(icon, color: iconColor)
                            : const Icon(Icons.radio_button_unchecked, color: Colors.grey),
                        title: Text(
                          option,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            color: isSelected ? Colors.blue : Colors.black,
                          ),
                        ),
                        onTap: () => answerQuestion(index),
                      ),
                    );
                  }),

                  // الشرح
                  if (showExplanation) ...[
                    const SizedBox(height: 20),
                    Card(
                      color: Colors.blue[50],
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.lightbulb_outline, color: Colors.amber),
                                SizedBox(width: 8),
                                Text(
                                  'هل تعلم؟',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blue,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              currentQuestion.explanation,
                              style: const TextStyle(
                                fontSize: 14,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          const Spacer(),

          // زر التالي
          if (showExplanation)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 20),
              child: ElevatedButton(
                onPressed: nextQuestion,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 4,
                ),
                child: Text(
                  currentQuestionIndex < widget.questions.length - 1
                      ? 'السؤال التالي'
                      : 'إنهاء المستوى',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
        ],
      ),
    );
  }
}