import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants.dart';
import '../widgets/section_header.dart';

class TestimonialsSection extends StatefulWidget {
  const TestimonialsSection({super.key});

  @override
  State<TestimonialsSection> createState() => _TestimonialsSectionState();
}

class _TestimonialsSectionState extends State<TestimonialsSection> {
  int _current = 0;

  static const List<Map<String, String>> _testimonials = [
    {
      'name': 'Mr. Daniel Scott',
      'role': 'CEO at astra.com',
      'text': 'The support team is available throughout, which makes it easier to solve the issues and challenges. It is a great ticketing system.',
      'image': 'https://axleo-wp.egenslab.com/wp-content/uploads/2024/05/testimonial-img-01.webp',
      'rating': '5',
      'label': 'Great Agency!',
    },
    {
      'name': 'Luka Moris',
      'role': 'Catch, CEO',
      'text': 'Their IT service management is highly customizable, allowing users to tailor the platform to meet their needs, processes and workflows. Highly recommended!',
      'image': 'https://axleo-wp.egenslab.com/wp-content/uploads/2024/05/testimonial-img-02.webp',
      'rating': '5',
      'label': 'Awesome Agency!',
    },
    {
      'name': 'Flurance Miyagi',
      'role': 'Catch, CEO',
      'text': 'Risersol Tech service helps me to improve my business growth. Really worthy services.',
      'image': 'https://axleo-wp.egenslab.com/wp-content/uploads/2024/05/testimonial-img-03.webp',
      'rating': '5',
      'label': 'Great Service!',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 768;
    return Container(
      width: double.infinity,
      color: AppColors.white,
      padding: const EdgeInsets.symmetric(vertical: AppSizes.sectionPaddingV, horizontal: AppSizes.sectionPaddingH),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxWidth),
          child: Column(
            children: [
              //  SectionHeader(
              //   tag: 'TESTIMONIALS',
              //   title: 'What Our Clients Say',
              //   alignment: CrossAxisAlignment.center,
              // ),
              // const SizedBox(height: 48),
              // isDesktop
              //     ? Row(
              //         children: List.generate(_testimonials.length, (i) => Expanded(
              //           child: Padding(
              //             padding: EdgeInsets.only(right: i < _testimonials.length - 1 ? 24 : 0),
              //             child: _TestimonialCard(data: _testimonials[i], isActive: i == 0),
              //           ),
              //         )),
              //       )
              //     : Column(
              //         children: [
              //           _TestimonialCard(data: _testimonials[_current], isActive: true),
              //           const SizedBox(height: 20),
              //           Row(
              //             mainAxisAlignment: MainAxisAlignment.center,
              //             children: List.generate(_testimonials.length, (i) => GestureDetector(
              //               onTap: () => setState(() => _current = i),
              //               child: AnimatedContainer(
              //                 duration: const Duration(milliseconds: 300),
              //                 margin: const EdgeInsets.symmetric(horizontal: 4),
              //                 width: _current == i ? 24 : 8,
              //                 height: 8,
              //                 decoration: BoxDecoration(
              //                   color: _current == i ? AppColors.accent : AppColors.borderColor,
              //                   borderRadius: BorderRadius.circular(4),
              //                 ),
              //               ),
              //             )),
              //           ),
              //         ],
              //       ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TestimonialCard extends StatelessWidget {
  final Map<String, String> data;
  final bool isActive;
  const _TestimonialCard({required this.data, required this.isActive});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: isActive ? AppColors.primary : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isActive ? AppColors.primary : AppColors.borderColor),
        boxShadow: isActive
            ? [BoxShadow(color: AppColors.primary.withOpacity(0.2), blurRadius: 30, offset: const Offset(0, 10))]
            : [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: List.generate(5, (_) => Icon(Icons.star, color: const Color(0xFFFBBF24), size: 16)),
          ),
          const SizedBox(height: 12),
          Text(
            data['label']!,
            style: GoogleFonts.montserrat(fontSize: 18, fontWeight: FontWeight.w700, color: isActive ? Colors.white : AppColors.dark),
          ),
          const SizedBox(height: 12),
          Text(
            data['text']!,
            style: GoogleFonts.inter(fontSize: 14, color: isActive ? Colors.white70 : AppColors.mediumGray, height: 1.7),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              ClipOval(
                child: Image.network(data['image']!, width: 44, height: 44, fit: BoxFit.cover, errorBuilder: (_, __, ___) => CircleAvatar(radius: 22, backgroundColor: AppColors.accent, child: Text(data['name']![0], style: const TextStyle(color: Colors.white)))),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(data['name'] as String, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700, color: isActive ? Colors.white : AppColors.dark)),
                  Text(data['role'] as String, style: GoogleFonts.inter(fontSize: 12, color: isActive ? Colors.white60 : AppColors.mediumGray)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}