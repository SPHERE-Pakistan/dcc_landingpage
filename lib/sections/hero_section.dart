import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:url_launcher/url_launcher.dart';
import '../constants.dart';

class HeroSection extends StatefulWidget {
  final void Function(String) onNavTap;
  const HeroSection({super.key, required this.onNavTap});

  @override
  State<HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends State<HeroSection> with TickerProviderStateMixin {
  late final AnimationController _particleController;
  final List<String> _taglines = [
    'SURVEY MANAGEMENT PLATFORM',
    'REAL-TIME DATA ANALYTICS',
    'FIELD DATA COLLECTION',
    'AI-POWERED INSIGHTS',
  ];
  int _taglineIndex = 0;

  @override
  void initState() {
    super.initState();
    _particleController = AnimationController(vsync: this, duration: const Duration(seconds: 8))..repeat();
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 3));
      if (mounted) { setState(() => _taglineIndex = (_taglineIndex + 1) % _taglines.length); return true; }
      return false;
    });
  }

  @override
  void dispose() { _particleController.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: MediaQuery.of(context).size.height * (isMobile ? 0.85 : 0.92)),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF011F2B), Color(0xFF02374A), Color(0xFF04526E)],
        ),
      ),
      child: Stack(
        children: [
          // ── Animated background grid ───────────────────────────────────
          Positioned.fill(child: _GridPattern()),

          // ── Floating glow orbs ─────────────────────────────────────────
          Positioned(top: -80, right: -80, child: _GlowOrb(size: 400, color: AppColors.accent.withOpacity(0.08))),
          Positioned(bottom: 20, left: -60, child: _GlowOrb(size: 300, color: AppColors.primaryLight.withOpacity(0.1))),
          Positioned(top: 200, right: 100, child: _GlowOrb(size: 150, color: AppColors.accentLight.withOpacity(0.06))),

          // ── Content ────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(28, 60, 28, 80),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: AppSizes.maxWidth),
                child: isDesktop
                    ? Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                        Expanded(flex: 6, child: _buildHeroText(isMobile)),
                        const SizedBox(width: 60),
                        Expanded(flex: 5, child: _buildHeroVisual()),
                      ])
                    : Column(children: [
                        _buildHeroText(isMobile),
                        const SizedBox(height: 40),
                        _buildHeroVisual(),
                      ]),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroText(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.accentLight.withOpacity(0.4)),
            borderRadius: BorderRadius.circular(20),
            color: AppColors.accentLight.withOpacity(0.08),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 7, height: 7, decoration: const BoxDecoration(color: AppColors.accentLight, shape: BoxShape.circle)),
            const SizedBox(width: 8),
            Text('SPHERE SURVEYS', style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.accentLight, letterSpacing: 2)),
          ]),
        ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.3),

        const SizedBox(height: 20),

        // Main heading
        Text('Data Command\nCenter',
            style: GoogleFonts.outfit(
              fontSize: isMobile ? 40 : 58,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              height: 1.1,
              letterSpacing: -1,
            )).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2),

        const SizedBox(height: 16),

        // Animated tagline
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 500),
          child: Text(
            _taglines[_taglineIndex],
            key: ValueKey(_taglineIndex),
            style: GoogleFonts.outfit(fontSize: isMobile ? 14 : 16, fontWeight: FontWeight.w500, color: AppColors.accentLight, letterSpacing: 1.5),
          ).animate().fadeIn().slideX(begin: -0.1),
        ),

        const SizedBox(height: 24),

        Text(
          'A unified platform for survey creation, field data collection, real-time analytics and intelligent reporting — built for enterprise teams managing data at scale.',
          style: GoogleFonts.outfit(fontSize: 16, color: Colors.white.withOpacity(0.7), height: 1.7),
        ).animate().fadeIn(delay: 400.ms),

        const SizedBox(height: 40),

        // CTA buttons
        Wrap(spacing: 16, runSpacing: 12, children: [
          _HeroButton(
            label: 'Explore Features',
            icon: Icons.explore_rounded,
            isPrimary: true,
            onTap: () => widget.onNavTap('Features'),
          ),
          _HeroButton(
            label: 'View Analytics',
            icon: Icons.analytics_rounded,
            isPrimary: false,
            onTap: () => widget.onNavTap('Analytics'),
          ),
        ]).animate().fadeIn(delay: 500.ms).slideY(begin: 0.3),

        const SizedBox(height: 48),

        // Trust indicators
        Row(children: [
          _TrustBadge(icon: Icons.security_rounded, label: 'Enterprise Secure'),
          const SizedBox(width: 24),
          _TrustBadge(icon: Icons.cloud_done_rounded, label: 'Cloud Ready'),
          const SizedBox(width: 24),
          _TrustBadge(icon: Icons.offline_bolt_rounded, label: 'Works Offline'),
        ]).animate().fadeIn(delay: 600.ms),
      ],
    );
  }

  Widget _buildHeroVisual() {
    return Stack(
      children: [
        // Dashboard mockup card
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withOpacity(0.12)),
            boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.5), blurRadius: 60, offset: const Offset(0, 30))],
          ),
          child: Column(children: [
            // Mini stats row
            Row(children: [
              _MiniStatCard(value: '12.4K', label: 'Responses', color: AppColors.success),
              const SizedBox(width: 12),
              _MiniStatCard(value: '98.2%', label: 'Accuracy', color: AppColors.accent),
              const SizedBox(width: 12),
              _MiniStatCard(value: '340', label: 'Forms', color: AppColors.accentGold),
            ]),
            const SizedBox(height: 20),
            // Fake bar chart
            _FakeBarChart(),
            const SizedBox(height: 20),
            // Search field preview
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.06),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.accent.withOpacity(0.3)),
              ),
              child: Row(children: [
                const Icon(Icons.search_rounded, color: AppColors.accent, size: 18),
                const SizedBox(width: 10),
                Text('Enter Form ID to analyze...', style: GoogleFonts.outfit(color: Colors.white38, fontSize: 13)),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(gradient: AppColors.accentGradient, borderRadius: BorderRadius.circular(6)),
                  child: Text('Search', style: GoogleFonts.outfit(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
                ),
              ]),
            ),
          ]),
        ).animate().fadeIn(delay: 300.ms).scale(begin: const Offset(0.9, 0.9)),

        // Floating badge
        Positioned(
          top: -12, right: 16,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              gradient: AppColors.accentGradient,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: AppColors.accent.withOpacity(0.4), blurRadius: 16, offset: const Offset(0, 4))],
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.trending_up_rounded, color: Colors.white, size: 14),
              const SizedBox(width: 5),
              Text('Live Data', style: GoogleFonts.outfit(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
            ]),
          ).animate().fadeIn(delay: 800.ms).scale(),
        ),
      ],
    );
  }
}

