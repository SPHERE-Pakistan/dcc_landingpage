import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants.dart';
import '../widgets/section_header.dart';

class BlogSection extends StatelessWidget {
  const BlogSection({super.key});

  static const List<Map<String, String>> _posts = [
    {
      'category': 'Artificial Intelligence',
      'date': '10 Mar, 2025',
      'title': 'How AI & Machine Learning Are Redefining Business Operations in 2025',
      'image': 'https://images.unsplash.com/photo-1677442135703-1787eea5ce01?w=600&q=80',
    },
    {
      'category': 'Cloud Computing',
      'date': '18 Feb, 2025',
      'title': 'Why Multi-Cloud Strategy Is Essential for Enterprise Scalability',
      'image': 'https://images.unsplash.com/photo-1451187580459-43490279c0fa?w=600&q=80',
    },
    {
      'category': 'Automation',
      'date': '05 Jan, 2025',
      'title': 'Hyperautomation: Combining RPA and AI for Maximum Business Impact',
      'image': 'https://images.unsplash.com/photo-1485827404703-89b55fcc595e?w=600&q=80',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 768;
    return Container(
      width: double.infinity,
      color: AppColors.lightGray,
      padding: const EdgeInsets.symmetric(vertical: AppSizes.sectionPaddingV, horizontal: AppSizes.sectionPaddingH),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxWidth),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                   SectionHeader(
                    tag: 'BLOG',
                    title: 'Our Latest ARTICLE',
                    subtitle: 'Services to help businesses establish\nand enhance their online presence.',
                  ),
                  TextButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.arrow_forward, size: 16, color: AppColors.accent),
                    label: Text('Explore more', style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: AppColors.accent)),
                  ),
                ],
              ),
              const SizedBox(height: 40),
              isDesktop
                  ? Row(children: _posts.map((p) => Expanded(child: Padding(padding: EdgeInsets.only(right: p != _posts.last ? 24 : 0), child: _BlogCard(post: p)))).toList())
                  : Column(children: _posts.map((p) => Padding(padding: const EdgeInsets.only(bottom: 24), child: _BlogCard(post: p))).toList()),
            ],
          ),
        ),
      ),
    );
  }
}

class _BlogCard extends StatefulWidget {
  final Map<String, String> post;
  const _BlogCard({required this.post});

  @override
  State<_BlogCard> createState() => _BlogCardState();
}

class _BlogCardState extends State<_BlogCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: _hovered
              ? [BoxShadow(color: AppColors.primary.withOpacity(0.15), blurRadius: 25, offset: const Offset(0, 8))]
              : [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              child: Image.network(
                widget.post['image']!,
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(height: 200, color: AppColors.primary.withOpacity(0.2), child: const Icon(Icons.article, size: 40, color: Colors.grey)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: AppColors.accent.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                        child: Text(widget.post['category']!, style: GoogleFonts.inter(fontSize: 11, color: AppColors.accent, fontWeight: FontWeight.w600)),
                      ),
                      const Spacer(),
                      Text(widget.post['date']!, style: GoogleFonts.inter(fontSize: 11, color: AppColors.mediumGray)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(widget.post['title']!, style: GoogleFonts.montserrat(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.dark, height: 1.4)),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Text('Read More', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.accent)),
                      const SizedBox(width: 6),
                      const Icon(Icons.arrow_forward, size: 14, color: AppColors.accent),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
