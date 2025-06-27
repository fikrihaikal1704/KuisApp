import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/quiz_question_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class QuizPage extends StatefulWidget {
  final String moduleTitle;

  const QuizPage({
    Key? key,
    required this.moduleTitle,
  }) : super(key: key);

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  int _currentQuestionIndex = 0;
  int _score = 0;
  bool _quizCompleted = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() =>
      Provider.of<QuizQuestionProvider>(context, listen: false)
        .fetchQuestionsForModule(widget.moduleTitle)
    );
  }

  void _checkAnswer(String selectedKey, String correctKey) {
    if (selectedKey == correctKey) {
      setState(() {
        _score++;
      });
    }
    final provider = Provider.of<QuizQuestionProvider>(context, listen: false);
    if (_currentQuestionIndex < provider.questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
      });
    } else {
      _completeQuiz();
    }
  }

  Future<void> _completeQuiz() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('allQuizzesCompleted', true);
    
    // Calculate and save quiz score
    final provider = Provider.of<QuizQuestionProvider>(context, listen: false);
    final totalQuestions = provider.questions.length;
    final scorePercentage = totalQuestions > 0 ? _score / totalQuestions : 0.0;
    await prefs.setDouble('${widget.moduleTitle}_quiz_score', scorePercentage);
    
    setState(() {
      _quizCompleted = true;
    });
  }

  void _restartQuiz() {
    setState(() {
      _currentQuestionIndex = 0;
      _score = 0;
      _quizCompleted = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Kuis ${widget.moduleTitle}'),
        backgroundColor: const Color(0xFF6C63FF),
      ),
      body: Consumer<QuizQuestionProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (provider.error != null) {
            return Center(child: Text(provider.error!));
          }
          final questions = provider.questions;
          if (_quizCompleted) {
            return _buildQuizResult(questions.length);
          }
          if (questions.isEmpty) {
            return const Center(child: Text('Kuis belum tersedia'));
          }
          final current = questions[_currentQuestionIndex];
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LinearProgressIndicator(
                  value: (_currentQuestionIndex + 1) / questions.length,
                  backgroundColor: Colors.grey[200],
                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF6C63FF)),
                ),
                const SizedBox(height: 20),
                Text(
                  'Pertanyaan ${_currentQuestionIndex + 1}/${questions.length}',
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  current.question,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 30),
                ...current.options.entries.map((entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ElevatedButton(
                    onPressed: () => _checkAnswer(entry.key, current.answer),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF2D3142),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(color: Color(0xFF6C63FF)),
                      ),
                    ),
                    child: Text('${entry.key}. ${entry.value}', style: const TextStyle(fontSize: 16)),
                  ),
                )),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildQuizResult(int totalQuestions) {
    final percentage = (_score / totalQuestions) * 100;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.emoji_events,
              size: 100,
              color: Color(0xFF6C63FF),
            ),
            const SizedBox(height: 20),
            const Text(
              'Selamat!',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Color(0xFF6C63FF),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Anda telah menyelesaikan kuis dengan skor:',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              '$_score/$totalQuestions',
              style: const TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: Color(0xFF6C63FF),
              ),
            ),
            Text(
              '(${percentage.toStringAsFixed(1)}%)',
              style: TextStyle(
                fontSize: 24,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 40),
            ElevatedButton.icon(
              onPressed: _restartQuiz,
              icon: const Icon(Icons.refresh, color: Colors.white),
              label: const Text(
                'Ulangi Kuis',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6C63FF),
                minimumSize: const Size(180, 48),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                elevation: 4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
