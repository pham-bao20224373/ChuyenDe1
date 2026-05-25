// ============================================================
// FILE: lib/models/user_model.dart
// ============================================================

class UserModel {
  final int id;
  final String name;
  final String email;
  final String? avatar;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.avatar,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: int.parse(json['id'].toString()),
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      avatar: json['avatar'],
    );
  }
}

// ============================================================
// FILE: lib/models/subject_model.dart
// ============================================================

class SubjectModel {
  final int id;
  final String name;
  final String? icon;
  final String color;
  final String? description;
  final int examCount;

  SubjectModel({
    required this.id,
    required this.name,
    this.icon,
    required this.color,
    this.description,
    required this.examCount,
  });

  factory SubjectModel.fromJson(Map<String, dynamic> json) {
    return SubjectModel(
      id: int.parse(json['id'].toString()),
      name: json['name'] ?? '',
      icon: json['icon'],
      color: json['color'] ?? '#1565C0',
      description: json['description'],
      examCount: int.parse((json['exam_count'] ?? 0).toString()),
    );
  }
}

// ============================================================
// FILE: lib/models/exam_model.dart
// ============================================================

class ExamModel {
  final int id;
  final int subjectId;
  final String title;
  final String? description;
  final int durationMinutes;
  final int totalQuestions;
  final String difficulty;
  final String? subjectName;
  final String? subjectColor;

  ExamModel({
    required this.id,
    required this.subjectId,
    required this.title,
    this.description,
    required this.durationMinutes,
    required this.totalQuestions,
    required this.difficulty,
    this.subjectName,
    this.subjectColor,
  });

  factory ExamModel.fromJson(Map<String, dynamic> json) {
    return ExamModel(
      id: int.parse(json['id'].toString()),
      subjectId: int.parse(json['subject_id'].toString()),
      title: json['title'] ?? '',
      description: json['description'],
      durationMinutes: int.parse((json['duration_minutes'] ?? 30).toString()),
      totalQuestions: int.parse((json['total_questions'] ?? 0).toString()),
      difficulty: json['difficulty'] ?? 'medium',
      subjectName: json['subject_name'],
      subjectColor: json['subject_color'],
    );
  }

  String get difficultyLabel {
    switch (difficulty) {
      case 'easy': return 'Dễ';
      case 'medium': return 'Trung bình';
      case 'hard': return 'Khó';
      default: return 'Trung bình';
    }
  }
}

// ============================================================
// FILE: lib/models/question_model.dart
// ============================================================

class AnswerModel {
  final int id;
  final String content;

  AnswerModel({required this.id, required this.content});

  factory AnswerModel.fromJson(Map<String, dynamic> json) {
    return AnswerModel(
      id: int.parse(json['id'].toString()),
      content: json['content'] ?? '',
    );
  }
}

class QuestionModel {
  final int id;
  final String? topic;
  final String content;
  final List<AnswerModel> answers;

  QuestionModel({
    required this.id,
    this.topic,
    required this.content,
    required this.answers,
  });

  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    final answerList = (json['answers'] as List<dynamic>? ?? [])
        .map((a) => AnswerModel.fromJson(a))
        .toList();
    return QuestionModel(
      id: int.parse(json['id'].toString()),
      topic: json['topic'],
      content: json['content'] ?? '',
      answers: answerList,
    );
  }
}

// ============================================================
// FILE: lib/models/result_model.dart
// ============================================================

class ResultModel {
  final int id;
  final double score;
  final int totalQuestions;
  final int correctAnswers;
  final int wrongAnswers;
  final int durationSeconds;
  final String submittedAt;
  final String? examTitle;
  final String? subjectName;
  final String? subjectColor;
  final String? subjectIcon;
  final String? difficulty;
  final List<String> weakTopics;
  final String? feedback;

  ResultModel({
    required this.id,
    required this.score,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.wrongAnswers,
    required this.durationSeconds,
    required this.submittedAt,
    this.examTitle,
    this.subjectName,
    this.subjectColor,
    this.subjectIcon,
    this.difficulty,
    required this.weakTopics,
    this.feedback,
  });

  factory ResultModel.fromJson(Map<String, dynamic> json) {
    final rawTopics = json['weak_topics'];
    List<String> topics = [];
    if (rawTopics is List) {
      topics = rawTopics.map((t) => t.toString()).toList();
    }

    return ResultModel(
      id: int.parse((json['result_id'] ?? json['id'] ?? 0).toString()),
      score: double.parse((json['score'] ?? 0).toString()),
      totalQuestions: int.parse((json['total_questions'] ?? 0).toString()),
      correctAnswers: int.parse((json['correct_answers'] ?? 0).toString()),
      wrongAnswers: int.parse((json['wrong_answers'] ?? 0).toString()),
      durationSeconds: int.parse((json['duration_seconds'] ?? 0).toString()),
      submittedAt: json['submitted_at']?.toString() ?? '',
      examTitle: json['exam_title'],
      subjectName: json['subject_name'],
      subjectColor: json['subject_color'],
      subjectIcon: json['subject_icon'],
      difficulty: json['difficulty'],
      weakTopics: topics,
      feedback: json['feedback'],
    );
  }

  String get formattedDuration {
    final minutes = durationSeconds ~/ 60;
    final seconds = durationSeconds % 60;
    return '${minutes}p ${seconds}s';
  }
}
