// ============================================================
// FILE: lib/screens/exam_screen.dart
// ============================================================

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/models.dart';
import '../providers/auth_provider.dart';
import '../providers/exam_provider.dart';
import 'result_screen.dart';

class ExamScreen extends StatefulWidget {
  final ExamModel exam;
  const ExamScreen({super.key, required this.exam});

  @override
  State<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends State<ExamScreen> {
  late Timer _timer;
  int _secondsLeft = 0;
  int _elapsedSeconds = 0;
  bool _isLoading = true;
  bool _isSubmitting = false;
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _secondsLeft = widget.exam.durationMinutes * 60;
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    final ok = await context.read<ExamProvider>().loadQuestions(widget.exam.id);
    if (!ok || !mounted) return;
    setState(() => _isLoading = false);
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) { t.cancel(); return; }
      setState(() {
        _elapsedSeconds++;
        if (_secondsLeft > 0) {
          _secondsLeft--;
        } else {
          t.cancel();
          _submitExam(autoSubmit: true);
        }
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _pageController.dispose();
    super.dispose();
  }

  // ─── Timer color ─────────────────────────────────────────
  Color get _timerColor {
    if (_secondsLeft > 120) return const Color(0xFF1565C0);
    if (_secondsLeft > 60)  return Colors.orange;
    return Colors.red;
  }

  String get _timerText {
    final m = _secondsLeft ~/ 60;
    final s = _secondsLeft % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  // ─── Submit ──────────────────────────────────────────────
  Future<void> _submitExam({bool autoSubmit = false}) async {
    if (_isSubmitting) return;

    final examProv = context.read<ExamProvider>();
    if (!autoSubmit && !examProv.allAnswered) {
      final unanswered = examProv.totalQuestions - examProv.answeredCount;
      final confirm = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('Nộp bài?',
              style: GoogleFonts.nunito(fontWeight: FontWeight.w800)),
          content: Text(
            'Bạn còn $unanswered câu chưa trả lời. Vẫn muốn nộp?',
            style: GoogleFonts.nunito(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text('Làm tiếp',
                  style: GoogleFonts.nunito(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Nộp bài'),
            ),
          ],
        ),
      );
      if (confirm != true) return;
    }

    setState(() => _isSubmitting = true);
    _timer.cancel();

    final userId = context.read<AuthProvider>().user!.id;
    final result = await examProv.submitExam(userId, _elapsedSeconds);

    if (!mounted) return;

    if (result != null && result['success'] == true) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ResultScreen(
            resultData: result['data'],
            exam: widget.exam,
          ),
        ),
      );
    } else {
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lỗi nộp bài, vui lòng thử lại'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final examProv = context.watch<ExamProvider>();

    return WillPopScope(
      onWillPop: () async {
        final exit = await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Text('Thoát bài thi?',
                style: GoogleFonts.nunito(fontWeight: FontWeight.w800)),
            content: Text(
              'Bài làm sẽ không được lưu nếu thoát.',
              style: GoogleFonts.nunito(),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text('Ở lại', style: GoogleFonts.nunito(color: Colors.grey)),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: const Text('Thoát'),
              ),
            ],
          ),
        );
        return exit ?? false;
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F8FF),
        appBar: AppBar(
          title: Text(
            widget.exam.title,
            style: GoogleFonts.nunito(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          backgroundColor: const Color(0xFF1565C0),
          leading: IconButton(
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: () => Navigator.maybePop(context),
          ),
          actions: [
            // Đồng hồ đếm ngược
            Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _timerColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withOpacity(0.5)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.timer, color: Colors.white, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    _timerText,
                    style: GoogleFonts.nunito(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _isSubmitting
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: 16),
                        Text('Đang nộp bài...', style: GoogleFonts.nunito()),
                      ],
                    ),
                  )
                : Column(
                    children: [
                      // Progress bar + số câu
                      _ProgressHeader(
                        current: examProv.currentQuestionIndex,
                        total: examProv.totalQuestions,
                        answered: examProv.answeredCount,
                      ),

                      // Danh sách câu hỏi (PageView)
                      Expanded(
                        child: PageView.builder(
                          controller: _pageController,
                          onPageChanged: (i) => examProv.goToQuestion(i),
                          itemCount: examProv.questions.length,
                          itemBuilder: (context, index) {
                            final question = examProv.questions[index];
                            final selectedId =
                                examProv.selectedAnswers[question.id];
                            return _QuestionPage(
                              question: question,
                              questionNumber: index + 1,
                              selectedAnswerId: selectedId,
                              onAnswerSelected: (answerId) {
                                examProv.selectAnswer(question.id, answerId);
                              },
                            );
                          },
                        ),
                      ),

                      // Navigation buttons
                      _NavBar(
                        onPrev: examProv.currentQuestionIndex > 0
                            ? () {
                                examProv.prevQuestion();
                                _pageController.previousPage(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                );
                              }
                            : null,
                        onNext: examProv.currentQuestionIndex <
                                examProv.totalQuestions - 1
                            ? () {
                                examProv.nextQuestion();
                                _pageController.nextPage(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                );
                              }
                            : null,
                        onSubmit: () => _submitExam(),
                        isLastQuestion: examProv.currentQuestionIndex ==
                            examProv.totalQuestions - 1,
                      ),
                    ],
                  ),
      ),
    );
  }
}

