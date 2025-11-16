import 'package:flutter/material.dart';
import 'game_screen.dart';
import '../models/biome_model.dart'; // Import the model

class LevelScreen extends StatelessWidget {
  final Biome biome; // Change from String to Biome object
  final List<Level> levels; // Change from List<Map> to List<Level>

  const LevelScreen({
    super.key,
    required this.biome,
    required this.levels,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${biome.emoji} ${biome.title} Levels'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE8F5E8), Color(0xFFC8E6C9)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: ListView.builder(
          itemCount: levels.length,
          itemBuilder: (context, index) {
            final level = levels[index];
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              elevation: 4,
              color: level.unlocked ? Colors.white : Colors.grey.shade300,
              child: ListTile(
                leading: Icon(
                  level.unlocked ? Icons.play_circle_filled : Icons.lock,
                  color: level.unlocked ? Colors.green : Colors.grey,
                  size: 32,
                ),
                title: Text(
                  level.title,
                  style: TextStyle(
                    color: level.unlocked ? Colors.black : Colors.grey.shade600,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                subtitle: level.unlocked
                    ? Text('Target Score: ${level.targetScore}', style: const TextStyle(color: Colors.green))
                    : const Text('Complete previous level to unlock'),
                trailing: Icon(
                  level.unlocked ? Icons.arrow_forward_ios : Icons.lock,
                  color: level.unlocked ? Colors.green : Colors.grey,
                ),
                onTap: level.unlocked
                    ? () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => GameScreen(
                        biome: biome, // Pass the biome object
                        level: level, // Pass the level object
                      ),
                    ),
                  );
                }
                    : null,
              ),
            );
          },
        ),
      ),
    );
  }
}