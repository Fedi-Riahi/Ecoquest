import 'package:flutter/material.dart';
import '../widgets/biome_card.dart';
import '../data/biome_data.dart';
import 'biome_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    int totalScore = _calculateTotalScore();
    int completedLevels = _calculateCompletedLevels();
    int totalLevels = _calculateTotalLevels();

    return Scaffold(
      appBar: AppBar(
        title: const Text('مهمة البيئة'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          // إضافة زر إعادة تعيين للتجربة
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              _resetProgress(context);
            },
            tooltip: 'إعادة تعيين التقدم',
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE8F5E8), Color(0xFFC8E6C9)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            // رأس الصفحة
            _buildHeader(totalScore, completedLevels, totalLevels),

            // قائمة المناطق الحيوية
            _buildBiomesList(context),
          ],
        ),
      ),
    );
  }

  // بناء رأس الصفحة مع الإحصائيات
  Widget _buildHeader(int totalScore, int completedLevels, int totalLevels) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.green,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        children: [
          const Text(
            '🌍 مهمة البيئة',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 10),

          // إحصائيات التقدم
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem('النقاط', '$totalScore', Icons.emoji_events),
                _buildStatItem('المستويات', '$completedLevels/$totalLevels', Icons.flag),
                _buildStatItem('الإكمال', '${((completedLevels / totalLevels) * 100).toInt()}%', Icons.timeline),
              ],
            ),
          ),

          const SizedBox(height: 10),
          const Text(
            'أكمل المستويات لفتح تحديات جديدة!',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white70,
            ),
          ),

          // شريط التقدم العام
          const SizedBox(height: 16),
          LinearProgressIndicator(
            value: totalLevels > 0 ? completedLevels / totalLevels : 0,
            backgroundColor: Colors.white.withOpacity(0.3),
            color: Colors.white,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      ),
    );
  }

  // بناء عنصر الإحصائيات
  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }

  // بناء قائمة المناطق الحيوية
  Widget _buildBiomesList(BuildContext context) {
    return Expanded(
      child: ListView.builder(
        itemCount: biomes.length,
        itemBuilder: (context, index) {
          final biome = biomes[index];
          return BiomeCard(
            biome: biome,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => BiomeScreen(biome: biome),
                ),
              );
            },
          );
        },
      ),
    );
  }

  // حساب إجمالي النقاط
  int _calculateTotalScore() {
    return biomes.expand((biome) => biome.levels)
        .where((level) => level.unlocked)
        .fold(0, (sum, level) => sum + level.targetScore ~/ 2);
  }

  // حساب المستويات المكتملة
  int _calculateCompletedLevels() {
    return biomes.expand((biome) => biome.levels)
        .where((level) => level.unlocked)
        .length;
  }

  // حساب إجمالي المستويات
  int _calculateTotalLevels() {
    return biomes.expand((biome) => biome.levels).length;
  }

  // إعادة تعيين التقدم (للتجربة)
  void _resetProgress(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إعادة تعيين التقدم'),
        content: const Text('هل تريد إعادة تعيين كل التقدم والبدء من جديد؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              _resetAllProgress();
              Navigator.pop(context);
              // إعادة تحميل الصفحة
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const HomeScreen()),
              );
            },
            child: const Text('نعم', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // إعادة تعيين كل التقدم
  void _resetAllProgress() {
    for (var biome in biomes) {
      for (var level in biome.levels) {
        level.unlocked = false;
      }
      // إعادة فتح المستوى الأول فقط في كل منطقة
      if (biome.levels.isNotEmpty) {
        biome.levels.first.unlocked = true;
      }
    }
  }
}