import 'dart:collection';
import 'dart:typed_data';

import 'package:data_command_center/constants.dart';
import 'package:data_command_center/models/formsResponseModel.dart' as m;
import 'package:excel/excel.dart' as xl;
import 'package:file_saver/file_saver.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart' hide TextDirection;

// Web-only import — guarded by kIsWeb at runtime
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html show Blob, Url, AnchorElement;

class AnalyticsScreen extends StatefulWidget {
  final Map<String, dynamic> formData;
  final String formId;
  const AnalyticsScreen(
      {super.key, required this.formData, required this.formId});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen>
    with TickerProviderStateMixin {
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

  // Typed submissions list — used by export
  late final List<m.Submissions> _typedSubmissions;

  bool _isExporting = false;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);

    _filledForms = (widget.formData['filledForms'] as List?) ?? [];
    filledCount = _filledForms.length;
    target = widget.formData['noOfCount'] as int?;
    remainingCount =
    target != null ? (target! - filledCount).clamp(0, target!) : 0;
    completionPct = target != null && target! > 0
        ? (filledCount / target! * 100).clamp(0.0, 100.0)
        : 0;
    _sections = (widget.formData['sections'] as List?) ?? [];
    isActive = widget.formData['isActive'] ?? false;
    isLive = widget.formData['isLive'] ?? false;
    isPublished = widget.formData['isPublished'] ?? false;

    // ── Typed submissions for export ────────────────────────────────────────
    final rawSubs = widget.formData['submissions'];
    _typedSubmissions = rawSubs is List<m.Submissions>
        ? rawSubs
        : (rawSubs as List? ?? []).whereType<m.Submissions>().toList();

    // ── Build questionStats from pre-computed map (no sections needed) ───────
    // toAnalyticsMap() injects 'questionStats' as List<Map<String,dynamic>>.
    // Each entry: {id, label, type, answers: List<String>, frequency: Map<String,int>, responseRate}
    final rawStats =
        (widget.formData['questionStats'] as List?) ?? [];

    final List<_QuestionStat> qs = [];
    for (final q in rawStats) {
      final qMap = q as Map<String, dynamic>;
      final answers = List<String>.from(qMap['answers'] as List? ?? []);
      final rawFreq = qMap['frequency'] as Map? ?? {};
      final freq = rawFreq.map<String, int>(
              (k, v) => MapEntry(k.toString(), (v as num).toInt()));
      qs.add(_QuestionStat(
        id: qMap['id']?.toString() ?? '',
        label: qMap['label']?.toString() ?? '',
        type: (qMap['type'] ?? 'text').toString().toLowerCase(),
        answers: answers,
        frequency: freq,
        responseRate: (qMap['responseRate'] as num? ?? 0).toDouble(),
      ));
    }

    totalQuestions = qs.length;
    questionStats = qs;
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  // ── Monthly trend ───────────────────────────────────────────────────────────
  Map<String, int> get _monthlyTrend {
    const months = [
      'Jan','Feb','Mar','Apr','May','Jun',
      'Jul','Aug','Sep','Oct','Nov','Dec'
    ];
    final trend = <String, int>{};
    for (final f in _filledForms) {
      DateTime? dt;
      try {
        final ts = f['submittedAt'];
        if (ts != null) dt = DateTime.tryParse(ts.toString());
      } catch (_) {}
      if (dt != null) {
        final key = '${months[dt.month - 1]} ${dt.year}';
        trend[key] = (trend[key] ?? 0) + 1;
      }
    }
    return trend;
  }

  // ── User submission counts ─────────────────────────────────────────────────
  Map<String, int> get _userSubmissions {
    final users = <String, int>{};
    int liveCounter = 0;
    for (final f in _filledForms) {
      final uid = (f['userId'] ?? '').toString().trim();
      final isGuestEntry = uid.isEmpty || uid.toLowerCase() == 'unknown';
      String displayName;
      if (isGuestEntry) {
        liveCounter++;
        displayName = 'Live #$liveCounter';
      } else {
        final inlineName =
        (f['username'] ?? f['name'] ?? '').toString().trim();
        displayName = inlineName.isNotEmpty
            ? inlineName
            : (uid.length > 10 ? '${uid.substring(0, 10)}…' : uid);
      }
      users[displayName] = (users[displayName] ?? 0) + 1;
    }
    return users;
  }

  // ── Day-of-week counts ─────────────────────────────────────────────────────
  List<int> get _dayOfWeekCounts {
    final counts = List.filled(7, 0);
    for (final f in _filledForms) {
      DateTime? dt;
      try {
        final ts = f['submittedAt'];
        if (ts != null) dt = DateTime.tryParse(ts.toString());
      } catch (_) {}
      if (dt != null) counts[dt.weekday % 7]++;
    }
    return counts;
  }

