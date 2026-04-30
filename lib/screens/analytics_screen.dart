import 'package:data_command_center/constants.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart' hide TextDirection;

import 'package:file_saver/file_saver.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:excel/excel.dart' as xl;
import 'package:file_saver/file_saver.dart';
import 'dart:collection';
import 'dart:typed_data';

class AnalyticsScreen extends StatefulWidget {
  final Map<String, dynamic> formData;
  final String formId;
  const AnalyticsScreen({super.key, required this.formData, required this.formId});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> with TickerProviderStateMixin {
  late TabController _tabCtrl;

  late final List _filledForms;
  late final int filledCount;
  late final int? target;
  late final int remainingCount;
  late final double completionPct;
  late final List _sections;
  late final int totalQuestions;
  late final bool isActive, isLive, isPublished;
  late final List<_QuestionStat> questionStats;
  Map<String, String> _userIdToName = {};
  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
    // length stays 4: Overview | Overall Analysis | Questions | Submissions
    _filledForms  = (widget.formData['filledForms'] as List?) ?? [];
    filledCount   = _filledForms.length;
    target        = widget.formData['noOfCount'] as int?;
    remainingCount = target != null ? (target! - filledCount).clamp(0, target!) : 0;
    completionPct  = target != null && target! > 0
        ? (filledCount / target! * 100).clamp(0.0, 100.0) : 0;
    _sections   = (widget.formData['sections'] as List?) ?? [];
    isActive    = widget.formData['isActive']    ?? false;
    isLive      = widget.formData['isLive']       ?? false;
    isPublished = widget.formData['isPublished'] ?? false;
    _fetchUserNames();
    int tq = 0;
    final List<_QuestionStat> qs = [];
    for (final s in _sections) {
      for (final p in (s['pages'] as List?) ?? []) {
        for (final q in (p['questions'] as List?) ?? []) {
          tq++;
          final qId    = q['questionId'] ?? q['id'] ?? '';
          final qLabel = q['label'] ?? q['text'] ?? 'Question $tq';
          final qType  = (q['type'] ?? 'text').toString().toLowerCase();
          final List<String> answers = [];
          for (final f in _filledForms) {
            for (final r in (f['answers'] as List?) ?? []) {
              if (r['questionId'] == qId) {
                final a = r['answer']?.toString() ?? '';
                if (a.isNotEmpty) answers.add(a);
              }
            }
          }
          final freq = <String, int>{};
          for (final a in answers) { freq[a] = (freq[a] ?? 0) + 1; }
          qs.add(_QuestionStat(id: qId, label: qLabel, type: qType, answers: answers,
              frequency: freq, responseRate: filledCount > 0 ? answers.length / filledCount : 0));
        }
      }
    }
    totalQuestions = tq;
    questionStats  = qs;
  }

  @override
  void dispose() { _tabCtrl.dispose(); super.dispose(); }
  Future<void> _fetchUserNames() async {
    final Set<String> ids = {};
    for (final f in _filledForms) {
      final uid = (f['userId'] ?? '').toString().trim();
      if (uid.isNotEmpty && uid.toLowerCase() != 'unknown') ids.add(uid);
    }
    if (ids.isEmpty) return;

    final Map<String, String> nameMap = {};
    final idList = ids.toList();
    for (int i = 0; i < idList.length; i += 10) {
      final batch = idList.sublist(i, (i + 10).clamp(0, idList.length));
      final snap = await FirebaseFirestore.instance
          .collection('users')
          .where(FieldPath.documentId, whereIn: batch)
          .get();
      for (final doc in snap.docs) {
        final data = doc.data();
        final firstName = (data['firstName'] ?? '').toString().trim();
        final lastName  = (data['lastName']  ?? '').toString().trim();
        final fullName  = [firstName, lastName]
            .where((s) => s.isNotEmpty)
            .join(' ');
        nameMap[doc.id] = fullName.isNotEmpty ? fullName : doc.id;
      }
    }

    if (mounted) setState(() => _userIdToName = nameMap);
  }  Map<String, int> get _monthlyTrend {
    const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    final trend = <String, int>{};
    for (final f in _filledForms) {
      DateTime? dt;
      try {
        final ts = f['submittedAt'];
        if (ts is Map && ts['_seconds'] != null) {
          dt = DateTime.fromMillisecondsSinceEpoch((ts['_seconds'] as int) * 1000);
        } else if (ts != null) { dt = DateTime.tryParse(ts.toString()); }
      } catch (_) {}
      if (dt != null) {
        final key = '${months[dt.month - 1]} ${dt.year}';
        trend[key] = (trend[key] ?? 0) + 1;
      }
    }
    return trend;
  }

  Map<String, int> get _userSubmissions {
    final users = <String, int>{};
    int liveCounter = 0;
    for (final f in _filledForms) {
      final uid = (f['userId'] ?? '').toString().trim();
      final isLiveUser = uid.isEmpty || uid.toLowerCase() == 'unknown';
      String displayName;
      if (isLiveUser) {
        liveCounter++;
        displayName = 'Live #$liveCounter';
      } else {
        // First check resolved names from Firestore, then fallback
        final resolvedName = _userIdToName[uid] ?? '';
        final inlineName = (f['username'] ?? f['name'] ?? '').toString().trim();
        displayName = resolvedName.isNotEmpty
            ? resolvedName
            : inlineName.isNotEmpty
            ? inlineName
            : (uid.length > 10 ? '${uid.substring(0, 10)}…' : uid);
      }
      users[displayName] = (users[displayName] ?? 0) + 1;
    }
    return users;
  }

  List<int> get _dayOfWeekCounts {
    final counts = List.filled(7, 0);
    for (final f in _filledForms) {
      DateTime? dt;
      try {
        final ts = f['submittedAt'];
        if (ts is Map && ts['_seconds'] != null) {
          dt = DateTime.fromMillisecondsSinceEpoch((ts['_seconds'] as int) * 1000);
        } else if (ts != null) { dt = DateTime.tryParse(ts.toString()); }
      } catch (_) {}
      if (dt != null) counts[dt.weekday % 7]++;
    }
    return counts;
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 768;
    return Scaffold(
      backgroundColor: const Color(0xFF040E18),
      body: Column(children: [
        _buildHeader(isMobile),
        Container(
          color: const Color(0xFF071220),
          child: TabBar(
            controller: _tabCtrl,
            isScrollable: true,
            indicatorColor: AppColors.accent,
            indicatorWeight: 3,
            labelColor: AppColors.accentLight,
            unselectedLabelColor: Colors.white38,
            labelStyle: GoogleFonts.outfit(fontWeight: FontWeight.w600, fontSize: 14),
            unselectedLabelStyle: GoogleFonts.outfit(fontSize: 14),
            tabs: const [
              Tab(icon: Icon(Icons.dashboard_rounded, size: 16), text: 'Overview'),
              Tab(icon: Icon(Icons.analytics_rounded, size: 16), text: 'Overall Analysis'),
              Tab(icon: Icon(Icons.people_rounded, size: 16), text: 'Submissions'),
            ],
          ),
        ),
        Expanded(child: TabBarView(controller: _tabCtrl, children: [
          _OverviewTab(screen: this),
          _OverallAnalysisTab(screen: this),
          _SubmissionsTab(screen: this),
        ])),
      ]),
    );
  }

