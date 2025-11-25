import 'package:flutter/material.dart';
import '../models/plant_tree_game.dart';

// Tree class defined outside the widget class
class Tree {
  final String type;
  final String emoji;
  final Color color;
  final int co2Reduction;
  int growthStage;
  int waterLevel;
  int sunlightLevel;
  bool isFullyGrown;
  final int waterNeeded;
  final int sunlightNeeded;
  final List<String> growthStages;

  Tree({
    required this.type,
    required this.emoji,
    required this.color,
    required this.co2Reduction,
    required this.waterNeeded,
    required this.sunlightNeeded,
    required this.growthStages,
  })  : growthStage = 0,
        waterLevel = 0,
        sunlightLevel = 0,
        isFullyGrown = false;
}

class PlantTreeGameWidget extends StatefulWidget {
  final PlantTreeGame game;

  const PlantTreeGameWidget({super.key, required this.game});

  @override
  State<PlantTreeGameWidget> createState() => _PlantTreeGameWidgetState();
}

class _PlantTreeGameWidgetState extends State<PlantTreeGameWidget> {
  int _planted = 0;
  int _co2Reduced = 0;
  int _score = 0;
  List<Tree> _trees = [];

  // Tree care resources
  int _water = 5;
  int _sunlight = 5;
  int _fertilizer = 3;

  // Available tree types
  final List<Map<String, dynamic>> _treeTypes = [
    {
      'name': 'شجرة بلوط',
      'emoji': '🌳',
      'color': Colors.green,
      'co2Reduction': 22,
      'waterNeeded': 2,
      'sunlightNeeded': 2,
      'growthStages': ['🌱', '🪴', '🌿', '🌳']
    },
    {
      'name': 'شجرة زيتون',
      'emoji': '🫒',
      'color': Colors.lightGreen,
      'co2Reduction': 18,
      'waterNeeded': 1,
      'sunlightNeeded': 3,
      'growthStages': ['🌱', '🪴', '🌿', '🫒']
    },
    {
      'name': 'شجرة نخيل',
      'emoji': '🌴',
      'color': Colors.greenAccent,
      'co2Reduction': 25,
      'waterNeeded': 3,
      'sunlightNeeded': 3,
      'growthStages': ['🌱', '🪴', '🌿', '🌴']
    },
    {
      'name': 'شجرة برتقال',
      'emoji': '🍊',
      'color': Colors.orange,
      'co2Reduction': 20,
      'waterNeeded': 2,
      'sunlightNeeded': 2,
      'growthStages': ['🌱', '🪴', '🌿', '🍊']
    },
  ];

  String _selectedTreeType = 'شجرة بلوط';

  void _plantTree() {
    if (_planted < widget.game.treesToPlant) {
      setState(() {
        var treeType = _treeTypes.firstWhere((tree) => tree['name'] == _selectedTreeType);

        _trees.add(Tree(
          type: treeType['name'] as String,
          emoji: treeType['emoji'] as String,
          color: treeType['color'] as Color,
          co2Reduction: treeType['co2Reduction'] as int,
          waterNeeded: treeType['waterNeeded'] as int,
          sunlightNeeded: treeType['sunlightNeeded'] as int,
          growthStages: treeType['growthStages'] as List<String>,
        ));

        _planted++;
        _score += 10; // Points for planting
      });
    }
  }

  void _careForTree(int treeIndex, String careType) {
    if (treeIndex < _trees.length) {
      final tree = _trees[treeIndex];
      if (tree.isFullyGrown) return; // Don't care for fully grown trees

      setState(() {
        if (careType == 'water' && _water > 0) {
          tree.waterLevel++;
          _water--;
          _score += 5;
        } else if (careType == 'sunlight' && _sunlight > 0) {
          tree.sunlightLevel++;
          _sunlight--;
          _score += 5;
        } else if (careType == 'fertilizer' && _fertilizer > 0) {
          // Fertilizer boosts both water and sunlight
          tree.waterLevel++;
          tree.sunlightLevel++;
          _fertilizer--;
          _score += 10;
        }

        // Check if tree can grow
        if (tree.waterLevel >= tree.waterNeeded && tree.sunlightLevel >= tree.sunlightNeeded) {
          if (tree.growthStage < tree.growthStages.length - 1) {
            tree.growthStage++;
            tree.waterLevel = 0;
            tree.sunlightLevel = 0;
            _score += 20;

            // If tree reached final stage, add CO2 reduction
            if (tree.growthStage == tree.growthStages.length - 1) {
              tree.isFullyGrown = true;
              _co2Reduced += tree.co2Reduction;
              _score += 50;
            }
          }
        }
      });
    }
  }

  void _selectTreeType(String treeName) {
    setState(() {
      _selectedTreeType = treeName;
    });
  }

  void _addResources() {
    setState(() {
      _water += 2;
      _sunlight += 2;
      _fertilizer += 1;
      _score += 5; // Small cost for getting resources
    });
  }

  bool get _isCompleted {
    final fullyGrownTrees = _trees.where((tree) => tree.isFullyGrown).length;
    return fullyGrownTrees >= widget.game.treesToPlant;
  }

