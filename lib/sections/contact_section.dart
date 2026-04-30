import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:url_launcher/url_launcher.dart';
import '../constants.dart';

class ContactSection extends StatefulWidget {
  const ContactSection({super.key});
  @override
  State<ContactSection> createState() => _ContactSectionState();
}

class _ContactSectionState extends State<ContactSection> {
  final _nameCtrl    = TextEditingController();
  final _emailCtrl   = TextEditingController();
  final _orgCtrl     = TextEditingController();
  final _messageCtrl = TextEditingController();
  bool _sending = false;
  bool _sent = false;

  Future<void> _send() async {
    if (_nameCtrl.text.isEmpty || _emailCtrl.text.isEmpty || _messageCtrl.text.isEmpty) return;
    setState(() => _sending = true);
    await Future.delayed(const Duration(seconds: 1));
    setState(() { _sending = false; _sent = true; });
  }

  Future<void> _launch(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  void dispose() { _nameCtrl.dispose(); _emailCtrl.dispose(); _orgCtrl.dispose(); _messageCtrl.dispose(); super.dispose(); }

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
              Text('SUPPORT', style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.accent, letterSpacing: 2.5)),
              const SizedBox(width: 10),
              Container(width: 32, height: 2, color: AppColors.accent),
            ]).animate().fadeIn(),
            const SizedBox(height: 14),
            Text('Get In Touch',
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(fontSize: 36, fontWeight: FontWeight.w800, color: AppColors.primary, height: 1.2)
            ).animate().fadeIn(delay: 100.ms),
            const SizedBox(height: 12),
            Text('Have questions about Data Command Center? Our team is ready to help.',
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(fontSize: 16, color: AppColors.mediumGray)
            ).animate().fadeIn(delay: 200.ms),
            const SizedBox(height: 56),

            isDesktop
                ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(flex: 4, child: _buildInfo()),
                    const SizedBox(width: 56),
                    Expanded(flex: 5, child: _buildForm()),
                  ])
                : Column(children: [_buildInfo(), const SizedBox(height: 40), _buildForm()]),
          ]),
        ),
      ),
    );
  }

  Widget _buildInfo() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Contact Information', style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.primary)),
      const SizedBox(height: 8),
      Text('Reach us through any channel that works best for you.',
          style: GoogleFonts.outfit(fontSize: 14, color: AppColors.mediumGray, height: 1.6)),
      const SizedBox(height: 32),

      // Contact cards
      _ContactCard(
        icon: Icons.email_rounded,
        title: 'Email',
        value: 'info@sphere.org.pk',
        color: AppColors.primary,
        onTap: () => _launch('mailto:info@sphere.org.pk'),
      ),
      const SizedBox(height: 12),
      _ContactCard(
        icon: Icons.language_rounded,
        title: 'Website',
        value: 'sphere.org.pk',
        color: AppColors.accent,
        onTap: () => _launch('https://sphere.org.pk/'),
      ),
      const SizedBox(height: 12),
      _ContactCard(
        icon: Icons.chat_rounded,
        title: 'WhatsApp',
        value: 'Chat with us',
        color: const Color(0xFF25D366),
        onTap: () => _launch('https://wa.me/923001234567?text=Hello! I want to know more about DCC.'),
      ),

      const SizedBox(height: 40),

      // Developed by
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: AppColors.heroGradient,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.2), blurRadius: 16, offset: const Offset(0, 6))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Developed by', style: GoogleFonts.outfit(fontSize: 11, color: Colors.white38, fontWeight: FontWeight.w500, letterSpacing: 1.5)),
          const SizedBox(height: 8),
          Row(children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
              child: const Icon(Icons.business_rounded, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Sphere Consulting', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
              GestureDetector(
                onTap: () => _launch('https://sphere.org.pk/'),
                child: Text('sphere.org.pk',
                    style: GoogleFonts.outfit(fontSize: 13, color: AppColors.accentLight, fontWeight: FontWeight.w500,
                        decoration: TextDecoration.underline, decorationColor: AppColors.accentLight)),
              ),
            ]),
          ]),
          const SizedBox(height: 12),
          Text('Enterprise technology solutions for organizations across Pakistan.',
              style: GoogleFonts.outfit(fontSize: 12, color: Colors.white54, height: 1.5)),
        ]),
      ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1),
    ]).animate().fadeIn(delay: 200.ms).slideX(begin: -0.08);
  }

  Widget _buildForm() {
    if (_sent) {
      return Container(
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.borderColor),
        ),
        child: Column(children: [
          Container(
            width: 64, height: 64,
            decoration: BoxDecoration(color: AppColors.success.withOpacity(0.1), shape: BoxShape.circle),
            child: const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 36),
          ),
          const SizedBox(height: 16),
          Text('Message Sent!', style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.primary)),
          const SizedBox(height: 8),
          Text('Thank you for reaching out. We\'ll get back to you within 24 hours.',
              textAlign: TextAlign.center,
              style: GoogleFonts.outfit(fontSize: 14, color: AppColors.mediumGray, height: 1.6)),
        ]),
      ).animate().fadeIn().scale(begin: const Offset(0.9, 0.9));
    }

    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderColor),
        boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.06), blurRadius: 24, offset: const Offset(0, 8))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Send a Message', style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.primary)),
        const SizedBox(height: 24),
        Row(children: [
          Expanded(child: _Field(ctrl: _nameCtrl, label: 'Full Name', icon: Icons.person_outline_rounded)),
          const SizedBox(width: 16),
          Expanded(child: _Field(ctrl: _emailCtrl, label: 'Email Address', icon: Icons.email_outlined)),
        ]),
        const SizedBox(height: 16),
        _Field(ctrl: _orgCtrl, label: 'Organization (optional)', icon: Icons.business_outlined),
        const SizedBox(height: 16),
        _Field(ctrl: _messageCtrl, label: 'Your message...', icon: Icons.chat_bubble_outline_rounded, maxLines: 4),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity, height: 52,
          child: DecoratedBox(
            decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(10),
                boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 4))]),
            child: ElevatedButton.icon(
              onPressed: _sending ? null : _send,
              icon: _sending
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                  : const Icon(Icons.send_rounded, size: 18),
              label: Text(_sending ? 'Sending...' : 'Send Message',
                  style: GoogleFonts.outfit(fontWeight: FontWeight.w600, fontSize: 15)),
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent, shadowColor: Colors.transparent,
                  foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
            ),
          ),
        ),
      ]),
    ).animate().fadeIn(delay: 300.ms).slideX(begin: 0.08);
  }
}

