import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../constants.dart';

class FooterWidget extends StatelessWidget {
  final void Function(String label)? onNavTap;
  const FooterWidget({super.key, this.onNavTap});

  Future<void> _launch(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 768;
    return Container(
      color: const Color(0xFF040E18),
      padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxWidth),
          child: Column(children: [
            isDesktop
                ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(flex: 3, child: _buildBrand()),
                    Expanded(flex: 2, child: _buildLinks('Navigation', [
                      ('Home', 'Home'), ('About', 'About'), ('Features', 'Features'),
                      ('Analytics', 'Analytics'), ('Download', 'Download'), ('Contact', 'Contact'),
                    ])),
                    Expanded(flex: 2, child: _buildLinks('Platform', [
                      ('Admin Panel', ''), ('Mobile App', ''), ('Survey Builder', ''),
                      ('Role Management', ''), ('Data Export', ''),
                    ])),
                    Expanded(flex: 2, child: _buildContact()),
                  ])
                : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    _buildBrand(),
                    const SizedBox(height: 32),
                    Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Expanded(child: _buildLinks('Navigation', [
                        ('Home', 'Home'), ('About', 'About'), ('Features', 'Features'), ('Contact', 'Contact'),
                      ])),
                      Expanded(child: _buildLinks('Platform', [
                        ('Admin Panel', ''), ('Mobile App', ''), ('Survey Builder', ''),
                      ])),
                    ]),
                    const SizedBox(height: 32),
                    _buildContact(),
                  ]),
            const SizedBox(height: 48),
            const Divider(color: Colors.white10),
            const SizedBox(height: 20),
            LayoutBuilder(builder: (_, constraints) {
              final isMobile = constraints.maxWidth < 600;
              if (isMobile) return Column(children: [
                Text('© 2025 Data Command Center. All rights reserved.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.outfit(fontSize: 12, color: Colors.white24)),
                const SizedBox(height: 6),
                GestureDetector(
                  onTap: () => _launch('https://sphere.org.pk/'),
                  child: Text('Developed by Sphere Consulting · sphere.org.pk',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.outfit(fontSize: 12, color: Colors.white38, fontWeight: FontWeight.w500,
                          decoration: TextDecoration.underline, decorationColor: Colors.white38)),
                ),
              ]);
              return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('© 2025 Data Command Center. All rights reserved.',
                    style: GoogleFonts.outfit(fontSize: 12, color: Colors.white24)),
                GestureDetector(
                  onTap: () => _launch('https://sphere.org.pk/'),
                  child: Text('Developed by Sphere Consulting · sphere.org.pk',
                      style: GoogleFonts.outfit(fontSize: 12, color: Colors.white38, fontWeight: FontWeight.w500,
                          decoration: TextDecoration.underline, decorationColor: Colors.white38)),
                ),
              ]);
            }),
          ]),
        ),
      ),
    );
  }

  Widget _buildBrand() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Container(
          width: 40, height: 40,
          decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(10)),
          child: const Icon(Icons.public_rounded, color: Colors.white, size: 22),
        ),
        const SizedBox(width: 12),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('DATA COMMAND', style: GoogleFonts.outfit(fontWeight: FontWeight.w800, fontSize: 14, color: Colors.white, letterSpacing: 0.8)),
          Text('CENTER', style: GoogleFonts.outfit(fontWeight: FontWeight.w400, fontSize: 10, color: AppColors.accent, letterSpacing: 3)),
        ]),
      ]),
      const SizedBox(height: 16),
      Text('Enterprise survey management and field data collection platform.',
          style: GoogleFonts.outfit(fontSize: 13, color: Colors.white38, height: 1.6)),
      const SizedBox(height: 20),
      // Sphere consulting badge
      GestureDetector(
        onTap: () => _launch('https://sphere.org.pk/'),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.04),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.business_rounded, color: Colors.white38, size: 14),
            const SizedBox(width: 8),
            Text('Sphere Consulting', style: GoogleFonts.outfit(fontSize: 12, color: Colors.white38, fontWeight: FontWeight.w500)),
          ]),
        ),
      ),
    ]);
  }

  Widget _buildLinks(String title, List<(String, String)> links) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: 0.5)),
      const SizedBox(height: 16),
      ...links.map((item) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: GestureDetector(
          onTap: item.$2.isNotEmpty && onNavTap != null ? () => onNavTap!(item.$2) : null,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.chevron_right, size: 14, color: AppColors.accent),
            const SizedBox(width: 4),
            Text(item.$1, style: GoogleFonts.outfit(fontSize: 13, color: Colors.white38,
                fontWeight: item.$2.isNotEmpty ? FontWeight.w500 : FontWeight.w400)),
          ]),
        ),
      )),
    ]);
  }

  Widget _buildContact() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Contact', style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: 0.5)),
      const SizedBox(height: 16),
      _FooterContact(Icons.email_rounded, 'info@sphere.org.pk', onTap: () => _launch('mailto:info@sphere.org.pk')),
      const SizedBox(height: 10),
      _FooterContact(Icons.language_rounded, 'sphere.org.pk', onTap: () => _launch('https://sphere.org.pk/')),
      const SizedBox(height: 10),
      _FooterContact(Icons.phone_android_rounded, 'Sphere Surveys App', onTap: () => _launch('https://play.google.com/store/apps/details?id=com.sphere.surveys')),
    ]);
  }
}

class _FooterContact extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback? onTap;
  const _FooterContact(this.icon, this.text, {this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Row(children: [
      Icon(icon, color: AppColors.accent, size: 14),
      const SizedBox(width: 8),
      Flexible(child: Text(text, style: GoogleFonts.outfit(fontSize: 12, color: Colors.white38))),
    ]),
  );
}
