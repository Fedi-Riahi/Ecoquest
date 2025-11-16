import 'package:flutter/material.dart';
import '../models/biome_model.dart';

class LevelCard extends StatelessWidget {
  final String title;
  final bool unlocked;
  final GameType gameType;
  final VoidCallback onTap;

  const LevelCard({
    super.key,
    required this.title,
    required this.unlocked,
    required this.gameType,
    required this.onTap,
  });

  IconData _getGameIcon() {
    switch (gameType) {
      case GameType.quiz:
        return Icons.quiz;
      case GameType.dragDrop:
      case GameType.cleanUp:
        return Icons.drag_handle;
      case GameType.sorting:
        return Icons.sort;
      case GameType.recycling:
        return Icons.recycling;
      case GameType.puzzle:
        return Icons.extension;
      default:
        return Icons.play_arrow;
    }
  }

  String _getGameTypeText() {
    switch (gameType) {
      case GameType.quiz:
        return 'أسئلة تعليمية';
      case GameType.dragDrop:
      case GameType.cleanUp:
        return 'سحب وإفلات';
      case GameType.sorting:
        return 'فرز النفايات';
      case GameType.recycling:
        return 'إعادة تدوير';
      case GameType.puzzle:
        return 'لعبة تركيب';
      default:
        return 'لعبة تفاعلية';
    }
  }

  Color _getCardColor(bool unlocked) {
    if (!unlocked) return Colors.grey.shade300;

    switch (gameType) {
      case GameType.quiz:
        return Colors.blue.shade50;
      case GameType.dragDrop:
      case GameType.cleanUp:
        return Colors.green.shade50;
      case GameType.sorting:
        return Colors.orange.shade50;
      case GameType.recycling:
        return Colors.purple.shade50;
      case GameType.puzzle:
        return Colors.pink.shade50;
      default:
        return Colors.white;
    }
  }

  Color _getBorderColor(bool unlocked) {
    if (!unlocked) return Colors.grey;

    switch (gameType) {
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

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: unlocked ? onTap : null,
      child: Card(
        margin: EdgeInsets.zero,
        elevation: unlocked ? 4 : 1,
        color: _getCardColor(unlocked),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: _getBorderColor(unlocked),
            width: 2,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              // أيقونة اللعبة
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: unlocked ? _getBorderColor(unlocked).withOpacity(0.1) : Colors.grey,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: unlocked ? _getBorderColor(unlocked) : Colors.grey,
                    width: 2,
                  ),
                ),
                child: Icon(
                  _getGameIcon(),
                  color: unlocked ? _getBorderColor(unlocked) : Colors.grey,
                  size: 24,
                ),
              ),

              const SizedBox(width: 16),

              // معلومات المستوى
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: unlocked ? Colors.black : Colors.grey.shade600,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _getGameTypeText(),
                      style: TextStyle(
                        color: unlocked ? _getBorderColor(unlocked) : Colors.grey,
                        fontSize: 14,
                      ),
                    ),
                    if (!unlocked) ...[
                      const SizedBox(height: 4),
                      Text(
                        'أكمل المستويات السابقة لفتح هذا المستوى',
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 12,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // حالة المستوى
              Icon(
                unlocked ? Icons.lock_open : Icons.lock,
                color: unlocked ? Colors.green : Colors.grey,
                size: 24,
              ),

              const SizedBox(width: 8),

              // سهم التنقل
              Icon(
                Icons.arrow_forward_ios,
                color: unlocked ? _getBorderColor(unlocked) : Colors.grey,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}