// ─── Progress Header ─────────────────────────────────────────

class _ProgressHeader extends StatelessWidget {
  final int current;
  final int total;
  final int answered;
  const _ProgressHeader(
      {required this.current, required this.total, required this.answered});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Câu ${current + 1} / $total',
                style: GoogleFonts.nunito(
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1565C0),
                ),
              ),
              Text(
                'Đã trả lời: $answered/$total',
                style: GoogleFonts.nunito(
                  fontSize: 13,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: total > 0 ? (current + 1) / total : 0,
              minHeight: 6,
              backgroundColor: const Color(0xFFE3F2FD),
              valueColor:
                  const AlwaysStoppedAnimation<Color>(Color(0xFF1565C0)),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Question Page ───────────────────────────────────────────

class _QuestionPage extends StatelessWidget {
  final QuestionModel question;
  final int questionNumber;
  final int? selectedAnswerId;
  final ValueChanged<int> onAnswerSelected;

  const _QuestionPage({
    required this.question,
    required this.questionNumber,
    required this.selectedAnswerId,
    required this.onAnswerSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Topic tag
          if (question.topic != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFE3F2FD),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '📌 ${question.topic}',
                style: GoogleFonts.nunito(
                  fontSize: 12,
                  color: const Color(0xFF1565C0),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          const SizedBox(height: 12),

          // Câu hỏi
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1565C0),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          '$questionNumber',
                          style: GoogleFonts.nunito(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        question.content,
                        style: GoogleFonts.nunito(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF1A237E),
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Đáp án
          ...question.answers.asMap().entries.map((entry) {
            final index  = entry.key;
            final answer = entry.value;
            final isSelected = selectedAnswerId == answer.id;
            final labels = ['A', 'B', 'C', 'D'];

            return GestureDetector(
              onTap: () => onAnswerSelected(answer.id),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFF1565C0)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFF1565C0)
                        : const Color(0xFFBBDEFB),
                    width: isSelected ? 2 : 1.5,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: const Color(0xFF1565C0).withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          )
                        ]
                      : [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          )
                        ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.white.withOpacity(0.25)
                            : const Color(0xFFE3F2FD),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          index < labels.length ? labels[index] : '?',
                          style: GoogleFonts.nunito(
                            fontWeight: FontWeight.w800,
                            color: isSelected
                                ? Colors.white
                                : const Color(0xFF1565C0),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        answer.content,
                        style: GoogleFonts.nunito(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: isSelected ? Colors.white : const Color(0xFF263238),
                        ),
                      ),
                    ),
                    if (isSelected)
                      const Icon(Icons.check_circle,
                          color: Colors.white, size: 20),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

// ─── Navigation Bar ──────────────────────────────────────────

class _NavBar extends StatelessWidget {
  final VoidCallback? onPrev;
  final VoidCallback? onNext;
  final VoidCallback onSubmit;
  final bool isLastQuestion;

  const _NavBar({
    this.onPrev,
    this.onNext,
    required this.onSubmit,
    required this.isLastQuestion,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      child: Row(
        children: [
          // Prev
          if (onPrev != null)
            OutlinedButton.icon(
              onPressed: onPrev,
              icon: const Icon(Icons.arrow_back_ios, size: 16),
              label: const Text('Trước'),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFF1565C0)),
                foregroundColor: const Color(0xFF1565C0),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            )
          else
            const SizedBox(width: 100),

          const Spacer(),

          // Submit (nếu là câu cuối)
          if (isLastQuestion)
            ElevatedButton.icon(
              onPressed: onSubmit,
              icon: const Icon(Icons.send, size: 16),
              label: const Text('Nộp bài'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2E7D32),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            )
          else if (onNext != null)
            ElevatedButton.icon(
              onPressed: onNext,
              icon: const Icon(Icons.arrow_forward_ios, size: 16),
              label: const Text('Tiếp'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
        ],
      ),
    );
  }
}
