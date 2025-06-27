import 'package:cloud_firestore/cloud_firestore.dart';

class QuizResultService {
  Future<void> saveQuizResult({
    required String userId,
    required String moduleId,
    required int score,
    required int totalQuestions,
  }) async {
    await FirebaseFirestore.instance.collection('quiz_results').add({
      'userId': userId,
      'moduleId': moduleId,
      'score': score,
      'totalQuestions': totalQuestions,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }
} 