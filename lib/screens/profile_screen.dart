// ============================================================
// FILE: lib/screens/profile_screen.dart
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import 'auth/login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _analysisData;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadAnalysis();
  }

  Future<void> _loadAnalysis() async {
    setState(() { _isLoading = true; _error = null; });
    final userId = context.read<AuthProvider>().user?.id;
    if (userId == null) return;

    try {
      final result = await ApiService.getAnalysis(userId);
      if (result['success'] == true) {
        setState(() {
          _analysisData = result['data'] as Map<String, dynamic>;
          _isLoading = false;
        });
      } else {
        setState(() { _error = result['message']; _isLoading = false; });
      }
    } catch (e) {
      setState(() { _error = 'Không thể tải dữ liệu phân tích'; _isLoading = false; });
    }
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Đăng xuất?',
            style: GoogleFonts.nunito(fontWeight: FontWeight.w800)),
        content: Text('Bạn có chắc muốn đăng xuất không?',
            style: GoogleFonts.nunito()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Hủy', style: GoogleFonts.nunito(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<AuthProvider>().logout();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FF),
      body: CustomScrollView(
        slivers: [
          // Header
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            automaticallyImplyLeading: false,
            backgroundColor: const Color(0xFF1565C0),
            actions: [
              IconButton(
                icon: const Icon(Icons.logout, color: Colors.white),
                onPressed: _logout,
                tooltip: 'Đăng xuất',
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF0D47A1), Color(0xFF42A5F5)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Avatar
                      CircleAvatar(
                        radius: 42,
                        backgroundColor: Colors.white.withOpacity(0.3),
                        child: Text(
                          (user?.name ?? 'A')[0].toUpperCase(),
                          style: GoogleFonts.nunito(
                            color: Colors.white,
                            fontSize: 36,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        user?.name ?? '',
                        style: GoogleFonts.nunito(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        user?.email ?? '',
                        style: GoogleFonts.nunito(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Nội dung
          if (_isLoading)
            const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_error != null)
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_error!, style: GoogleFonts.nunito(color: Colors.grey)),
                    const SizedBox(height: 12),
                    ElevatedButton(
                        onPressed: _loadAnalysis,
                        child: const Text('Thử lại')),
                  ],
                ),
              ),
            )
          else if (_analysisData != null)
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Tổng quan
                  _SectionTitle(title: '📊 Tổng quan'),
                  const SizedBox(height: 12),
                  _OverviewCards(overview: _analysisData!['overview'] ?? {}),
                  const SizedBox(height: 24),

                  // Phân tích theo chủ đề
                  _SectionTitle(title: '🧠 Phân tích kiến thức'),
                  const SizedBox(height: 12),
                  _AnalysisMessage(message: _analysisData!['message']?.toString() ?? ''),
                  const SizedBox(height: 12),

                  // Topics yếu
                  if ((_analysisData!['weak_topics'] as List?)?.isNotEmpty == true) ...[
                    _TopicSection(
                      title: '⚠️ Cần ôn luyện',
                      topics: (_analysisData!['weak_topics'] as List)
                          .map((e) => e.toString()).toList(),
                      color: Colors.orange,
                      icon: Icons.trending_down,
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Topics mạnh
                  if ((_analysisData!['strong_topics'] as List?)?.isNotEmpty == true) ...[
                    _TopicSection(
                      title: '💪 Đã nắm vững',
                      topics: (_analysisData!['strong_topics'] as List)
                          .map((e) => e.toString()).toList(),
                      color: Colors.green,
                      icon: Icons.trending_up,
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Chi tiết từng chủ đề
                  if ((_analysisData!['topic_stats'] as List?)?.isNotEmpty == true) ...[
                    _SectionTitle(title: '📋 Chi tiết theo chủ đề'),
                    const SizedBox(height: 12),
                    ...((_analysisData!['topic_stats'] as List)).map(
                      (topic) => _TopicStatRow(topicData: topic as Map<String, dynamic>),
                    ),
                  ],

                  const SizedBox(height: 32),
                ]),
              ),
            ),
        ],
      ),
    );
  }
}

