import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/eco_runner_game.dart';

class EcoRunnerGameWidget extends StatefulWidget {
  final EcoRunnerGame game;

  const EcoRunnerGameWidget({super.key, required this.game});

  @override
  State<EcoRunnerGameWidget> createState() => _EcoRunnerGameWidgetState();
}

class _EcoRunnerGameWidgetState extends State<EcoRunnerGameWidget> {
  // Game mechanics
  int score = 0;
  int lives = 3;
  bool isGameOver = false;
  bool isPaused = false;
  int streak = 0;

  // Timer
  int _timeRemaining = 60;
  Timer? _gameTimer;

  // Game objects - falling waste items
  List<Map<String, dynamic>> fallingItems = [];
  final math.Random _random = math.Random();

  // Currently dragged item
  Map<String, dynamic>? _draggedItem;
  Offset? _dragPosition;

  // Recycling bins
  final List<Map<String, dynamic>> bins = [
    {'type': 'plastic', 'color': Colors.blue, 'icon': Icons.recycling, 'x': 80.0},
    {'type': 'paper', 'color': Colors.green, 'icon': Icons.description, 'x': 160.0},
    {'type': 'glass', 'color': Colors.amber, 'icon': Icons.local_drink, 'x': 240.0},
    {'type': 'organic', 'color': Colors.brown, 'icon': Icons.eco, 'x': 320.0},
  ];

  // Waste types and their correct bins
  final Map<String, String> wasteToBin = {
    'bottle': 'plastic',
    'container': 'plastic',
    'bag': 'plastic',
    'newspaper': 'paper',
    'cardboard': 'paper',
    'book': 'paper',
    'jar': 'glass',
    'bottle_glass': 'glass',
    'window': 'glass',
    'apple': 'organic',
    'banana': 'organic',
    'leaf': 'organic',
  };

  @override
  void initState() {
    super.initState();
    startGame();
  }

