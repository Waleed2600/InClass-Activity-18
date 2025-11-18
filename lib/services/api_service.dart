import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/question.dart';

/// Simple API service that fetches trivia questions from the Open Trivia DB.
class ApiService {
  static const String _url =
      'https://opentdb.com/api.php?amount=10&category=9&difficulty=easy&type=multiple';

  /// Fetches questions and returns a list of [Question].
  /// Throws an Exception if the request fails.
  static Future<List<Question>> fetchQuestions() async {
    final uri = Uri.parse(_url);
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final Map<String, dynamic> decoded = json.decode(response.body) as Map<String, dynamic>;
      final results = decoded['results'] as List<dynamic>;
      return results
          .map((e) => Question.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception('Failed to load questions');
    }
  }
}
