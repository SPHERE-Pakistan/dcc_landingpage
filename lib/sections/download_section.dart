import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:url_launcher/url_launcher.dart';
import '../constants.dart';

class DownloadSection extends StatelessWidget {
  const DownloadSection({super.key});
  static const _playStoreUrl = 'https://play.google.com/store/apps/details?id=com.sphere.surveys';

  Future<void> _launch() async {
    final uri = Uri.parse(_playStoreUrl);
    if (await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;
    final isMobile = MediaQuery.of(context).size.width < 600;
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: AppSizes.sectionPaddingV, horizontal: AppSizes.sectionPaddingH),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxWidth),
          child: Container(
            padding: EdgeInsets.all(isDesktop ? 56 : 32),
            decoration: BoxDecoration(
              gradient: AppColors.heroGradient,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 48, offset: const Offset(0, 20))],
            ),
            child: Stack(
              children: [
                // Background decoration
                Positioned(top: -30, right: -30, child: Container(
                  width: 200, height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.accent.withOpacity(0.08),
                  ),
                )),
                Positioned(bottom: -40, left: 100, child: Container(
                  width: 150, height: 150,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.accentLight.withOpacity(0.06),
                  ),
                )),

                // Content
                isDesktop
                    ? Row(children: [
                        Expanded(flex: 5, child: _buildText(isMobile)),
                        const SizedBox(width: 48),
                        Expanded(flex: 4, child: _buildPhoneMockup()),
                      ])
                    : Column(children: [
                        _buildText(isMobile),
                        const SizedBox(height: 40),
                        _buildPhoneMockup(),
                      ]),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildText(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.accentLight.withOpacity(0.4)),
            borderRadius: BorderRadius.circular(20),
            color: AppColors.accentLight.withOpacity(0.08),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.phone_android_rounded, color: AppColors.accentLight, size: 14),
            const SizedBox(width: 8),
            Text('SPHERE SURVEYS APP', style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.accentLight, letterSpacing: 2)),
          ]),
        ).animate().fadeIn(),
        const SizedBox(height: 20),
        Text('Take Surveys\nAnywhere, Anytime',
            style: GoogleFonts.outfit(fontSize: isMobile ? 32 : 40, fontWeight: FontWeight.w800, color: Colors.white, height: 1.15, letterSpacing: -0.5)
        ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.2),
        const SizedBox(height: 16),
        Text(
          'The Sphere Surveys mobile app brings the full power of Data Command Center to the field. Works completely offline — perfect for remote data collection.',
          style: GoogleFonts.outfit(fontSize: 15, color: Colors.white.withOpacity(0.7), height: 1.7),
        ).animate().fadeIn(delay: 200.ms),
        const SizedBox(height: 28),

        // App features
        ..._appFeatures.map((f) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(children: [
            const Icon(Icons.check_circle_rounded, color: AppColors.accentLight, size: 16),
            const SizedBox(width: 10),
            Text(f, style: GoogleFonts.outfit(fontSize: 14, color: Colors.white.withOpacity(0.85))),
          ]).animate().fadeIn(delay: (300 + _appFeatures.indexOf(f) * 60).ms),
        )),

        const SizedBox(height: 36),

        // Play Store button
        GestureDetector(
          onTap: _launch,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 20, offset: const Offset(0, 8))],
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF4285F4), Color(0xFF34A853), Color(0xFFFBBC05), Color(0xFFEA4335)]),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 14),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Get it on', style: GoogleFonts.outfit(fontSize: 10, color: AppColors.mediumGray, fontWeight: FontWeight.w500)),
                Text('Google Play', style: GoogleFonts.outfit(fontSize: 16, color: AppColors.dark, fontWeight: FontWeight.w800)),
              ]),
            ]),
          ),
        ).animate().fadeIn(delay: 500.ms).scale(begin: const Offset(0.9, 0.9)),

        const SizedBox(height: 12),
        Text('Free to download · Requires account',
            style: GoogleFonts.outfit(fontSize: 12, color: Colors.white38)),
      ],
    );
  }

  Widget _buildPhoneMockup() {
    return Center(
      child: Container(
        width: 220,
        height: 380,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.06),
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: Colors.white.withOpacity(0.15), width: 2),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 40, offset: const Offset(0, 20))],
        ),
        child: Column(children: [
          // Phone top notch
          const SizedBox(height: 16),
          Container(width: 60, height: 6, decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(3))),
          const SizedBox(height: 12),
          // Screen content
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(children: [
                // Header
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.08), borderRadius: BorderRadius.circular(10)),
                  child: Row(children: [
                    const Icon(Icons.public_rounded, color: AppColors.accentLight, size: 16),
                    const SizedBox(width: 8),
                    Text('Sphere Surveys', style: GoogleFonts.outfit(fontSize: 11, color: Colors.white, fontWeight: FontWeight.w600)),
                  ]),
                ),
                const SizedBox(height: 10),
                // Survey cards
                ...[
                  ('Community Survey', '4/10', AppColors.success),
                  ('Health Assessment', '12/20', AppColors.accent),
                  ('Market Research', '7/15', AppColors.accentGold),
                ].map((s) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.white.withOpacity(0.1)),
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(s.$1, style: GoogleFonts.outfit(fontSize: 10, color: Colors.white, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 5),
                    Row(children: [
                      Expanded(child: ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: LinearProgressIndicator(
                          value: int.parse(s.$2.split('/')[0]) / int.parse(s.$2.split('/')[1]),
                          minHeight: 4,
                          backgroundColor: Colors.white10,
                          valueColor: AlwaysStoppedAnimation<Color>(s.$3),
                        ),
                      )),
                      const SizedBox(width: 8),
                      Text(s.$2, style: GoogleFonts.outfit(fontSize: 9, color: Colors.white38)),
                    ]),
                  ]),
                )),
                const Spacer(),
                // Bottom nav
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                    const Icon(Icons.home_rounded, color: AppColors.accentLight, size: 18),
                    const Icon(Icons.assignment_outlined, color: Colors.white38, size: 18),
                    const Icon(Icons.person_outline_rounded, color: Colors.white38, size: 18),
                  ]),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 12),
        ]),
      ).animate().fadeIn(delay: 400.ms).scale(begin: const Offset(0.9, 0.9)),
    );
  }

  static const _appFeatures = [
    'Fully offline survey filling',
    'Auto-GPS tagging on submission',
    'Photo, audio & video capture',
    'Instant sync when back online',
    'Survey preview before starting',
  ];
}
