import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/quiz_question_model.dart';

class QuizQuestionService {
  Future<List<QuizQuestionModel>> fetchQuestions() async {
    final snapshot = await FirebaseFirestore.instance.collection('quis').get();
    return snapshot.docs
        .map((doc) => QuizQuestionModel.fromFirestore(doc.id, doc.data()))
        .toList();
  }

  Future<List<QuizQuestionModel>> fetchQuestionsForModule(String moduleId) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('modules')
        .doc(moduleId)
        .collection('quis')
        .get();
    return snapshot.docs
        .map((doc) => QuizQuestionModel.fromFirestore(doc.id, doc.data()))
        .toList();
  }
} 