  Widget _buildHeader(bool isMobile) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
      padding: EdgeInsets.fromLTRB(isMobile ? 16 : 28, 48, isMobile ? 16 : 28, 20),
      child: SafeArea(bottom: false, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          MouseRegion(cursor: SystemMouseCursors.click, child: GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.12), borderRadius: BorderRadius.circular(8)),
              child: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 20),
            ),
          )),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Survey Analytics', style: GoogleFonts.outfit(fontSize: 11, color: Colors.white38, letterSpacing: 2)),
            Text(widget.formData['title'] ?? 'Untitled Form',
                style: GoogleFonts.outfit(fontSize: isMobile ? 17 : 22, fontWeight: FontWeight.w800, color: Colors.white),
                overflow: TextOverflow.ellipsis),
          ])),
          if (!isMobile) ...[
            _StatusPill(label: isLive ? 'LIVE' : isPublished ? 'PUBLISHED' : 'DRAFT',
                color: isLive ? AppColors.success : isPublished ? AppColors.accent : AppColors.accentGold),
            const SizedBox(width: 8),
            _StatusPill(label: isActive ? 'ACTIVE' : 'INACTIVE',
                color: isActive ? AppColors.accentLight : AppColors.mediumGray),
          ],
        ]),
        const SizedBox(height: 16),
        Wrap(spacing: 8, runSpacing: 8, children: [
          _QuickPill(icon: Icons.how_to_vote_rounded, value: '$filledCount', label: 'Responses', color: AppColors.success),
          _QuickPill(icon: Icons.flag_rounded, value: target?.toString() ?? '∞', label: 'Target', color: AppColors.accentGold),
          _QuickPill(icon: Icons.quiz_rounded, value: '$totalQuestions', label: 'Questions', color: AppColors.accent),
          _QuickPill(icon: Icons.donut_large_rounded, value: '${completionPct.toInt()}%', label: 'Complete', color: AppColors.primaryLight),
        ]),
      ]).animate().fadeIn(duration: 400.ms)),
    );
  }
}

// ── Tabs ──────────────────────────────────────────────────────────────────────
class _OverviewTab extends StatelessWidget {
  final _AnalyticsScreenState screen;
  const _OverviewTab({required this.screen});
  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;
    final s = screen;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(children: [
        GridView.count(
          shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: isDesktop ? 4 : 2,
          crossAxisSpacing: 14, mainAxisSpacing: 14,
          childAspectRatio: isDesktop ? 1.55 : 1.3,
          children: [
            _KpiCard(icon: Icons.how_to_vote_rounded, value: '${s.filledCount}', label: 'Total Responses',
                color: AppColors.success, suffix: s.target != null ? '/ ${s.target}' : null)
                .animate().fadeIn(delay: 50.ms).scale(begin: const Offset(0.88,0.88), curve: Curves.elasticOut),
            _KpiCard(icon: Icons.hourglass_bottom_rounded, value: '${s.remainingCount}', label: 'Remaining',
                color: AppColors.accentGold)
                .animate().fadeIn(delay: 100.ms).scale(begin: const Offset(0.88,0.88), curve: Curves.elasticOut),
            _KpiCard(icon: Icons.quiz_rounded, value: '${s.totalQuestions}', label: 'Questions',
                color: AppColors.accent)
                .animate().fadeIn(delay: 150.ms).scale(begin: const Offset(0.88,0.88), curve: Curves.elasticOut),
            _KpiCard(icon: Icons.layers_rounded, value: '${s._sections.length}', label: 'Sections',
                color: AppColors.primaryLight)
                .animate().fadeIn(delay: 200.ms).scale(begin: const Offset(0.88,0.88), curve: Curves.elasticOut),
          ],
        ),
        const SizedBox(height: 22),
        if (isDesktop)
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(flex: 4, child: _CompletionGauge(pct: s.completionPct, filled: s.filledCount, target: s.target)),
            const SizedBox(width: 18),
            Expanded(flex: 6, child: _StatusBreakdownCard(screen: s)),
          ]).animate().fadeIn(delay: 250.ms).slideY(begin: 0.06)
        else Column(children: [
          _CompletionGauge(pct: s.completionPct, filled: s.filledCount, target: s.target),
          const SizedBox(height: 14),
          _StatusBreakdownCard(screen: s),
        ]).animate().fadeIn(delay: 250.ms),
        const SizedBox(height: 22),
        _DarkCard(title: 'Questions per Section', icon: Icons.bar_chart_rounded,
            child: _HorizBarChart(sections: s._sections))
            .animate().fadeIn(delay: 350.ms).slideY(begin: 0.06),
      ]),
    );
  }
}

// ── Overall Analysis Tab ──────────────────────────────────────────────────────
class _OverallAnalysisTab extends StatelessWidget {
  final _AnalyticsScreenState screen;
  const _OverallAnalysisTab({required this.screen});

