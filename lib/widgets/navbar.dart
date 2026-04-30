import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants.dart';

class NavbarWidget extends StatefulWidget {
  final ScrollController scrollController;
  final void Function(String label) onNavTap;
  const NavbarWidget({super.key, required this.scrollController, required this.onNavTap});

  @override
  State<NavbarWidget> createState() => _NavbarWidgetState();
}

class _NavbarWidgetState extends State<NavbarWidget> with SingleTickerProviderStateMixin {
  bool _isScrolled = false;
  bool _isMobileMenuOpen = false;
  late AnimationController _menuAnim;
  late Animation<double> _menuFade;

  @override
  void initState() {
    super.initState();
    widget.scrollController.addListener(_onScroll);
    _menuAnim = AnimationController(vsync: this, duration: const Duration(milliseconds: 280));
    _menuFade = CurvedAnimation(parent: _menuAnim, curve: Curves.easeInOutCubic);
  }

  void _onScroll() {
    final scrolled = widget.scrollController.offset > 50;
    if (scrolled != _isScrolled) setState(() => _isScrolled = scrolled);
  }

  void _toggleMobileMenu() {
    setState(() => _isMobileMenuOpen = !_isMobileMenuOpen);
    _isMobileMenuOpen ? _menuAnim.forward() : _menuAnim.reverse();
  }

  @override
  void dispose() {
    widget.scrollController.removeListener(_onScroll);
    _menuAnim.dispose();
    super.dispose();
  }

  static const _navItems = ['Home', 'About', 'Features', 'Analytics', 'How It Works', 'Download'];

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;
    return Positioned(
      top: 0, left: 0, right: 0,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          color: _isScrolled ? Colors.white : Colors.white.withOpacity(0.95),
          boxShadow: _isScrolled
              ? [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 24, offset: const Offset(0, 2))]
              : [],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
              child: Row(
                children: [
                  // Logo
                  GestureDetector(
                    onTap: () => widget.onNavTap('Home'),
                    child: Row(children: [
                      Container(
                        width: 42, height: 42,
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 4))],
                        ),
                        child: const Center(child: Icon(Icons.public_rounded, color: Colors.white, size: 22)),
                      ),
                      const SizedBox(width: 12),
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('DATA COMMAND',
                            style: GoogleFonts.outfit(fontWeight: FontWeight.w800, fontSize: 14, color: AppColors.primary, letterSpacing: 1.0)),
                        Text('CENTER',
                            style: GoogleFonts.outfit(fontWeight: FontWeight.w400, fontSize: 10, color: AppColors.accent, letterSpacing: 3.0)),
                      ]),
                    ]),
                  ),
                  const Spacer(),
                  if (isDesktop) ...[
                    ..._navItems.map((label) => _NavItem(label: label, onTap: () => widget.onNavTap(label))),
                    const SizedBox(width: 12),
                    _CtaButton(label: 'Contact Us', onTap: () => widget.onNavTap('Contact')),
                  ] else
                    GestureDetector(
                      onTap: _toggleMobileMenu,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: Icon(
                          _isMobileMenuOpen ? Icons.close_rounded : Icons.menu_rounded,
                          key: ValueKey(_isMobileMenuOpen),
                          color: AppColors.primary, size: 28,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (!isDesktop)
              SizeTransition(
                sizeFactor: _menuFade,
                child: FadeTransition(
                  opacity: _menuFade,
                  child: Container(
                    color: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                    child: Column(
                      children: [
                        ..._navItems.map((label) => ListTile(
                          dense: true,
                          title: Text(label, style: GoogleFonts.outfit(fontWeight: FontWeight.w500, color: AppColors.dark)),
                          trailing: const Icon(Icons.chevron_right, size: 16, color: AppColors.mediumGray),
                          onTap: () { _toggleMobileMenu(); widget.onNavTap(label); },
                        )),
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () { _toggleMobileMenu(); widget.onNavTap('Contact'); },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                              child: Text('Contact Us', style: GoogleFonts.outfit(fontWeight: FontWeight.w600)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  const _NavItem({required this.label, required this.onTap});
  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem> {
  bool _hovered = false;
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: _hovered ? AppColors.primary.withOpacity(0.07) : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(widget.label, style: GoogleFonts.outfit(
              fontWeight: FontWeight.w500, fontSize: 14,
              color: _hovered ? AppColors.primary : AppColors.dark,
            )),
            const SizedBox(height: 3),
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              height: 2, width: _hovered ? 20 : 0,
              decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(1)),
            ),
          ]),
        ),
      ),
    );
  }
}

class _CtaButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  const _CtaButton({required this.label, required this.onTap});
  @override
  State<_CtaButton> createState() => _CtaButtonState();
}

class _CtaButtonState extends State<_CtaButton> {
  bool _hovered = false;
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(6),
            boxShadow: _hovered
                ? [BoxShadow(color: AppColors.primary.withOpacity(0.4), blurRadius: 20, offset: const Offset(0, 6))]
                : [BoxShadow(color: AppColors.primary.withOpacity(0.2), blurRadius: 8, offset: const Offset(0, 3))],
          ),
          child: Text(widget.label, style: GoogleFonts.outfit(fontWeight: FontWeight.w600, fontSize: 14, color: Colors.white)),
        ),
      ),
    );
  }
}
