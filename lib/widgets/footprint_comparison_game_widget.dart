import 'package:flutter/material.dart';
import '../models/footprint_comparison_game.dart';

class FootprintComparisonGameWidget extends StatefulWidget {
  final FootprintComparisonGame game;

  const FootprintComparisonGameWidget({super.key, required this.game});

  @override
  State<FootprintComparisonGameWidget> createState() => _FootprintComparisonGameWidgetState();
}

class _FootprintComparisonGameWidgetState extends State<FootprintComparisonGameWidget> {
  List<String> _userChoices = [];
  List<Map<String, dynamic>> _lifestyleQuestions = [
    {
      'question': 'كم مرة تستخدم السيارة أسبوعياً؟',
      'options': ['كل يوم', '3-4 أيام', '1-2 أيام', 'لا أستخدم'],
      'scores': [4, 3, 2, 1]
    },
    {
      'question': 'كم من اللحوم تتناول أسبوعياً؟',
      'options': ['كل يوم', '3-4 أيام', '1-2 أيام', 'نباتي'],
      'scores': [4, 3, 2, 1]
    },
    {
      'question': 'كيف تستخدم الطاقة في المنزل؟',
      'options': ['طاقة متجددة', 'كهرباء موفرة', 'كهرباء عادية', 'لا أدخر'],
      'scores': [1, 2, 3, 4]
    },
  ];
  int _currentQuestion = 0;
  double _calculatedFootprint = 0;

  void _selectAnswer(int choiceIndex) {
    setState(() {
      _userChoices.add(_lifestyleQuestions[_currentQuestion]['options'][choiceIndex]);

      if (_currentQuestion < _lifestyleQuestions.length - 1) {
        _currentQuestion++;
      } else {
        _calculateFootprint();
      }
    });
  }

  void _calculateFootprint() {
    double totalScore = 0;
    for (int i = 0; i < _lifestyleQuestions.length; i++) {
      int choiceIndex = _lifestyleQuestions[i]['options'].indexOf(_userChoices[i]);
      totalScore += _lifestyleQuestions[i]['scores'][choiceIndex];
    }
    _calculatedFootprint = (totalScore / _lifestyleQuestions.length) * 2;
  }

  void _resetQuiz() {
    setState(() {
      _userChoices = [];
      _currentQuestion = 0;
      _calculatedFootprint = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("👣 حاسبة البصمة الكربونية"),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE3F2FD), Color(0xFFBBDEFB)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: _userChoices.length < _lifestyleQuestions.length
            ? _buildQuestionScreen()
            : _buildResultsScreen(),
      ),
    );
  }

  Widget _buildQuestionScreen() {
    final question = _lifestyleQuestions[_currentQuestion];

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Progress
          LinearProgressIndicator(
            value: (_currentQuestion + 1) / _lifestyleQuestions.length,
            backgroundColor: Colors.blue[100],
            color: Colors.blue,
          ),
          const SizedBox(height: 20),

          // Question
          Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    'سؤال ${_currentQuestion + 1} من ${_lifestyleQuestions.length}',
                    style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    question['question'],
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 30),

          // Options
          Expanded(
            child: ListView.builder(
              itemCount: question['options'].length,
              itemBuilder: (context, index) {
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.blue.withOpacity(0.1),
                      child: Text('${index + 1}'),
                    ),
                    title: Text(question['options'][index]),
                    onTap: () => _selectAnswer(index),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultsScreen() {
    String getFootprintLevel(double footprint) {
      if (footprint <= 3) return 'ممتاز';
      if (footprint <= 5) return 'جيد';
      if (footprint <= 7) return 'متوسط';
      return 'يحتاج تحسين';
    }

    Color getFootprintColor(double footprint) {
      if (footprint <= 3) return Colors.green;
      if (footprint <= 5) return Colors.blue;
      if (footprint <= 7) return Colors.orange;
      return Colors.red;
    }

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Results Card
          Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Text(
                    'نتيجة البصمة الكربونية',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),

                  // Your Footprint
                  _buildFootprintItem(
                    'بصمتك الكربونية',
                    '$_calculatedFootprint طن/سنوياً',
                    getFootprintColor(_calculatedFootprint),
                    Icons.person,
                  ),

                  const SizedBox(height: 15),

                  // Average Footprint
                  _buildFootprintItem(
                    'المتوسط العالمي',
                    '${widget.game.averageFootprint} طن/سنوياً',
                    Colors.blue,
                    Icons.people,
                  ),

                  const SizedBox(height: 20),

                  // Comparison
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: getFootprintColor(_calculatedFootprint).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.assessment, color: getFootprintColor(_calculatedFootprint)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'مستوى بصمتك: ${getFootprintLevel(_calculatedFootprint)}',
                            style: TextStyle(
                              color: getFootprintColor(_calculatedFootprint),
                              fontWeight: FontWeight.bold,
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

          const SizedBox(height: 20),

          // Tips
          Expanded(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'نصائح لتقليل البصمة الكربونية:',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    _buildTip('🚗 استخدم المواصلات العامة أو الدراجة'),
                    _buildTip('🌱 قلل استهلاك اللحوم'),
                    _buildTip('💡 استخدم الإضاءة الموفرة للطاقة'),
                    _buildTip('♻️ أعد تدوير النفايات'),
                    _buildTip('🌳 ازرع الأشجار'),
                  ],
                ),
              ),
            ),
          ),

          // Reset Button
          ElevatedButton.icon(
            onPressed: _resetQuiz,
            icon: const Icon(Icons.refresh),
            label: const Text('إعادة الاختبار'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFootprintItem(String title, String value, Color color, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: color, size: 30),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 16)),
              Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTip(String tip) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const Icon(Icons.eco, color: Colors.green, size: 16),
          const SizedBox(width: 8),
          Expanded(child: Text(tip)),
        ],
      ),
    );
  }
}