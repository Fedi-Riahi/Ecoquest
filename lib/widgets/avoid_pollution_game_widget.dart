import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../models/avoid_pollution_game.dart';

class AvoidPollutionGameWidget extends StatefulWidget {
  final AvoidPollutionGame game;

  const AvoidPollutionGameWidget({super.key, required this.game});

  @override
  State<AvoidPollutionGameWidget> createState() =>
      _AvoidPollutionGameWidgetState();
}

class _AvoidPollutionGameWidgetState extends State<AvoidPollutionGameWidget>
    with TickerProviderStateMixin {
  double playerX = 0.0;
  int score = 0;
  int lives = 3;
  late Timer timer;
  double timeElapsed = 0.0;
  final List<_FallingItem> fallingItems = [];
  final Random random = Random();
  final double screenWidth = 360.0;
  final double screenHeight = 700.0;

  // Animation controllers
  late AnimationController _playerController;
  late Animation<double> _playerAnimation;
  late AnimationController _shakeController;

  // Game states
  bool _isGameOver = false;
  bool _isPaused = false;

  // Particle effects
  final List<_Particle> _particles = [];

  @override
  void initState() {
    super.initState();

    // Initialize player position to center
    playerX = screenWidth / 2 - 25;

    // Player breathing animation
    _playerController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..repeat(reverse: true);

    _playerAnimation = Tween<double>(begin: 45, end: 50).animate(
      CurvedAnimation(parent: _playerController, curve: Curves.easeInOut),
    );

    // Screen shake animation for hits
    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    // Start game loop
    _startGame();
  }

  void _startGame() {
    timer = Timer.periodic(const Duration(milliseconds: 16), (_) {
      if (!_isPaused && !_isGameOver) {
        setState(() {
          timeElapsed += 0.016;
          if (timeElapsed >= widget.game.maxDuration) {
            _gameOver(won: true);
          }

          // Spawn new items with increasing difficulty
          double spawnChance = 0.03 + (timeElapsed / widget.game.maxDuration) * 0.05;
          if (random.nextDouble() < spawnChance) {
            _spawnFallingItem();
          }

          // Update falling items
          _updateFallingItems();

          // Update particles
          _updateParticles();
        });
      }
    });
  }

  void _spawnFallingItem() {
    bool isGood = random.nextDouble() > 0.4; // 60% good items
    IconData icon;
    Color color;
    double speed = 1.0 + random.nextDouble() * 2.0;

    if (isGood) {
      var collectible = widget.game.collectibles[random.nextInt(widget.game.collectibles.length)];
      icon = collectible.icon;
      color = Colors.green;
    } else {
      var pollution = widget.game.pollutionItems[random.nextInt(widget.game.pollutionItems.length)];
      icon = pollution.icon;
      color = Colors.red;
      speed *= 1.1;
    }

    fallingItems.add(_FallingItem(
      x: random.nextDouble() * (screenWidth - 50),
      y: -30,
      icon: icon,
      isGood: isGood,
      color: color,
      speed: speed,
      rotation: random.nextDouble() * pi * 2,
      rotationSpeed: (random.nextDouble() - 0.5) * 0.05,
    ));
  }

  void _updateFallingItems() {
    for (var item in fallingItems) {
      item.y += item.speed;
      item.rotation += item.rotationSpeed;
    }

    fallingItems.removeWhere((item) {
      if (item.y >= screenHeight) {
        // No penalty feedback for missed items
        return true;
      }

      bool isColliding = _checkCollision(item);
      if (isColliding) {
        _handleCollision(item);
        return true;
      }

      return false;
    });
  }

  bool _checkCollision(_FallingItem item) {
    double playerCenterX = playerX + 25;
    double playerCenterY = screenHeight - 75;
    double playerRadius = 20;

    double itemCenterX = item.x + 15;
    double itemCenterY = item.y + 15;
    double itemRadius = 12;

    double distance = sqrt(
        pow(playerCenterX - itemCenterX, 2) +
            pow(playerCenterY - itemCenterY, 2)
    );

    return distance < (playerRadius + itemRadius);
  }

  void _handleCollision(_FallingItem item) {
    if (item.isGood) {
      score += 15;
      _createParticles(item.x + 15, item.y + 15, Colors.green, 8);
    } else {
      score = (score - 10).clamp(0, 9999);
      lives--;
      _createParticles(item.x + 15, item.y + 15, Colors.red, 12);
      _shakeScreen();

      if (lives <= 0) {
        _gameOver(won: false);
      }
    }
  }

  void _createParticles(double x, double y, Color color, int count) {
    for (int i = 0; i < count; i++) {
      _particles.add(_Particle(
        x: x,
        y: y,
        vx: (random.nextDouble() - 0.5) * 6,
        vy: (random.nextDouble() - 0.5) * 6,
        color: color,
        size: random.nextDouble() * 3 + 2,
        life: 1.0,
      ));
    }
  }

  void _updateParticles() {
    _particles.removeWhere((particle) {
      particle.x += particle.vx;
      particle.y += particle.vy;
      particle.vy += 0.05;
      particle.life -= 0.015;
      return particle.life <= 0;
    });
  }

  void _shakeScreen() {
    _shakeController.forward(from: 0.0);
  }

  void _gameOver({required bool won}) {
    _isGameOver = true;
    timer.cancel();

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
              won ? "انتهى الوقت! ⏰" : "انتهت اللعبة ❌",
              style: TextStyle(
                fontSize: 24,
                color: won ? Colors.green : Colors.red,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "النتيجة النهائية: $score",
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Text(
                  won ? "أحسنت! حافظت على البيئة نظيفة 🌱" : "التلوث كان أقوى... حاول مرة أخرى! 💪",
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
    setState(() {
      score = 0;
      lives = 3;
      timeElapsed = 0.0;
      fallingItems.clear();
      _particles.clear();
      _isGameOver = false;
      _isPaused = false;
      playerX = screenWidth / 2 - 25;
    });
    _playerController.repeat(reverse: true);
    _startGame();
  }

  void _togglePause() {
    setState(() {
      _isPaused = !_isPaused;
      if (_isPaused) {
        _playerController.stop();
      } else {
        _playerController.repeat(reverse: true);
      }
    });
  }

  void movePlayer(double delta) {
    if (!_isPaused && !_isGameOver) {
      setState(() {
        playerX += delta * 1.5;
        playerX = playerX.clamp(0.0, screenWidth - 50);
      });
    }
  }

  @override
  void dispose() {
    timer.cancel();
    _playerController.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("🎯 تجنب التلوث"),
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
        ),
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFE8F5E8), Color(0xFFA5D6A7)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Stack(
            children: [
              // Game area with GestureDetector covering the entire screen
              Positioned.fill(
                child: GestureDetector(
                  onPanUpdate: (details) => movePlayer(details.delta.dx),
                  behavior: HitTestBehavior.opaque,
                  child: AnimatedBuilder(
                    animation: _shakeController,
                    builder: (context, child) {
                      double shakeOffset = _shakeController.value * 8 * sin(_shakeController.value * 15);
                      return Transform.translate(
                        offset: Offset(shakeOffset, 0),
                        child: child,
                      );
                    },
                    child: Stack(
                      children: [
                        // Background
                        Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Color(0xFFE8F5E8), Color(0xFFA5D6A7)],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                        ),

                        // Falling items
                        ...fallingItems.map((item) => _buildFallingItem(item)),

                        // Particles
                        ..._particles.map((particle) => _buildParticle(particle)),

                        // Player with animation
                        Positioned(
                          left: playerX,
                          bottom: 50,
                          child: AnimatedBuilder(
                            animation: _playerAnimation,
                            builder: (context, child) {
                              return Container(
                                width: _playerAnimation.value,
                                height: _playerAnimation.value,
                                decoration: BoxDecoration(
                                  color: Colors.blue[400],
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.blue.withOpacity(0.5),
                                      blurRadius: 10,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                  border: Border.all(color: Colors.blue[700]!, width: 2),
                                ),
                                child: const Icon(Icons.eco, color: Colors.white, size: 30),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // UI Elements on top (non-interactive for dragging)
              // Positioned at the top with limited height to not interfere with falling items
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: _buildGameUI(),
              ),

              // Pause overlay
              if (_isPaused) _buildPauseOverlay(),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: _togglePause,
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
          child: Icon(_isPaused ? Icons.play_arrow : Icons.pause),
        ),
      ),
    );
  }

  Widget _buildFallingItem(_FallingItem item) {
    return Positioned(
      left: item.x,
      top: item.y,
      child: Transform.rotate(
        angle: item.rotation,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.95),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: item.color.withOpacity(0.3),
                blurRadius: 8,
                spreadRadius: 2,
              ),
            ],
            border: Border.all(color: item.color, width: 3),
          ),
          child: Stack(
            children: [
              Center(
                child: Icon(item.icon, size: 22, color: item.color),
              ),
              // Good/Bad indicator
              if (item.isGood)
                Positioned(
                  right: 2,
                  top: 2,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.check, size: 8, color: Colors.white),
                  ),
                )
              else
                Positioned(
                  right: 2,
                  top: 2,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close, size: 8, color: Colors.white),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildParticle(_Particle particle) {
    return Positioned(
      left: particle.x,
      top: particle.y,
      child: Opacity(
        opacity: particle.life,
        child: Container(
          width: particle.size,
          height: particle.size,
          decoration: BoxDecoration(
            color: particle.color,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }

  Widget _buildGameUI() {
    return IgnorePointer(
      child: Container(
        color: Colors.transparent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header with stats - OPAQUE background
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green[50], // Opaque light green background
                border: Border(
                  bottom: BorderSide(color: Colors.green[300]!, width: 1),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.game.instruction,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.green[900],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatItem("النقاط", "$score", Icons.emoji_events, Colors.amber),
                      _buildStatItem("الوقت", "${(widget.game.maxDuration - timeElapsed).ceil()}s", Icons.timer, Colors.blue),
                      _buildStatItem("الحياة", "❤️" * lives, Icons.favorite, Colors.red),
                    ],
                  ),
                ],
              ),
            ),

            // Progress bar - compact design
            Container(
              color: Colors.white.withOpacity(0.8),
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      LinearProgressIndicator(
                        value: timeElapsed / widget.game.maxDuration,
                        backgroundColor: Colors.grey[200],
                        color: Colors.green,
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${((timeElapsed / widget.game.maxDuration) * 100).toInt()}% - ${(widget.game.maxDuration - timeElapsed).ceil()}s',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 10),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Game objective indicators - compact and non-interfering
            Container(
              color: Colors.white.withOpacity(0.8),
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildObjectiveIndicator("✓ اجمع", Colors.green, Icons.check_circle),
                      _buildObjectiveIndicator("✗ تجنب", Colors.red, Icons.cancel),
                      _buildObjectiveIndicator("🎯 الهدف", Colors.blue, Icons.flag),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
        Text(label, style: const TextStyle(fontSize: 8, color: Colors.grey)),
      ],
    );
  }

  Widget _buildObjectiveIndicator(String text, Color color, IconData icon) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(height: 2),
        Text(
          text,
          style: TextStyle(
            fontSize: 10,
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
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
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'خذ نفساً واستعد للمواصلة 🌿',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: _togglePause,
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

class _FallingItem {
  double x;
  double y;
  final IconData icon;
  final bool isGood;
  final Color color;
  final double speed;
  double rotation;
  final double rotationSpeed;

  _FallingItem({
    required this.x,
    required this.y,
    required this.icon,
    required this.isGood,
    required this.color,
    required this.speed,
    required this.rotation,
    required this.rotationSpeed,
  });
}

class _Particle {
  double x;
  double y;
  double vx;
  double vy;
  Color color;
  double size;
  double life;

  _Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.color,
    required this.size,
    required this.life,
  });
}