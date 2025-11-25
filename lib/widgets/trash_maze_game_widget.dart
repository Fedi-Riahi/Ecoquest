import 'package:flutter/material.dart';
import '../models/trash_maze_game.dart';

class TrashMazeGameWidget extends StatefulWidget {
  final TrashMazeGame game;

  const TrashMazeGameWidget({super.key, required this.game});

  @override
  State<TrashMazeGameWidget> createState() => _TrashMazeGameWidgetState();
}

class _TrashMazeGameWidgetState extends State<TrashMazeGameWidget> {
  int playerRow = 0;
  int playerCol = 0;
  int _trashCollected = 0;
  int _score = 0;
  Set<String> _collectedTrash = {};
  bool _gameCompleted = false;

  Map<String, Map<String, dynamic>> _trashTypes = {
    'P': {'name': 'بلاستيك', 'icon': Icons.local_drink, 'color': Colors.blue, 'points': 10},
    'B': {'name': 'زجاجة', 'icon': Icons.water_drop, 'color': Colors.green, 'points': 15},
    'C': {'name': 'علبة', 'icon': Icons.lunch_dining, 'color': Colors.orange, 'points': 12},
    'F': {'name': 'شبكة صيد', 'icon': Icons.filter_alt, 'color': Colors.red, 'points': 20},
    'G': {'name': 'زجاج', 'icon': Icons.wine_bar, 'color': Colors.purple, 'points': 8},
  };

  @override
  void initState() {
    super.initState();
    _findStartPosition();
  }

  void _findStartPosition() {
    for (int r = 0; r < widget.game.mazeLayout.length; r++) {
      for (int c = 0; c < widget.game.mazeLayout[r].length; c++) {
        if (widget.game.mazeLayout[r][c] == 'S') {
          setState(() {
            playerRow = r;
            playerCol = c;
          });
          return;
        }
      }
    }
  }

  void movePlayer(int dRow, int dCol) {
    int newRow = playerRow + dRow;
    int newCol = playerCol + dCol;

    if (newRow >= 0 &&
        newRow < widget.game.mazeLayout.length &&
        newCol >= 0 &&
        newCol < widget.game.mazeLayout[0].length &&
        widget.game.mazeLayout[newRow][newCol] != 'X') {

      setState(() {
        playerRow = newRow;
        playerCol = newCol;
        _checkTrashCollection();
        _checkGameCompletion();
      });
    }
  }

  void _checkTrashCollection() {
    String currentCell = widget.game.mazeLayout[playerRow][playerCol];
    String trashKey = '$playerRow-$playerCol';

    if (_trashTypes.containsKey(currentCell) && !_collectedTrash.contains(trashKey)) {
      _collectedTrash.add(trashKey);
      _trashCollected++;
      _score += _trashTypes[currentCell]!['points'] as int;
    }
  }

  void _checkGameCompletion() {
    if (widget.game.mazeLayout[playerRow][playerCol] == 'E') {
      setState(() {
        _gameCompleted = true;
        _score += 100; // Bonus for reaching the end
      });
    }
  }

  void _resetGame() {
    setState(() {
      _findStartPosition();
      _trashCollected = 0;
      _score = 0;
      _collectedTrash.clear();
      _gameCompleted = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Get screen dimensions
    double screenHeight = MediaQuery.of(context).size.height;
    double screenWidth = MediaQuery.of(context).size.width;

    // Calculate maze size - use less space for maze to fit controls
    double maxMazeHeight = screenHeight * 0.4; // Reduced to 40% for more control space
    double cellSize = (screenWidth - 32) / widget.game.mazeLayout[0].length;
    double mazeHeight = cellSize * widget.game.mazeLayout.length;

    // If maze is too tall, reduce cell size
    if (mazeHeight > maxMazeHeight) {
      cellSize = maxMazeHeight / widget.game.mazeLayout.length;
      mazeHeight = maxMazeHeight;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("🧩 متاهة النفايات"),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        toolbarHeight: 48,
        actions: [
          IconButton(
            onPressed: _resetGame,
            icon: const Icon(Icons.refresh),
            tooltip: 'إعادة اللعبة',
          ),
        ],
      ),
      body: SafeArea(
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFE0F2F1), Color(0xFFB2DFDB)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Column(
            children: [
              // Ultra Compact Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(8),
                color: Colors.teal.withOpacity(0.1),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.game.instruction,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatItem("النقاط", "$_score", Icons.emoji_events),
                        _buildStatItem("النفايات", "$_trashCollected", Icons.delete),
                        _buildStatItem("الهدف", "النهاية", Icons.flag),
                      ],
                    ),
                  ],
                ),
              ),

