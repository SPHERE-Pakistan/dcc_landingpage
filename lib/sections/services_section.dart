import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../constants.dart';
import '../widgets/section_header.dart';
import '../service_detail_page.dart';

class ServicesSection extends StatelessWidget {
  const ServicesSection({super.key});

  static final List<Map<String, dynamic>> _services = [
    {
      'number': '1.',
      'title': 'Artificial Intelligence & ML',
      'description': 'We build cutting-edge AI and ML solutions that automate decision-making, enhance prediction accuracy, and drive business intelligence.',
      'tags': ['Deep Learning', 'NLP', 'Computer Vision', 'Predictive AI'],
      'icon': Icons.psychology,
      'color': Color(0xFF3B82F6),
      'heroImage': 'https://images.unsplash.com/photo-1677442135703-1787eea5ce01?w=1200&q=80',
      'contentImage': 'https://images.unsplash.com/photo-1620712943543-bcc4688e7485?w=800&q=80',
      'tagline': 'Transforming businesses through intelligent automation and data-driven insights.',
      'overview': 'At AIG ALGO, our AI and Machine Learning services empower businesses to harness the full potential of data. We design and deploy custom AI models that automate complex processes, generate actionable insights, and create competitive advantages. From natural language processing to computer vision, our AI solutions are tailored to your specific industry needs.',
      'features': [
        'Custom Machine Learning Model Development',
        'Natural Language Processing (NLP) & Chatbots',
        'Computer Vision & Image Recognition',
        'Predictive Analytics & Forecasting',
        'AI-Powered Recommendation Engines',
        'Model Deployment & MLOps Pipelines',
      ],
      'benefits': [
        {'icon': Icons.speed, 'title': 'Faster Decisions', 'desc': 'Automate complex decisions in real-time'},
        {'icon': Icons.trending_up, 'title': 'Revenue Growth', 'desc': 'Unlock new revenue streams with AI'},
        {'icon': Icons.security, 'title': 'Risk Reduction', 'desc': 'Detect fraud and anomalies instantly'},
        {'icon': Icons.people, 'title': 'Better CX', 'desc': 'Personalize customer experiences at scale'},
        {'icon': Icons.auto_awesome, 'title': 'Automation', 'desc': 'Reduce manual workloads by up to 80%'},
        {'icon': Icons.insights, 'title': 'Deep Insights', 'desc': 'Turn raw data into actionable intelligence'},
      ],
    },
    {
      'number': '2.',
      'title': 'Robotic Process Automation',
      'description': 'Automate repetitive business processes with intelligent bots that work 24/7, reducing errors and cutting operational costs significantly.',
      'tags': ['Process Mining', 'Bot Development', 'Workflow Automation', 'RPA'],
      'icon': Icons.smart_toy,
      'color': Color(0xFF8B5CF6),
      'heroImage': 'https://images.unsplash.com/photo-1485827404703-89b55fcc595e?w=1200&q=80',
      'contentImage': 'https://images.unsplash.com/photo-1531746790731-6c087fecd65a?w=800&q=80',
      'tagline': 'Automate repetitive tasks so your team can focus on what matters most.',
      'overview': 'Our Robotic Process Automation solutions help organizations automate high-volume, rule-based tasks across departments. From finance and HR to customer service and supply chain, we deploy intelligent bots that execute processes faster, with zero errors, around the clock.',
      'features': [
        'Process Discovery & Assessment',
        'Attended & Unattended Bot Development',
        'Intelligent Document Processing (IDP)',
        'RPA + AI Integration (Hyperautomation)',
        'Bot Orchestration & Monitoring',
        'Legacy System Integration',
      ],
      'benefits': [
        {'icon': Icons.access_time, 'title': '24/7 Operation', 'desc': 'Bots work around the clock without breaks'},
        {'icon': Icons.verified, 'title': 'Zero Errors', 'desc': 'Eliminate human error in repetitive tasks'},
        {'icon': Icons.savings, 'title': 'Cost Savings', 'desc': 'Reduce operational costs by up to 60%'},
        {'icon': Icons.bolt, 'title': 'Speed', 'desc': 'Processes completed 10x faster than manually'},
        {'icon': Icons.scale, 'title': 'Scalability', 'desc': 'Scale bot workforce on demand instantly'},
        {'icon': Icons.rule, 'title': 'Compliance', 'desc': 'Maintain full audit trails and compliance'},
      ],
    },
    {
      'number': '3.',
      'title': 'Cloud Infrastructure & DevOps',
      'description': 'Design, migrate, and manage scalable cloud environments on AWS, Google Cloud, and Azure with full CI/CD DevOps.',
      'tags': ['AWS', 'Google Cloud', 'Azure', 'CI/CD', 'Kubernetes'],
      'icon': Icons.cloud,
      'color': Color(0xFF10B981),
      'heroImage': 'https://images.unsplash.com/photo-1451187580459-43490279c0fa?w=1200&q=80',
      'contentImage': 'https://images.unsplash.com/photo-1558494949-ef010cbdcc31?w=800&q=80',
      'tagline': 'Scalable, secure, and reliable cloud infrastructure for modern enterprises.',
      'overview': 'AIG ALGO\'s Cloud & DevOps team helps organizations modernize their infrastructure by designing and implementing cloud-native architectures on AWS, Google Cloud, and Microsoft Azure. We establish CI/CD pipelines that accelerate software delivery and reduce infrastructure costs.',
      'features': [
        'Cloud Architecture Design & Migration',
        'Multi-Cloud Strategy (AWS, GCP, Azure)',
        'Kubernetes & Container Orchestration',
        'CI/CD Pipeline Implementation',
        'Infrastructure as Code (Terraform, Ansible)',
        'Cloud Cost Optimization',
      ],
      'benefits': [
        {'icon': Icons.rocket_launch, 'title': 'Faster Releases', 'desc': 'Deploy code multiple times per day'},
        {'icon': Icons.shield, 'title': 'Security', 'desc': 'Enterprise-grade security by default'},
        {'icon': Icons.currency_exchange, 'title': 'Cost Control', 'desc': 'Optimize cloud spend continuously'},
        {'icon': Icons.high_quality, 'title': 'Reliability', 'desc': '99.99% uptime SLA guarantee'},
        {'icon': Icons.storage, 'title': 'Flexibility', 'desc': 'Scale infrastructure with demand'},
        {'icon': Icons.monitor_heart, 'title': 'Monitoring', 'desc': 'Full observability and alerting'},
      ],
    },
    {
      'number': '4.',
      'title': 'AI-Powered Applications',
      'description': 'Build next-generation web and mobile apps embedded with AI capabilities — from intelligent chatbots to vision-enabled platforms.',
      'tags': ['AI Apps', 'LLM Integration', 'Smart UI', 'Chatbots'],
      'icon': Icons.apps,
      'color': Color(0xFFF59E0B),
      'heroImage': 'https://images.unsplash.com/photo-1512941937669-90a1b58e7e9c?w=1200&q=80',
      'contentImage': 'https://images.unsplash.com/photo-1555774698-0b77e0d5fac6?w=800&q=80',
      'tagline': 'Applications that think, learn, and adapt to your users needs.',
      'overview': 'We develop AI-powered web and mobile applications that go beyond traditional software by embedding intelligence directly into the user experience. Whether you need a smart customer-facing app or an LLM-integrated platform, our engineering team builds solutions that are fast, scalable, and genuinely intelligent.',
      'features': [
        'LLM Integration (GPT-4, Claude, Gemini)',
        'AI Chatbot & Virtual Assistant Development',
        'Intelligent Search & Recommendation',
        'Voice & Vision-Enabled Interfaces',
        'React, Flutter & Native Mobile Development',
        'API-First Architecture',
      ],
      'benefits': [
        {'icon': Icons.auto_fix_high, 'title': 'Smart UX', 'desc': 'Experiences that adapt to each user'},
        {'icon': Icons.timeline, 'title': 'Engagement', 'desc': 'Increase user retention and satisfaction'},
        {'icon': Icons.precision_manufacturing, 'title': 'Precision', 'desc': 'AI-driven accuracy in every feature'},
        {'icon': Icons.integration_instructions, 'title': 'Integration', 'desc': 'Seamlessly connects to your systems'},
        {'icon': Icons.device_hub, 'title': 'Cross-Platform', 'desc': 'Web, iOS, and Android ready'},
        {'icon': Icons.update, 'title': 'Continuous AI', 'desc': 'Models improve with every interaction'},
      ],
    },
    {
      'number': '5.',
      'title': 'Data Analytics & Big Data',
      'description': 'Transform raw data into strategic insights with our end-to-end data engineering, analytics, and business intelligence solutions.',
      'tags': ['BI Dashboards', 'Data Pipelines', 'ETL', 'Big Data'],
      'icon': Icons.bar_chart,
      'color': Color(0xFFEF4444),
      'heroImage': 'https://images.unsplash.com/photo-1551288049-bebda4e38f71?w=1200&q=80',
      'contentImage': 'https://images.unsplash.com/photo-1460925895917-afdab827c52f?w=800&q=80',
      'tagline': 'Your data holds the answers — we help you ask the right questions.',
      'overview': 'AIG ALGO\'s Data Analytics practice helps businesses build robust data ecosystems — from ingestion and warehousing to visualization and insight generation. We build scalable data pipelines, real-time analytics platforms, and executive BI dashboards that turn complex datasets into clear, actionable intelligence.',
      'features': [
        'Data Warehouse Design & Implementation',
        'Real-Time Data Streaming (Kafka, Spark)',
        'ETL/ELT Pipeline Development',
        'BI Dashboards (Power BI, Tableau)',
        'Data Quality & Governance Frameworks',
        'Big Data Architecture on Cloud',
      ],
      'benefits': [
        {'icon': Icons.lightbulb, 'title': 'Actionable Insights', 'desc': 'Make data-driven decisions confidently'},
        {'icon': Icons.visibility, 'title': 'Full Visibility', 'desc': 'See your entire business in real-time'},
        {'icon': Icons.compare_arrows, 'title': 'Unified Data', 'desc': 'Break down data silos across teams'},
        {'icon': Icons.schedule, 'title': 'Real-Time', 'desc': 'Stream and analyze data as it arrives'},
        {'icon': Icons.gavel, 'title': 'Governance', 'desc': 'Comply with data regulations confidently'},
        {'icon': Icons.hub, 'title': 'Integration', 'desc': 'Connect all your data sources seamlessly'},
      ],
    },
    {
      'number': '6.',
      'title': 'Custom Software Development',
      'description': 'Design and build enterprise-grade custom software solutions tailored precisely to your business workflows and requirements.',
      'tags': ['Enterprise Software', 'APIs', 'Microservices', 'Agile'],
      'icon': Icons.code,
      'color': Color(0xFF0EA5E9),
      'heroImage': 'https://images.unsplash.com/photo-1504639725590-34d0984388bd?w=1200&q=80',
      'contentImage': 'https://images.unsplash.com/photo-1498050108023-c5249f4df085?w=800&q=80',
      'tagline': 'Software engineered precisely for your business — no compromises.',
      'overview': 'Off-the-shelf software rarely fits perfectly. AIG ALGO designs and builds custom software solutions from scratch, aligned to your exact business processes and goals. Our experienced engineering teams follow Agile methodologies to deliver high-quality, maintainable, and scalable systems on time and within budget.',
      'features': [
        'Requirements Analysis & Solution Architecture',
        'Full-Stack Web Application Development',
        'Microservices & API Development',
        'Legacy System Modernization',
        'Quality Assurance & Automated Testing',
        'Post-Launch Support & Maintenance',
      ],
      'benefits': [
        {'icon': Icons.fit_screen, 'title': 'Perfect Fit', 'desc': 'Built exactly for your workflows'},
        {'icon': Icons.lock, 'title': 'Ownership', 'desc': 'You own the full source code'},
        {'icon': Icons.engineering, 'title': 'Quality', 'desc': 'Rigorous QA and code standards'},
        {'icon': Icons.expand, 'title': 'Scalable', 'desc': 'Grows seamlessly with your business'},
        {'icon': Icons.support_agent, 'title': 'Support', 'desc': 'Dedicated post-launch support team'},
        {'icon': Icons.security_update_good, 'title': 'Security', 'desc': 'Security-first development practices'},
      ],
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
               SectionHeader(
                tag: 'OUR CORE SOLUTIONS',
                title: 'Intelligent Services for\nthe Digital Age',
                subtitle: 'Helping businesses transform through AI, Automation, Cloud, and Data Intelligence.',
                alignment: CrossAxisAlignment.center,
              ),

              const SizedBox(height: 40),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: isDesktop ? 3 : (MediaQuery.of(context).size.width > 500 ? 2 : 1),
                  crossAxisSpacing: 24,
                  mainAxisSpacing: 24,
                  childAspectRatio: isDesktop ? 0.85 : 0.9,
                ),
                itemCount: _services.length,
                itemBuilder: (_, i) => _ServiceCard(service: _services[i], index: i),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ServiceCard extends StatefulWidget {
  final Map<String, dynamic> service;
  final int index;
  const _ServiceCard({required this.service, required this.index});

  @override
  State<_ServiceCard> createState() => _ServiceCardState();
}

class _ServiceCardState extends State<_ServiceCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ServiceDetailPage(service: widget.service),
            ),
          );
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: _hovered ? AppColors.primary : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _hovered ? AppColors.primary : AppColors.borderColor),
            boxShadow: _hovered
                ? [BoxShadow(color: AppColors.primary.withOpacity(0.2), blurRadius: 30, offset: const Offset(0, 10))]
                : [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: (widget.service['color'] as Color).withOpacity(_hovered ? 0.2 : 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(widget.service['icon'] as IconData, color: _hovered ? Colors.white : widget.service['color'] as Color, size: 24),
                  ),
                  const Spacer(),
                  Text(widget.service['number'] as String, style: GoogleFonts.montserrat(fontSize: 36, fontWeight: FontWeight.w900, color: _hovered ? Colors.white.withOpacity(0.1) : AppColors.lightGray.withOpacity(0.8))),
                ],
              ),
              const SizedBox(height: 20),
              Text(widget.service['title'] as String, style: GoogleFonts.montserrat(fontSize: 17, fontWeight: FontWeight.w700, color: _hovered ? Colors.white : AppColors.dark)),
              const SizedBox(height: 10),
              Text(widget.service['description'] as String, style: GoogleFonts.inter(fontSize: 13, color: _hovered ? Colors.white70 : AppColors.mediumGray, height: 1.6)),
              const SizedBox(height: 16),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: (widget.service['tags'] as List<String>).map((tag) => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _hovered ? Colors.white.withOpacity(0.1) : AppColors.lightGray,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(tag, style: GoogleFonts.inter(fontSize: 11, color: _hovered ? Colors.white70 : AppColors.mediumGray)),
                )).toList(),
              ),
              const Spacer(),
              Row(
                children: [
                  Text('Learn More', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: _hovered ? Colors.white : AppColors.accent)),
                  const SizedBox(width: 6),
                  Icon(Icons.arrow_forward, size: 14, color: _hovered ? Colors.white : AppColors.accent),
                ],
              ),
            ],
          ),
        ).animate().fadeIn(delay: Duration(milliseconds: 100 * widget.index), duration: 600.ms).slideY(begin: 0.3),
      ),
    );
  }
}