  @override
  Widget build(BuildContext context) {
    final fullyGrownTrees = _trees.where((tree) => tree.isFullyGrown).length;
    final progressValue = widget.game.treesToPlant > 0
        ? fullyGrownTrees / widget.game.treesToPlant
        : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text("🌳 حملة زراعة الأشجار"),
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
        child: Column(
          children: [
            // Header with stats
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: Colors.green.withOpacity(0.1),
              child: Column(
                children: [
                  Text(
                    widget.game.instruction,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatItem("الأشجار", "$fullyGrownTrees/${widget.game.treesToPlant}", Icons.park),
                      _buildStatItem("CO₂ المختزل", "$_co2Reduced كجم", Icons.eco),
                      _buildStatItem("النقاط", "$_score", Icons.emoji_events),
                    ],
                  ),
                ],
              ),
            ),

            // Resources Bar
            Card(
              margin: const EdgeInsets.all(12),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildResourceItem("💧 ماء", "$_water", Colors.blue),
                    _buildResourceItem("☀️ ضوء", "$_sunlight", Colors.orange),
                    _buildResourceItem("🌱 سماد", "$_fertilizer", Colors.brown),
                    IconButton(
                      onPressed: _addResources,
                      icon: const Icon(Icons.add_circle, color: Colors.green),
                      tooltip: 'إضافة موارد',
                    ),
                  ],
                ),
              ),
            ),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    // Tree Selection
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'اختر نوع الشجرة:',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: _treeTypes.map((tree) {
                                  bool isSelected = _selectedTreeType == tree['name'];
                                  return Container(
                                    margin: const EdgeInsets.only(right: 8),
                                    child: ChoiceChip(
                                      label: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(tree['emoji'] as String),
                                          const SizedBox(width: 4),
                                          Text(
                                            tree['name'] as String,
                                            style: const TextStyle(fontSize: 12),
                                          ),
                                        ],
                                      ),
                                      selected: isSelected,
                                      onSelected: (selected) => _selectTreeType(tree['name'] as String),
                                      backgroundColor: Colors.grey[200],
                                      selectedColor: tree['color'] as Color,
                                      labelStyle: TextStyle(
                                        color: isSelected ? Colors.white : Colors.black,
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: _plantTree,
                                icon: const Icon(Icons.eco),
                                label: Text('ازرع $_selectedTreeType'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Progress
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          children: [
                            LinearProgressIndicator(
                              value: progressValue,
                              backgroundColor: Colors.grey[200],
                              color: Colors.green,
                              minHeight: 12,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${((progressValue) * 100).toInt()}% مكتمل - $fullyGrownTrees من ${widget.game.treesToPlant} شجرة ناضجة',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Trees Garden - One tree per row
                    Expanded(
                      child: _trees.isEmpty
                          ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.park, size: 64, color: Colors.grey),
                            SizedBox(height: 8),
                            Text(
                              'ازرع أول شجرة لتبدأ!',
                              style: TextStyle(fontSize: 16, color: Colors.grey),
                            ),
                          ],
                        ),
                      )
                          : ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        itemCount: _trees.length,
                        itemBuilder: (context, index) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: _buildTreeCard(_trees[index], index),
                          );
                        },
                      ),
                    ),

                    // Completion Message
                    if (_isCompleted)
                      Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.green),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.celebration, color: Colors.green[700]),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                "🎉 أحسنت! لقد نمت جميع الأشجار ووفرت $_co2Reduced كجم من ثاني أكسيد الكربون",
                                style: TextStyle(
                                  color: Colors.green[800],
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTreeCard(Tree tree, int index) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: const EdgeInsets.all(12),
        height: 120, // Fixed height for consistent layout
        child: Row(
          children: [
            // Tree emoji and growth stage
            Container(
              width: 80,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    tree.growthStages[tree.growthStage],
                    style: const TextStyle(fontSize: 40),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tree.type,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: tree.color,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            // Vertical divider
            Container(
              width: 1,
              height: 80,
              color: Colors.grey[300],
              margin: const EdgeInsets.symmetric(horizontal: 12),
            ),

            // Tree info and care buttons
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Growth progress
                  Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'مرحلة النمو',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[700],
                            ),
                          ),
                          Text(
                            '${tree.growthStage + 1}/${tree.growthStages.length}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      LinearProgressIndicator(
                        value: tree.growthStage / (tree.growthStages.length - 1),
                        backgroundColor: Colors.grey[200],
                        color: tree.color,
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ],
                  ),

                  // Resource requirements
                  if (!tree.isFullyGrown)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildResourceIndicator('💧', tree.waterLevel, tree.waterNeeded, Colors.blue),
                        _buildResourceIndicator('☀️', tree.sunlightLevel, tree.sunlightNeeded, Colors.orange),
                      ],
                    ),

                  // Care buttons or completion status
                  if (!tree.isFullyGrown)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildCareButton('💧 سقي', () => _careForTree(index, 'water'), _water > 0),
                        _buildCareButton('☀️ ضوء', () => _careForTree(index, 'sunlight'), _sunlight > 0),
                        _buildCareButton('🌱 تسميد', () => _careForTree(index, 'fertilizer'), _fertilizer > 0),
                      ],
                    )
                  else
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.green),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check_circle, color: Colors.green, size: 16),
                          const SizedBox(width: 4),
                          Text(
                            'شجرة ناضجة - وفرت ${tree.co2Reduction} كجم CO₂',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.green[800],
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResourceIndicator(String emoji, int current, int needed, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(emoji, style: const TextStyle(fontSize: 14)),
        const SizedBox(width: 4),
        Text(
          '$current/$needed',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: current >= needed ? Colors.green : color,
          ),
        ),
      ],
    );
  }

  Widget _buildCareButton(String label, VoidCallback onPressed, bool isEnabled) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        child: ElevatedButton(
          onPressed: isEnabled ? onPressed : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: isEnabled ? Colors.green : Colors.grey,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
            textStyle: const TextStyle(fontSize: 10),
            minimumSize: const Size(0, 30),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.green[700], size: 20),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
      ],
    );
  }

  Widget _buildResourceItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(label, style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.bold)),
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
      ],
    );
  }
}