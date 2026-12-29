import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_application_1/core/festival/festival_theme_manager.dart';

class HelpSupportPage extends StatefulWidget {
  const HelpSupportPage({super.key});

  @override
  State<HelpSupportPage> createState() => _HelpSupportPageState();
}

class _HelpSupportPageState extends State<HelpSupportPage> {
  static const Color navy = Color(0xFF101828);
  static const Color greyText = Color(0xFF667085);
  static const Color borderGrey = Color(0xFFE4E7EC);

  final _formKey = GlobalKey<FormState>();
  final _messageController = TextEditingController();
  String _selectedTopic = 'Order & Delivery';

  static const List<String> _topics = [
    'Order & Delivery',
    'Payment & Refunds',
    'Product Warranty',
    'Account & Login',
    'Other',
  ];

  static const List<({String q, String a})> _faqs = [
    (
      q: 'How do I track my order?',
      a: 'Open "My Orders" from the drawer to view live status updates for every order from confirmation to delivery.',
    ),
    (
      q: 'What payment methods are supported?',
      a: 'We support UPI, credit/debit cards, net banking via Razorpay, and Cash on Delivery (COD) on eligible orders.',
    ),
    (
      q: 'What is your return & replacement policy?',
      a: 'Unused items in original packaging can be returned or replaced within 7 days of delivery if damaged or defective.',
    ),
    (
      q: 'How do I claim a product warranty?',
      a: 'All electronics include official brand warranty. Keep your order invoice from "My Orders" and contact our support team for assistance.',
    ),
  ];

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _copyToClipboard(String label, String value) {
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('$label copied to clipboard')),
      );
  }

  void _submitRequest() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    _messageController.clear();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            '$_selectedTopic request received! Our team will reply shortly.',
          ),
        ),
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
                          'Help & Support',
                          textAlign: TextAlign.center,
                          style: theme.uiTextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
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
                      // Hero support banner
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
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: const Icon(
                                Icons.support_agent_rounded,
                                color: Colors.white,
                                size: 30,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'How can we help?',
                                    style: theme.uiTextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'Fast assistance for orders, payments & warranty',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Contact Channels
                      _SectionCard(
                        title: 'Contact Us',
                        themeTextStyle: theme.uiTextStyle(
                          color: navy,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                        child: Column(
                          children: [
                            _ContactRow(
                              icon: Icons.email_outlined,
                              accent: theme.accent,
                              label: 'Email Support',
                              value: 'support@technova.store',
                              onTap: () => _copyToClipboard(
                                'Support email',
                                'support@technova.store',
                              ),
                            ),
                            const Divider(height: 20, color: borderGrey),
                            _ContactRow(
                              icon: Icons.phone_outlined,
                              accent: theme.accent,
                              label: 'Helpline (Toll-Free)',
                              value: '+91 1800 123 4567',
                              onTap: () => _copyToClipboard(
                                'Helpline number',
                                '+91 1800 123 4567',
                              ),
                            ),
                            const Divider(height: 20, color: borderGrey),
                            _ContactRow(
                              icon: Icons.schedule_outlined,
                              accent: theme.accent,
                              label: 'Support Hours',
                              value: 'Mon – Sun, 9:00 AM – 9:00 PM IST',
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Support Request Form
                      _SectionCard(
                        title: 'Send a Message',
                        themeTextStyle: theme.uiTextStyle(
                          color: navy,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              DropdownButtonFormField<String>(
                                initialValue: _selectedTopic,
                                decoration: InputDecoration(
                                  labelText: 'Topic',
                                  filled: true,
                                  fillColor: const Color(0xFFF9FAFB),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: const BorderSide(
                                      color: borderGrey,
                                    ),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: const BorderSide(
                                      color: borderGrey,
                                    ),
                                  ),
                                ),
                                items: _topics
                                    .map(
                                      (t) => DropdownMenuItem(
                                        value: t,
                                        child: Text(t),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() => _selectedTopic = val);
                                  }
                                },
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _messageController,
                                maxLines: 4,
                                decoration: InputDecoration(
                                  hintText:
                                      'Describe your issue or include your order ID...',
                                  filled: true,
                                  fillColor: const Color(0xFFF9FAFB),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: const BorderSide(
                                      color: borderGrey,
                                    ),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: const BorderSide(
                                      color: borderGrey,
                                    ),
                                  ),
                                ),
                                validator: (val) {
                                  if (val == null || val.trim().isEmpty) {
                                    return 'Please enter your message';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 14),
                              SizedBox(
                                width: double.infinity,
                                height: 50,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: theme.isFestival
                                        ? LinearGradient(
                                            colors: theme.bannerGradient,
                                          )
                                        : null,
                                    color:
                                        theme.isFestival ? null : theme.accent,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: ElevatedButton(
                                    onPressed: _submitRequest,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.transparent,
                                      shadowColor: Colors.transparent,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                    ),
                                    child: Text(
                                      'Submit Request',
                                      style: theme.uiTextStyle(
                                        color: Colors.white,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // FAQs
                      _SectionCard(
                        title: 'Frequently Asked Questions',
                        themeTextStyle: theme.uiTextStyle(
                          color: navy,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                        child: Column(
                          children: [
                            for (int i = 0; i < _faqs.length; i++) ...[
                              if (i > 0)
                                const Divider(height: 8, color: borderGrey),
                              Theme(
                                data: Theme.of(context).copyWith(
                                  dividerColor: Colors.transparent,
                                ),
                                child: ExpansionTile(
                                  tilePadding: EdgeInsets.zero,
                                  childrenPadding: const EdgeInsets.only(
                                    bottom: 10,
                                  ),
                                  iconColor: theme.accent,
                                  collapsedIconColor: greyText,
                                  title: Text(
                                    _faqs[i].q,
                                    style: const TextStyle(
                                      color: navy,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  children: [
                                    Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        _faqs[i].a,
                                        style: const TextStyle(
                                          color: greyText,
                                          fontSize: 13.5,
                                          height: 1.5,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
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
  final TextStyle themeTextStyle;
  final Widget child;

  const _SectionCard({
    required this.title,
    required this.themeTextStyle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _HelpSupportPageState.borderGrey),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: themeTextStyle),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  final IconData icon;
  final Color accent;
  final String label;
  final String value;
  final VoidCallback? onTap;

  const _ContactRow({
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
                      color: _HelpSupportPageState.greyText,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: const TextStyle(
                      color: _HelpSupportPageState.navy,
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
                color: _HelpSupportPageState.greyText,
              ),
          ],
        ),
      ),
    );
  }
}
