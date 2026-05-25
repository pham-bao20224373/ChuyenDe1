// ============================================================
// FILE: lib/screens/result_screen.dart
// ============================================================

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../models/models.dart';
import 'home_screen.dart';

class ResultScreen extends StatelessWidget {
  final Map<String, dynamic> resultData;
  final ExamModel exam;

  const ResultScreen({
    super.key,
    required this.resultData,
    required this.exam,
  });

  double get _score => double.tryParse(resultData['score'].toString()) ?? 0;
  int get _total    => int.tryParse(resultData['total_questions'].toString()) ?? 0;
  int get _correct  => int.tryParse(resultData['correct_answers'].toString()) ?? 0;
  int get _wrong    => int.tryParse(resultData['wrong_answers'].toString()) ?? 0;
  int get _duration => int.tryParse(resultData['duration_seconds'].toString()) ?? 0;
  String get _feedback => resultData['feedback']?.toString() ?? '';
  List<String> get _weakTopics {
    final raw = resultData['weak_topics'];
    if (raw is List) return raw.map((e) => e.toString()).toList();
    return [];
  }

  Color get _scoreColor {
    if (_score >= 8) return const Color(0xFF2E7D32);
    if (_score >= 6) return const Color(0xFF1565C0);
    if (_score >= 5) return Colors.orange;
    return Colors.red;
  }

  String get _scoreEmoji {
    if (_score >= 9) return '🌟';
    if (_score >= 8) return '🎉';
    if (_score >= 7) return '👍';
    if (_score >= 5) return '📚';
    return '💪';
  }

  String get _durationText {
    final m = _duration ~/ 60;
    final s = _duration % 60;
    return '${m}p ${s}s';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FF),
      body: CustomScrollView(
        slivers: [
          // Header
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            automaticallyImplyLeading: false,
            backgroundColor: _scoreColor,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      _scoreColor,
                      _scoreColor.withOpacity(0.7),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(_scoreEmoji,
                          style: const TextStyle(fontSize: 52)),
                      const SizedBox(height: 8),
                      Text(
                        'Kết Quả Bài Thi',
                        style: GoogleFonts.nunito(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Vòng tròn điểm
                      CircularPercentIndicator(
                        radius: 70,
                        lineWidth: 10,
                        percent: _score / 10,
                        center: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _score.toStringAsFixed(1),
                              style: GoogleFonts.nunito(
                                color: Colors.white,
                                fontSize: 32,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              '/ 10',
                              style: GoogleFonts.nunito(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        progressColor: Colors.white,
                        backgroundColor: Colors.white.withOpacity(0.2),
                        circularStrokeCap: CircularStrokeCap.round,
                        animation: true,
                        animationDuration: 1000,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Thống kê
                _SectionTitle(title: '📊 Thống kê'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        icon: Icons.check_circle_outline,
                        label: 'Đúng',
                        value: '$_correct câu',
                        color: const Color(0xFF2E7D32),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StatCard(
                        icon: Icons.cancel_outlined,
                        label: 'Sai',
                        value: '$_wrong câu',
                        color: Colors.red,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StatCard(
                        icon: Icons.timer_outlined,
                        label: 'Thời gian',
                        value: _durationText,
                        color: const Color(0xFF1565C0),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Nhận xét
                _SectionTitle(title: '💬 Nhận xét'),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: _scoreColor.withOpacity(0.3), width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      )
                    ],
                  ),
                  child: Text(
                    _feedback,
                    style: GoogleFonts.nunito(
                      fontSize: 15,
                      height: 1.6,
                      color: const Color(0xFF263238),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Phần kiến thức yếu
                if (_weakTopics.isNotEmpty) ...[
                  _SectionTitle(title: '⚠️ Cần ôn luyện thêm'),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF3E0),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: Colors.orange.withOpacity(0.4), width: 1.5),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bạn còn yếu ở những phần sau:',
                          style: GoogleFonts.nunito(
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFFE65100),
                          ),
                        ),
                        const SizedBox(height: 10),
                        ..._weakTopics.map(
                          (topic) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              children: [
                                const Icon(Icons.arrow_right,
                                    color: Colors.orange, size: 20),
                                const SizedBox(width: 6),
                                Text(
                                  topic,
                                  style: GoogleFonts.nunito(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF5D4037),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '💡 Hãy xem lại lý thuyết và làm thêm bài tập về những phần này.',
                          style: GoogleFonts.nunito(
                            fontSize: 13,
                            color: Colors.orange[800],
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],

                // Nếu làm tốt
                if (_weakTopics.isEmpty && _score >= 8) ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E9),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: Colors.green.withOpacity(0.4), width: 1.5),
                    ),
                    child: Row(
                      children: [
                        const Text('🎯', style: TextStyle(fontSize: 28)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Xuất sắc! Bạn đã nắm vững kiến thức ở đề này. Hãy thử đề khó hơn!',
                            style: GoogleFonts.nunito(
                              color: const Color(0xFF1B5E20),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],

                // Buttons
                ElevatedButton.icon(
                  onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const HomeScreen()),
                    (route) => false,
                  ),
                  icon: const Icon(Icons.home),
                  label: const Text('Về Trang Chủ'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.replay),
                  label: const Text('Làm lại'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                    side: const BorderSide(color: Color(0xFF1565C0)),
                    foregroundColor: const Color(0xFF1565C0),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                ),
                const SizedBox(height: 32),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: GoogleFonts.nunito(
        fontSize: 16,
        fontWeight: FontWeight.w800,
        color: const Color(0xFF1A237E),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          )
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(height: 6),
          Text(
            value,
            style: GoogleFonts.nunito(
              fontWeight: FontWeight.w800,
              fontSize: 15,
              color: color,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.nunito(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
}
