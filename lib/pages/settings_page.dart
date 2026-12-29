import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/festival/festival_theme_data.dart';
import 'package:flutter_application_1/core/festival/festival_theme_manager.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  static const Color greyText = Color(0xFF667085);

  @override
  Widget build(BuildContext context) {
    final mgr = FestivalThemeManager.instance;

    return ListenableBuilder(
      listenable: mgr,
      builder: (context, _) {
        final theme = mgr.currentTheme;
        final indian = mgr.allFestivals.where((f) => f.isIndian).toList();
        final international =
            mgr.allFestivals.where((f) => !f.isIndian).toList();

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
                      const Expanded(
                        child: Text(
                          'Settings',
                          textAlign: TextAlign.center,
                          style: TextStyle(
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
                      // Active theme preview
                      Container(
                        padding: const EdgeInsets.all(16),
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
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                theme.icon,
                                color: Colors.white,
                                size: 26,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Active: ${theme.name}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    mgr.isAutomatic
                                        ? 'Automatic mode (based on today\'s date)'
                                        : 'Manual selection saved',
                                    style: const TextStyle(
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

                      // Animations toggle
                      Material(
                        color: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                          side: const BorderSide(color: Color(0xFFE4E7EC)),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: SwitchListTile(
                          value: mgr.animationsEnabled,
                          onChanged: mgr.setAnimationsEnabled,
                          activeThumbColor: theme.accent,
                          title: const Text(
                            'Festival Animations',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                          subtitle: const Text(
                            'Floating diyas, snowflakes, Holi colours & sparkles',
                            style: TextStyle(color: greyText, fontSize: 12.5),
                          ),
                        ),
                      ),

                      const SizedBox(height: 22),
                      _sectionTitle('THEME MODE', theme.primaryDark),
                      const SizedBox(height: 8),

                      _modeTile(
                        title: 'Automatic (By Date)',
                        subtitle: 'Activates festivals on their calendar dates',
                        icon: Icons.auto_mode_rounded,
                        colors: [
                          theme.primaryDark,
                          theme.accent,
                          theme.secondaryAccent,
                        ],
                        selected: mgr.mode == FestivalThemeManager.modeAuto,
                        accent: theme.accent,
                        onTap: () =>
                            mgr.setMode(FestivalThemeManager.modeAuto),
                      ),
                      const SizedBox(height: 8),
                      _modeTile(
                        title: FestivalThemeData.defaultTheme.name,
                        subtitle: FestivalThemeData.defaultTheme.subtitle,
                        icon: FestivalThemeData.defaultTheme.icon,
                        colors: [
                          FestivalThemeData.defaultTheme.primaryDark,
                          FestivalThemeData.defaultTheme.accent,
                          FestivalThemeData.defaultTheme.secondaryAccent,
                        ],
                        selected: mgr.mode == FestivalThemeManager.modeDefault,
                        accent: theme.accent,
                        onTap: () =>
                            mgr.setMode(FestivalThemeManager.modeDefault),
                      ),

                      const SizedBox(height: 22),
                      _sectionTitle('INDIAN FESTIVALS', theme.primaryDark),
                      const SizedBox(height: 8),
                      for (final f in indian) ...[
                        _modeTile(
                          title: f.name,
                          subtitle: f.subtitle,
                          icon: f.icon,
                          colors: [f.primaryDark, f.accent, f.secondaryAccent],
                          selected: mgr.mode == f.id.name,
                          accent: theme.accent,
                          onTap: () => mgr.setMode(f.id.name),
                        ),
                        const SizedBox(height: 8),
                      ],

                      const SizedBox(height: 14),
                      _sectionTitle('INTERNATIONAL FESTIVALS', theme.primaryDark),
                      const SizedBox(height: 8),
                      for (final f in international) ...[
                        _modeTile(
                          title: f.name,
                          subtitle: f.subtitle,
                          icon: f.icon,
                          colors: [f.primaryDark, f.accent, f.secondaryAccent],
                          selected: mgr.mode == f.id.name,
                          accent: theme.accent,
                          onTap: () => mgr.setMode(f.id.name),
                        ),
                        const SizedBox(height: 8),
                      ],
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

  Widget _sectionTitle(String title, Color color) => Padding(
    padding: const EdgeInsets.only(left: 4),
    child: Text(
      title,
      style: TextStyle(
        color: color.withValues(alpha: 0.7),
        fontSize: 11.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.1,
      ),
    ),
  );

  Widget _modeTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required List<Color> colors,
    required bool selected,
    required Color accent,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? accent : const Color(0xFFE4E7EC),
              width: selected ? 1.8 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: colors[1].withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: colors[1], size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(color: greyText, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final c in colors)
                    Container(
                      width: 10,
                      height: 10,
                      margin: const EdgeInsets.only(left: 3),
                      decoration: BoxDecoration(
                        color: c,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.black.withValues(alpha: 0.08),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 10),
              Icon(
                selected ? Icons.check_circle_rounded : Icons.circle_outlined,
                color: selected ? accent : const Color(0xFFD0D5DD),
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