  @override
  Widget build(BuildContext context) {
    final s = screen;
    const choiceTypes = ['radio', 'dropdown', 'checkbox'];
    const ratingTypes = ['rating'];
    const allowedTypes = [...choiceTypes, ...ratingTypes];

    final List<Map<String, dynamic>> summaries = [];
    for (final q in s.questionStats) {
      final t = q.type.toLowerCase();
      if (!allowedTypes.contains(t)) continue;
      if (q.answers.isEmpty) continue;

      if (choiceTypes.contains(t) && q.frequency.isNotEmpty) {
        final top = q.frequency.entries.reduce((a, b) => a.value >= b.value ? a : b);
        final pct = top.value / q.answers.length;
        summaries.add({'label': q.label, 'type': t, 'topAnswer': top.key, 'pct': pct, 'isRating': false});
      } else if (ratingTypes.contains(t)) {
        final nums = q.answers.map((a) => double.tryParse(a)).whereType<double>().toList();
        if (nums.isNotEmpty) {
          final avg = nums.reduce((a, b) => a + b) / nums.length;
          final maxNum = nums.reduce((a, b) => a > b ? a : b);
          final pct = maxNum > 0 ? (avg / maxNum).clamp(0.0, 1.0) : 0.0;
          summaries.add({'label': q.label, 'type': t, 'topAnswer': avg.toStringAsFixed(1), 'pct': pct, 'isRating': true});
        }
      }
    }

    final colors = [
      AppColors.accent, AppColors.success, AppColors.accentGold,
      AppColors.primaryLight, AppColors.error, AppColors.accentLight,
    ];

    // All questions for full analysis (only choice types)
    final analysisQuestions = s.questionStats
        .where((q) => allowedTypes.contains(q.type.toLowerCase()) && q.answers.isNotEmpty)
        .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        // ── Overall Analysis Header ──────────────────────────────────────────
        Text('Overall Analysis', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
        const SizedBox(height: 6),
        Text('Top response per question across all ${s.filledCount} submissions',
            style: GoogleFonts.outfit(fontSize: 12, color: Colors.white38)),
        const SizedBox(height: 20),

        // ── Summary Circles ──────────────────────────────────────────────────
        if (summaries.isNotEmpty)
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: summaries.asMap().entries.map((e) {
              final item = e.value;
              final color = colors[e.key % colors.length];
              final pct = (item['pct'] as double).clamp(0.0, 1.0);
              final isRating = item['isRating'] == true;
              final label = (item['label'] as String);
              final shortLabel = label.length > 20 ? '${label.substring(0, 18)}…' : label;
              final topAnswer = (item['topAnswer'] as String);
              final shortAnswer = topAnswer.length > 14 ? '${topAnswer.substring(0, 12)}…' : topAnswer;

              return Container(
                width: 130,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.04),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: color.withOpacity(0.2)),
                ),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Stack(alignment: Alignment.center, children: [
                    SizedBox(width: 72, height: 72, child: CircularProgressIndicator(
                      value: pct, strokeWidth: 7,
                      backgroundColor: Colors.white.withOpacity(0.06),
                      valueColor: AlwaysStoppedAnimation<Color>(color),
                    )),
                    Column(mainAxisSize: MainAxisSize.min, children: [
                      if (isRating)
                        Row(mainAxisSize: MainAxisSize.min, children: [
                          const Icon(Icons.star_rounded, color: Colors.amber, size: 12),
                          const SizedBox(width: 2),
                          Text(topAnswer, style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w800, color: color)),
                        ])
                      else
                        Text('${(pct * 100).toInt()}%', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w800, color: color)),
                    ]),
                  ]),
                  const SizedBox(height: 10),
                  Text(shortLabel, textAlign: TextAlign.center,
                      style: GoogleFonts.outfit(fontSize: 10, color: Colors.white54), maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(5)),
                    child: Text('($shortAnswer)', textAlign: TextAlign.center,
                        style: GoogleFonts.outfit(fontSize: 9, fontWeight: FontWeight.w600, color: color),
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                ]),
              ).animate().fadeIn(delay: (e.key * 40).ms).scale(begin: const Offset(0.85, 0.85), curve: Curves.elasticOut);
            }).toList(),
          ),

        const SizedBox(height: 28),



        // ── Question Analysis ────────────────────────────────────────────────
        Text('Question Analysis', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
        const SizedBox(height: 6),
        Text('Full answer breakdown for all choice & rating questions',
            style: GoogleFonts.outfit(fontSize: 12, color: Colors.white38)),
        const SizedBox(height: 16),

        if (analysisQuestions.isEmpty)
          const _EmptyState(message: 'No choice or rating questions found.')
        else
          ...analysisQuestions.asMap().entries.map((e) {
            final q = e.value;
            final qColors = [AppColors.accent, AppColors.success, AppColors.accentGold, AppColors.primaryLight, AppColors.error, AppColors.accentLight];
            final isChoice = choiceTypes.contains(q.type.toLowerCase());

            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.04),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withOpacity(0.07)),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                // Question header
                Row(children: [
                  Expanded(child: Text(q.label,
                      style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white))),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text('${q.answers.length} responses',
                        style: GoogleFonts.outfit(fontSize: 10, color: Colors.white38)),
                  ),
                ]),
                const SizedBox(height: 16),

                // Answer bars
                if (isChoice && q.frequency.isNotEmpty) ...[
                  ...(() {
                    final sorted = q.frequency.entries.toList()
                      ..sort((a, b) => b.value.compareTo(a.value));
                    return sorted.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final ans = entry.value;
                      final ratio = q.answers.isEmpty ? 0.0 : ans.value / q.answers.length;
                      final color = qColors[idx % qColors.length];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(children: [
                          Container(width: 10, height: 10, margin: const EdgeInsets.only(right: 8, top: 2),
                              decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Row(children: [
                              Expanded(child: Text(ans.key,
                                  style: GoogleFonts.outfit(fontSize: 12, color: Colors.white70))),
                              Text('${ans.value} (${(ratio * 100).toStringAsFixed(1)}%)',
                                  style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
                            ]),
                            const SizedBox(height: 5),
                            Stack(children: [
                              Container(height: 8,
                                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(4))),
                              FractionallySizedBox(widthFactor: ratio,
                                  child: Container(height: 8,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(colors: [color, color.withOpacity(0.5)]),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ).animate().scaleX(begin: 0, duration: 600.ms, curve: Curves.easeOutExpo, alignment: Alignment.centerLeft)),
                            ]),
                          ])),
                        ]),
                      );
                    }).toList();
                  })(),
                ]

                else if (ratingTypes.contains(q.type.toLowerCase())) ...[


                  // Rating average display
                  Builder(builder: (_) {
                    final nums = q.answers.map((a) => double.tryParse(a)).whereType<double>().toList();
                    final avg = nums.isEmpty ? 0.0 : nums.reduce((a, b) => a + b) / nums.length;
                    final maxNum = nums.isEmpty ? 1.0 : nums.reduce((a, b) => a > b ? a : b);
                    final pct = maxNum > 0 ? (avg / maxNum).clamp(0.0, 1.0) : 0.0;
                    return Row(children: [
                      const Icon(Icons.star_rounded, color: Colors.amber, size: 20),
                      const SizedBox(width: 8),
                      Text(avg.toStringAsFixed(1),
                          style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.accentGold)),
                      const SizedBox(width: 12),
                      Expanded(child: Stack(children: [
                        Container(height: 10,
                            decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(5))),
                        FractionallySizedBox(widthFactor: pct,
                            child: Container(height: 10,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(colors: [Colors.amber, Colors.amber.withOpacity(0.4)]),
                                borderRadius: BorderRadius.circular(5),
                              ),
                            ).animate().scaleX(begin: 0, duration: 600.ms, curve: Curves.easeOutExpo, alignment: Alignment.centerLeft)),
                      ])),
                    ]);
                  }),
                ],
              ]),
            ).animate().fadeIn(delay: (e.key * 50).ms).slideY(begin: 0.05);
          }).toList(),
      ]),
    );
  }
}



