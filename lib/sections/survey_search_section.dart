import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../constants.dart';
import '../screens/analytics_screen.dart';

class SurveySearchSection extends StatefulWidget {
  const SurveySearchSection({super.key});
  @override
  State<SurveySearchSection> createState() => _SurveySearchSectionState();
}

class _SurveySearchSectionState extends State<SurveySearchSection> {
  final _ctrl = TextEditingController();
  bool _isLoading = false;
  Map<String, dynamic>? _formData;
  String? _error;
  String? _loadedId;

  Future<void> _search() async {
    final id = _ctrl.text.trim();
    if (id.isEmpty) return;
    setState(() { _isLoading = true; _error = null; _formData = null; });
    try {
      final doc = await FirebaseFirestore.instance.collection('forms').doc(id).get();
      if (!doc.exists) {
        setState(() { _error = 'No form found with ID "$id"'; _isLoading = false; });
        return;
      }
      if (!mounted) return;
      setState(() => _isLoading = false);
      Navigator.push(context, PageRouteBuilder(
        pageBuilder: (_, __, ___) => AnalyticsScreen(formData: doc.data()!, formId: id),
        transitionsBuilder: (_, anim, __, child) => FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 400),
      ));
    } catch (e) {
      setState(() { _error = 'Error: ${e.toString()}'; _isLoading = false; });
    }
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(gradient: AppColors.heroGradient),
      padding: const EdgeInsets.symmetric(vertical: AppSizes.sectionPaddingV, horizontal: AppSizes.sectionPaddingH),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxWidth),
          child: Column(
            children: [
              // Header
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Container(width: 32, height: 2, color: AppColors.accentLight.withOpacity(0.4)),
                const SizedBox(width: 10),
                Text('SURVEY ANALYTICS', style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.accentLight, letterSpacing: 2.5)),
                const SizedBox(width: 10),
                Container(width: 32, height: 2, color: AppColors.accentLight.withOpacity(0.4)),
              ]).animate().fadeIn(),
              const SizedBox(height: 14),
              Text('Instant Survey Intelligence',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.outfit(fontSize: 36, fontWeight: FontWeight.w800, color: Colors.white, height: 1.2)
              ).animate().fadeIn(delay: 100.ms),
              const SizedBox(height: 12),
              Text('Enter any Form Document ID to get complete analytics, stats and insights.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.outfit(fontSize: 16, color: Colors.white60, height: 1.6)
              ).animate().fadeIn(delay: 200.ms),
              const SizedBox(height: 40),

              // Search bar
              Container(
                constraints: const BoxConstraints(maxWidth: 640),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white.withOpacity(0.15)),
                ),
                child: Row(children: [
                    const SizedBox(width: 16),
                const Icon(Icons.search_rounded, color: AppColors.accentLight, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    onSubmitted: (_) => _search(),
                    style: GoogleFonts.outfit(color: Colors.white, fontSize: 15),
                    decoration: InputDecoration(
                      hintText: 'Enter Form Document ID (e.g. xK9mP2...) ',
                      hintStyle: GoogleFonts.outfit(color: Colors.white38, fontSize: 14),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 18),
                    ),
                  ),
                ),
                MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: _isLoading ? null : _search,
                        child: Container(
                          margin: const EdgeInsets.all(6),
                          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                          decoration: BoxDecoration(
                            gradient: AppColors.accentGradient,
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [BoxShadow(color: AppColors.accent.withOpacity(0.4), blurRadius: 12, offset: const Offset(0, 4))],
                          ),
                          child: _isLoading
                              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                              : Text('Analyze', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
                        ),
                      ),
                    ),

              ).animate().fadeIn(delay: 300.ms).scale(begin: const Offset(0.97, 0.97)),

              // Error
              if (_error != null) ...[
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(color: AppColors.error.withOpacity(0.15), borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.error.withOpacity(0.4))),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.error_outline_rounded, color: AppColors.error, size: 18),
                    const SizedBox(width: 8),
                    Text(_error!, style: GoogleFonts.outfit(color: AppColors.error, fontSize: 14)),
                  ]),
                ),
              ],

              // Results
              if (_formData != null) ...[
                const SizedBox(height: 40),
                _SurveyAnalyticsView(formData: _formData!, formId: _loadedId!),
              ],
            ],
          ),
        ),
      ]),
    ))
    );
  }
}

