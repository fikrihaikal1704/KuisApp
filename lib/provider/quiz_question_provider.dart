import 'package:flutter/material.dart';
import '../models/quiz_question_model.dart';
import '../services/quiz_question_service.dart';

class QuizQuestionProvider with ChangeNotifier {
  final QuizQuestionService _service = QuizQuestionService();
  List<QuizQuestionModel> _questions = [];
  bool _isLoading = false;
  String? _error;

  List<QuizQuestionModel> get questions => _questions;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchQuestions() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _questions = await _service.fetchQuestions();
      if (_questions.isEmpty) {
        _error = 'Kuis belum tersedia';
      }
    } catch (e) {
      _error = 'Kuis belum tersedia';
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchQuestionsForModule(String moduleId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _questions = await _service.fetchQuestionsForModule(moduleId);
      if (_questions.isEmpty) {
        _error = 'Kuis belum tersedia';
      }
    } catch (e) {
      _error = 'Kuis belum tersedia';
    }
    _isLoading = false;
    notifyListeners();
  }
} 