class AIService {
  Future<String> askQuestion(String question) async {
    await Future.delayed(const Duration(seconds: 1));
    if (question.toLowerCase().contains("plastic")) {
      return "Plastic can take hundreds of years to decompose! Always recycle it. ♻️";
    }
    return "That’s a great question! Remember to reduce, reuse, and recycle. 🌍";
  }
}
