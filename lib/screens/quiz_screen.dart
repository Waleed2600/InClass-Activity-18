import 'package:flutter/material.dart';

import '../models/question.dart';
import '../services/api_service.dart';

class QuizScreen extends StatefulWidget {
  @override
  _QuizScreenState createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  List<Question> _questions = [];
  int _currentQuestionIndex = 0;
  int _score = 0;
  bool _loading = true;
  bool _answered = false;
  String _selectedAnswer = "";
  String _feedbackText = "";
  String _errorMessage = "";

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    setState(() {
      _loading = true;
      _errorMessage = "";
      _questions = [];
      _currentQuestionIndex = 0;
      _score = 0;
      _answered = false;
      _selectedAnswer = "";
      _feedbackText = "";
    });

    try {
      final questions = await ApiService.fetchQuestions();
      setState(() {
        _questions = questions;
        _loading = false;
      });
    } catch (e) {
      // Print and show a simple error message in the UI.
      print('Error fetching questions: $e');
      setState(() {
        _loading = false;
        _errorMessage = 'Failed to load questions. Please check your connection and try again.';
      });
    }
  }

  void _submitAnswer(String selectedAnswer) {
    if (_answered) return; // ignore multiple submissions

    setState(() {
      _answered = true;
      _selectedAnswer = selectedAnswer;
      final correctAnswer = _questions[_currentQuestionIndex].correctAnswer;
      if (selectedAnswer == correctAnswer) {
        _score++;
        _feedbackText = "Correct! The answer is $correctAnswer.";
      } else {
        _feedbackText = "Incorrect. The correct answer is $correctAnswer.";
      }
    });
  }

  void _nextQuestion() {
    setState(() {
      _currentQuestionIndex++;
      _answered = false;
      _selectedAnswer = "";
      _feedbackText = "";
    });
  }

  // Optional restart helper
  void _restartQuiz() {
    _loadQuestions();
  }

  Widget _buildOptionButton(String option) {
    final question = _questions[_currentQuestionIndex];

    // Choose color based on answered state and whether this option is correct or selected.
    Color? backgroundColor;
    if (_answered) {
      if (option == question.correctAnswer) {
        backgroundColor = Colors.green.shade600;
      } else if (option == _selectedAnswer) {
        backgroundColor = Colors.red.shade600;
      }
    }

    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(vertical: 6),
      child: ElevatedButton(
        onPressed: _answered ? null : () => _submitAnswer(option),
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor, // will be null for default
          padding: EdgeInsets.symmetric(vertical: 14),
        ),
        child: Text(option, style: TextStyle(fontSize: 16)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Loading state
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: Text('Quiz App')),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // Error state with retry
    if (_errorMessage.isNotEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text('Quiz App')),
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_errorMessage, textAlign: TextAlign.center),
                SizedBox(height: 12),
                ElevatedButton(onPressed: _loadQuestions, child: Text('Retry')),
              ],
            ),
          ),
        ),
      );
    }

    // Completed quiz — show final score
    if (_currentQuestionIndex >= _questions.length) {
      return Scaffold(
        appBar: AppBar(title: Text('Quiz Finished')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Quiz Finished! Your Score: $_score/${_questions.length}', style: TextStyle(fontSize: 20)),
              SizedBox(height: 12),
              ElevatedButton(onPressed: _restartQuiz, child: Text('Restart Quiz')),
            ],
          ),
        ),
      );
    }

    // Active question display
    final question = _questions[_currentQuestionIndex];

    return Scaffold(
      appBar: AppBar(title: Text('Quiz App')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Question ${_currentQuestionIndex + 1}/${_questions.length}', style: TextStyle(fontSize: 18)),
            SizedBox(height: 12),
            Text(question.question, style: TextStyle(fontSize: 20)),
            SizedBox(height: 16),
            // Option buttons
            ...question.options.map((option) => _buildOptionButton(option)).toList(),
            SizedBox(height: 16),
            // Feedback and next button
            if (_answered) ...[
              Text(
                _feedbackText,
                style: TextStyle(
                  color: _selectedAnswer == question.correctAnswer ? Colors.green : Colors.red,
                  fontSize: 16,
                ),
              ),
              SizedBox(height: 12),
              ElevatedButton(onPressed: _nextQuestion, child: Text('Next Question')),
            ],
          ],
        ),
      ),
    );
  }
}
