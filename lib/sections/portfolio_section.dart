import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants.dart';
import '../widgets/section_header.dart';

class PortfolioSection extends StatelessWidget {
  const PortfolioSection({super.key});

  static const List<Map<String, String>> _items = [
    {
      'title': 'AI Customer Support Chatbot',
      'image': 'https://images.unsplash.com/photo-1531746790731-6c087fecd65a?w=600&q=80',
      'category': 'AI & Machine Learning',
    },
    {
      'title': 'Cloud Data Pipeline (AWS)',
      'image': 'https://images.unsplash.com/photo-1451187580459-43490279c0fa?w=600&q=80',
      'category': 'Cloud Infrastructure',
    },
    {
      'title': 'Predictive Analytics Dashboard',
      'image': 'https://images.unsplash.com/photo-1551288049-bebda4e38f71?w=600&q=80',
      'category': 'Data Analytics',
    },
    {
      'title': 'RPA Invoice Automation',
      'image': 'https://images.unsplash.com/photo-1518186285589-2f7649de83e0?w=600&q=80',
      'category': 'Robotic Automation',
    },
    {
      'title': 'Computer Vision QA System',
      'image': 'https://images.unsplash.com/photo-1620712943543-bcc4688e7485?w=600&q=80',
      'category': 'AI & Machine Learning',
    },
    {
      'title': 'Real-Time Big Data Platform',
      'image': 'https://images.unsplash.com/photo-1558494949-ef010cbdcc31?w=600&q=80',
      'category': 'Big Data',
    },
    {
      'title': 'NLP Document Intelligence',
      'image': 'https://images.unsplash.com/photo-1677442135703-1787eea5ce01?w=600&q=80',
      'category': 'AI & Machine Learning',
    },
    {
      'title': 'DevOps CI/CD Automation',
      'image': 'https://images.unsplash.com/photo-1629654297299-c8506221ca97?w=600&q=80',
      'category': 'DevOps',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final crossCount = screenWidth > 1024 ? 4 : screenWidth > 600 ? 3 : 2;

    return Container(
      width: double.infinity,
      color: AppColors.lightGray,
      padding: const EdgeInsets.symmetric(
          vertical: AppSizes.sectionPaddingV, horizontal: AppSizes.sectionPaddingH),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxWidth),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                   SectionHeader(tag: 'PORTFOLIO', title: 'Our Work'),
                  TextButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.arrow_forward, size: 16, color: AppColors.primary),
                    label: Text('Explore More',
                        style: GoogleFonts.inter(
                            fontWeight: FontWeight.w600, color: AppColors.primary)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'A showcase of projects we have proudly delivered for our clients.',
                style: GoogleFonts.inter(color: AppColors.mediumGray, fontSize: 14),
              ),
              const SizedBox(height: 40),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossCount,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.85,
                ),
                itemCount: _items.length,
                itemBuilder: (_, i) => _PortfolioCard(item: _items[i]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Portfolio card with network image + shimmer loader ─────────────────────────
class _PortfolioCard extends StatefulWidget {
  final Map<String, String> item;
  const _PortfolioCard({required this.item});

  @override
  State<_PortfolioCard> createState() => _PortfolioCardState();
}

class _PortfolioCardState extends State<_PortfolioCard>
    with SingleTickerProviderStateMixin {
  bool _hovered = false;
  late AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit:  (_) => setState(() => _hovered = false),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // ── Network image with shimmer placeholder ──────────
            Image.network(
              widget.item['image']!,
              fit: BoxFit.cover,
              // While loading → shimmer
              loadingBuilder: (_, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return AnimatedBuilder(
                  animation: _shimmerController,
                  builder: (_, __) {
                    return Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment(-1 + 2 * _shimmerController.value, 0),
                          end: Alignment(1 + 2 * _shimmerController.value, 0),
                          colors: const [
                            Color(0xFFE0E0E0),
                            Color(0xFFF5F5F5),
                            Color(0xFFE0E0E0),
                          ],
                        ),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded /
                                      loadingProgress.expectedTotalBytes!
                                  : null,
                              color: AppColors.primary,
                              strokeWidth: 2.5,
                            ),
                            const SizedBox(height: 8),
                            Text('Loading…',
                                style: GoogleFonts.inter(
                                    fontSize: 11, color: AppColors.mediumGray)),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
              // On error → branded fallback
              errorBuilder: (_, __, ___) => Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primary.withOpacity(0.7),
                      AppColors.primaryDark,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.image_not_supported_outlined,
                        size: 36, color: Colors.white54),
                    const SizedBox(height: 8),
                    Text(widget.item['title']!,
                        style: GoogleFonts.inter(
                            fontSize: 12, color: Colors.white70),
                        textAlign: TextAlign.center),
                  ],
                ),
              ),
            ),

            // ── Hover overlay ───────────────────────────────────
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              color: _hovered ? AppColors.primary.withOpacity(0.78) : Colors.transparent,
            ),

            // ── Hover content ───────────────────────────────────
            AnimatedOpacity(
              opacity: _hovered ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 300),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(widget.item['category']!,
                          style: GoogleFonts.inter(
                              fontSize: 10, color: Colors.white, fontWeight: FontWeight.w700)),
                    ),
                    const SizedBox(height: 6),
                    Text(widget.item['title']!,
                        style: GoogleFonts.montserrat(
                            fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text('View Project',
                            style: GoogleFonts.inter(
                                fontSize: 12,
                                color: Colors.white70,
                                fontWeight: FontWeight.w500)),
                        const SizedBox(width: 4),
                        const Icon(Icons.arrow_forward, size: 13, color: Colors.white70),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // ── Default bottom label ────────────────────────────
            AnimatedOpacity(
              opacity: _hovered ? 0.0 : 1.0,
              duration: const Duration(milliseconds: 250),
              child: Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Colors.black.withOpacity(0.65)],
                    ),
                  ),
                  child: Text(widget.item['title']!,
                      style: GoogleFonts.inter(
                          fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