class _SubmissionsTab extends StatelessWidget {
  final _AnalyticsScreenState screen;
  const _SubmissionsTab({required this.screen});
  @override
  Widget build(BuildContext context) {
    final userDist = screen._userSubmissions;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(children: [
        _DarkCard(title: 'Submissions by User', icon: Icons.people_rounded,
          child: userDist.isEmpty
              ? const _EmptyState(message: 'No submission data available.')
              : _UserBarChart(data: userDist),
        ).animate().fadeIn().slideY(begin: 0.05),
        const SizedBox(height: 18),
        _DarkCard(
          title: 'All Submissions (${screen.filledCount})',
          icon: Icons.list_alt_rounded,
          trailing: screen._filledForms.isEmpty ? null : _ExportMenuButton(
            filled: screen._filledForms,
            formTitle: (screen.widget.formData['title'] ?? 'form').toString(),
          ),
          child: screen._filledForms.isEmpty
              ? const _EmptyState(message: 'No submissions yet.')
              : Column(children: screen._filledForms.asMap().entries.take(50)
              .map((e) => _SubmissionRow(
            index: e.key,
            data: Map<String, dynamic>.from(e.value),
            onTap: () => _showSubmissionDetail(context, e.key, Map<String, dynamic>.from(e.value)),
          )).toList()),
        ).animate().fadeIn(delay: 100.ms),
      ]),
    );
  }

  void _showSubmissionDetail(BuildContext context, int index, Map<String, dynamic> data) {
    final uid = (data['userId'] ?? '').toString().toLowerCase();
    final isLive = uid == 'unknown' || uid.isEmpty;
    final name = isLive
        ? 'Live Submission ${index + 1}'
        : (data['username'] ?? data['name'] ?? 'User').toString();
    final List answers = data['answers'] ?? [];
    DateTime? dt;
    try {
      final ts = data['submittedAt'];
      if (ts is Map && ts['_seconds'] != null) dt = DateTime.fromMillisecondsSinceEpoch((ts['_seconds'] as int) * 1000);
      else if (ts != null) dt = DateTime.tryParse(ts.toString());
    } catch (_) {}

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.75,
        maxChildSize: 0.95,
        minChildSize: 0.4,
        builder: (_, ctrl) => Container(
          decoration: const BoxDecoration(
            color: Color(0xFF071220),
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(children: [
            Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 40, height: 4,
              decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text('${index + 1}', style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w800, color: Colors.white)),
                ),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(name, style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
                  if (dt != null) Text(
                    '${dt.day}/${dt.month}/${dt.year}  ${dt.hour.toString().padLeft(2,'0')}:${dt.minute.toString().padLeft(2,'0')}',
                    style: GoogleFonts.outfit(fontSize: 11, color: Colors.white38),
                  ),
                ])),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: (isLive ? AppColors.accentGold : AppColors.accent).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: (isLive ? AppColors.accentGold : AppColors.accent).withOpacity(0.4)),
                  ),
                  child: Text(isLive ? 'LIVE' : 'APP', style: GoogleFonts.outfit(
                    fontSize: 9, fontWeight: FontWeight.w700,
                    color: isLive ? AppColors.accentGold : AppColors.accent,
                  )),
                ),
              ]),
            ),
            const Divider(color: Colors.white10),
            Expanded(child: ListView.builder(
              controller: ctrl,
              padding: const EdgeInsets.all(16),
              itemCount: answers.length,
              itemBuilder: (_, i) {
                final ans = answers[i] as Map<String, dynamic>;
                final q = (ans['questionText'] ?? ans['label'] ?? 'Question ${i + 1}').toString();
                final a = (ans['answer'] ?? '—').toString();
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.03),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white.withOpacity(0.06)),
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Container(
                        width: 20, height: 20,
                        decoration: BoxDecoration(color: AppColors.accent.withOpacity(0.15), borderRadius: BorderRadius.circular(5)),
                        child: Center(child: Text('${i + 1}', style: GoogleFonts.outfit(fontSize: 9, fontWeight: FontWeight.w700, color: AppColors.accent))),
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: Text(q, style: GoogleFonts.outfit(fontSize: 12, color: Colors.white54, fontWeight: FontWeight.w500))),
                    ]),
                    const SizedBox(height: 6),
                    Padding(
                      padding: const EdgeInsets.only(left: 28),
                      child: Text(a.isNotEmpty ? a : '—', style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
                    ),
                  ]),
                );
              },
            )),
          ]),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Charts
// ─────────────────────────────────────────────────────────────────────────────
class _LineChartWidget extends StatelessWidget {
  final Map<String, int> trend;
  const _LineChartWidget({required this.trend});
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 200,
    child: CustomPaint(
      painter: _LineChartPainter(entries: trend.entries.toList(),
          maxVal: trend.values.fold(1, (m, v) => v > m ? v : m)),
      size: Size.infinite,
    ),
  );
}

class _LineChartPainter extends CustomPainter {
  final List<MapEntry<String, int>> entries;
  final int maxVal;
  _LineChartPainter({required this.entries, required this.maxVal});
  @override
  void paint(Canvas canvas, Size size) {
    if (entries.isEmpty) return;
    final pts = entries.length;
    final dx = pts > 1 ? size.width / (pts - 1) : size.width;
    final points = <Offset>[];
    for (int i = 0; i < pts; i++) {
      points.add(Offset(i * dx, size.height - (entries[i].value / maxVal * size.height * 0.8) - 15));
    }
    // Fill
    final fp = Path()..moveTo(0, size.height);
    for (final p in points) fp.lineTo(p.dx, p.dy);
    fp..lineTo(size.width, size.height)..close();
    canvas.drawPath(fp, Paint()..shader = LinearGradient(
      begin: Alignment.topCenter, end: Alignment.bottomCenter,
      colors: [AppColors.accent.withOpacity(0.4), Colors.transparent],
    ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)));
    // Line
    final lp = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      final cx = (points[i-1].dx + points[i].dx) / 2;
      lp.cubicTo(cx, points[i-1].dy, cx, points[i].dy, points[i].dx, points[i].dy);
    }
    canvas.drawPath(lp, Paint()..color = AppColors.accent..strokeWidth = 2.5..style = PaintingStyle.stroke);
    // Dots
    final tp = TextPainter(textDirection: TextDirection.ltr);
    for (int i = 0; i < pts; i++) {
      canvas.drawCircle(points[i], 5, Paint()..color = const Color(0xFF040E18));
      canvas.drawCircle(points[i], 3.5, Paint()..color = AppColors.accentLight);
      tp.text = TextSpan(text: entries[i].key.split(' ').first,
          style: const TextStyle(color: Color(0x55FFFFFF), fontSize: 9, fontFamily: 'Outfit'));
      tp.layout();
      tp.paint(canvas, Offset(points[i].dx - tp.width / 2, size.height - 12));
    }
  }
  @override bool shouldRepaint(_) => false;
}