  void startGame() {
    // Stop any existing timer
    _gameTimer?.cancel();

    // Set proper initial time
    _timeRemaining = 60;

    setState(() {
      score = 0;
      lives = 3;
      isGameOver = false;
      isPaused = false;
      streak = 0;
      fallingItems.clear();
      _draggedItem = null;
      _dragPosition = null;
    });

    // Start the game timer (1 second intervals)
    _gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!isPaused && !isGameOver) {
        setState(() {
          _timeRemaining--;

          if (_timeRemaining <= 0) {
            endGame();
            timer.cancel();
          }
        });
      }
    });

    // Start the game loop for animations
    _startGameLoop();
  }

  void _startGameLoop() {
    if (!isPaused && !isGameOver) {
      Future.delayed(const Duration(milliseconds: 100), () {
        if (mounted) {
          setState(() {
            updateFallingItems();
            spawnItems();
            checkMissedItems();
          });
          _startGameLoop();
        }
      });
    }
  }

  // ---------------------------------------------
  // FALLING ITEMS MOVEMENT
  // ---------------------------------------------
  void updateFallingItems() {
    // Only update items that aren't being dragged
    for (var item in fallingItems) {
      if (item != _draggedItem) {
        double currentY = item['y'] as double;
        item['y'] = currentY + 3.0;
        item['rotation'] = (item['rotation'] as double) + (item['rotationSpeed'] as double);
      }
    }
  }

  // ---------------------------------------------
  // SPAWN ITEMS
  // ---------------------------------------------
  void spawnItems() {
    if (_random.nextDouble() < 0.3) {
      List<String> wasteTypes = wasteToBin.keys.toList();
      String wasteType = wasteTypes[_random.nextInt(wasteTypes.length)];

      fallingItems.add({
        'id': DateTime.now().millisecondsSinceEpoch + _random.nextInt(1000),
        'x': _random.nextDouble() * 280 + 40,
        'y': -50.0,
        'type': wasteType,
        'correctBin': wasteToBin[wasteType],
        'rotation': 0.0,
        'rotationSpeed': (_random.nextDouble() - 0.5) * 0.02,
      });
    }
  }

  // ---------------------------------------------
  // CHECK MISSED ITEMS
  // ---------------------------------------------
  void checkMissedItems() {
    for (var item in List.from(fallingItems)) {
      if (item != _draggedItem && (item['y'] as double) > 500) {
        fallingItems.remove(item);
        lives--;
        streak = 0;
        if (lives <= 0) {
          endGame();
        }
      }
    }
  }

  // ---------------------------------------------
  // DRAG HANDLERS - FIXED VERSION
  // ---------------------------------------------
  void _onDragStart(Map<String, dynamic> item, Offset localPosition) {
    setState(() {
      _draggedItem = item;
      // Store the initial position where the drag started
      _dragPosition = Offset(
        localPosition.dx - 25, // Subtract half of item width (50/2)
        localPosition.dy - 25, // Subtract half of item height (50/2)
      );
    });
  }

  void _onDragUpdate(Offset localPosition) {
    if (_draggedItem != null) {
      setState(() {
        // Update position to follow finger, centered on touch point
        _dragPosition = Offset(
          localPosition.dx - 25, // Center the item on finger
          localPosition.dy - 25,
        );
      });
    }
  }

  void _onDragEnd() {
    if (_draggedItem != null && _dragPosition != null) {
      // Calculate the center position of the item for bin detection
      double itemCenterX = _dragPosition!.dx + 25;
      double itemCenterY = _dragPosition!.dy + 25;

      // Check which bin the item was dropped on
      String? targetBin;
      for (var bin in bins) {
        double binCenterX = bin['x'] as double;
        // Check if item center is near bin center (within bin width)
        if ((itemCenterX - binCenterX).abs() < 30) { // Reduced tolerance for better accuracy
          targetBin = bin['type'] as String;
          break;
        }
      }

      // Handle the drop result
      if (targetBin != null) {
        String correctBin = _draggedItem!['correctBin'] as String;
        if (targetBin == correctBin) {
          score += 10;
          streak++;
          if (streak >= 5) {
            score += 20;
          } else if (streak >= 3) {
            score += 10;
          }
        } else {
          lives--;
          streak = 0;
        }
      } else {
        // Item dropped outside bins - count as miss
        lives--;
        streak = 0;
      }

      // Remove the item from the game
      fallingItems.remove(_draggedItem);

      // Check for game over
      if (lives <= 0) {
        endGame();
      }
    }

    setState(() {
      _draggedItem = null;
      _dragPosition = null;
    });
  }

  void togglePause() {
    setState(() {
      isPaused = !isPaused;
      if (!isPaused) {
        _startGameLoop();
      }
    });
  }

  // ---------------------------------------------
  // END GAME
  // ---------------------------------------------
  void endGame() {
    if (isGameOver) return;

    isGameOver = true;
    _gameTimer?.cancel();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            backgroundColor: Colors.white.withOpacity(0.95),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Text(
              lives <= 0 ? "انتهت اللعبة! ❌" : "انتهى الوقت! ⏰",
              style: TextStyle(
                fontSize: 24,
                color: lives <= 0 ? Colors.red : Colors.green,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("النتيجة النهائية: $score",
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text("أعلى تسلسل: $streak",
                    style: const TextStyle(fontSize: 16)),
                const SizedBox(height: 12),
                Text(
                  lives <= 0 ?
                  "حاول مرة أخرى وساعد في إعادة التدوير! ♻️" :
                  "أحسنت! ساعدت في فرز النفايات! 🌱",
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
            actions: [
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("القائمة الرئيسية"),
                    ),
                  ),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _restartGame,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                      ),
                      child: const Text("العب مرة أخرى", style: TextStyle(color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    });
  }

  void _restartGame() {
    Navigator.pop(context);
    startGame();
  }

  @override
  void dispose() {
    _gameTimer?.cancel();
    super.dispose();
  }

  // ---------------------------------------------
  // UI + GRAPHICS
  // ---------------------------------------------
  Widget getWasteIcon(String wasteType) {
    Map<String, Map<String, dynamic>> icons = {
      'bottle': {'icon': Icons.local_drink, 'color': Colors.blue},
      'container': {'icon': Icons.fastfood, 'color': Colors.blue},
      'bag': {'icon': Icons.shopping_bag, 'color': Colors.blue},
      'newspaper': {'icon': Icons.article, 'color': Colors.green},
      'cardboard': {'icon': Icons.inventory_2, 'color': Colors.green},
      'book': {'icon': Icons.menu_book, 'color': Colors.green},
      'jar': {'icon': Icons.kitchen, 'color': Colors.amber},
      'bottle_glass': {'icon': Icons.wine_bar, 'color': Colors.amber},
      'window': {'icon': Icons.window, 'color': Colors.amber},
      'apple': {'icon': Icons.apple, 'color': Colors.brown},
      'banana': {'icon': Icons.food_bank, 'color': Colors.brown},
      'leaf': {'icon': Icons.grass, 'color': Colors.brown},
    };

    var iconData = icons[wasteType] ?? {'icon': Icons.help, 'color': Colors.grey};

    return Icon(
      iconData['icon'] as IconData,
      size: 30,
      color: iconData['color'],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.lightBlue[50],
        appBar: AppBar(
          title: const Text("♻️ فرز النفايات"),
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              icon: Icon(isPaused ? Icons.play_arrow : Icons.pause),
              onPressed: togglePause,
            ),
          ],
        ),
        body: Stack(
          children: [
            // Background
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF87CEEB),
                    Color(0xFF98FB98),
                  ],
                ),
              ),
            ),

            // Recycling bins at bottom
            ...bins.map((bin) {
              return Positioned(
                bottom: 20.0,
                left: (bin['x'] as double) - 30,
                child: Column(
                  children: [
                    Container(
                      width: 60,
                      height: 80,
                      decoration: BoxDecoration(
                        color: bin['color'] as Color,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(10),
                          topRight: Radius.circular(10),
                        ),
                        border: Border.all(color: Colors.black, width: 2),
                      ),
                      child: Icon(
                        bin['icon'] as IconData,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _getBinName(bin['type'] as String),
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              );
            }),

            // Falling waste items (non-dragged)
            ...fallingItems.where((item) => item != _draggedItem).map((item) {
              return Positioned(
                left: item['x'] as double,
                top: item['y'] as double,
                child: GestureDetector(
                  onPanStart: (details) {
                    _onDragStart(item, details.localPosition);
                  },
                  onPanUpdate: (details) {
                    _onDragUpdate(details.localPosition);
                  },
                  onPanEnd: (details) {
                    _onDragEnd();
                  },
                  child: Transform.rotate(
                    angle: item['rotation'] as double,
                    child: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: _getBinColor(item['correctBin'] as String), width: 3),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 5,
                            offset: const Offset(2, 2),
                          ),
                        ],
                      ),
                      child: getWasteIcon(item['type'] as String),
                    ),
                  ),
                ),
              );
            }),

            // Dragged item (on top)
            if (_draggedItem != null && _dragPosition != null)
              Positioned(
                left: _dragPosition!.dx,
                top: _dragPosition!.dy,
                child: GestureDetector(
                  onPanUpdate: (details) {
                    _onDragUpdate(details.localPosition);
                  },
                  onPanEnd: (details) {
                    _onDragEnd();
                  },
                  child: Transform.rotate(
                    angle: _draggedItem!['rotation'] as double,
                    child: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: _getBinColor(_draggedItem!['correctBin'] as String), width: 3),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.5),
                            blurRadius: 8,
                            offset: const Offset(4, 4),
                          ),
                        ],
                      ),
                      child: getWasteIcon(_draggedItem!['type'] as String),
                    ),
                  ),
                ),
              ),

            // HUD
            _buildGameUI(),

            // Pause overlay
            if (isPaused) _buildPauseOverlay(),
          ],
        ),
      ),
    );
  }

  String _getBinName(String binType) {
    switch (binType) {
      case 'plastic': return 'بلاستيك';
      case 'paper': return 'ورق';
      case 'glass': return 'زجاج';
      case 'organic': return 'عضوي';
      default: return binType;
    }
  }

  Color _getBinColor(String binType) {
    switch (binType) {
      case 'plastic': return Colors.blue;
      case 'paper': return Colors.green;
      case 'glass': return Colors.amber;
      case 'organic': return Colors.brown;
      default: return Colors.grey;
    }
  }

  Widget _buildGameUI() {
    return Column(
      children: [
        // Stats header
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.green.withOpacity(0.3), Colors.transparent],
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem("النقاط", "$score", Icons.emoji_events, Colors.amber),
              _buildStatItem("الوقت", "${_timeRemaining}s", Icons.timer, Colors.blue),
              _buildStatItem("الحياة", "❤️" * lives, Icons.favorite, Colors.red),
              _buildStatItem("التسلسل", "$streak", Icons.star, Colors.orange),
            ],
          ),
        ),

        // Instructions
        Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.8),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Column(
            children: [
              Row(
                children: [
                  Icon(Icons.touch_app, color: Colors.green),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "اسحب النفايات إلى سلة إعادة التدوير الصحيحة",
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8),
              Text(
                "بلاستيك أزرق | ورق أخضر | زجاج ذهبي | عضوي بني",
                style: TextStyle(fontSize: 12, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
      ],
    );
  }

  Widget _buildPauseOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.7),
      child: Center(
        child: Card(
          elevation: 8,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.pause_circle_filled, size: 64, color: Colors.green),
                const SizedBox(height: 16),
                const Text(
                  'اللعبة متوقفة',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green),
                ),
                const SizedBox(height: 8),
                const Text('استعد للمواصلة! 🌿', style: TextStyle(fontSize: 16, color: Colors.grey)),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: togglePause,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('استئناف اللعب'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}