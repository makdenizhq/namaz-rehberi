import 'package:flutter/material.dart';
import '../../data/models/quiz_question.dart';
import '../../data/datasources/database_service.dart';

class QuizProvider with ChangeNotifier {
  final List<QuizQuestion> _questions = QuizData.getWeeklyQuestions();
  int _currentIndex = 0;
  int _score = 0;
  bool _isFinished = false;

  List<QuizQuestion> get questions => _questions;
  int get currentIndex => _currentIndex;
  int get score => _score;
  bool get isFinished => _isFinished;

  void answerQuestion(int index) {
    if (index == _questions[_currentIndex].correctIndex) {
      _score += 10;
    }
    
    if (_currentIndex < _questions.length - 1) {
      _currentIndex++;
    } else {
      _isFinished = true;
      _saveScore();
    }
    notifyListeners();
  }

  Future<void> _saveScore() async {
    await DatabaseService.addScore('Weekly Quiz', _score);
  }

  void reset() {
    _currentIndex = 0;
    _score = 0;
    _isFinished = false;
    notifyListeners();
  }
}
