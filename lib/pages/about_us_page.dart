import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_application_1/core/festival/festival_theme_manager.dart';
import 'package:google_fonts/google_fonts.dart';

class AboutUsPage extends StatelessWidget {
  const AboutUsPage({super.key});

  static const Color navy = Color(0xFF101828);
  static const Color blue = Color(0xFF2563EB);
  static const Color greyText = Color(0xFF667085);
  static const Color borderGrey = Color(0xFFE4E7EC);

  void _copyToClipboard(BuildContext context, String label, String value) {
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('$label copied to clipboard')),
      );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: FestivalThemeManager.instance,
      builder: (context, _) {
        final theme = FestivalThemeManager.instance.currentTheme;

        return Scaffold(
          backgroundColor: theme.primaryDark,
          body: Column(
            children: [
              // ---------- Gradient header ----------
              Container(
                width: double.infinity,
                padding: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: theme.headerGradient,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: SafeArea(
                  bottom: false,
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                      ),
                      Expanded(
                        child: Text(
                          'About Us',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            fontFamily: GoogleFonts.lato().fontFamily,
                          ),
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                ),
              ),

              // ---------- Content sheet ----------
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: theme.pageBg,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(28),
                    ),
                  ),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
                    children: [
                      // Brand hero banner
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: theme.bannerGradient,
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color: blue,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: blue.withValues(alpha: 0.35),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.bolt,
                                color: Colors.white,
                                size: 32,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'TechNova',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                      fontFamily: GoogleFonts.lato().fontFamily,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'Smart Tech, Delivered Fast',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                'v1.0.0',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Our Story card
                      _SectionCard(
                        title: 'Who We Are',
                        child: const Text(
                          'TechNova is your trusted destination for modern '
                          'electronics, laptops, audio gear, and everyday '
                          'smart accessories. We curate authentic products from '
                          'leading brands and deliver them with transparent '
                          'pricing, real-time order tracking, and dedicated '
                          'customer care.',
                          style: TextStyle(
                            color: greyText,
                            fontSize: 14,
                            height: 1.55,
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Highlights card
                      _SectionCard(
                        title: 'Why Shop With Us',
                        child: Column(
                          children: [
                            _HighlightRow(
                              icon: Icons.verified_outlined,
                              accent: theme.accent,
                              title: '100% Genuine Products',
                              subtitle:
                                  'Sourced directly from authorized distributors with official warranty.',
                            ),
                            const Divider(height: 22, color: borderGrey),
                            _HighlightRow(
                              icon: Icons.local_shipping_outlined,
                              accent: theme.accent,
                              title: 'Fast & Trackable Delivery',
                              subtitle:
                                  'Live order status updates from checkout to your doorstep.',
                            ),
                            const Divider(height: 22, color: borderGrey),
                            _HighlightRow(
                              icon: Icons.lock_outline,
                              accent: theme.accent,
                              title: 'Secure Payments',
                              subtitle:
                                  'Pay safely via Razorpay, UPI, cards, or Cash on Delivery.',
                            ),
                            const Divider(height: 22, color: borderGrey),
                            _HighlightRow(
                              icon: Icons.support_agent_outlined,
                              accent: theme.accent,
                              title: 'Dedicated Support',
                              subtitle:
                                  'Quick assistance for orders, returns, and product questions.',
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Contact & Info card
                      _SectionCard(
                        title: 'Get in Touch',
                        child: Column(
                          children: [
                            _ContactTile(
                              icon: Icons.email_outlined,
                              accent: theme.accent,
                              label: 'Support Email',
                              value: 'support@technova.store',
                              onTap: () => _copyToClipboard(
                                context,
                                'Support email',
                                'support@technova.store',
                              ),
                            ),
                            const Divider(height: 20, color: borderGrey),
                            _ContactTile(
                              icon: Icons.phone_outlined,
                              accent: theme.accent,
                              label: 'Customer Care',
                              value: '+91 1800 123 4567',
                              onTap: () => _copyToClipboard(
                                context,
                                'Phone number',
                                '+91 1800 123 4567',
                              ),
                            ),
                            const Divider(height: 20, color: borderGrey),
                            _ContactTile(
                              icon: Icons.location_on_outlined,
                              accent: theme.accent,
                              label: 'Headquarters',
                              value: 'Ahmedabad, Gujarat, India',
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      const Center(
                        child: Text(
                          '© 2026 TechNova. All rights reserved.',
                          style: TextStyle(
                            color: greyText,
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _SectionCard({
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AboutUsPage.borderGrey),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AboutUsPage.navy,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _HighlightRow extends StatelessWidget {
  final IconData icon;
  final Color accent;
  final String title;
  final String subtitle;

  const _HighlightRow({
    required this.icon,
    required this.accent,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: accent, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AboutUsPage.navy,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  color: AboutUsPage.greyText,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ContactTile extends StatelessWidget {
  final IconData icon;
  final Color accent;
  final String label;
  final String value;
  final VoidCallback? onTap;

  const _ContactTile({
    required this.icon,
    required this.accent,
    required this.label,
    required this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: accent, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      color: AboutUsPage.greyText,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: const TextStyle(
                      color: AboutUsPage.navy,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            if (onTap != null)
              const Icon(
                Icons.copy_rounded,
                size: 18,
                color: AboutUsPage.greyText,
              ),
          ],
        ),
      ),
    );
  }
}
