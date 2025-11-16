import 'package:flutter/material.dart';
import '../models/biome_model.dart';
import '../widgets/level_card.dart';
import 'game_screen.dart';

class BiomeScreen extends StatelessWidget {
  final Biome biome;

  const BiomeScreen({super.key, required this.biome});

  @override
  Widget build(BuildContext context) {
    // حساب عدد المستويات المفتوحة والإجمالي
    int unlockedLevels = biome.levels.where((level) => level.unlocked).length;
    int totalLevels = biome.levels.length;

    // حساب إجمالي النقاط المحتملة
    int totalPossibleScore = biome.levels.fold(0, (sum, level) => sum + level.targetScore);

    return Scaffold(
      appBar: AppBar(
        title: Text('${biome.emoji} ${biome.title}'),
        backgroundColor: _getBiomeColor(),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          // زر المشاركة أو المعلومات
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              _showBiomeInfo(context);
            },
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: _getBackgroundGradient(),
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // رأس المنطقة الحيوية
            _buildBiomeHeader(context, unlockedLevels, totalLevels, totalPossibleScore),

            // قسم المستويات
            _buildLevelsSection(context),
          ],
        ),
      ),
    );
  }

  // بناء رأس المنطقة الحيوية
  Widget _buildBiomeHeader(BuildContext context, int unlockedLevels, int totalLevels, int totalScore) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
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
          // الإيموجي الكبير
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: _getBiomeColor().withOpacity(0.1),
              shape: BoxShape.circle,
              border: Border.all(
                color: _getBiomeColor(),
                width: 3,
              ),
            ),
            child: Center(
              child: Text(
                biome.emoji,
                style: const TextStyle(fontSize: 48),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // عنوان المنطقة
          Text(
            biome.title,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: _getBiomeColor(),
            ),
          ),

          const SizedBox(height: 12),

          // وصف المنطقة
          Text(
            biome.description,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[700],
              height: 1.4,
            ),
          ),

          const SizedBox(height: 20),

          // إحصائيات المنطقة
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _getBiomeColor().withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: _getBiomeColor().withOpacity(0.3),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem('المستويات', '$unlockedLevels/$totalLevels', Icons.flag),
                _buildStatItem('النقاط', '$totalScore', Icons.emoji_events),
                _buildStatItem('الحالة', unlockedLevels == totalLevels ? 'مكتمل' : 'مستمر', Icons.timeline),
              ],
            ),
          ),

          // شريط التقدم
          const SizedBox(height: 16),
          LinearProgressIndicator(
            value: totalLevels > 0 ? unlockedLevels / totalLevels : 0,
            backgroundColor: Colors.grey[300],
            color: _getBiomeColor(),
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 8),
          Text(
            'التقدم: ${((unlockedLevels / totalLevels) * 100).toInt()}%',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // بناء عنصر الإحصائيات
  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: _getBiomeColor(), size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: _getBiomeColor(),
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  // بناء قسم المستويات
  Widget _buildLevelsSection(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // عنوان قسم المستويات
            Row(
              children: [
                Icon(Icons.list_alt, color: _getBiomeColor()),
                const SizedBox(width: 8),
                Text(
                  'المستويات',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: _getBiomeColor(),
                  ),
                ),
                const Spacer(),
                Text(
                  '${biome.levels.length} مستويات',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // قائمة المستويات
            Expanded(
              child: ListView.builder(
                itemCount: biome.levels.length,
                itemBuilder: (context, index) {
                  final level = biome.levels[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: LevelCard(
                      title: level.title,
                      unlocked: level.unlocked,
                      gameType: level.gameType,
                      onTap: () {
                        _navigateToGameScreen(context, level);
                      },
                    ),
                  );
                },
              ),
            ),

            // زر العودة - تم إصلاح context هنا
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: 16),
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: _getBiomeColor(),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: _getBiomeColor()),
                  ),
                  elevation: 2,
                ),
                icon: const Icon(Icons.arrow_back),
                label: const Text(
                  'العودة إلى المناطق',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // التنقل إلى شاشة اللعبة
  void _navigateToGameScreen(BuildContext context, Level level) {
    if (level.unlocked) {
      Navigator.push(
        context,
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => GameScreen(
            biome: biome,
            level: level,
          ),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const begin = Offset(1.0, 0.0);
            const end = Offset.zero;
            const curve = Curves.easeInOut;
            var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
            var offsetAnimation = animation.drive(tween);

            return SlideTransition(
              position: offsetAnimation,
              child: child,
            );
          },
          transitionDuration: const Duration(milliseconds: 300),
        ),
      );
    } else {
      // عرض رسالة أن المستوى مقفل
      _showLockedLevelDialog(context, level);
    }
  }

  // عرض معلومات المنطقة الحيوية
  void _showBiomeInfo(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Text(biome.emoji),
            const SizedBox(width: 8),
            Text(biome.title),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              biome.description,
              style: const TextStyle(fontSize: 16, height: 1.4),
            ),
            const SizedBox(height: 16),
            const Text(
              '🎯 الأهداف التعليمية:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _buildLearningObjective('تعلم أهمية النظافة'),
            _buildLearningObjective('حماية البيئة من التلوث'),
            _buildLearningObjective('فرز النفايات بشكل صحيح'),
            _buildLearningObjective('تشجيع إعادة التدوير'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('حسناً'),
          ),
        ],
      ),
    );
  }

  // بناء هدف تعليمي
  Widget _buildLearningObjective(String objective) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(Icons.check_circle, color: _getBiomeColor(), size: 16),
          const SizedBox(width: 8),
          Text(objective),
        ],
      ),
    );
  }

  // عرض رسالة المستوى المقفل
  void _showLockedLevelDialog(BuildContext context, Level level) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.lock, color: Colors.orange),
            SizedBox(width: 8),
            Text('المستوى مقفل'),
          ],
        ),
        content: Text(
          'يجب عليك إكمال المستويات السابقة أولاً لفتح "${level.title}"',
          style: const TextStyle(fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('حسناً'),
          ),
        ],
      ),
    );
  }

  // الحصول على لون المنطقة الحيوية
  Color _getBiomeColor() {
    switch (biome.title) {
      case 'الغابة':
        return const Color(0xFF4CAF50); // أخضر
      case 'المحيط':
        return const Color(0xFF2196F3); // أزرق
      case 'الصحراء':
        return const Color(0xFFFF9800); // برتقالي
      case 'الحديقة العامة':
        return const Color(0xFF8BC34A); // أخضر فاتح
      case 'شاطئ البحر':
        return const Color(0xFF00BCD4); // تركواز
      case 'إعادة التدوير':
        return const Color(0xFF795548); // بني
      case 'المدرسة':
        return const Color(0xFF9C27B0); // بنفسجي
      default:
        return const Color(0xFF4CAF50); // أخضر افتراضي
    }
  }

  // الحصول على تدرج الخلفية
  List<Color> _getBackgroundGradient() {
    final baseColor = _getBiomeColor();
    return [
      baseColor.withOpacity(0.05),
      baseColor.withOpacity(0.02),
      Colors.white.withOpacity(0.8),
    ];
  }
}