  // ── Export ─────────────────────────────────────────────────────────────────
  Future<void> _exportToExcel(List<m.Submissions> submissions) async {
    if (_isExporting) return;
    setState(() => _isExporting = true);
    try {
      final excel = xl.Excel.createExcel();
      final xl.Sheet sheet = excel['Submissions'];
      try {
        excel.delete('Sheet1');
      } catch (_) {}

      // Collect unique question labels in insertion order
      final Set<String> allQs = LinkedHashSet<String>();
      for (final sub in submissions) {
        for (final ans in sub.answers ?? []) {
          final q = _capFirst(ans.question ?? '');
          if (q.isNotEmpty) allQs.add(q);
        }
      }
      final questionList = allQs.toList();

      // Write a single cell by (row, col).
      // Assign the raw String directly — compatible with excel ^2.x, ^3.x,
      // and ^4.x without needing TextCellValue / CellValue wrappers.
      void writeCell(int row, int col, String value) {
        final cellIndex = xl.CellIndex.indexByColumnRow(
            columnIndex: col, rowIndex: row);
        // ignore: invalid_assignment
        sheet.cell(cellIndex).value = value;
      }

      // Header row (row 0)
      final headers = [
        '#', 'Type', 'Submitted At',
        'Latitude', 'Longitude', ...questionList,
      ];
      for (var c = 0; c < headers.length; c++) {
        writeCell(0, c, headers[c]);
      }

      // Data rows
      for (var i = 0; i < submissions.length; i++) {
        final sub = submissions[i];
        final dt = sub.submittedAtDate;
        final row = i + 1;

        // Build question → answer lookup
        final Map<String, String> ansMap = {};
        for (final ans in sub.answers ?? []) {
          final q = _capFirst(ans.question ?? '');
          if (q.isEmpty) continue;
          if ((ans.type ?? '').toLowerCase() == 'image') {
            ansMap[q] = ans.answer ?? '-';
          } else {
            ansMap[q] = ans.isMultiSelect
                ? ans.answerItems.join(', ')
                : (ans.answer ?? '');
          }
        }

        final rowValues = [
          '${i + 1}',
          sub.isGuest ? 'Guest' : 'User',
          dt != null ? DateFormat('MMM d, y  h:mm a').format(dt) : '-',
          sub.latitude ?? '-',
          sub.longitude ?? '-',
          ...questionList.map((q) => ansMap[q] ?? '-'),
        ];

        for (var c = 0; c < rowValues.length; c++) {
          writeCell(row, c, rowValues[c]);
        }
      }

      // Column widths
      sheet.setColWidth(0, 5);   // #
      sheet.setColWidth(1, 8);   // Type
      sheet.setColWidth(2, 22);  // Submitted At
      sheet.setColWidth(3, 16);  // Latitude
      sheet.setColWidth(4, 16);  // Longitude
      for (var c = 0; c < questionList.length; c++) {
        sheet.setColWidth(
            c + 5, questionList[c].length.toDouble().clamp(20.0, 50.0));
      }

      // Encode
      final List<int>? rawBytes = excel.encode();
      if (rawBytes == null) throw Exception('Failed to encode workbook');
      final Uint8List bytes = Uint8List(rawBytes.length);
      bytes.setRange(0, rawBytes.length, rawBytes);

      // Save / download
      final safeName = widget.formData['title']
          .toString()
          .replaceAll(RegExp(r'[^\w\s\-]'), '')
          .replaceAll(' ', '_')
          .toLowerCase();

      if (kIsWeb) {
        final blob = html.Blob(
          [bytes],
          'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
        );
        final url = html.Url.createObjectUrlFromBlob(blob);
        html.AnchorElement(href: url)
          ..setAttribute('download', '${safeName}_submissions.xlsx')
          ..click();
        html.Url.revokeObjectUrl(url);
      } else {
        await FileSaver.instance.saveFile(
          name: '${safeName}_submissions',
          bytes: bytes,

          mimeType: MimeType.microsoftExcel,
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(
              'Exported ${submissions.length} '
                  'submission${submissions.length == 1 ? '' : 's'} to Excel ✓'),
        ));
      }
    } catch (e, st) {
      debugPrint('Excel export error: $e\n$st');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  String _capFirst(String s) =>
      s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

  // ── Scaffold ────────────────────────────────────────────────────────────────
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
            labelStyle:
            GoogleFonts.outfit(fontWeight: FontWeight.w600, fontSize: 14),
            unselectedLabelStyle: GoogleFonts.outfit(fontSize: 14),
            tabs: const [
              Tab(icon: Icon(Icons.dashboard_rounded, size: 16), text: 'Overview'),
              Tab(icon: Icon(Icons.analytics_rounded, size: 16), text: 'Overall Analysis'),
              Tab(icon: Icon(Icons.people_rounded, size: 16), text: 'Submissions'),
            ],
          ),
        ),
        Expanded(
            child: TabBarView(controller: _tabCtrl, children: [
              _OverviewTab(screen: this),
              _OverallAnalysisTab(screen: this),
              _SubmissionsTab(screen: this),
            ])),
      ]),
    );
  }

  Widget _buildHeader(bool isMobile) {
    return Container(
      decoration:
      const BoxDecoration(gradient: AppColors.primaryGradient),
      padding: EdgeInsets.fromLTRB(
          isMobile ? 16 : 28, 48, isMobile ? 16 : 28, 20),
      child: SafeArea(
          bottom: false,
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(8)),
                          child: const Icon(Icons.arrow_back_rounded,
                              color: Colors.white, size: 20),
                        ),
                      )),
                  const SizedBox(width: 14),
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Survey Analytics',
                                style: GoogleFonts.outfit(
                                    fontSize: 11,
                                    color: Colors.white38,
                                    letterSpacing: 2)),
                            Text(
                                widget.formData['title'] ?? 'Untitled Form',
                                style: GoogleFonts.outfit(
                                    fontSize: isMobile ? 17 : 22,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white),
                                overflow: TextOverflow.ellipsis),
                          ])),
                  if (!isMobile) ...[
                    _StatusPill(
                        label: isLive
                            ? 'LIVE'
                            : isPublished
                            ? 'PUBLISHED'
                            : 'DRAFT',
                        color: isLive
                            ? AppColors.success
                            : isPublished
                            ? AppColors.accent
                            : AppColors.accentGold),
                    const SizedBox(width: 8),
                    _StatusPill(
                        label: isActive ? 'ACTIVE' : 'INACTIVE',
                        color: isActive
                            ? AppColors.accentLight
                            : AppColors.mediumGray),
                  ],
                ]),
                const SizedBox(height: 16),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  _QuickPill(
                      icon: Icons.how_to_vote_rounded,
                      value: '$filledCount',
                      label: 'Responses',
                      color: AppColors.success),
                  _QuickPill(
                      icon: Icons.flag_rounded,
                      value: target?.toString() ?? '∞',
                      label: 'Target',
                      color: AppColors.accentGold),
                  _QuickPill(
                      icon: Icons.quiz_rounded,
                      value: '$totalQuestions',
                      label: 'Questions',
                      color: AppColors.accent),
                  _QuickPill(
                      icon: Icons.donut_large_rounded,
                      value: '${completionPct.toInt()}%',
                      label: 'Complete',
                      color: AppColors.primaryLight),
                ]),
              ]).animate().fadeIn(duration: 400.ms)),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Overview Tab
