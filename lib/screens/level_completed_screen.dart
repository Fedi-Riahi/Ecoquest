import 'package:flutter/material.dart';
import '../models/biome_model.dart';

class LevelCompletedScreen extends StatelessWidget {
  final int score;
  final Level level;
  final VoidCallback onNextLevel;

  const LevelCompletedScreen({
    super.key,
    required this.score,
    required this.level,
    required this.onNextLevel,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Level Completed")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.emoji_events, size: 100, color: Colors.amber),
            const SizedBox(height: 20),
            Text("Level Completed!", style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text("Score: $score", style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                onNextLevel();
                Navigator.popUntil(context, (route) => route.isFirst); // Go back to BiomeScreen
              },
              child: const Text("Next Level"),
            ),
          ],
        ),
      ),
    );
  }
}
