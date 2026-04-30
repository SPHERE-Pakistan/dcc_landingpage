import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants.dart';

class SectionHeader extends StatelessWidget {
  final String tag;
  final String title;
  final String? subtitle;
  final CrossAxisAlignment alignment;
  Color? color;

   SectionHeader({
    super.key,
    required this.tag,
    required this.title,
    this.subtitle,
    this.alignment = CrossAxisAlignment.start,
    this.color
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alignment,
      children: [
        Row(
          mainAxisSize: alignment == CrossAxisAlignment.center ? MainAxisSize.min : MainAxisSize.max,
          children: [
            Container(width: 20, height: 3, color: AppColors.accent),
            const SizedBox(width: 8),
            Text(tag, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.accent, letterSpacing: 2)),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          title,
          style: GoogleFonts.montserrat(fontSize: 32, fontWeight: FontWeight.w800, color: color??AppColors.dark, height: 1.25),
          textAlign: alignment == CrossAxisAlignment.center ? TextAlign.center : TextAlign.start,
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 12),
          Text(subtitle!, style: GoogleFonts.inter(fontSize: 16, color: AppColors.mediumGray, height: 1.6),
              textAlign: alignment == CrossAxisAlignment.center ? TextAlign.center : TextAlign.start),
        ],
      ],
    );
  }
}