              // Maze with strict height limit
              Container(
                height: mazeHeight,
                padding: const EdgeInsets.all(8),
                child: Card(
                  elevation: 2,
                  child: Stack(
                    children: [
                      // Grid background
                      for (int r = 0; r < widget.game.mazeLayout.length; r++)
                        for (int c = 0; c < widget.game.mazeLayout[r].length; c++)
                          Positioned(
                            left: c * cellSize,
                            top: r * cellSize,
                            child: Container(
                              width: cellSize,
                              height: cellSize,
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: Colors.grey[400]!,
                                  width: 0.5,
                                ),
                                color: _getCellColor(widget.game.mazeLayout[r][c]),
                              ),
                              child: _buildCellContent(widget.game.mazeLayout[r][c], r, c, cellSize),
                            ),
                          ),

                      // Player
                      Positioned(
                        left: playerCol * cellSize,
                        top: playerRow * cellSize,
                        child: Container(
                          width: cellSize,
                          height: cellSize,
                          child: Center(
                            child: Container(
                              width: cellSize * 0.6,
                              height: cellSize * 0.6,
                              decoration: BoxDecoration(
                                color: Colors.blue,
                                borderRadius: BorderRadius.circular(cellSize * 0.3),
                              ),
                              child: Icon(Icons.person, color: Colors.white, size: cellSize * 0.4),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Compact but bigger controls - positioned upward
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Direction Controls - Compact but touch-friendly
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Up Button
                        _buildControlButton(
                          Icons.arrow_upward,
                          'أعلى',
                              () => movePlayer(-1, 0),
                          Colors.teal,
                        ),
                        const SizedBox(height: 8),
                        // Left/Right Buttons
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildControlButton(
                              Icons.arrow_back,
                              'يسار',
                                  () => movePlayer(0, -1),
                              Colors.teal,
                            ),
                            const SizedBox(width: 60),
                            _buildControlButton(
                              Icons.arrow_forward,
                              'يمين',
                                  () => movePlayer(0, 1),
                              Colors.teal,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        // Down Button
                        _buildControlButton(
                          Icons.arrow_downward,
                          'أسفل',
                              () => movePlayer(1, 0),
                          Colors.teal,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Completion Message - Only appears when needed
              if (_gameCompleted)
                Container(
                  margin: const EdgeInsets.all(8),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.teal.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Colors.teal),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.celebration, color: Colors.teal[700], size: 14),
                      const SizedBox(width: 4),
                      Text(
                        "🎉 اكتملت! $_score نقطة",
                        style: TextStyle(
                          color: Colors.teal[800],
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),

              // Flexible space at the bottom to push everything upward
              const Expanded(
                child: SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.teal[700], size: 16),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
        Text(label, style: const TextStyle(fontSize: 9, color: Colors.grey)),
      ],
    );
  }

  Widget _buildControlButton(IconData icon, String label, VoidCallback onPressed, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Optimized button size - 60x60 for good touch targets
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.3),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: IconButton(
            onPressed: onPressed,
            icon: Icon(icon, color: Colors.white, size: 24),
            padding: EdgeInsets.zero,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 10,
          ),
        ),
      ],
    );
  }

  Color _getCellColor(String cell) {
    switch (cell) {
      case 'X':
        return Colors.grey[800]!;
      case 'S':
        return Colors.green[100]!;
      case 'E':
        return Colors.red[100]!;
      default:
        return Colors.white;
    }
  }

  Widget _buildCellContent(String cell, int row, int col, double cellSize) {
    String trashKey = '$row-$col';
    bool isCollected = _collectedTrash.contains(trashKey);

    if (_trashTypes.containsKey(cell)) {
      if (isCollected) {
        return Icon(Icons.check, color: Colors.green, size: cellSize * 0.5);
      } else {
        var trash = _trashTypes[cell]!;
        return Icon(trash['icon'], color: trash['color'], size: cellSize * 0.5);
      }
    }

    switch (cell) {
      case 'S':
        return Icon(Icons.play_arrow, color: Colors.green, size: cellSize * 0.5);
      case 'E':
        return Icon(Icons.flag, color: Colors.red, size: cellSize * 0.5);
      case 'X':
        return Icon(Icons.close, color: Colors.white, size: cellSize * 0.4);
      default:
        return const SizedBox();
    }
  }
}