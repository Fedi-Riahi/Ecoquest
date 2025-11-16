import 'package:flutter/material.dart';
import '../services/ai_service.dart';

class AIChatScreen extends StatefulWidget {
  const AIChatScreen({super.key});

  @override
  State<AIChatScreen> createState() => _AIChatScreenState();
}

class _AIChatScreenState extends State<AIChatScreen> {
  final _controller = TextEditingController();
  String response = "";

  void askAI() async {
    final question = _controller.text;
    if (question.isEmpty) return;
    final reply = await AIService().askQuestion(question);
    setState(() => response = reply);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Ask EcoAI 🌿")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: _controller, decoration: const InputDecoration(labelText: "Ask about recycling...")),
            const SizedBox(height: 10),
            ElevatedButton(onPressed: askAI, child: const Text("Ask")),
            const SizedBox(height: 20),
            Text(response, style: const TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }
}
