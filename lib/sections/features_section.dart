import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../constants.dart';

class FeaturesSection extends StatelessWidget {
  const FeaturesSection({super.key});

  static const _adminFeatures = [
    {'icon': Icons.dashboard_customize_rounded, 'title': 'Visual Form Builder', 'desc': 'Drag-and-drop builder with 12+ question types, conditional logic, and multi-section layouts.', 'tag': 'Admin'},
    {'icon': Icons.account_tree_rounded, 'title': 'Conditional Logic', 'desc': 'Show/hide questions based on equals, not-equals, or numeric range conditions.', 'tag': 'Admin'},
    {'icon': Icons.people_rounded, 'title': 'Role & Permissions', 'desc': 'Granular RBAC — assign roles like Data Enumerator, Supervisor, Admin with per-feature access.', 'tag': 'Admin'},
    {'icon': Icons.assignment_turned_in_rounded, 'title': 'Form Assignments', 'desc': 'Assign specific surveys to specific users with deadline and expiry controls.', 'tag': 'Admin'},
    {'icon': Icons.file_download_rounded, 'title': 'Excel Export', 'desc': 'Export survey responses, analytics, and form data to structured Excel files with one click.', 'tag': 'Admin'},
    {'icon': Icons.analytics_rounded, 'title': 'Response Analytics', 'desc': 'Charts, graphs, maps and circle diagrams for each survey — all auto-generated.', 'tag': 'Admin'},
    {'icon': Icons.history_rounded, 'title': 'Survey History', 'desc': 'Full audit trail of submissions, edits and status changes across your entire form library.', 'tag': 'Admin'},
    {'icon': Icons.table_chart_rounded, 'title': 'Live Dashboard', 'desc': 'Real-time overview of all active surveys, pending responses, and completion stats.', 'tag': 'Admin'},
  ];

  static const _appFeatures = [
    {'icon': Icons.offline_bolt_rounded, 'title': 'Offline Data Capture', 'desc': 'Field agents fill surveys without internet. Data auto-syncs when connectivity returns.', 'tag': 'App'},
    {'icon': Icons.location_on_rounded, 'title': 'GPS Location Tagging', 'desc': 'Automatically attach GPS coordinates to every submission for geographic analysis.', 'tag': 'App'},
    {'icon': Icons.camera_alt_rounded, 'title': 'Media Attachments', 'desc': 'Capture photos, audio, and video directly within survey questions.', 'tag': 'App'},
    {'icon': Icons.preview_rounded, 'title': 'Survey Preview', 'desc': 'Preview all questions before starting — read-only view shows conditional questions too.', 'tag': 'App'},
  ];

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 768;
    final cols = isDesktop ? 4 : 2;

    return Container(
      width: double.infinity,
      color: AppColors.lightGray,
      padding: const EdgeInsets.symmetric(vertical: AppSizes.sectionPaddingV, horizontal: AppSizes.sectionPaddingH),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxWidth),
          child: Column(
            children: [
              // Section header
              _SectionLabel(tag: 'KEY FEATURES', title: 'Everything You Need to\nManage Surveys at Scale'),
              const SizedBox(height: 16),
              Text(
                'A complete ecosystem — powerful Admin Panel for managers and a polished mobile app for field workers.',
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(fontSize: 16, color: AppColors.mediumGray, height: 1.6),
              ),
              const SizedBox(height: 56),

              // Admin Panel label
              _TabLabel(label: '🖥  Admin Panel', color: AppColors.primary),
              const SizedBox(height: 20),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: cols,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: isDesktop ? 1.35 : 1.1,
                children: _adminFeatures.asMap().entries.map((e) =>
                    _FeatureCard(data: e.value, index: e.key, color: AppColors.primary)
                ).toList(),
              ),

              const SizedBox(height: 40),

              // Mobile App label
              _TabLabel(label: '📱  Mobile App', color: AppColors.accent),
              const SizedBox(height: 20),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: cols,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: isDesktop ? 1.35 : 1.1,
                children: _appFeatures.asMap().entries.map((e) =>
                    _FeatureCard(data: e.value, index: e.key, color: AppColors.accent)
                ).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabLabel extends StatelessWidget {
  final String label;
  final Color color;
  const _TabLabel({required this.label, required this.color});
  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Text(label, style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w700, color: color)),
    ),
  );
}

class _FeatureCard extends StatefulWidget {
  final Map<String, dynamic> data;
  final int index;
  final Color color;
  const _FeatureCard({required this.data, required this.index, required this.color});
  @override
  State<_FeatureCard> createState() => _FeatureCardState();
}

class _FeatureCardState extends State<_FeatureCard> {
  bool _hovered = false;
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: _hovered ? widget.color : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _hovered ? widget.color : AppColors.borderColor),
          boxShadow: _hovered
              ? [BoxShadow(color: widget.color.withOpacity(0.25), blurRadius: 24, offset: const Offset(0, 8))]
              : [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: _hovered ? Colors.white.withOpacity(0.15) : widget.color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(widget.data['icon'] as IconData,
                color: _hovered ? Colors.white : widget.color, size: 22),
          ),
          const SizedBox(height: 14),
          Text(widget.data['title']!,
              style: GoogleFonts.outfit(
                  fontSize: 14, fontWeight: FontWeight.w700,
                  color: _hovered ? Colors.white : AppColors.primary)),
          const SizedBox(height: 6),
          Expanded(
            child: Text(widget.data['desc']!,
                style: GoogleFonts.outfit(
                    fontSize: 12, color: _hovered ? Colors.white70 : AppColors.mediumGray, height: 1.5)),
          ),
        ]),
      ).animate().fadeIn(delay: (widget.index * 60).ms).scale(begin: const Offset(0.95, 0.95)),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String tag;
  final String title;
  const _SectionLabel({required this.tag, required this.title});
  @override
  Widget build(BuildContext context) => Column(children: [
    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(width: 32, height: 2, color: AppColors.accent),
      const SizedBox(width: 10),
      Text(tag, style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.accent, letterSpacing: 2.5)),
      const SizedBox(width: 10),
      Container(width: 32, height: 2, color: AppColors.accent),
    ]),
    const SizedBox(height: 14),
    Text(title,
        textAlign: TextAlign.center,
        style: GoogleFonts.outfit(fontSize: 36, fontWeight: FontWeight.w800, color: AppColors.primary, height: 1.2, letterSpacing: -0.5)),
  ]);
}
