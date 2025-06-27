class QuizQuestionModel {
  final String id;
  final String question;
  final Map<String, String> options;
  final String answer;

  QuizQuestionModel({
    required this.id,
    required this.question,
    required this.options,
    required this.answer,
  });

  factory QuizQuestionModel.fromFirestore(String id, Map<String, dynamic> data) {
    final options = Map<String, String>.from(data['Options'] ?? {});
    return QuizQuestionModel(
      id: id,
      question: data['Questions'] ?? '',
      options: options,
      answer: data['jawaban'] ?? '',
    );
  }
} 