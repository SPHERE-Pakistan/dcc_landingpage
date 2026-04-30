import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../constants.dart';

class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;
    return Container(
      width: double.infinity,
      color: AppColors.white,
      padding: const EdgeInsets.symmetric(vertical: AppSizes.sectionPaddingV, horizontal: AppSizes.sectionPaddingH),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxWidth),
          child: isDesktop
              ? Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
            Expanded(flex: 5, child: _buildVisual()),
            const SizedBox(width: 72),
            Expanded(flex: 6, child: _buildContent()),
          ])
              : Column(children: [_buildVisual(), const SizedBox(height: 48), _buildContent()]),
        ),
      ),
    );
  }

  Widget _buildVisual() {
    return SizedBox(
      height: 420,
      child: Stack(
        children: [
          Positioned(
            bottom: 0, left: 0, right: 60,
            child: Container(
              height: 340,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                  colors: [Color(0xFF011F2B), Color(0xFF04526E)],
                ),
              ),
              child: Stack(children: [
                Positioned.fill(child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.network(
                    'https://images.unsplash.com/photo-1551288049-bebda4e38f71?w=800',
                    fit: BoxFit.cover,
                    color: AppColors.primary.withOpacity(0.6),
                    colorBlendMode: BlendMode.overlay,
                    errorBuilder: (_, __, ___) => Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: AppColors.heroGradient,
                      ),
                      child: const Icon(Icons.dashboard_rounded, size: 80, color: Colors.white24),
                    ),
                  ),
                )),
                // Overlay stats
                Positioned(bottom: 20, left: 20, right: 20,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white.withOpacity(0.15)),

                    ),
                    child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                      _InlineStatItem('500+', 'Surveys'),
                      Container(width: 1, height: 30, color: Colors.white30),
                      _InlineStatItem('12K+', 'Responses'),
                      Container(width: 1, height: 30, color: Colors.white30),
                      _InlineStatItem('99.5%', 'Uptime'),
                    ]),
                  ),
                ),
              ]),
            ).animate().fadeIn(duration: 700.ms).slideX(begin: -0.15),
          ),
          Positioned(
            top: 0, right: 0,
            child: Container(
              width: 180, height: 200,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: AppColors.accentGradient,
                boxShadow: [BoxShadow(color: AppColors.accent.withOpacity(0.35), blurRadius: 28, offset: const Offset(0, 12))],
              ),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(Icons.public_rounded, color: Colors.white, size: 48),
                const SizedBox(height: 12),
                Text('Global\nPlatform', textAlign: TextAlign.center,
                    style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
              ]),
            ).animate().fadeIn(delay: 300.ms).slideX(begin: 0.15),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Container(width: 40, height: 3, decoration: BoxDecoration(gradient: AppColors.accentGradient, borderRadius: BorderRadius.circular(2))),
          const SizedBox(width: 10),
          Text('ABOUT US', style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.accent, letterSpacing: 2.5)),
        ]).animate().fadeIn(),
        const SizedBox(height: 16),
        Text('Transforming How Organizations\nCollect & Understand Data',
            style: GoogleFonts.outfit(fontSize: 32, fontWeight: FontWeight.w800, color: AppColors.primary, height: 1.2, letterSpacing: -0.5)
        ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.2),
        const SizedBox(height: 20),
        Text(
          'Data Command Center is Sphere Consulting\'s enterprise-grade survey and data intelligence platform. We help organizations deploy surveys at scale, collect field data offline, and transform raw responses into actionable insights through powerful analytics dashboards.',
          style: GoogleFonts.outfit(fontSize: 16, color: AppColors.mediumGray, height: 1.8),
        ).animate().fadeIn(delay: 200.ms),
        const SizedBox(height: 32),
        ..._points.map((p) => Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(color: AppColors.accent.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
              child: Icon(p['icon'] as IconData, color: AppColors.accent, size: 18),
            ),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p['title'] as String, style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.primary)),
              Text(p['desc'] as String, style: GoogleFonts.outfit(fontSize: 13, color: AppColors.mediumGray, height: 1.5)),
            ])),
          ]).animate().fadeIn(delay: (300 + _points.indexOf(p) * 80).ms).slideX(begin: 0.1),
        )),
      ],
    );
  }

  static const _points = [
    {'icon': Icons.cloud_sync_rounded, 'title': 'Real-Time Sync', 'desc': 'Data flows instantly from field to dashboard with Firebase integration.'},
    {'icon': Icons.offline_bolt_rounded, 'title': 'Offline-First', 'desc': 'Mobile app captures data without connectivity and syncs when online.'},
    {'icon': Icons.bar_chart_rounded, 'title': 'Advanced Analytics', 'desc': 'Visualize trends, completion rates and insights in interactive charts.'},
    {'icon': Icons.security_rounded, 'title': 'Enterprise Security', 'desc': 'Role-based access control with granular permissions for every user.'},
  ];
}

class _InlineStatItem extends StatelessWidget {
  final String value;
  final String label;
  const _InlineStatItem(this.value, this.label);
  @override
  Widget build(BuildContext context) => Column(children: [
    Text(value, style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
    Text(label, style: GoogleFonts.outfit(fontSize: 10, color: Colors.white60)),
  ]);
}