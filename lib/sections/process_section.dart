import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../constants.dart';

class ProcessSection extends StatefulWidget {
  const ProcessSection({super.key});
  @override
  State<ProcessSection> createState() => _ProcessSectionState();
}

class _ProcessSectionState extends State<ProcessSection> {
  int _activeStep = 0;

  static const _steps = [
    {'num': '01', 'title': 'Design Your Survey', 'desc': 'Use the visual form builder to create sections, pages, and questions. Add conditional logic so questions appear only when relevant.', 'items': ['12+ Question Types', 'Conditional Logic', 'Multi-page Layouts'], 'icon': Icons.design_services_rounded},
    {'num': '02', 'title': 'Assign to Field Teams', 'desc': 'Set roles and assign surveys to specific enumerators. Configure expiry dates, targets and submission limits.', 'items': ['Role-based Access', 'User Assignment', 'Expiry Controls'], 'icon': Icons.group_rounded},
    {'num': '03', 'title': 'Collect in the Field', 'desc': 'Field agents use the mobile app to fill surveys — online or offline. Photos, GPS and media are captured automatically.', 'items': ['Offline Support', 'GPS Tagging', 'Media Capture'], 'icon': Icons.mobile_friendly_rounded},
    {'num': '04', 'title': 'Analyze & Export', 'desc': 'Real-time analytics dashboards show completion rates, response trends and geographic distribution. Export to Excel anytime.', 'items': ['Live Analytics', 'Charts & Maps', 'Excel Export'], 'icon': Icons.analytics_rounded},
  ];

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;
    return Container(
      width: double.infinity,
      color: AppColors.lightGray,
      padding: const EdgeInsets.symmetric(vertical: AppSizes.sectionPaddingV, horizontal: AppSizes.sectionPaddingH),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxWidth),
          child: Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Container(width: 32, height: 2, color: AppColors.accent),
              const SizedBox(width: 10),
              Text('HOW IT WORKS', style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.accent, letterSpacing: 2.5)),
              const SizedBox(width: 10),
              Container(width: 32, height: 2, color: AppColors.accent),
            ]),
            const SizedBox(height: 14),
            Text('Simple 4-Step Process',
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(fontSize: 36, fontWeight: FontWeight.w800, color: AppColors.primary, height: 1.2)),
            const SizedBox(height: 56),

            isDesktop
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Step tabs
                      Expanded(
                        flex: 4,
                        child: Column(
                          children: _steps.asMap().entries.map((e) => _StepTab(
                            step: e.value,
                            index: e.key,
                            isActive: _activeStep == e.key,
                            onTap: () => setState(() => _activeStep = e.key),
                          )).toList(),
                        ),
                      ),
                      const SizedBox(width: 56),
                      // Detail panel
                      Expanded(
                        flex: 6,
                        child: _StepDetail(step: _steps[_activeStep]),
                      ),
                    ],
                  )
                : Column(children: _steps.asMap().entries.map((e) => _StepCard(step: e.value, index: e.key)).toList()),
          ]),
        ),
      ),
    );
  }
}

class _StepTab extends StatelessWidget {
  final Map<String, dynamic> step;
  final int index;
  final bool isActive;
  final VoidCallback onTap;
  const _StepTab({required this.step, required this.index, required this.isActive, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isActive ? AppColors.primary : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isActive ? AppColors.primary : AppColors.borderColor),
        boxShadow: isActive ? [BoxShadow(color: AppColors.primary.withOpacity(0.2), blurRadius: 16, offset: const Offset(0, 6))] : [],
      ),
      child: Row(children: [
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(
            color: isActive ? Colors.white.withOpacity(0.15) : AppColors.primary.withOpacity(0.08),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(step['icon'] as IconData, color: isActive ? Colors.white : AppColors.primary, size: 18),
        ),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(step['num'] as String, style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.w600, color: isActive ? Colors.white54 : AppColors.mediumGray, letterSpacing: 1)),
          Text(step['title'] as String, style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w700, color: isActive ? Colors.white : AppColors.primary)),
        ])),
        Icon(Icons.chevron_right_rounded, color: isActive ? Colors.white54 : AppColors.mediumGray, size: 18),
      ]),
    ),
  );
}

class _StepDetail extends StatelessWidget {
  final Map<String, dynamic> step;
  const _StepDetail({required this.step});
  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: const Duration(milliseconds: 300),
    child: Container(
      key: ValueKey(step['num']),
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderColor),
        boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.06), blurRadius: 24, offset: const Offset(0, 8))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(12)),
            child: Icon(step['icon'] as IconData, color: Colors.white, size: 26),
          ),
          const SizedBox(width: 16),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Step ${step['num']}', style: GoogleFonts.outfit(fontSize: 12, color: AppColors.accent, fontWeight: FontWeight.w600, letterSpacing: 1)),
            Text(step['title'] as String, style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.primary)),
          ]),
        ]),
        const SizedBox(height: 20),
        Text(step['desc'] as String, style: GoogleFonts.outfit(fontSize: 15, color: AppColors.mediumGray, height: 1.7)),
        const SizedBox(height: 24),
        Wrap(
          spacing: 10, runSpacing: 10,
          children: (step['items'] as List<String>).map((item) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: AppColors.accent.withOpacity(0.08),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.accent.withOpacity(0.2)),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.check_circle_rounded, color: AppColors.accent, size: 14),
              const SizedBox(width: 6),
              Text(item, style: GoogleFonts.outfit(fontSize: 13, color: AppColors.accent, fontWeight: FontWeight.w600)),
            ]),
          )).toList(),
        ),
      ]),
    ).animate().fadeIn().slideX(begin: 0.05),
  );
}

class _StepCard extends StatelessWidget {
  final Map<String, dynamic> step;
  final int index;
  const _StepCard({required this.step, required this.index});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 16),
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.borderColor),
    ),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        width: 44, height: 44,
        decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(12)),
        child: Icon(step['icon'] as IconData, color: Colors.white, size: 22),
      ),
      const SizedBox(width: 16),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Step ${step['num']}', style: GoogleFonts.outfit(fontSize: 11, color: AppColors.accent, fontWeight: FontWeight.w600)),
        Text(step['title'] as String, style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.primary)),
        const SizedBox(height: 4),
        Text(step['desc'] as String, style: GoogleFonts.outfit(fontSize: 13, color: AppColors.mediumGray, height: 1.5)),
      ])),
    ]),
  ).animate().fadeIn(delay: (index * 100).ms).slideY(begin: 0.1);
}
