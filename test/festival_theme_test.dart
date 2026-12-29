import 'package:flutter_application_1/core/festival/festival_date_config.dart';
import 'package:flutter_application_1/core/festival/festival_theme_data.dart';
import 'package:flutter_application_1/core/festival/festival_theme_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('FestivalDateConfig', () {
    test('detects fixed-date international and Indian festivals', () {
      expect(
        FestivalDateConfig.resolveFestivalForDate(DateTime(2026, 12, 25)),
        FestivalId.christmas,
      );
      expect(
        FestivalDateConfig.resolveFestivalForDate(DateTime(2026, 1, 1)),
        FestivalId.newYear,
      );
      expect(
        FestivalDateConfig.resolveFestivalForDate(DateTime(2026, 1, 26)),
        FestivalId.republicDay,
      );
      expect(
        FestivalDateConfig.resolveFestivalForDate(DateTime(2026, 2, 14)),
        FestivalId.valentinesDay,
      );
      expect(
        FestivalDateConfig.resolveFestivalForDate(DateTime(2026, 8, 15)),
        FestivalId.independenceDay,
      );
      expect(
        FestivalDateConfig.resolveFestivalForDate(DateTime(2026, 1, 14)),
        FestivalId.uttarayan,
      );
    });

    test('detects Indian lunar and Eid festivals for 2026', () {
      expect(
        FestivalDateConfig.resolveFestivalForDate(DateTime(2026, 3, 20)),
        FestivalId.eid,
      );
      expect(
        FestivalDateConfig.resolveFestivalForDate(DateTime(2026, 3, 4)),
        FestivalId.holi,
      );
      expect(
        FestivalDateConfig.resolveFestivalForDate(DateTime(2026, 8, 28)),
        FestivalId.rakshaBandhan,
      );
      expect(
        FestivalDateConfig.resolveFestivalForDate(DateTime(2026, 9, 14)),
        FestivalId.ganeshChaturthi,
      );
      expect(
        FestivalDateConfig.resolveFestivalForDate(DateTime(2026, 10, 14)),
        FestivalId.navratri,
      );
      expect(
        FestivalDateConfig.resolveFestivalForDate(DateTime(2026, 11, 8)),
        FestivalId.diwali,
      );
    });

    test('returns none when no festival is active', () {
      expect(
        FestivalDateConfig.resolveFestivalForDate(DateTime(2026, 6, 10)),
        FestivalId.none,
      );
    });
  });

  group('FestivalThemeManager', () {
    test('supports automatic, default, manual switching, and persistence', () async {
      SharedPreferences.setMockInitialValues({});
      final mgr = FestivalThemeManager.instance;

      await mgr.init(DateTime(2026, 12, 25));
      expect(mgr.isAutomatic, true);
      expect(mgr.activeFestivalId, FestivalId.christmas);

      // Manual switch to Diwali
      await mgr.setMode(FestivalId.diwali.name);
      expect(mgr.activeFestivalId, FestivalId.diwali);
      expect(mgr.currentTheme.name, 'Diwali');

      // Re-init simulates app restart and verifies SharedPreferences persistence
      await mgr.init(DateTime(2026, 6, 10));
      expect(mgr.activeFestivalId, FestivalId.diwali);

      // Switch to Default
      await mgr.setMode(FestivalThemeManager.modeDefault);
      expect(mgr.activeFestivalId, FestivalId.none);
      expect(mgr.currentTheme.id, FestivalId.none);

      // Toggle animations
      await mgr.setAnimationsEnabled(false);
      expect(mgr.animationsEnabled, false);
      await mgr.init(DateTime(2026, 6, 10));
      expect(mgr.animationsEnabled, false);

      // Restore auto
      await mgr.setMode(
        FestivalThemeManager.modeAuto,
        testDate: DateTime(2026, 6, 10),
      );
      expect(mgr.activeFestivalId, FestivalId.none);
    });
  });
}
