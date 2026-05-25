// ============================================================
// FILE: lib/screens/history_screen.dart
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<dynamic> _history = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() { _isLoading = true; _error = null; });
    final userId = context.read<AuthProvider>().user?.id;
    if (userId == null) return;

    try {
      final result = await ApiService.getHistory(userId);
      if (result['success'] == true) {
        setState(() {
          _history  = result['data'] as List;
          _isLoading = false;
        });
      } else {
        setState(() { _error = result['message']; _isLoading = false; });
      }
    } catch (e) {
      setState(() { _error = 'Không thể tải lịch sử'; _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FF),
      appBar: AppBar(
        title: const Text('Lịch Sử Thi'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadHistory,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('😕', style: TextStyle(fontSize: 40)),
                      const SizedBox(height: 12),
                      Text(_error!, style: GoogleFonts.nunito(color: Colors.grey)),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: _loadHistory,
                        child: const Text('Thử lại'),
                      ),
                    ],
                  ),
                )
              : _history.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('📝', style: TextStyle(fontSize: 52)),
                          const SizedBox(height: 16),
                          Text(
                            'Chưa có lịch sử thi',
                            style: GoogleFonts.nunito(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Hãy làm bài thi đầu tiên của bạn!',
                            style: GoogleFonts.nunito(color: Colors.grey[500]),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadHistory,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _history.length,
                        itemBuilder: (context, index) =>
                            _HistoryCard(item: _history[index]),
                      ),
                    ),
    );
  }
}

// ─── History Card ─────────────────────────────────────────────

class _HistoryCard extends StatelessWidget {
  final Map<String, dynamic> item;
  const _HistoryCard({required this.item});

  double get _score => double.tryParse(item['score'].toString()) ?? 0;
  int get _correct  => int.tryParse(item['correct_answers'].toString()) ?? 0;
  int get _total    => int.tryParse(item['total_questions'].toString()) ?? 0;
  int get _duration => int.tryParse(item['duration_seconds'].toString()) ?? 0;

  Color get _scoreColor {
    if (_score >= 8) return const Color(0xFF2E7D32);
    if (_score >= 6) return const Color(0xFF1565C0);
    if (_score >= 5) return Colors.orange;
    return Colors.red;
  }

  Color get _subjectColor {
    final hex = item['subject_color']?.toString() ?? '#1565C0';
    try {
      return Color(int.parse(hex.replaceFirst('#', 'FF'), radix: 16));
    } catch (_) {
      return const Color(0xFF1565C0);
    }
  }

  String get _formattedDate {
    try {
      final dt = DateTime.parse(item['submitted_at'].toString());
      return DateFormat('dd/MM/yyyy HH:mm').format(dt);
    } catch (_) {
      return item['submitted_at']?.toString() ?? '';
    }
  }

  String get _durationText {
    final m = _duration ~/ 60;
    final s = _duration % 60;
    return '${m}p ${s}s';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Score badge
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: _scoreColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _score.toStringAsFixed(1),
                      style: GoogleFonts.nunito(
                        color: _scoreColor,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      '/10',
                      style: GoogleFonts.nunito(
                        color: _scoreColor.withOpacity(0.7),
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 14),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Subject tag
                  Row(
                    children: [
                      Text(
                        item['subject_icon']?.toString() ?? '📚',
                        style: const TextStyle(fontSize: 14),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        item['subject_name']?.toString() ?? '',
                        style: GoogleFonts.nunito(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: _subjectColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  // Exam title
                  Text(
                    item['exam_title']?.toString() ?? '',
                    style: GoogleFonts.nunito(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1A237E),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  // Stats row
                  Row(
                    children: [
                      _Tag(
                        icon: Icons.check_circle_outline,
                        text: '$_correct/$_total đúng',
                        color: Colors.green,
                      ),
                      const SizedBox(width: 8),
                      _Tag(
                        icon: Icons.timer_outlined,
                        text: _durationText,
                        color: Colors.blueGrey,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _formattedDate,
                    style: GoogleFonts.nunito(
                      fontSize: 11,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ),

            // Difficulty chip
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _scoreColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _score >= 8 ? '🌟' : _score >= 6 ? '👍' : '📚',
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  const _Tag({required this.icon, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: color.withOpacity(0.7)),
        const SizedBox(width: 3),
        Text(
          text,
          style: GoogleFonts.nunito(
            fontSize: 12,
            color: Colors.grey[600],
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