// ─────────────────────────────────────────────────────────────────────────────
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
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: isDesktop ? 4 : 2,
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
          childAspectRatio: isDesktop ? 1.55 : 1.3,
          children: [
            _KpiCard(
                icon: Icons.how_to_vote_rounded,
                value: '${s.filledCount}',
                label: 'Total Responses',
                color: AppColors.success,
                suffix: s.target != null ? '/ ${s.target}' : null)
                .animate()
                .fadeIn(delay: 50.ms)
                .scale(
                begin: const Offset(0.88, 0.88),
                curve: Curves.elasticOut),
            _KpiCard(
                icon: Icons.hourglass_bottom_rounded,
                value: '${s.remainingCount}',
                label: 'Remaining',
                color: AppColors.accentGold)
                .animate()
                .fadeIn(delay: 100.ms)
                .scale(
                begin: const Offset(0.88, 0.88),
                curve: Curves.elasticOut),
            _KpiCard(
                icon: Icons.quiz_rounded,
                value: '${s.totalQuestions}',
                label: 'Questions',
                color: AppColors.accent)
                .animate()
                .fadeIn(delay: 150.ms)
                .scale(
                begin: const Offset(0.88, 0.88),
                curve: Curves.elasticOut),
            _KpiCard(
                icon: Icons.people_rounded,
                value: '${s.filledCount}',
                label: 'Submissions',
                color: AppColors.primaryLight)
                .animate()
                .fadeIn(delay: 200.ms)
                .scale(
                begin: const Offset(0.88, 0.88),
                curve: Curves.elasticOut),
          ],
        ),
        const SizedBox(height: 22),
        if (isDesktop)
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
                flex: 4,
                child: _CompletionGauge(
                    pct: s.completionPct,
                    filled: s.filledCount,
                    target: s.target)),
            const SizedBox(width: 18),
            Expanded(flex: 6, child: _StatusBreakdownCard(screen: s)),
          ]).animate().fadeIn(delay: 250.ms).slideY(begin: 0.06)
        else
          Column(children: [
            _CompletionGauge(
                pct: s.completionPct,
                filled: s.filledCount,
                target: s.target),
            const SizedBox(height: 14),
            _StatusBreakdownCard(screen: s),
          ]).animate().fadeIn(delay: 250.ms),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Overall Analysis Tab — radio, checkbox, rating, dropdown
// ─────────────────────────────────────────────────────────────────────────────
class _OverallAnalysisTab extends StatelessWidget {
  final _AnalyticsScreenState screen;
  const _OverallAnalysisTab({required this.screen});

