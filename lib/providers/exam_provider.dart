// ============================================================
// FILE: lib/providers/exam_provider.dart
// ============================================================

import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../services/api_service.dart';

class ExamProvider extends ChangeNotifier {
  List<SubjectModel> _subjects = [];
  List<ExamModel> _exams = [];
  List<QuestionModel> _questions = [];
  ExamModel? _currentExam;
  bool _isLoading = false;
  String? _error;

  // Trạng thái làm bài
  Map<int, int?> _selectedAnswers = {}; // question_id -> answer_id
  int _currentQuestionIndex = 0;

  // Getters
  List<SubjectModel> get subjects => _subjects;
  List<ExamModel> get exams => _exams;
  List<QuestionModel> get questions => _questions;
  ExamModel? get currentExam => _currentExam;
  bool get isLoading => _isLoading;
  String? get error => _error;
  Map<int, int?> get selectedAnswers => _selectedAnswers;
  int get currentQuestionIndex => _currentQuestionIndex;

  void _setLoading(bool v) {
    _isLoading = v;
    notifyListeners();
  }

  // ─── LOAD SUBJECTS ─────────────────────────────────────────

  Future<void> loadSubjects() async {
    _setLoading(true);
    try {
      final result = await ApiService.getSubjects();
      if (result['success'] == true) {
        _subjects = (result['data'] as List)
            .map((s) => SubjectModel.fromJson(s))
            .toList();
      } else {
        _error = result['message'];
      }
    } catch (e) {
      _error = 'Không thể tải môn học';
    }
    _setLoading(false);
  }

  // ─── LOAD EXAMS ────────────────────────────────────────────

  Future<void> loadExams({int? subjectId}) async {
    _setLoading(true);
    try {
      final result = await ApiService.getExams(subjectId: subjectId);
      if (result['success'] == true) {
        _exams = (result['data'] as List)
            .map((e) => ExamModel.fromJson(e))
            .toList();
      } else {
        _error = result['message'];
      }
    } catch (e) {
      _error = 'Không thể tải đề thi';
    }
    _setLoading(false);
  }

  // ─── LOAD QUESTIONS ────────────────────────────────────────

  Future<bool> loadQuestions(int examId) async {
    _setLoading(true);
    try {
      final result = await ApiService.getQuestions(examId);
      if (result['success'] == true) {
        _currentExam = ExamModel.fromJson(result['data']['exam']);
        _questions = (result['data']['questions'] as List)
            .map((q) => QuestionModel.fromJson(q))
            .toList();
        _resetExamState();
        _setLoading(false);
        return true;
      } else {
        _error = result['message'];
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _error = 'Không thể tải câu hỏi';
      _setLoading(false);
      return false;
    }
  }

  // ─── EXAM STATE ────────────────────────────────────────────

  void _resetExamState() {
    _selectedAnswers = {};
    _currentQuestionIndex = 0;
  }

  void selectAnswer(int questionId, int answerId) {
    _selectedAnswers[questionId] = answerId;
    notifyListeners();
  }

  void goToQuestion(int index) {
    if (index >= 0 && index < _questions.length) {
      _currentQuestionIndex = index;
      notifyListeners();
    }
  }

  void nextQuestion() => goToQuestion(_currentQuestionIndex + 1);
  void prevQuestion() => goToQuestion(_currentQuestionIndex - 1);

  int get answeredCount => _selectedAnswers.values.where((v) => v != null).length;
  int get totalQuestions => _questions.length;
  bool get allAnswered => answeredCount == totalQuestions;

  // ─── SUBMIT ────────────────────────────────────────────────

  Future<Map<String, dynamic>?> submitExam(
    int userId, int durationSeconds,
  ) async {
    if (_currentExam == null) return null;

    final answers = _questions.map((q) {
      return {
        'question_id': q.id,
        'selected_answer_id': _selectedAnswers[q.id],
      };
    }).toList();

    try {
      final result = await ApiService.submitExam(
        userId: userId,
        examId: _currentExam!.id,
        durationSeconds: durationSeconds,
        answers: answers,
      );
      return result;
    } catch (e) {
      return null;
    }
  }
}