class _SurveyAnalyticsView extends StatelessWidget {
  final Map<String, dynamic> formData;
  final String formId;
  const _SurveyAnalyticsView({required this.formData, required this.formId});

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;
    final filledForms = (formData['filledForms'] as List?)?.length ?? 0;
    final noOfCount = formData['noOfCount'] as int?;
    final completionRate = noOfCount != null && noOfCount > 0
        ? (filledForms / noOfCount * 100).clamp(0, 100).toInt()
        : null;
    final sections = (formData['sections'] as List?) ?? [];
    int totalQuestions = 0;
    for (final s in sections) {
      final pages = (s['pages'] as List?) ?? [];
      for (final p in pages) {
        totalQuestions += ((p['questions'] as List?) ?? []).length;
      }
    }
    final isActive = formData['isActive'] ?? false;
    final isLive = formData['isLive'] ?? false;

    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Form header
        Row(children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(gradient: AppColors.accentGradient, borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.assignment_rounded, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(formData['title'] ?? 'Untitled Form',
                style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white)),
            Text('ID: $formId', style: GoogleFonts.outfit(fontSize: 12, color: Colors.white38, letterSpacing: 0.5)),
          ])),
          Row(mainAxisSize: MainAxisSize.min, children: [
            _StatusBadge(label: isLive ? 'LIVE' : 'DRAFT', color: isLive ? AppColors.success : AppColors.accentGold),
            const SizedBox(width: 8),
            _StatusBadge(label: isActive ? 'ACTIVE' : 'INACTIVE', color: isActive ? AppColors.accent : AppColors.mediumGray),
          ]),
        ]),

        const SizedBox(height: 24),
        Divider(color: Colors.white12),
        const SizedBox(height: 24),

        // Stats grid
        GridView.count(
          shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: isDesktop ? 4 : 2,
          crossAxisSpacing: 16, mainAxisSpacing: 16,
          childAspectRatio: 1.6,
          children: [
            _AnalyticCard(icon: Icons.how_to_vote_rounded, value: filledForms.toString(), label: 'Total Responses', color: AppColors.success),
            _AnalyticCard(icon: Icons.help_outline_rounded, value: totalQuestions.toString(), label: 'Questions', color: AppColors.accent),
            _AnalyticCard(icon: Icons.flag_rounded, value: noOfCount?.toString() ?? '—', label: 'Target', color: AppColors.accentGold),
            _AnalyticCard(
              icon: Icons.donut_large_rounded,
              value: completionRate != null ? '$completionRate%' : '—',
              label: 'Completion Rate',
              color: AppColors.primaryLight,
            ),
          ],
        ),

        if (completionRate != null) ...[
          const SizedBox(height: 24),
          // Progress bar
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Completion Progress', style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white70)),
              Text('$filledForms / $noOfCount responses', style: GoogleFonts.outfit(fontSize: 12, color: Colors.white38)),
            ]),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: completionRate / 100,
                minHeight: 12,
                backgroundColor: Colors.white10,
                valueColor: AlwaysStoppedAnimation<Color>(
                  completionRate >= 80 ? AppColors.success : completionRate >= 50 ? AppColors.accentGold : AppColors.accent,
                ),
              ),
            ),
          ]),
        ],

        const SizedBox(height: 24),
        // Bar chart of responses by section
        if (sections.isNotEmpty) ...[
          Text('Questions per Section', style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white70)),
          const SizedBox(height: 16),
          _SectionBarChart(sections: sections),
        ],

        const SizedBox(height: 24),
        // Export button
        Align(
          alignment: Alignment.centerRight,
          child: _ExportButton(formId: formId, formData: formData),
        ),
      ]),
    ).animate().fadeIn().scale(begin: const Offset(0.97, 0.97));
  }
}

class _SectionBarChart extends StatelessWidget {
  final List sections;
  const _SectionBarChart({required this.sections});
  @override
  Widget build(BuildContext context) {
    final items = sections.take(6).map((s) {
      final pages = (s['pages'] as List?) ?? [];
      int q = 0;
      for (final p in pages) { q += ((p['questions'] as List?) ?? []).length; }
      return {'title': s['title'] ?? 'Section', 'count': q};
    }).toList();
    final max = items.fold<int>(1, (m, i) => (i['count'] as int) > m ? (i['count'] as int) : m);
    return Column(
      children: items.map((item) {
        final ratio = (item['count'] as int) / max;
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(children: [
            SizedBox(width: 110, child: Text(
              (item['title'] as String).length > 14
                  ? '${(item['title'] as String).substring(0, 14)}…'
                  : item['title'] as String,
              style: GoogleFonts.outfit(fontSize: 11, color: Colors.white54),
            )),
            const SizedBox(width: 10),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: ratio, minHeight: 16,
                  backgroundColor: Colors.white10,
                  valueColor: const AlwaysStoppedAnimation<Color>(AppColors.accent),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text('${item['count']}', style: GoogleFonts.outfit(fontSize: 12, color: AppColors.accentLight, fontWeight: FontWeight.w700)),
          ]),
        );
      }).toList(),
    );
  }
}

class _ExportButton extends StatefulWidget {
  final String formId;
  final Map<String, dynamic> formData;
  const _ExportButton({required this.formId, required this.formData});
  @override
  State<_ExportButton> createState() => _ExportButtonState();
}

class _ExportButtonState extends State<_ExportButton> {
  bool _exporting = false;

  Future<void> _export() async {
    setState(() => _exporting = true);
    await Future.delayed(const Duration(seconds: 1)); // Simulate
    if (mounted) setState(() => _exporting = false);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Excel export ready! (Integration with admin panel)',
          style: GoogleFonts.outfit()),
      backgroundColor: AppColors.success,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      margin: const EdgeInsets.all(16),
    ));
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: _exporting ? null : _export,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.success.withOpacity(0.15),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.success.withOpacity(0.4)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        _exporting
            ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.success))
            : const Icon(Icons.download_rounded, color: AppColors.success, size: 18),
        const SizedBox(width: 8),
        Text(_exporting ? 'Exporting...' : 'Export to Excel',
            style: GoogleFonts.outfit(color: AppColors.success, fontWeight: FontWeight.w600, fontSize: 13)),
      ]),
    ),
  );
}

class _AnalyticCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;
  const _AnalyticCard({required this.icon, required this.value, required this.label, required this.color});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: color.withOpacity(0.08),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: color.withOpacity(0.25)),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
      Row(children: [
        Icon(icon, color: color, size: 18),
        const Spacer(),
      ]),
      const SizedBox(height: 8),
      Text(value, style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w800, color: color)),
      Text(label, style: GoogleFonts.outfit(fontSize: 11, color: Colors.white54)),
    ]),
  );
}

class _StatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  const _StatusBadge({required this.label, required this.color});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(6), border: Border.all(color: color.withOpacity(0.4))),
    child: Text(label, style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.w700, color: color, letterSpacing: 0.5)),
  );
}
