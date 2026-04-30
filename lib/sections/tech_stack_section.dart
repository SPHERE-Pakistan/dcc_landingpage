import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants.dart';
import '../widgets/section_header.dart';

class TechStackSection extends StatefulWidget {
  const TechStackSection({super.key});

  @override
  State<TechStackSection> createState() => _TechStackSectionState();
}

class _TechStackSectionState extends State<TechStackSection> {
  String _activeTab = 'AI & ML';

  static const Map<String, List<Map<String, String>>> _techData = {
    'AI & ML': [
      {'name': 'TensorFlow', 'icon': '🧠'}, {'name': 'PyTorch', 'icon': '🔥'}, {'name': 'Scikit-Learn', 'icon': '📐'},
      {'name': 'OpenAI GPT', 'icon': '🤖'}, {'name': 'LangChain', 'icon': '🔗'}, {'name': 'HuggingFace', 'icon': '🤗'},
      {'name': 'Keras', 'icon': '💡'}, {'name': 'OpenCV', 'icon': '👁️'}, {'name': 'NLTK', 'icon': '📝'},
      {'name': 'MLflow', 'icon': '📊'},
    ],
    'Cloud': [
      {'name': 'AWS', 'icon': '☁️'}, {'name': 'Google Cloud', 'icon': '🌐'}, {'name': 'Azure', 'icon': '🔷'},
      {'name': 'Kubernetes', 'icon': '⚙️'}, {'name': 'Docker', 'icon': '🐳'}, {'name': 'Terraform', 'icon': '🌍'},
      {'name': 'Ansible', 'icon': '🔧'},
    ],
    'Data': [
      {'name': 'Apache Spark', 'icon': '⚡'}, {'name': 'Kafka', 'icon': '📨'}, {'name': 'Databricks', 'icon': '🧱'},
      {'name': 'Snowflake', 'icon': '❄️'}, {'name': 'Power BI', 'icon': '📈'}, {'name': 'Tableau', 'icon': '📉'},
      {'name': 'dbt', 'icon': '🔄'}, {'name': 'Airflow', 'icon': '🌬️'},
    ],
    'Dev': [
      {'name': 'Python', 'icon': '🐍'}, {'name': 'React JS', 'icon': '⚛️'}, {'name': 'Node JS', 'icon': '🟢'},
      {'name': 'Flutter', 'icon': '💙'}, {'name': 'FastAPI', 'icon': '⚡'}, {'name': 'GraphQL', 'icon': '🔗'},
      {'name': 'PostgreSQL', 'icon': '🐘'},
    ],
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.darkGray,
      padding: const EdgeInsets.symmetric(vertical: AppSizes.sectionPaddingV, horizontal: AppSizes.sectionPaddingH),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxWidth),
          child: Column(
            children: [
               SectionHeader(
                 color: Colors.white,
                tag: 'TECHNOLOGY',
                title: 'We Use Advanced\nTECHNOLOGY',
                subtitle: 'Offer a wide range of services to help businesses establish and enhance their online presence.',
                alignment: CrossAxisAlignment.center,

              ),
              const SizedBox(height: 40),
              // Tabs
              Wrap(
                spacing: 8,
                children: _techData.keys.map((tab) => GestureDetector(
                  onTap: () => setState(() => _activeTab = tab),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                    decoration: BoxDecoration(
                      color: _activeTab == tab ? AppColors.accent : Colors.transparent,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: _activeTab == tab ? AppColors.accent : Colors.white24),
                    ),
                    child: Text(tab, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: _activeTab == tab ? Colors.white : Colors.white60)),
                  ),
                )).toList(),
              ),
              const SizedBox(height: 40),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: (_techData[_activeTab] ?? []).map((tech) => _TechChip(tech: tech)).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TechChip extends StatefulWidget {
  final Map<String, String> tech;
  const _TechChip({required this.tech});

  @override
  State<_TechChip> createState() => _TechChipState();
}

class _TechChipState extends State<_TechChip> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: _hovered ? AppColors.accent : Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: _hovered ? AppColors.accent : Colors.white12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(widget.tech['icon']!, style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 10),
            Text(widget.tech['name']!, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.white)),
          ],
        ),
      ),
    );
  }
}
