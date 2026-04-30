import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../constants.dart';

class WhatsAppFab extends StatefulWidget {
  final String phoneNumber;
  final String message;
  const WhatsAppFab({super.key, required this.phoneNumber, this.message = "Hello! I'd like to know more about Data Command Center."});

  @override
  State<WhatsAppFab> createState() => _WhatsAppFabState();
}

class _WhatsAppFabState extends State<WhatsAppFab> with SingleTickerProviderStateMixin {
  bool _hovered = false;
  bool _showLabel = false;
  late AnimationController _pulse;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 1.0, end: 1.2).animate(CurvedAnimation(parent: _pulse, curve: Curves.easeInOut));
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() => _showLabel = true);
        Future.delayed(const Duration(seconds: 5), () { if (mounted) setState(() => _showLabel = false); });
      }
    });
  }

  @override
  void dispose() { _pulse.dispose(); super.dispose(); }

  Future<void> _open() async {
    final clean = widget.phoneNumber.replaceAll(RegExp(r'[\s\-\(\)\+]'), '');
    final encoded = Uri.encodeComponent(widget.message);
    final uri = Uri.parse('https://wa.me/$clean?text=$encoded');
    if (await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: 20, bottom: 24,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          AnimatedOpacity(
            opacity: (_showLabel || _hovered) ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 220),
            child: AnimatedSlide(
              offset: (_showLabel || _hovered) ? Offset.zero : const Offset(0.08, 0),
              duration: const Duration(milliseconds: 220),
              child: Container(
                margin: const EdgeInsets.only(bottom: 10, right: 2),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF25D366),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: const Color(0xFF25D366).withOpacity(0.4), blurRadius: 14, offset: const Offset(0, 4))],
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.support_agent_rounded, size: 14, color: Colors.white),
                  const SizedBox(width: 6),
                  Text('Chat with Support!', style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
                ]),
              ),
            ),
          ),
          MouseRegion(
            onEnter: (_) => setState(() => _hovered = true),
            onExit: (_) => setState(() => _hovered = false),
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: _open,
              child: AnimatedBuilder(
                animation: _pulse,
                builder: (_, __) => Stack(
                  alignment: Alignment.center,
                  children: [
                    if (!_hovered)
                      Transform.scale(
                        scale: _pulseAnim.value,
                        child: Container(
                          width: 66, height: 66,
                          decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFF25D366).withOpacity(0.2)),
                        ),
                      ),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: _hovered ? 64 : 56,
                      height: _hovered ? 64 : 56,
                      decoration: BoxDecoration(
                        color: const Color(0xFF25D366),
                        shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: const Color(0xFF25D366).withOpacity(_hovered ? 0.55 : 0.3), blurRadius: _hovered ? 24 : 14, offset: const Offset(0, 5))],
                      ),
                      child: const Icon(Icons.chat_rounded, color: Colors.white, size: 26),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