class _Field extends StatelessWidget {
  final TextEditingController ctrl;
  final String label;
  final IconData icon;
  final int maxLines;
  const _Field({required this.ctrl, required this.label, required this.icon, this.maxLines = 1});
  @override
  Widget build(BuildContext context) => TextField(
    controller: ctrl,
    maxLines: maxLines,
    style: GoogleFonts.outfit(fontSize: 14, color: AppColors.dark),
    decoration: InputDecoration(
      labelText: label,
      labelStyle: GoogleFonts.outfit(color: AppColors.mediumGray, fontSize: 13),
      prefixIcon: Icon(icon, size: 18, color: AppColors.mediumGray),
      filled: true,
      fillColor: AppColors.lightGray,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.borderColor)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.borderColor)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.accent, width: 1.8)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
  );
}

class _ContactCard extends StatefulWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;
  final VoidCallback onTap;
  const _ContactCard({required this.icon, required this.title, required this.value, required this.color, required this.onTap});
  @override
  State<_ContactCard> createState() => _ContactCardState();
}

class _ContactCardState extends State<_ContactCard> {
  bool _hovered = false;
  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => _hovered = true),
    onExit: (_) => setState(() => _hovered = false),
    cursor: SystemMouseCursors.click,
    child: GestureDetector(
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _hovered ? widget.color.withOpacity(0.08) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _hovered ? widget.color.withOpacity(0.3) : AppColors.borderColor),
        ),
        child: Row(children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(color: widget.color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
            child: Icon(widget.icon, color: widget.color, size: 20),
          ),
          const SizedBox(width: 14),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(widget.title, style: GoogleFonts.outfit(fontSize: 11, color: AppColors.mediumGray, fontWeight: FontWeight.w500)),
            Text(widget.value, style: GoogleFonts.outfit(fontSize: 14, color: AppColors.primary, fontWeight: FontWeight.w700)),
          ]),
          const Spacer(),
          Icon(Icons.arrow_forward_rounded, color: widget.color, size: 16),
        ]),
      ),
    ),
  );
}
