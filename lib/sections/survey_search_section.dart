import 'package:data_command_center/service/formsService.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../constants.dart';
import '../screens/analytics_screen.dart';

class SurveySearchSection extends StatefulWidget {
  const SurveySearchSection({super.key});
  @override
  State<SurveySearchSection> createState() => _SurveySearchSectionState();
}

class _SurveySearchSectionState extends State<SurveySearchSection> {
  final _ctrl = TextEditingController();
  bool _isLoading = false;
  String? _error;

  Future<void> _search() async {
    final id = _ctrl.text.trim();
    if (id.isEmpty) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final model = await FormsService.instance.getFormsById(id);

      if (!mounted) return;

      if (model.success != true || model.data == null) {
        setState(() {
          _error = model.message ?? 'No form found with ID "$id"';
          _isLoading = false;
        });
        return;
      }

      setState(() => _isLoading = false);

      // Build the analytics map — includes pre-built questionStats,
      // typed submissions list for export, and filledForms for display.
      final formData = model.data!.toAnalyticsMap();

      Navigator.push(
        context,
        PageRouteBuilder(
          pageBuilder: (_, __, ___) =>
              AnalyticsScreen(formData: formData, formId: id),
          transitionsBuilder: (_, anim, __, child) =>
              FadeTransition(opacity: anim, child: child),
          transitionDuration: const Duration(milliseconds: 400),
        ),
      );
    } on FormServiceException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Unexpected error: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(gradient: AppColors.heroGradient),
      padding: const EdgeInsets.symmetric(
        vertical: AppSizes.sectionPaddingV,
        horizontal: AppSizes.sectionPaddingH,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxWidth),
          child: Column(
            children: [
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Container(width: 32, height: 2, color: AppColors.accentLight.withOpacity(0.4)),
                const SizedBox(width: 10),
                Text(
                  'SURVEY ANALYTICS',
                  style: GoogleFonts.outfit(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accentLight,
                    letterSpacing: 2.5,
                  ),
                ),
                const SizedBox(width: 10),
                Container(width: 32, height: 2, color: AppColors.accentLight.withOpacity(0.4)),
              ]).animate().fadeIn(),

              const SizedBox(height: 14),
              Text(
                'Instant Survey Intelligence',
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  height: 1.2,
                ),
              ).animate().fadeIn(delay: 100.ms),

              const SizedBox(height: 12),
              Text(
                'Enter any Form ID to get complete analytics, stats and insights.',
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(fontSize: 16, color: Colors.white60, height: 1.6),
              ).animate().fadeIn(delay: 200.ms),

              const SizedBox(height: 40),

              Container(
                constraints: const BoxConstraints(maxWidth: 640),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white.withOpacity(0.15)),
                ),
                child: Row(children: [
                  const SizedBox(width: 16),
                  const Icon(Icons.search_rounded, color: AppColors.accentLight, size: 22),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      onSubmitted: (_) => _search(),
                      keyboardType: TextInputType.number,
                      style: GoogleFonts.outfit(color: Colors.white, fontSize: 15),
                      decoration: InputDecoration(
                        hintText: 'Enter Form ID (e.g. 42)',
                        hintStyle: GoogleFonts.outfit(color: Colors.white38, fontSize: 14),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 18),
                      ),
                    ),
                  ),
                  MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: _isLoading ? null : _search,
                      child: Container(
                        margin: const EdgeInsets.all(6),
                        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                        decoration: BoxDecoration(
                          gradient: AppColors.accentGradient,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.accent.withOpacity(0.4),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: _isLoading
                            ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2.5))
                            : Text(
                          'Analyze',
                          style: GoogleFonts.outfit(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 15),
                        ),
                      ),
                    ),
                  ),
                ]),
              ).animate().fadeIn(delay: 300.ms).scale(begin: const Offset(0.97, 0.97)),

              if (_error != null) ...[
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.error.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.error.withOpacity(0.4)),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.error_outline_rounded,
                        color: AppColors.error, size: 18),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(_error!,
                          style: GoogleFonts.outfit(
                              color: AppColors.error, fontSize: 14)),
                    ),
                  ]),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}