// ─── Overview cards ──────────────────────────────────────────

class _OverviewCards extends StatelessWidget {
  final Map<String, dynamic> overview;
  const _OverviewCards({required this.overview});

  @override
  Widget build(BuildContext context) {
    final totalExams = int.tryParse(overview['total_exams'].toString()) ?? 0;
    final avgScore   = double.tryParse(overview['avg_score'].toString()) ?? 0;
    final bestScore  = double.tryParse(overview['best_score'].toString()) ?? 0;

    return Row(
      children: [
        Expanded(child: _OverviewCard(
          icon: '🏆',
          label: 'Số đề đã thi',
          value: '$totalExams',
          color: const Color(0xFF1565C0),
        )),
        const SizedBox(width: 10),
        Expanded(child: _OverviewCard(
          icon: '📈',
          label: 'Điểm TB',
          value: avgScore.toStringAsFixed(1),
          color: const Color(0xFF00838F),
        )),
        const SizedBox(width: 10),
        Expanded(child: _OverviewCard(
          icon: '⭐',
          label: 'Điểm cao nhất',
          value: bestScore.toStringAsFixed(1),
          color: const Color(0xFF2E7D32),
        )),
      ],
    );
  }
}

class _OverviewCard extends StatelessWidget {
  final String icon, label, value;
  final Color color;
  const _OverviewCard({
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
          Text(icon, style: const TextStyle(fontSize: 24)),
          const SizedBox(height: 6),
          Text(
            value,
            style: GoogleFonts.nunito(
              fontWeight: FontWeight.w900,
              fontSize: 20,
              color: color,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.nunito(fontSize: 11, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ─── Analysis message ────────────────────────────────────────

class _AnalysisMessage extends StatelessWidget {
  final String message;
  const _AnalysisMessage({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFE3F2FD),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF90CAF9)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('💡', style: TextStyle(fontSize: 20)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: GoogleFonts.nunito(
                color: const Color(0xFF0D47A1),
                fontWeight: FontWeight.w600,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Topic section ───────────────────────────────────────────

class _TopicSection extends StatelessWidget {
  final String title;
  final List<String> topics;
  final Color color;
  final IconData icon;

  const _TopicSection({
    required this.title,
    required this.topics,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 6),
              Text(
                title,
                style: GoogleFonts.nunito(
                  fontWeight: FontWeight.w800,
                  color: color,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: topics.map((topic) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                topic,
                style: GoogleFonts.nunito(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: color.withOpacity(0.9),
                ),
              ),
            )).toList(),
          ),
        ],
      ),
    );
  }
}

// ─── Topic stat row ──────────────────────────────────────────

class _TopicStatRow extends StatelessWidget {
  final Map<String, dynamic> topicData;
  const _TopicStatRow({required this.topicData});

  double get _accuracy =>
      double.tryParse(topicData['accuracy_percent'].toString()) ?? 0;

  Color get _color {
    if (_accuracy >= 80) return Colors.green;
    if (_accuracy >= 60) return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  topicData['topic']?.toString() ?? '',
                  style: GoogleFonts.nunito(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: const Color(0xFF263238),
                  ),
                ),
              ),
              Text(
                '${_accuracy.toStringAsFixed(0)}%',
                style: GoogleFonts.nunito(
                  fontWeight: FontWeight.w800,
                  color: _color,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: _accuracy / 100,
              minHeight: 6,
              backgroundColor: _color.withOpacity(0.15),
              valueColor: AlwaysStoppedAnimation<Color>(_color),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${topicData['correct_count']}/${topicData['total_attempts']} câu đúng',
            style: GoogleFonts.nunito(fontSize: 12, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }
}

// ─── Section title helper ────────────────────────────────────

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
