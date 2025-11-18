// A simple immutable model representing a trivia question.
// It contains the question text, a shuffled list of options, and the correct answer.
class Question {
  final String question;
  final List<String> options;
  final String correctAnswer;

  const Question({
    required this.question,
    required this.options,
    required this.correctAnswer,
  });

  // Construct a Question from the Open Trivia DB JSON structure.
  // This merges incorrect_answers with correct_answer, then shuffles the options
  // so the correct answer isn't always in the same position.
  factory Question.fromJson(Map<String, dynamic> json) {
    // Ensure we copy the incorrect answers into a new list of strings.
    final incorrect = List<String>.from(json['incorrect_answers'] as List<dynamic>);
    final correct = json['correct_answer'] as String;

    final options = List<String>.from(incorrect)..add(correct);
    options.shuffle(); // randomize option order

    return Question(
      question: json['question'] as String,
      options: options,
      correctAnswer: correct,
    );
  }
}
