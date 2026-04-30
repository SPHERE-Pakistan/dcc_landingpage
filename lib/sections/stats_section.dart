import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../constants.dart';

class StatsSection extends StatelessWidget {
  const StatsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 600;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 70, horizontal: 24),
      color: Colors.white,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxWidth),
          child: Wrap(
            spacing: 24, runSpacing: 24,
            alignment: WrapAlignment.center,
            children: const [
              _CounterCard(target: 500, suffix: '+', label: 'Surveys Created', icon: Icons.description_rounded, color: AppColors.primary),
              _CounterCard(target: 12000, suffix: '+', label: 'Responses Collected', icon: Icons.how_to_vote_rounded, color: AppColors.accent),
              _CounterCard(target: 50, suffix: '+', label: 'Organizations', icon: Icons.business_rounded, color: AppColors.accentGold),
              _CounterCard(target: 99, suffix: '.5%', label: 'Platform Uptime', icon: Icons.cloud_done_rounded, color: AppColors.success),
            ],
          ),
        ),
      ),
    );
  }
}

class _CounterCard extends StatefulWidget {
  final int target;
  final String suffix;
  final String label;
  final IconData icon;
  final Color color;
  const _CounterCard({required this.target, required this.suffix, required this.label, required this.icon, required this.color});

  @override
  State<_CounterCard> createState() => _CounterCardState();
}

class _CounterCardState extends State<_CounterCard> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<int> _anim;
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800));
    _anim = IntTween(begin: 0, end: widget.target)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutExpo));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 400), () {
        if (mounted) { setState(() => _visible = true); _ctrl.forward(); }
      });
    });
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Container(
        width: 220,
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.borderColor),
          boxShadow: [BoxShadow(color: widget.color.withOpacity(0.08), blurRadius: 24, offset: const Offset(0, 8))],
        ),
        child: Column(children: [
          Container(
            width: 52, height: 52,
            decoration: BoxDecoration(color: widget.color.withOpacity(0.1), borderRadius: BorderRadius.circular(14)),
            child: Icon(widget.icon, color: widget.color, size: 26),
          ),
          const SizedBox(height: 16),
          Text('${_anim.value}${widget.suffix}',
              style: GoogleFonts.outfit(fontSize: 32, fontWeight: FontWeight.w800, color: widget.color)),
          const SizedBox(height: 4),
          Text(widget.label, textAlign: TextAlign.center,
              style: GoogleFonts.outfit(fontSize: 13, color: AppColors.mediumGray, fontWeight: FontWeight.w500)),
        ]),
      ).animate().fadeIn(delay: 200.ms).scale(begin: const Offset(0.9, 0.9)),
    );
  }
}