class _DonutChartWidget extends StatelessWidget {
  final int filled, remaining; final int? target;
  const _DonutChartWidget({required this.filled, required this.remaining, required this.target});
  @override
  Widget build(BuildContext context) {
    final total = target ?? (filled > 0 ? filled : 1);
    final pct = (filled / total * 100).clamp(0.0, 100.0);
    final color = pct >= 80 ? AppColors.success : pct >= 50 ? AppColors.accent : AppColors.accentGold;
    return SizedBox(height: 170, child: Row(children: [
      Expanded(flex: 3, child: Stack(alignment: Alignment.center, children: [
        SizedBox(width: 120, height: 120, child: CircularProgressIndicator(
          value: pct / 100, strokeWidth: 12,
          backgroundColor: Colors.white.withOpacity(0.06),
          valueColor: AlwaysStoppedAnimation<Color>(color),
        )),
        Column(mainAxisSize: MainAxisSize.min, children: [
          Text('${pct.toInt()}%', style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w800, color: color)),
          Text('filled', style: GoogleFonts.outfit(fontSize: 10, color: Colors.white30)),
        ]),
      ])),
      Expanded(flex: 4, child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        _DonutLegend(color: AppColors.success, label: 'Filled', value: filled.toString()),
        const SizedBox(height: 12),
        _DonutLegend(color: Colors.white12, label: 'Remaining', value: remaining > 0 ? remaining.toString() : '—'),
        if (target != null) ...[const SizedBox(height: 12),
          _DonutLegend(color: AppColors.accentGold, label: 'Target', value: target.toString())],
      ])),
    ]));
  }
}

class _DonutLegend extends StatelessWidget {
  final Color color; final String label, value;
  const _DonutLegend({required this.color, required this.label, required this.value});
  @override
  Widget build(BuildContext context) => Row(children: [
    Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
    const SizedBox(width: 8),
    Expanded(child: Text(label, style: GoogleFonts.outfit(fontSize: 12, color: Colors.white54))),
    Text(value, style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white70)),
  ]);
}

class _DayBarChart extends StatelessWidget {
  final List<int> counts;
  const _DayBarChart({required this.counts});
  @override
  Widget build(BuildContext context) {
    const days = ['Sun','Mon','Tue','Wed','Thu','Fri','Sat'];
    final max = counts.fold(1, (m, v) => v > m ? v : m);
    return SizedBox(height: 100, child: Row(crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(7, (i) => Expanded(child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
          Text('${counts[i]}', style: GoogleFonts.outfit(fontSize: 9, color: Colors.white38)),
          const SizedBox(height: 3),
          AnimatedContainer(duration: Duration(milliseconds: 500 + i * 60),
            height: 60 * (counts[i] / max) + 4,
            decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                  colors: [AppColors.accent, AppColors.accent.withOpacity(0.3)]),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 4),
          Text(days[i], style: GoogleFonts.outfit(fontSize: 9, color: Colors.white30)),
        ]),
      ))),
    ));
  }
}

class _HorizBarChart extends StatelessWidget {
  final List sections;
  const _HorizBarChart({required this.sections});
  @override
  Widget build(BuildContext context) {
    final items = <Map<String, dynamic>>[];
    for (final s in sections) {
      int q = 0;
      for (final p in (s['pages'] as List?) ?? []) q += ((p['questions'] as List?) ?? []).length;
      items.add({'title': s['title'] ?? 'Section', 'count': q});
    }
    if (items.isEmpty) return const _EmptyState(message: 'No sections.');
    final max = items.fold<int>(1, (m, i) => (i['count'] as int) > m ? (i['count'] as int) : m);
    final colors = [AppColors.accent, AppColors.success, AppColors.accentGold, AppColors.primaryLight, AppColors.error];
    return Column(children: items.asMap().entries.map((e) {
      final ratio = (e.value['count'] as int) / max;
      final color = colors[e.key % colors.length];
      return Padding(padding: const EdgeInsets.only(bottom: 14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(e.value['title'] as String, style: GoogleFonts.outfit(fontSize: 12, color: Colors.white60, fontWeight: FontWeight.w500))),
          Text('${e.value['count']} q', style: GoogleFonts.outfit(fontSize: 11, color: color, fontWeight: FontWeight.w700)),
        ]),
        const SizedBox(height: 6),
        Stack(children: [
          Container(height: 8, decoration: BoxDecoration(color: Colors.white.withOpacity(0.04), borderRadius: BorderRadius.circular(4))),
          FractionallySizedBox(widthFactor: ratio, child: Container(height: 8,
            decoration: BoxDecoration(gradient: LinearGradient(colors: [color, color.withOpacity(0.4)]), borderRadius: BorderRadius.circular(4)),
          ).animate().scaleX(begin: 0, duration: 700.ms, curve: Curves.easeOutExpo, alignment: Alignment.centerLeft)),
        ]),
      ]));
    }).toList());
  }
}

class _UserBarChart extends StatelessWidget {
  final Map<String, int> data;
  const _UserBarChart({required this.data});
  @override
  Widget build(BuildContext context) {
    final sorted = data.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final max = sorted.isEmpty ? 1 : sorted.first.value;
    final colors = [AppColors.accent, AppColors.success, AppColors.accentGold, AppColors.primaryLight, AppColors.error, AppColors.accentLight];
    return Column(children: sorted.take(8).toList().asMap().entries.map((e) {
      final ratio = e.value.value / max;
      final color = colors[e.key % colors.length];
      return Padding(padding: const EdgeInsets.only(bottom: 10), child: Row(children: [
        SizedBox(width: 90, child: Text(e.value.key, style: GoogleFonts.outfit(fontSize: 11, color: Colors.white54), overflow: TextOverflow.ellipsis)),
        const SizedBox(width: 10),
        Expanded(child: Stack(children: [
          Container(height: 28, decoration: BoxDecoration(color: Colors.white.withOpacity(0.03), borderRadius: BorderRadius.circular(6))),
          FractionallySizedBox(widthFactor: ratio, child: Container(height: 28,
            decoration: BoxDecoration(gradient: LinearGradient(colors: [color.withOpacity(0.8), color.withOpacity(0.4)]), borderRadius: BorderRadius.circular(6)),
          ).animate().scaleX(begin: 0, duration: 600.ms, curve: Curves.easeOutExpo, alignment: Alignment.centerLeft)),
          Positioned.fill(child: Align(alignment: Alignment.centerLeft,
              child: Padding(padding: const EdgeInsets.only(left: 10),
                  child: Text('${e.value.value}', style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white))))),
        ])),
      ]));
    }).toList());
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ── Export Menu Button ────────────────────────────────────────────────────────
class _ExportMenuButton extends StatelessWidget {
  final List filled;
  final String formTitle;
  const _ExportMenuButton({required this.filled, required this.formTitle});