  @override
  Widget build(BuildContext context) {
    final s = screen;
    const choiceTypes = ['radio', 'dropdown', 'checkbox'];
    const ratingTypes = ['rating'];
    const analysableTypes = [...choiceTypes, ...ratingTypes];

    // Summary circles — top answer per question
    final List<Map<String, dynamic>> summaries = [];
    for (final q in s.questionStats) {
      final t = q.type.toLowerCase();
      if (!analysableTypes.contains(t)) continue;
      if (q.answers.isEmpty) continue;

      if (choiceTypes.contains(t) && q.frequency.isNotEmpty) {
        final top = q.frequency.entries
            .reduce((a, b) => a.value >= b.value ? a : b);
        final pct = top.value / q.answers.length;
        summaries.add({
          'label': q.label,
          'type': t,
          'topAnswer': top.key,
          'pct': pct,
          'isRating': false
        });
      } else if (ratingTypes.contains(t)) {
        final nums = q.answers
            .map((a) => double.tryParse(a))
            .whereType<double>()
            .toList();
        if (nums.isNotEmpty) {
          final avg = nums.reduce((a, b) => a + b) / nums.length;
          final maxNum = nums.reduce((a, b) => a > b ? a : b);
          final pct = maxNum > 0 ? (avg / maxNum).clamp(0.0, 1.0) : 0.0;
          summaries.add({
            'label': q.label,
            'type': t,
            'topAnswer': avg.toStringAsFixed(1),
            'pct': pct,
            'isRating': true
          });
        }
      }
    }

    final colors = [
      AppColors.accent,
      AppColors.success,
      AppColors.accentGold,
      AppColors.primaryLight,
      AppColors.error,
      AppColors.accentLight,
    ];

    final analysisQuestions = s.questionStats
        .where((q) =>
    analysableTypes.contains(q.type.toLowerCase()) &&
        q.answers.isNotEmpty)
        .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Overall Analysis',
            style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Colors.white)),
        const SizedBox(height: 6),
        Text(
            'Top response per question across all ${s.filledCount} submissions',
            style: GoogleFonts.outfit(fontSize: 12, color: Colors.white38)),
        const SizedBox(height: 20),

        // Summary circles
        if (summaries.isNotEmpty)
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: summaries.asMap().entries.map((e) {
              final item = e.value;
              final color = colors[e.key % colors.length];
              final pct = (item['pct'] as double).clamp(0.0, 1.0);
              final isRating = item['isRating'] == true;
              final label = item['label'] as String;
              final shortLabel =
              label.length > 20 ? '${label.substring(0, 18)}…' : label;
              final topAnswer = item['topAnswer'] as String;
              final shortAnswer = topAnswer.length > 14
                  ? '${topAnswer.substring(0, 12)}…'
                  : topAnswer;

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
                    SizedBox(
                        width: 72,
                        height: 72,
                        child: CircularProgressIndicator(
                          value: pct,
                          strokeWidth: 7,
                          backgroundColor: Colors.white.withOpacity(0.06),
                          valueColor: AlwaysStoppedAnimation<Color>(color),
                        )),
                    if (isRating)
                      Row(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.star_rounded,
                            color: Colors.amber, size: 12),
                        const SizedBox(width: 2),
                        Text(topAnswer,
                            style: GoogleFonts.outfit(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: color)),
                      ])
                    else
                      Text('${(pct * 100).toInt()}%',
                          style: GoogleFonts.outfit(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: color)),
                  ]),
                  const SizedBox(height: 10),
                  Text(shortLabel,
                      textAlign: TextAlign.center,
                      style:
                      GoogleFonts.outfit(fontSize: 10, color: Colors.white54),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                        color: color.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(5)),
                    child: Text('($shortAnswer)',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.outfit(
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                            color: color),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                  ),
                ]),
              )
                  .animate()
                  .fadeIn(delay: (e.key * 40).ms)
                  .scale(
                  begin: const Offset(0.85, 0.85),
                  curve: Curves.elasticOut);
            }).toList(),
          ),

        const SizedBox(height: 28),

        // Full question breakdown
        Text('Question Analysis',
            style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Colors.white)),
        const SizedBox(height: 6),
        Text('Full answer breakdown for radio, checkbox, rating & dropdown questions',
            style: GoogleFonts.outfit(fontSize: 12, color: Colors.white38)),
        const SizedBox(height: 16),

        if (analysisQuestions.isEmpty)
          const _EmptyState(
              message: 'No radio, checkbox, rating or dropdown questions found.')
        else
          ...analysisQuestions.asMap().entries.map((e) {
            final q = e.value;
            final qColors = [
              AppColors.accent,
              AppColors.success,
              AppColors.accentGold,
              AppColors.primaryLight,
              AppColors.error,
              AppColors.accentLight
            ];
            final isChoice = choiceTypes.contains(q.type.toLowerCase());

            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.04),
                borderRadius: BorderRadius.circular(16),
                border:
                Border.all(color: Colors.white.withOpacity(0.07)),
              ),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Question header
                    Row(children: [
                      Expanded(
                          child: Text(q.label,
                              style: GoogleFonts.outfit(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white))),
                      // Type badge
                      Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                            color: AppColors.primaryLight.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(5)),
                        child: Text(q.type.toUpperCase(),
                            style: GoogleFonts.outfit(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primaryLight)),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.06),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text('${q.answers.length} responses',
                            style: GoogleFonts.outfit(
                                fontSize: 10, color: Colors.white38)),
                      ),
                    ]),
                    const SizedBox(height: 16),

                    // Choice answer bars (radio / dropdown / checkbox)
                    if (isChoice && q.frequency.isNotEmpty) ...[
                      ...(() {
                        final sorted = q.frequency.entries.toList()
                          ..sort((a, b) => b.value.compareTo(a.value));
                        return sorted.asMap().entries.map((entry) {
                          final idx = entry.key;
                          final ans = entry.value;
                          final ratio = q.answers.isEmpty
                              ? 0.0
                              : ans.value / q.answers.length;
                          final color = qColors[idx % qColors.length];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(children: [
                              Container(
                                  width: 10,
                                  height: 10,
                                  margin: const EdgeInsets.only(
                                      right: 8, top: 2),
                                  decoration: BoxDecoration(
                                      color: color,
                                      shape: BoxShape.circle)),
                              Expanded(
                                  child: Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        Row(children: [
                                          Expanded(
                                              child: Text(ans.key,
                                                  style: GoogleFonts.outfit(
                                                      fontSize: 12,
                                                      color: Colors.white70))),
                                          Text(
                                              '${ans.value} (${(ratio * 100).toStringAsFixed(1)}%)',
                                              style: GoogleFonts.outfit(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                  color: color)),
                                        ]),
                                        const SizedBox(height: 5),
                                        Stack(children: [
                                          Container(
                                              height: 8,
                                              decoration: BoxDecoration(
                                                  color: Colors.white
                                                      .withOpacity(0.05),
                                                  borderRadius:
                                                  BorderRadius.circular(
                                                      4))),
                                          FractionallySizedBox(
                                              widthFactor: ratio,
                                              child: Container(
                                                height: 8,
                                                decoration: BoxDecoration(
                                                  gradient: LinearGradient(
                                                      colors: [
                                                        color,
                                                        color.withOpacity(0.5)
                                                      ]),
                                                  borderRadius:
                                                  BorderRadius.circular(4),
                                                ),
                                              )
                                                  .animate()
                                                  .scaleX(
                                                  begin: 0,
                                                  duration: 600.ms,
                                                  curve:
                                                  Curves.easeOutExpo,
                                                  alignment:
                                                  Alignment.centerLeft)),
                                        ]),
                                      ])),
                            ]),
                          );
                        }).toList();
                      })(),
                    ]

                    // Rating average
                    else if (ratingTypes.contains(q.type.toLowerCase())) ...[
                      Builder(builder: (_) {
                        final nums = q.answers
                            .map((a) => double.tryParse(a))
                            .whereType<double>()
                            .toList();
                        final avg = nums.isEmpty
                            ? 0.0
                            : nums.reduce((a, b) => a + b) / nums.length;
                        final maxNum = nums.isEmpty
                            ? 1.0
                            : nums.reduce((a, b) => a > b ? a : b);
                        final pct = maxNum > 0
                            ? (avg / maxNum).clamp(0.0, 1.0)
                            : 0.0;
                        return Row(children: [
                          const Icon(Icons.star_rounded,
                              color: Colors.amber, size: 20),
                          const SizedBox(width: 8),
                          Text(avg.toStringAsFixed(1),
                              style: GoogleFonts.outfit(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.accentGold)),
                          const SizedBox(width: 12),
                          Expanded(
                              child: Stack(children: [
                                Container(
                                    height: 10,
                                    decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.05),
                                        borderRadius:
                                        BorderRadius.circular(5))),
                                FractionallySizedBox(
                                    widthFactor: pct,
                                    child: Container(
                                      height: 10,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(colors: [
                                          Colors.amber,
                                          Colors.amber.withOpacity(0.4)
                                        ]),
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                    )
                                        .animate()
                                        .scaleX(
                                        begin: 0,
                                        duration: 600.ms,
                                        curve: Curves.easeOutExpo,
                                        alignment:
                                        Alignment.centerLeft)),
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

// ─────────────────────────────────────────────────────────────────────────────
// Submissions Tab
// ─────────────────────────────────────────────────────────────────────────────
class _SubmissionsTab extends StatelessWidget {
  final _AnalyticsScreenState screen;
  const _SubmissionsTab({required this.screen});

  @override
  Widget build(BuildContext context) {
    final userDist = screen._userSubmissions;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(children: [
        _DarkCard(
          title: 'Submissions by User',
          icon: Icons.people_rounded,
          child: userDist.isEmpty
              ? const _EmptyState(message: 'No submission data available.')
              : _UserBarChart(data: userDist),
        ).animate().fadeIn().slideY(begin: 0.05),
        const SizedBox(height: 18),
        _DarkCard(
          title: 'All Submissions (${screen.filledCount})',
          icon: Icons.list_alt_rounded,
          trailing: screen._typedSubmissions.isEmpty
              ? null
              : _ExportMenuButton(screen: screen),
          child: screen._filledForms.isEmpty
              ? const _EmptyState(message: 'No submissions yet.')
              : Column(
              children: screen._filledForms
                  .asMap()
                  .entries
                  .take(50)
                  .map((e) => _SubmissionRow(
                index: e.key,
                data: Map<String, dynamic>.from(e.value),
                onTap: () => _showSubmissionDetail(
                    context,
                    e.key,
                    Map<String, dynamic>.from(e.value)),
              ))
                  .toList()),
        ).animate().fadeIn(delay: 100.ms),
      ]),
    );
  }

  void _showSubmissionDetail(
      BuildContext context, int index, Map<String, dynamic> data) {
    final uid = (data['userId'] ?? '').toString().toLowerCase();
    final isGuest = uid == 'unknown' || uid.isEmpty;
    final name = isGuest
        ? 'Live Submission ${index + 1}'
        : (data['username'] ?? data['name'] ?? 'User').toString();
    final List answers = data['answers'] ?? [];
    DateTime? dt;
    try {
      final ts = data['submittedAt'];
      if (ts != null) dt = DateTime.tryParse(ts.toString());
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
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2)),
            ),
            Padding(
              padding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text('${index + 1}',
                      style: GoogleFonts.outfit(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: Colors.white)),
                ),
                const SizedBox(width: 12),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name,
                              style: GoogleFonts.outfit(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white)),
                          if (dt != null)
                            Text(
                              '${dt.day}/${dt.month}/${dt.year}  '
                                  '${dt.hour.toString().padLeft(2, '0')}:'
                                  '${dt.minute.toString().padLeft(2, '0')}',
                              style: GoogleFonts.outfit(
                                  fontSize: 11, color: Colors.white38),
                            ),
                        ])),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: (isGuest
                        ? AppColors.accentGold
                        : AppColors.accent)
                        .withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: (isGuest
                            ? AppColors.accentGold
                            : AppColors.accent)
                            .withOpacity(0.4)),
                  ),
                  child: Text(isGuest ? 'GUEST' : 'USER',
                      style: GoogleFonts.outfit(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: isGuest
                            ? AppColors.accentGold
                            : AppColors.accent,
                      )),
                ),
              ]),
            ),
            const Divider(color: Colors.white10),
            Expanded(
                child: ListView.builder(
                  controller: ctrl,
                  padding: const EdgeInsets.all(16),
                  itemCount: answers.length,
                  itemBuilder: (_, i) {
                    final ans = answers[i] as Map<String, dynamic>;
                    final q = (ans['questionText'] ?? ans['label'] ??
                        'Question ${i + 1}')
                        .toString();
                    final a = (ans['answer'] ?? '—').toString();
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.03),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: Colors.white.withOpacity(0.06)),
                      ),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              Container(
                                width: 20,
                                height: 20,
                                decoration: BoxDecoration(
                                    color: AppColors.accent.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(5)),
                                child: Center(
                                    child: Text('${i + 1}',
                                        style: GoogleFonts.outfit(
                                            fontSize: 9,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.accent))),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                  child: Text(q,
                                      style: GoogleFonts.outfit(
                                          fontSize: 12,
                                          color: Colors.white54,
                                          fontWeight: FontWeight.w500))),
                            ]),
                            const SizedBox(height: 6),
                            Padding(
                              padding: const EdgeInsets.only(left: 28),
                              child: Text(a.isNotEmpty ? a : '—',
                                  style: GoogleFonts.outfit(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white)),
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
// Export Menu Button — uses typed Submissions model, no Firestore dependency
// ─────────────────────────────────────────────────────────────────────────────
class _ExportMenuButton extends StatelessWidget {
  final _AnalyticsScreenState screen;
  const _ExportMenuButton({required this.screen});

  List<m.Submissions> get _all => screen._typedSubmissions;
  List<m.Submissions> get _app =>
      _all.where((s) => !s.isGuest).toList();
  List<m.Submissions> get _live =>
      _all.where((s) => s.isGuest).toList();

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
          screen._isExporting
              ? const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                  color: AppColors.success, strokeWidth: 2))
              : Icon(Icons.download_rounded,
              color: AppColors.success, size: 14),
          const SizedBox(width: 5),
          Text('Export',
              style: GoogleFonts.outfit(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.success)),
        ]),
      ),
      tooltip: 'Export Submissions',
      color: const Color(0xFF0D1F30),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      onSelected: (value) {
        switch (value) {
          case 'xlsx_all':
            screen._exportToExcel(_all);
            break;
          case 'xlsx_app':
            screen._exportToExcel(_app);
            break;
          case 'xlsx_live':
            screen._exportToExcel(_live);
            break;
        }
      },
      itemBuilder: (_) => [
        PopupMenuItem(
          enabled: false,
          height: 28,
          child: Text('EXCEL',
              style: GoogleFonts.outfit(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Colors.white38,
                  letterSpacing: 1.1)),
        ),
        PopupMenuItem(
          value: 'xlsx_all',
          child: Row(children: [
            Icon(Icons.table_chart, color: AppColors.success, size: 18),
            const SizedBox(width: 10),
            Text('Export All (${_all.length})',
                style: GoogleFonts.outfit(color: Colors.white70)),
          ]),
        ),
        PopupMenuItem(
          value: 'xlsx_app',
          child: Row(children: [
            Icon(Icons.phone_android, color: AppColors.success, size: 18),
            const SizedBox(width: 10),
            Text('Export User Submissions (${_app.length})',
                style: GoogleFonts.outfit(color: Colors.white70)),
          ]),
        ),
        PopupMenuItem(
          value: 'xlsx_live',
          child: Row(children: [
            Icon(Icons.public, color: AppColors.success, size: 18),
            const SizedBox(width: 10),
            Text('Export Guest Submissions (${_live.length})',
                style: GoogleFonts.outfit(color: Colors.white70)),
          ]),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Charts
// ─────────────────────────────────────────────────────────────────────────────
class _UserBarChart extends StatelessWidget {
  final Map<String, int> data;
  const _UserBarChart({required this.data});

  @override
  Widget build(BuildContext context) {
    final sorted = data.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final max = sorted.isEmpty ? 1 : sorted.first.value;
    final colors = [
      AppColors.accent,
      AppColors.success,
      AppColors.accentGold,
      AppColors.primaryLight,
      AppColors.error,
      AppColors.accentLight
    ];
    return Column(
        children: sorted.take(8).toList().asMap().entries.map((e) {
          final ratio = e.value.value / max;
          final color = colors[e.key % colors.length];
          return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(children: [
                SizedBox(
                    width: 90,
                    child: Text(e.value.key,
                        style: GoogleFonts.outfit(
                            fontSize: 11, color: Colors.white54),
                        overflow: TextOverflow.ellipsis)),
                const SizedBox(width: 10),
                Expanded(
                    child: Stack(children: [
                      Container(
                          height: 28,
                          decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.03),
                              borderRadius: BorderRadius.circular(6))),
                      FractionallySizedBox(
                          widthFactor: ratio,
                          child: Container(
                            height: 28,
                            decoration: BoxDecoration(
                                gradient: LinearGradient(colors: [
                                  color.withOpacity(0.8),
                                  color.withOpacity(0.4)
                                ]),
                                borderRadius: BorderRadius.circular(6)),
                          )
                              .animate()
                              .scaleX(
                              begin: 0,
                              duration: 600.ms,
                              curve: Curves.easeOutExpo,
                              alignment: Alignment.centerLeft)),
                      Positioned.fill(
                          child: Align(
                              alignment: Alignment.centerLeft,
                              child: Padding(
                                  padding: const EdgeInsets.only(left: 10),
                                  child: Text('${e.value.value}',
                                      style: GoogleFonts.outfit(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white))))),
                    ])),
              ]));
        }).toList());
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Shared widgets
// ─────────────────────────────────────────────────────────────────────────────
class _KpiCard extends StatelessWidget {
  final IconData icon;
  final String value, label;
  final Color color;
  final String? suffix;
  const _KpiCard(
      {required this.icon,
        required this.value,
        required this.label,
        required this.color,
        this.suffix});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: color.withOpacity(0.07),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: color.withOpacity(0.2)),
      boxShadow: [
        BoxShadow(
            color: color.withOpacity(0.07),
            blurRadius: 14,
            offset: const Offset(0, 6))
      ],
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(9)),
            child: Icon(icon, color: color, size: 18)),
        const Spacer(),
        if (suffix != null)
          Text(suffix!,
              style: GoogleFonts.outfit(fontSize: 10, color: Colors.white24)),
      ]),
      const SizedBox(height: 10),
      Text(value,
          style: GoogleFonts.outfit(
              fontSize: 26, fontWeight: FontWeight.w800, color: color)),
      const SizedBox(height: 2),
      Text(label,
          style: GoogleFonts.outfit(fontSize: 11, color: Colors.white38)),
    ]),
  );
}

