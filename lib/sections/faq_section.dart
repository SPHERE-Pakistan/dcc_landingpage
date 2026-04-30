import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants.dart';
import '../widgets/section_header.dart';

class FaqSection extends StatefulWidget {
  const FaqSection({super.key});

  @override
  State<FaqSection> createState() => _FaqSectionState();
}

class _FaqSectionState extends State<FaqSection> {
  int? _expandedIndex;

  static const List<Map<String, String>> _faqs = [
    {
      'q': 'What services does AIG ALGO specialize in?',
      'a': 'AIG ALGO specializes in Artificial Intelligence & Machine Learning, Robotic Process Automation (RPA), Cloud Infrastructure & DevOps, AI-Powered Applications, Data Analytics & Big Data, and Custom Software Development.',
    },
    {
      'q': 'What cloud platforms does AIG ALGO work with?',
      'a': 'We work with all major cloud providers including Amazon Web Services (AWS), Google Cloud Platform (GCP), and Microsoft Azure. We also support multi-cloud and hybrid cloud strategies tailored to your business needs.',
    },
    {
      'q': 'How long does a typical AI or software project take?',
      'a': 'Project timelines vary based on scope and complexity. A typical AI pilot or MVP can be delivered in 6-12 weeks. Enterprise-scale custom software projects typically take 3-6 months. We follow Agile methodologies to deliver value iteratively.',
    },
    {
      'q': 'How can I get in touch with AIG ALGO?',
      'a': 'You can reach us by phone at +1(856)-534-6923, by email at Samra.Ehsan@aigalgo.com, or visit us at West Deptford, New Jersey, 08086. We respond to all inquiries within one business day.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.white,
      padding: const EdgeInsets.symmetric(vertical: AppSizes.sectionPaddingV, horizontal: AppSizes.sectionPaddingH),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(
            children: [
              SectionHeader(
                tag: 'FAQ',
                title: 'Frequently Asked\nQuestions',
                alignment: CrossAxisAlignment.center,
              ),
              const SizedBox(height: 40),
              ..._faqs.asMap().entries.map((entry) {
                final i = entry.key;
                final faq = entry.value;
                final isExpanded = _expandedIndex == i;
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: isExpanded ? AppColors.primary : Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: isExpanded ? AppColors.primary : AppColors.borderColor),
                  ),
                  child: Column(
                    children: [
                      ListTile(
                        title: Text(faq['q'] as String, style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600, color: isExpanded ? Colors.white : AppColors.dark)),
                        trailing: AnimatedRotation(
                          turns: isExpanded ? 0.25 : 0,
                          duration: const Duration(milliseconds: 200),
                          child: Icon(Icons.arrow_forward_ios, size: 14, color: isExpanded ? Colors.white60 : AppColors.mediumGray),
                        ),
                        onTap: () => setState(() => _expandedIndex = isExpanded ? null : i),
                      ),
                      if (isExpanded)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          child: Text(faq['a'] as String, style: GoogleFonts.inter(fontSize: 14, color: Colors.white70, height: 1.7)),
                        ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}