// ── Supporting widgets ─────────────────────────────────────────────────────────

class _GridPattern extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _GridPainter(), size: Size.infinite);
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.04)
      ..strokeWidth = 1;
    const spacing = 60.0;
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }
  @override
  bool shouldRepaint(_) => false;
}

class _GlowOrb extends StatelessWidget {
  final double size;
  final Color color;
  const _GlowOrb({required this.size, required this.color});
  @override
  Widget build(BuildContext context) => Container(
    width: size, height: size,
    decoration: BoxDecoration(shape: BoxShape.circle, color: color),
  );
}

class _HeroButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final bool isPrimary;
  final VoidCallback onTap;
  const _HeroButton({required this.label, required this.icon, required this.isPrimary, required this.onTap});
  @override
  State<_HeroButton> createState() => _HeroButtonState();
}

class _HeroButtonState extends State<_HeroButton> {
  bool _hovered = false;
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          decoration: BoxDecoration(
            gradient: widget.isPrimary ? AppColors.accentGradient : null,
            color: widget.isPrimary ? null : Colors.white.withOpacity(_hovered ? 0.12 : 0.07),
            borderRadius: BorderRadius.circular(8),
            border: widget.isPrimary ? null : Border.all(color: Colors.white.withOpacity(0.25)),
            boxShadow: widget.isPrimary && _hovered
                ? [BoxShadow(color: AppColors.accent.withOpacity(0.4), blurRadius: 20, offset: const Offset(0, 6))]
                : [],
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(widget.icon, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Text(widget.label, style: GoogleFonts.outfit(fontWeight: FontWeight.w600, fontSize: 15, color: Colors.white)),
          ]),
        ),
      ),
    );
  }
}

class _TrustBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  const _TrustBadge({required this.icon, required this.label});
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
    Icon(icon, color: AppColors.accentLight.withOpacity(0.7), size: 14),
    const SizedBox(width: 5),
    Text(label, style: GoogleFonts.outfit(fontSize: 12, color: Colors.white38, fontWeight: FontWeight.w500)),
  ]);
}

class _MiniStatCard extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  const _MiniStatCard({required this.value, required this.label, required this.color});
  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(value, style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w800, color: color)),
        Text(label, style: GoogleFonts.outfit(fontSize: 10, color: Colors.white54)),
      ]),
    ),
  );
}

class _FakeBarChart extends StatelessWidget {
  const _FakeBarChart();
  @override
  Widget build(BuildContext context) {
    final heights = [0.4, 0.7, 0.5, 0.9, 0.6, 0.8, 1.0, 0.75, 0.85, 0.6, 0.7, 0.5];
    final months = ['J', 'F', 'M', 'A', 'M', 'J', 'J', 'A', 'S', 'O', 'N', 'D'];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Survey Responses 2025', style: GoogleFonts.outfit(fontSize: 11, color: Colors.white38)),
      const SizedBox(height: 10),
      SizedBox(
        height: 90,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: List.generate(heights.length, (i) => Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                Container(
                  height: 70 * heights[i],
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter, end: Alignment.bottomCenter,
                      colors: [AppColors.accent, AppColors.accent.withOpacity(0.4)],
                    ),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ).animate(delay: (i * 80).ms).fadeIn().scale(alignment: Alignment.bottomCenter),
                const SizedBox(height: 4),
                Text(months[i], style: GoogleFonts.outfit(fontSize: 8, color: Colors.white24)),
              ]),
            ),
          )),
        ),
      ),
    ]);
  }
}