  List get _appFilled => filled.where((f) {
    final uid = (f['userId'] ?? '').toString().toLowerCase();
    return uid != 'unknown' && uid.isNotEmpty;
  }).toList();

  List get _liveFilled => filled.where((f) {
    final uid = (f['userId'] ?? '').toString().toLowerCase();
    return uid == 'unknown' || uid.isEmpty;
  }).toList();

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      icon: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: AppColors.success.withOpacity(0.12),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.success.withOpacity(0.3)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.download_rounded, color: AppColors.success, size: 14),
          const SizedBox(width: 5),
          Text('Export', style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.success)),
        ]),
      ),
      tooltip: 'Export Submissions',
      color: const Color(0xFF0D1F30),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      onSelected: (value) {
        final ctx = context;
        switch (value) {
          case 'xlsx_all':   _doExport(ctx, filled);       break;
          case 'xlsx_app':   _doExport(ctx, _appFilled);   break;
          case 'xlsx_live':  _doExport(ctx, _liveFilled);  break;
        }
      },
      itemBuilder: (_) => [
        PopupMenuItem(
          enabled: false,
          height: 28,
          child: Text('EXCEL', style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white38, letterSpacing: 1.1)),
        ),
        PopupMenuItem(
          value: 'xlsx_all',
          child: Row(children: [
            Icon(Icons.table_chart, color: AppColors.success, size: 18),
            const SizedBox(width: 10),
            Text('Export All (${filled.length})', style: GoogleFonts.outfit(color: Colors.white70)),
          ]),
        ),
        PopupMenuItem(
          value: 'xlsx_app',
          child: Row(children: [
            Icon(Icons.phone_android, color: AppColors.success, size: 18),
            const SizedBox(width: 10),
            Text('Export App Submissions', style: GoogleFonts.outfit(color: Colors.white70)),
          ]),
        ),
        PopupMenuItem(
          value: 'xlsx_live',
          child: Row(children: [
            Icon(Icons.public, color: AppColors.success, size: 18),
            const SizedBox(width: 10),
            Text('Export Live Submissions', style: GoogleFonts.outfit(color: Colors.white70)),
          ]),
        ),
      ],
    );
  }

  Future<void> _doExport(BuildContext context, List submissions) async {
    // This calls the _exportToExcel logic — delegate to a top-level helper
    // so it can be called from a StatelessWidget.
    // The actual implementation is provided by the parent screen via the
    // formTitle; we surface it via a static callback pattern.
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Exporting ${submissions.length} submissions…')),
    );
    // Actual export: call the helper below
    await _ExportHelper.exportToExcel(context, submissions, formTitle);
  }
}
String capitalize(String text) {
  if (text.isEmpty) return text;
  return text[0].toUpperCase() + text.substring(1).toLowerCase();
}

class _ExportHelper {
  static Future<void> exportToExcel(BuildContext context, List submissions, String formTitle) async {
    try {
      final xl.Excel excel = xl.Excel.createExcel();
      // Use the default sheet that already exists — avoids unmodifiable list error
      final xl.Sheet sheet = excel['Sheet1'];

      // ── Collect all unique question labels ──────────────────────────────
      final Set<String> allQuestions = LinkedHashSet<String>(); // preserves insertion order
      for (final sub in submissions) {
        final List answers = (sub as Map<String, dynamic>)['answers'] ?? [];
        for (final ans in answers) {
          final q = capitalize((ans['questionText'] ?? ans['label'] ?? '').toString());
          if (q.isNotEmpty) allQuestions.add(q);
        }
      }
      final questionList = allQuestions.map((q) => capitalize(q)).toList();
      // ── Header row ───────────────────────────────────────────────────────
      sheet.appendRow([
        '#',
        'Name',
        'Type',
        'Submitted At',
        'Latitude', 'Longitude',
        ...questionList,
      ]);

      // ── Data rows ──────────────────────────────────────────────────────
      for (var i = 0; i < submissions.length; i++) {
        final sub = submissions[i] as Map<String, dynamic>;
        final submittedAt = (sub['submittedAt'] as Timestamp?)?.toDate();
        final uid = (sub['userId'] ?? '').toString().toLowerCase();
        final isLive = uid == 'unknown' || uid.isEmpty;
        final lat = (sub['latitude'] ?? '').toString();
        final lng = (sub['longitude'] ?? '').toString();
        final name = isLive
            ? 'Live Submission ${i + 1}'
            : (sub['userName'] ?? sub['name'] ?? 'User').toString();
        final List answers = sub['answers'] ?? [];

        // Build a lookup: question label → answer
        final Map<String, String> answerMap = {};
        for (final ans in answers) {
          final q = capitalize((ans['questionText'] ?? ans['label'] ?? '').toString());
          final a = capitalize((ans['answer'] ?? '').toString());          if (q.isNotEmpty) answerMap[q] = a;
        }

        sheet.appendRow([
          i + 1,
          name,
          isLive ? 'Live' : 'App',
          submittedAt != null
              ? DateFormat('MMM d, y  h:mm a').format(submittedAt)
              : '-',
          lat,
          lng,
          ...questionList.map((q) => answerMap[q] ?? '-'),
        ]);
      }

      // ── Column widths ────────────────────────────────────────────────────
      // Fixed columns: #, Name, Type, Submitted At
      sheet.setColWidth(0, 6);   // #
      sheet.setColWidth(1, 24);  // Name
      sheet.setColWidth(2, 8);   // Type
      sheet.setColWidth(3, 22);  // Submitted At
      // Question columns: auto-size based on the question text length,
      // clamped between 20 and 50 characters wide
      for (var col = 0; col < questionList.length; col++) {
        final questionLen = questionList[col].length.toDouble();
        final width = questionLen.clamp(20.0, 50.0);
        sheet.setColWidth(col + 4, width);
      }

      // ── Save file ──────────────────────────────────────────────────────
      final bytes = excel.encode();
      if (bytes == null) throw Exception('Failed to encode Excel file');

      final safeName = formTitle
          .replaceAll(RegExp(r'[^\w\s-]'), '')
          .replaceAll(' ', '_')
          .toLowerCase();

      await FileSaver.instance.saveFile(
        name: '${safeName}_submissions',
        bytes: Uint8List.fromList(bytes),
        ext: 'xlsx',
        mimeType: MimeType.microsoftExcel,
      );

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
              Text('Exported ${submissions.length} submissions to Excel')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Excel export failed: $e')),
        );
      }
    }
  }

  static String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

