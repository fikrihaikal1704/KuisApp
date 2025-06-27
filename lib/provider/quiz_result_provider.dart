import 'package:flutter/material.dart';
import '../services/quiz_result_service.dart';

class QuizResultProvider with ChangeNotifier {
  final QuizResultService _service = QuizResultService();
  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> saveQuizResult({
    required String userId,
    required String moduleId,
    required int score,
    required int totalQuestions,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _service.saveQuizResult(
        userId: userId,
        moduleId: moduleId,
        score: score,
        totalQuestions: totalQuestions,
      );
    } catch (e) {
      _error = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }
} 