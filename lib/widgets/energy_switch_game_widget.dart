import 'package:flutter/material.dart';
import '../models/energy_switch_game.dart';

class EnergySwitchGameWidget extends StatefulWidget {
  final EnergySwitchGame game;

  const EnergySwitchGameWidget({super.key, required this.game});

  @override
  State<EnergySwitchGameWidget> createState() => _EnergySwitchGameWidgetState();
}

class _EnergySwitchGameWidgetState extends State<EnergySwitchGameWidget> {
  int _score = 0;
  int _energySaved = 0;
  bool _gameCompleted = false;

  void _toggleDevice(int index, bool value) {
    setState(() {
      widget.game.devices[index].isOn = value;
      _calculateScore();
    });
  }

  void _calculateScore() {
    int onCount = widget.game.devices.where((device) => device.isOn).length;
    _energySaved = onCount * 100; // Each device saves 100 energy units

    // Score based on energy saved and correct choices
    _score = _energySaved;

    // Check if all renewable devices are on
    if (onCount == widget.game.devices.length) {
      _gameCompleted = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("🌱 تبديل الطاقة النظيفة"),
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
        child: Column(
          children: [
            // Header with score
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              color: Colors.green.withOpacity(0.1),
              child: Column(
                children: [
                  Text(
                    widget.game.instruction,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatItem("الطاقة الموفرة", "$_energySaved كيلوواط", Icons.bolt),
                      _buildStatItem("النقاط", "$_score", Icons.eco),
                    ],
                  ),
                ],
              ),
            ),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // Energy Impact Info
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.green.withOpacity(0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.info, color: Colors.green[700]),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              "كل جهاز تشغله يوفر 100 كيلوواط من الطاقة ويقلل الانبعاثات الكربونية",
                              style: TextStyle(
                                color: Colors.green[800],
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Devices List
                    Expanded(
                      child: ListView.builder(
                        itemCount: widget.game.devices.length,
                        itemBuilder: (context, index) {
                          final device = widget.game.devices[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              leading: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: device.isOn ? Colors.green.withOpacity(0.2) : Colors.grey.withOpacity(0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  _getDeviceIcon(device.name),
                                  color: device.isOn ? Colors.green : Colors.grey,
                                  size: 24,
                                ),
                              ),
                              title: Text(
                                device.name,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: device.isOn ? Colors.green[800] : Colors.grey[700],
                                ),
                              ),
                              subtitle: Text(
                                device.isOn ? "✅ نشط - يوفر الطاقة" : "❌ غير نشط",
                                style: TextStyle(
                                  color: device.isOn ? Colors.green[600] : Colors.red[600],
                                ),
                              ),
                              trailing: Switch(
                                value: device.isOn,
                                onChanged: (val) => _toggleDevice(index, val),
                                activeColor: Colors.green,
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    // Completion Message
                    if (_gameCompleted)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.green),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.celebration, color: Colors.green[700]),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                "🎉 أحسنت! لقد وفرت $_energySaved كيلوواط من الطاقة النظيفة",
                                style: TextStyle(
                                  color: Colors.green[800],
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
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.green[700], size: 24),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  IconData _getDeviceIcon(String deviceName) {
    switch (deviceName) {
      case 'الطاقة الشمسية':
      case 'الألواح الشمسية':
        return Icons.wb_sunny;
      case 'طاقة الرياح':
      case 'توربينات الرياح':
        return Icons.air;
      case 'الطاقة الكهرومائية':
        return Icons.water_drop;
      case 'الطاقة الجوفية':
        return Icons.thermostat;
      default:
        return Icons.bolt;
    }
  }
}