// Question card (expandable)
// ─────────────────────────────────────────────────────────────────────────────
class _QuestionAnalysisCard extends StatefulWidget {
  final _QuestionStat stat; final int number, totalResponses;
  const _QuestionAnalysisCard({required this.stat, required this.number, required this.totalResponses});
  @override State<_QuestionAnalysisCard> createState() => _QuestionAnalysisCardState();
}
class _QuestionAnalysisCardState extends State<_QuestionAnalysisCard> {
  bool _expanded = false;
  @override
  Widget build(BuildContext context) {
    final stat = widget.stat;
    final isChoice = ['radio','dropdown','checkbox','singlechoice','multiplechoice'].contains(stat.type);
    final colors = [AppColors.accent, AppColors.success, AppColors.accentGold, AppColors.primaryLight, AppColors.error, AppColors.accentLight];
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.07)),
      ),
      child: Column(children: [
        MouseRegion(cursor: SystemMouseCursors.click, child: GestureDetector(
          onTap: () => setState(() => _expanded = !_expanded),
          child: Padding(padding: const EdgeInsets.all(16), child: Row(children: [
            Container(width: 30, height: 30,
              decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(8)),
              child: Center(child: Text('${widget.number}', style: GoogleFonts.outfit(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700))),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(stat.label, style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white), maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 3),
              Row(children: [
                _TypeChip(stat.type),
                const SizedBox(width: 8),
                Text('${stat.answers.length} answered', style: GoogleFonts.outfit(fontSize: 10, color: Colors.white38)),
              ]),
            ])),
            _ResponseRateCircle(rate: stat.responseRate),
            const SizedBox(width: 10),
            AnimatedRotation(turns: _expanded ? 0.5 : 0, duration: const Duration(milliseconds: 200),
                child: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white38, size: 20)),
          ])),
        )),
        AnimatedCrossFade(
          firstChild: const SizedBox(width: double.infinity),
          secondChild: Container(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Divider(color: Colors.white10, height: 20),
              if (isChoice && stat.frequency.isNotEmpty) ...[
                Text('Answer Distribution', style: GoogleFonts.outfit(fontSize: 11, color: Colors.white38)),
                const SizedBox(height: 10),
                ...stat.frequency.entries.toList().asMap().entries.map((e) {
                  final ratio = stat.answers.isEmpty ? 0.0 : e.value.value / stat.answers.length;
                  final color = colors[e.key % colors.length];
                  return Padding(padding: const EdgeInsets.only(bottom: 8), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: Text(e.value.key, style: GoogleFonts.outfit(fontSize: 12, color: Colors.white70))),
                      Text('${(ratio*100).toInt()}% (${e.value.value})', style: GoogleFonts.outfit(fontSize: 11, color: color, fontWeight: FontWeight.w600)),
                    ]),
                    const SizedBox(height: 4),
                    Stack(children: [
                      Container(height: 6, decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(3))),
                      FractionallySizedBox(widthFactor: ratio, child: Container(height: 6,
                        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
                      ).animate().scaleX(begin: 0, duration: 500.ms, alignment: Alignment.centerLeft)),
                    ]),
                  ]));
                }),
              ] else if (stat.answers.isNotEmpty) ...[
                Text('Sample Responses', style: GoogleFonts.outfit(fontSize: 11, color: Colors.white38)),
                const SizedBox(height: 8),
                ...stat.answers.take(5).map((a) => Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.03), borderRadius: BorderRadius.circular(8)),
                  child: Text(a, style: GoogleFonts.outfit(fontSize: 12, color: Colors.white60)),
                )),
              ] else
                Text('No responses.', style: GoogleFonts.outfit(fontSize: 12, color: Colors.white24)),
            ]),
          ),
          crossFadeState: _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
          duration: const Duration(milliseconds: 250),
        ),
      ]),
    );
  }
}

class _SubmissionRow extends StatelessWidget {
  final int index;
  final Map<String, dynamic> data;
  final VoidCallback? onTap;
  const _SubmissionRow({required this.index, required this.data, this.onTap});
  @override
  Widget build(BuildContext context) {
    final uid = (data['userId'] ?? '').toString().toLowerCase();
    final isLive = uid == 'unknown' || uid.isEmpty;
    final name = isLive
        ? 'Live Submission ${index + 1}'
        : (data['username'] ?? data['name'] ?? 'User').toString().trim();
    DateTime? dt;
    try {
      final ts = data['submittedAt'];
      if (ts is Map && ts['_seconds'] != null) dt = DateTime.fromMillisecondsSinceEpoch((ts['_seconds'] as int) * 1000);
      else if (ts != null) dt = DateTime.tryParse(ts.toString());
    } catch (_) {}
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.025),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white.withOpacity(0.07)),
          ),
          child: Row(children: [
            Container(width: 28, height: 28,
              decoration: BoxDecoration(color: AppColors.accent.withOpacity(0.1), borderRadius: BorderRadius.circular(7)),
              child: Center(child: Text('${index + 1}', style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.accent))),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                'Submission ${index + 1}',
                style: GoogleFonts.outfit(fontSize: 12, color: AppColors.accentLight, fontWeight: FontWeight.w700, decoration: TextDecoration.underline, decorationColor: AppColors.accentLight),
              ),
              Text(name, style: GoogleFonts.outfit(fontSize: 11, color: Colors.white54)),
              if (dt != null) Text('${dt.day}/${dt.month}/${dt.year}  ${dt.hour.toString().padLeft(2,'0')}:${dt.minute.toString().padLeft(2,'0')}',
                  style: GoogleFonts.outfit(fontSize: 10, color: Colors.white30)),
            ])),
            const Icon(Icons.chevron_right_rounded, color: Colors.white24, size: 18),
            const SizedBox(width: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: AppColors.success.withOpacity(0.1), borderRadius: BorderRadius.circular(5)),
              child: Text('Submitted', style: GoogleFonts.outfit(fontSize: 9, fontWeight: FontWeight.w700, color: AppColors.success)),
            ),
          ]),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Shared widgets
// ─────────────────────────────────────────────────────────────────────────────
class _KpiCard extends StatelessWidget {
  final IconData icon; final String value, label; final Color color; final String? suffix;
  const _KpiCard({required this.icon, required this.value, required this.label, required this.color, this.suffix});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: color.withOpacity(0.07), borderRadius: BorderRadius.circular(16),
      border: Border.all(color: color.withOpacity(0.2)),
      boxShadow: [BoxShadow(color: color.withOpacity(0.07), blurRadius: 14, offset: const Offset(0,6))],
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Container(width: 36, height: 36, decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(9)), child: Icon(icon, color: color, size: 18)),
        const Spacer(),
        if (suffix != null) Text(suffix!, style: GoogleFonts.outfit(fontSize: 10, color: Colors.white24)),
      ]),
      const SizedBox(height: 10),
      Text(value, style: GoogleFonts.outfit(fontSize: 26, fontWeight: FontWeight.w800, color: color)),
      const SizedBox(height: 2),
      Text(label, style: GoogleFonts.outfit(fontSize: 11, color: Colors.white38)),
    ]),
  );
}

