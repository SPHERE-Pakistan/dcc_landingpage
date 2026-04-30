import 'package:flutter/material.dart';
import 'widgets/navbar.dart';
import 'widgets/footer.dart';
import 'widgets/whatsapp_fab.dart';
import 'sections/hero_section.dart';
import 'sections/about_section.dart';
import 'sections/features_section.dart';
import 'sections/survey_search_section.dart';
import 'sections/stats_section.dart';
import 'sections/process_section.dart';
import 'sections/download_section.dart';
import 'sections/contact_section.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ScrollController _scrollController = ScrollController();

  final GlobalKey heroKey     = GlobalKey();
  final GlobalKey aboutKey    = GlobalKey();
  final GlobalKey featuresKey = GlobalKey();
  final GlobalKey searchKey   = GlobalKey();
  final GlobalKey processKey  = GlobalKey();
  final GlobalKey downloadKey = GlobalKey();
  final GlobalKey contactKey  = GlobalKey();

  void _scrollToKey(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(ctx,
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeInOutCubic);
  }

  void _handleNav(String label) {
    switch (label) {
      case 'Home':        _scrollToKey(heroKey);     break;
      case 'About':       _scrollToKey(aboutKey);    break;
      case 'Features':    _scrollToKey(featuresKey); break;
      case 'Analytics':   _scrollToKey(searchKey);   break;
      case 'How It Works':_scrollToKey(processKey);  break;
      case 'Download':    _scrollToKey(downloadKey); break;
      case 'Contact':     _scrollToKey(contactKey);  break;
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          SingleChildScrollView(
            controller: _scrollController,
            child: Column(
              children: [
                const SizedBox(height: 72),
                HeroSection(key: heroKey, onNavTap: _handleNav),
                AboutSection(key: aboutKey),
                FeaturesSection(key: featuresKey),
                SurveySearchSection(key: searchKey),
                const StatsSection(),
                ProcessSection(key: processKey),
                DownloadSection(key: downloadKey),
                ContactSection(key: contactKey),
                FooterWidget(onNavTap: _handleNav),
              ],
            ),
          ),
          NavbarWidget(
            scrollController: _scrollController,
            onNavTap: _handleNav,
          ),
          const WhatsAppFab(
            phoneNumber: '+923001234567',
            message: "Hello! I'd like to know more about Data Command Center.",
          ),
        ],
      ),
    );
  }
}
