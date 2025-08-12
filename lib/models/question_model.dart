class Question {
  final int id;
  final String category;
  final Map<String, String> questions;
  final Map<String, List<String>> options;
  final int answerIndex;

  Question({
    required this.id,
    required this.category,
    required this.questions,
    required this.options,
    required this.answerIndex,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'],
      category: json['category'],
      questions: Map<String, String>.from(json['question']),
      options: Map<String, List<String>>.from(
        json['options'].map(
          (key, value) => MapEntry(key, List<String>.from(value)),
        ),
      ),
      answerIndex: json['answerIndex'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': category,
      'question': questions,
      'options': options,
      'answerIndex': answerIndex,
    };
  }
}