class _CompletionGauge extends StatelessWidget {
  final double pct;
  final int filled;
  final int? target;
  const _CompletionGauge(
      {required this.pct, required this.filled, required this.target});

  @override
  Widget build(BuildContext context) {
    final color = pct >= 80
        ? AppColors.success
        : pct >= 50
        ? AppColors.accent
        : AppColors.accentGold;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.04),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.07))),
      child: Column(children: [
        Text('Completion',
            style: GoogleFonts.outfit(
                fontSize: 12,
                color: Colors.white38,
                fontWeight: FontWeight.w500)),
        const SizedBox(height: 20),
        Stack(alignment: Alignment.center, children: [
          SizedBox(
              width: 120,
              height: 120,
              child: CircularProgressIndicator(
                  value: pct / 100,
                  strokeWidth: 12,
                  backgroundColor: Colors.white.withOpacity(0.06),
                  valueColor: AlwaysStoppedAnimation<Color>(color))),
          Column(mainAxisSize: MainAxisSize.min, children: [
            Text('${pct.toInt()}%',
                style: GoogleFonts.outfit(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: color)),
            Text('done',
                style:
                GoogleFonts.outfit(fontSize: 10, color: Colors.white30)),
          ]),
        ]),
        const SizedBox(height: 16),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('$filled',
              style: GoogleFonts.outfit(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.success)),
          Text(' / ',
              style:
              GoogleFonts.outfit(fontSize: 14, color: Colors.white24)),
          Text(target?.toString() ?? '∞',
              style: GoogleFonts.outfit(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.white38)),
        ]),
        Text('responses / target',
            style: GoogleFonts.outfit(fontSize: 10, color: Colors.white24)),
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
    decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.07))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Form Details',
          style: GoogleFonts.outfit(
              fontSize: 12,
              color: Colors.white38,
              fontWeight: FontWeight.w500)),
      const SizedBox(height: 16),
      _StatusRow(
          label: 'Status',
          value: screen.isActive ? 'Active' : 'Inactive',
          color: screen.isActive ? AppColors.success : AppColors.error),
      _StatusRow(
          label: 'Mode',
          value: screen.isLive
              ? 'Live'
              : screen.isPublished
              ? 'Published'
              : 'Draft',
          color: screen.isLive
              ? AppColors.accentLight
              : screen.isPublished
              ? AppColors.accent
              : AppColors.accentGold),
      _StatusRow(
          label: 'Questions',
          value: '${screen.totalQuestions}',
          color: AppColors.primaryLight),
      _StatusRow(
          label: 'Answered Q\'s',
          value:
          '${screen.questionStats.where((q) => q.answers.isNotEmpty).length} / ${screen.totalQuestions}',
          color: AppColors.success),
      _StatusRow(
          label: 'Form ID',
          value: screen.widget.formId.length > 14
              ? '${screen.widget.formId.substring(0, 14)}…'
              : screen.widget.formId,
          color: Colors.white24),
    ]),
  );
}