class _CompletionGauge extends StatelessWidget {
  final double pct; final int filled; final int? target;
  const _CompletionGauge({required this.pct, required this.filled, required this.target});
  @override
  Widget build(BuildContext context) {
    final color = pct >= 80 ? AppColors.success : pct >= 50 ? AppColors.accent : AppColors.accentGold;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.04), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white.withOpacity(0.07))),
      child: Column(children: [
        Text('Completion', style: GoogleFonts.outfit(fontSize: 12, color: Colors.white38, fontWeight: FontWeight.w500)),
        const SizedBox(height: 20),
        Stack(alignment: Alignment.center, children: [
          SizedBox(width: 120, height: 120, child: CircularProgressIndicator(value: pct / 100, strokeWidth: 12,
              backgroundColor: Colors.white.withOpacity(0.06), valueColor: AlwaysStoppedAnimation<Color>(color))),
          Column(mainAxisSize: MainAxisSize.min, children: [
            Text('${pct.toInt()}%', style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.w800, color: color)),
            Text('done', style: GoogleFonts.outfit(fontSize: 10, color: Colors.white30)),
          ]),
        ]),
        const SizedBox(height: 16),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('$filled', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.success)),
          Text(' / ', style: GoogleFonts.outfit(fontSize: 14, color: Colors.white24)),
          Text(target?.toString() ?? '∞', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white38)),
        ]),
        Text('responses / target', style: GoogleFonts.outfit(fontSize: 10, color: Colors.white24)),
      ]),
    );
  }
}

class _StatusBreakdownCard extends StatelessWidget {
  final _AnalyticsScreenState screen;
  const _StatusBreakdownCard({required this.screen});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(color: Colors.white.withOpacity(0.04), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white.withOpacity(0.07))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Form Details', style: GoogleFonts.outfit(fontSize: 12, color: Colors.white38, fontWeight: FontWeight.w500)),
      const SizedBox(height: 16),
      _StatusRow(label: 'Status', value: screen.isActive ? 'Active' : 'Inactive', color: screen.isActive ? AppColors.success : AppColors.error),
      _StatusRow(label: 'Mode', value: screen.isLive ? 'Live' : screen.isPublished ? 'Published' : 'Draft',
          color: screen.isLive ? AppColors.accentLight : screen.isPublished ? AppColors.accent : AppColors.accentGold),
      _StatusRow(label: 'Sections', value: '${screen._sections.length}', color: AppColors.accent),
      _StatusRow(label: 'Questions', value: '${screen.totalQuestions}', color: AppColors.primaryLight),
      _StatusRow(label: "Answered Q's",
          value: '${screen.questionStats.where((q) => q.answers.isNotEmpty).length} / ${screen.totalQuestions}',
          color: AppColors.success),
      _StatusRow(label: 'Form ID',
          value: screen.widget.formId.length > 14 ? '${screen.widget.formId.substring(0, 14)}…' : screen.widget.formId,
          color: Colors.white24),
    ]),
  );
}

class _StatusRow extends StatelessWidget {
  final String label, value; final Color color;
  const _StatusRow({required this.label, required this.value, required this.color});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(children: [
      Container(width: 3, height: 14, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
      const SizedBox(width: 10),
      Expanded(child: Text(label, style: GoogleFonts.outfit(fontSize: 13, color: Colors.white38))),
      Text(value, style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w600, color: color)),
    ]),
  );
}

class _DarkCard extends StatelessWidget {
  final String title; final IconData icon; final Widget child; final Widget? trailing;
  const _DarkCard({required this.title, required this.icon, required this.child, this.trailing});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(color: Colors.white.withOpacity(0.04), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white.withOpacity(0.07))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Icon(icon, color: AppColors.accent, size: 15),
        const SizedBox(width: 8),
        Expanded(child: Text(title, style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white70))),
        if (trailing != null) trailing!,
      ]),
      Divider(color: Colors.white.withOpacity(0.05), height: 20),
      child,
    ]),
  );
}

class _ResponseRateCircle extends StatelessWidget {
  final double rate;
  const _ResponseRateCircle({required this.rate});
  @override
  Widget build(BuildContext context) {
    final color = rate >= 0.8 ? AppColors.success : rate >= 0.5 ? AppColors.accent : AppColors.accentGold;
    return Stack(alignment: Alignment.center, children: [
      SizedBox(width: 38, height: 38, child: CircularProgressIndicator(value: rate, strokeWidth: 3,
          backgroundColor: Colors.white10, valueColor: AlwaysStoppedAnimation<Color>(color))),
      Text('${(rate * 100).toInt()}%', style: GoogleFonts.outfit(fontSize: 8, fontWeight: FontWeight.w700, color: color)),
    ]);
  }
}

class _StatusPill extends StatelessWidget {
  final String label; final Color color;
  const _StatusPill({required this.label, required this.color});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(20), border: Border.all(color: color.withOpacity(0.4))),
    child: Text(label, style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.w700, color: color, letterSpacing: 0.5)),
  );
}

class _QuickPill extends StatelessWidget {
  final IconData icon; final String value, label; final Color color;
  const _QuickPill({required this.icon, required this.value, required this.label, required this.color});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(20), border: Border.all(color: color.withOpacity(0.25))),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, color: color, size: 13),
      const SizedBox(width: 6),
      Text('$value  ', style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w700, color: color)),
      Text(label, style: GoogleFonts.outfit(fontSize: 11, color: color.withOpacity(0.7))),
    ]),
  );
}

class _TypeChip extends StatelessWidget {
  final String type;
  const _TypeChip(this.type);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
    decoration: BoxDecoration(color: AppColors.primaryLight.withOpacity(0.12), borderRadius: BorderRadius.circular(5)),
    child: Text(type.toUpperCase(), style: GoogleFonts.outfit(fontSize: 9, fontWeight: FontWeight.w700, color: AppColors.primaryLight)),
  );
}

class _EmptyState extends StatelessWidget {
  final String message;
  const _EmptyState({required this.message});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 32),
    child: Column(children: [
      const Icon(Icons.inbox_rounded, color: Colors.white12, size: 44),
      const SizedBox(height: 12),
      Text(message, textAlign: TextAlign.center, style: GoogleFonts.outfit(fontSize: 13, color: Colors.white24, height: 1.6)),
    ]),
  );
}

class _QuestionStat {
  final String id, label, type;
  final List<String> answers;
  final Map<String, int> frequency;
  final double responseRate;
  _QuestionStat({required this.id, required this.label, required this.type,
    required this.answers, required this.frequency, required this.responseRate});
}