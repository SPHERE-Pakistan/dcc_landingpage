import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'constants.dart';
import 'widgets/footer.dart';

class ServiceDetailPage extends StatelessWidget {
  final Map<String, dynamic> service;

  const ServiceDetailPage({super.key, required this.service});

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 768;

    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [

          /// APP BAR
          SliverAppBar(
            expandedHeight: isDesktop ? 380 : 260,
            pinned: true,
            backgroundColor: AppColors.primary,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.transparent),
              onPressed: () => {}
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [

                  /// HERO IMAGE
                  Image.network(
                    service['heroImage'] as String,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            (service['color'] as Color).withOpacity(0.85),
                            AppColors.primaryDark,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                    ),
                  ),

                  /// DARK OVERLAY
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withOpacity(0.35),
                          Colors.black.withOpacity(0.72),
                        ],
                      ),
                    ),
                  ),

                  /// CONTENT
                  Positioned(
                    bottom: 32,
                    left: 24,
                    right: 24,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: (service['color'] as Color).withOpacity(0.25),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.white30),
                          ),
                          child: Icon(
                            service['icon'] as IconData,
                            color: Colors.white,
                            size: 32,
                          ),
                        ),

                        const SizedBox(height: 14),

                        Text(
                          service['title'] as String,
                          style: GoogleFonts.montserrat(
                            fontSize: isDesktop ? 36 : 26,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            height: 1.2,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          service['tagline'] as String,
                          style: GoogleFonts.inter(
                            fontSize: 15,
                            color: Colors.white70,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          /// BODY
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: AppSizes.maxWidth),
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      /// OVERVIEW
                      _SectionTitle(title: 'Overview'),
                      const SizedBox(height: 16),

                      Text(
                        service['overview'] as String,
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          color: AppColors.mediumGray,
                          height: 1.8,
                        ),
                      ),

                      const SizedBox(height: 40),

                      /// FEATURES + IMAGE
                      isDesktop
                          ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 5,
                            child: _FeaturesBlock(
                              features: service['features'] as List<String>,
                            ),
                          ),
                          const SizedBox(width: 40),
                          Expanded(
                            flex: 5,
                            child: _ServiceImage(
                              url: service['contentImage'] as String,
                            ),
                          ),
                        ],
                      )
                          : Column(
                        children: [
                          _ServiceImage(
                            url: service['contentImage'] as String,
                          ),
                          const SizedBox(height: 32),
                          _FeaturesBlock(
                            features: service['features'] as List<String>,
                          ),
                        ],
                      ),

                      const SizedBox(height: 48),

                      /// BENEFITS
                      _SectionTitle(title: 'Why Choose AIG ALGO?'),
                      const SizedBox(height: 24),

                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: isDesktop ? 3 : 2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: isDesktop ? 1.4 : 1.1,
                        children: (service['benefits']
                        as List<Map<String, dynamic>>)
                            .map((b) => _BenefitCard(benefit: b))
                            .toList(),
                      ),

                      const SizedBox(height: 48),



                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ),
          ),

          /// FOOTER
          SliverToBoxAdapter(
            child: FooterWidget(),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.montserrat(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: AppColors.dark,
          ),
        ),
        const SizedBox(height: 6),

        /// FIXED CONTAINER
        Container(
          width: 50,
          height: 3,
          decoration: BoxDecoration(
            color: AppColors.accent,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ],
    );
  }
}

class _FeaturesBlock extends StatelessWidget {
  final List<String> features;
  const _FeaturesBlock({required this.features});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(title: 'Key Features'),
        const SizedBox(height: 20),

        ...features.map(
              (f) => Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check,
                    size: 16,
                    color: AppColors.accent,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    f,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: AppColors.dark,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ServiceImage extends StatelessWidget {
  final String url;
  const _ServiceImage({required this.url});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.network(
        url,
        height: 300,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          height: 300,
          decoration: BoxDecoration(
            color: AppColors.lightGray,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Center(
            child: Icon(Icons.image_not_supported, size: 48, color: Colors.grey),
          ),
        ),
      ),
    );
  }
}

class _BenefitCard extends StatelessWidget {
  final Map<String, dynamic> benefit;
  const _BenefitCard({required this.benefit});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.lightGray,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(benefit['icon'] as IconData,
              color: AppColors.accent, size: 28),
          const SizedBox(height: 10),
          Text(
            benefit['title'] as String,
            style: GoogleFonts.montserrat(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.dark,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            benefit['desc'] as String,
            style: GoogleFonts.inter(
              fontSize: 11,
              color: AppColors.mediumGray,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}