class _StatusRow extends StatelessWidget {
  final String label, value;
  final Color color;
  const _StatusRow(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(children: [
      Container(
          width: 3,
          height: 14,
          decoration: BoxDecoration(
              color: color, borderRadius: BorderRadius.circular(2))),
      const SizedBox(width: 10),
      Expanded(
          child: Text(label,
              style: GoogleFonts.outfit(
                  fontSize: 13, color: Colors.white38))),
      Text(value,
          style: GoogleFonts.outfit(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: color)),
    ]),
  );
}

class _DarkCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;
  final Widget? trailing;
  const _DarkCard(
      {required this.title,
        required this.icon,
        required this.child,
        this.trailing});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.07))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Icon(icon, color: AppColors.accent, size: 15),
        const SizedBox(width: 8),
        Expanded(
            child: Text(title,
                style: GoogleFonts.outfit(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Colors.white70))),
        if (trailing != null) trailing!,
      ]),
      Divider(color: Colors.white.withOpacity(0.05), height: 20),
      child,
    ]),
  );
}

class _SubmissionRow extends StatelessWidget {
  final int index;
  final Map<String, dynamic> data;
  final VoidCallback? onTap;
  const _SubmissionRow(
      {required this.index, required this.data, this.onTap});

  @override
  Widget build(BuildContext context) {
    final uid = (data['userId'] ?? '').toString().toLowerCase();
    final isGuest = uid == 'unknown' || uid.isEmpty;
    final name = isGuest
        ? 'Guest Submission ${index + 1}'
        : (data['username'] ?? data['name'] ?? 'User').toString().trim();
    DateTime? dt;
    try {
      final ts = data['submittedAt'];
      if (ts != null) dt = DateTime.tryParse(ts.toString());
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
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                  color: AppColors.accent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(7)),
              child: Center(
                  child: Text('${index + 1}',
                      style: GoogleFonts.outfit(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.accent))),
            ),
            const SizedBox(width: 12),
            Expanded(
                child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Submission ${index + 1}',
                      style: GoogleFonts.outfit(
                          fontSize: 12,
                          color: AppColors.accentLight,
                          fontWeight: FontWeight.w700,
                          decoration: TextDecoration.underline,
                          decorationColor: AppColors.accentLight)),
                  Text(name,
                      style:
                      GoogleFonts.outfit(fontSize: 11, color: Colors.white54)),
                  if (dt != null)
                    Text(
                        '${dt.day}/${dt.month}/${dt.year}  '
                            '${dt.hour.toString().padLeft(2, '0')}:'
                            '${dt.minute.toString().padLeft(2, '0')}',
                        style: GoogleFonts.outfit(
                            fontSize: 10, color: Colors.white30)),
                ])),
            const Icon(Icons.chevron_right_rounded,
                color: Colors.white24, size: 18),
            const SizedBox(width: 4),
            Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(5)),
              child: Text('Submitted',
                  style: GoogleFonts.outfit(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: AppColors.success)),
            ),
          ]),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String label;
  final Color color;
  const _StatusPill({required this.label, required this.color});

  @override
  Widget build(BuildContext context) => Container(
    padding:
    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.4))),
    child: Text(label,
        style: GoogleFonts.outfit(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: color,
            letterSpacing: 0.5)),
  );
}

class _QuickPill extends StatelessWidget {
  final IconData icon;
  final String value, label;
  final Color color;
  const _QuickPill(
      {required this.icon,
        required this.value,
        required this.label,
        required this.color});

  @override
  Widget build(BuildContext context) => Container(
    padding:
    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.25))),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, color: color, size: 13),
      const SizedBox(width: 6),
      Text('$value  ',
          style: GoogleFonts.outfit(
              fontSize: 13, fontWeight: FontWeight.w700, color: color)),
      Text(label,
          style: GoogleFonts.outfit(
              fontSize: 11, color: color.withOpacity(0.7))),
    ]),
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
      Text(message,
          textAlign: TextAlign.center,
          style: GoogleFonts.outfit(
              fontSize: 13, color: Colors.white24, height: 1.6)),
    ]),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Internal data class
// ─────────────────────────────────────────────────────────────────────────────
class _QuestionStat {
  final String id, label, type;
  final List<String> answers;
  final Map<String, int> frequency;
  final double responseRate;
  _QuestionStat({
    required this.id,
    required this.label,
    required this.type,
    required this.answers,
    required this.frequency,
    required this.responseRate,
  });
}