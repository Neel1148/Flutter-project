import 'package:flutter_application_1/core/festival/festival_theme_data.dart';

/// Represents a date window during which a festival theme is active.
class FestivalDateRange {
  final FestivalId id;
  final DateTime start;
  final DateTime end;
  final int priority;

  const FestivalDateRange({
    required this.id,
    required this.start,
    required this.end,
    this.priority = 1,
  });

  bool includes(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    final s = DateTime(start.year, start.month, start.day);
    final e = DateTime(end.year, end.month, end.day);
    return !day.isBefore(s) && !day.isAfter(e);
  }
}

/// Configurable calendar & custom date ranges for automatic festival detection.
///
/// - Fixed-date festivals (Republic Day, Valentine's Day, Independence Day,
///   Christmas, New Year) are computed dynamically for any year.
/// - Lunar/Indian calendar festivals (Holi, Raksha Bandhan, Ganesh Chaturthi,
///   Navratri, Diwali) use multi-year lookup tables that can be extended or
///   overridden via [customRanges].
class FestivalDateConfig {
  /// Optional custom or server-supplied ranges (highest priority).
  static final List<FestivalDateRange> customRanges = [];

  static void registerCustomRange(FestivalDateRange range) {
    customRanges.add(range);
  }

  /// Lunar Indian festival peak dates (year -> { FestivalId: (month, day) }).
  /// Each festival automatically activates across a configurable window around
  /// the main day (e.g. 2 days before through 1 day after, or 9 days for Navratri).
  static const Map<int, Map<FestivalId, (int month, int day)>>
      _indianLunarPeakDates = {
    2025: {
      FestivalId.holi: (3, 14),
      FestivalId.rakshaBandhan: (8, 9),
      FestivalId.ganeshChaturthi: (8, 27),
      FestivalId.navratri: (9, 22), // Start of Sharad Navratri
      FestivalId.diwali: (10, 20),
      FestivalId.eid: (3, 31),
    },
    2026: {
      FestivalId.holi: (3, 4),
      FestivalId.rakshaBandhan: (8, 28),
      FestivalId.ganeshChaturthi: (9, 14),
      FestivalId.navratri: (10, 11),
      FestivalId.diwali: (11, 8),
      FestivalId.eid: (3, 20),
    },
    2027: {
      FestivalId.holi: (3, 22),
      FestivalId.rakshaBandhan: (8, 17),
      FestivalId.ganeshChaturthi: (9, 4),
      FestivalId.navratri: (9, 30),
      FestivalId.diwali: (10, 29),
      FestivalId.eid: (3, 9),
    },
    2028: {
      FestivalId.holi: (3, 11),
      FestivalId.rakshaBandhan: (8, 5),
      FestivalId.ganeshChaturthi: (8, 23),
      FestivalId.navratri: (9, 19),
      FestivalId.diwali: (10, 17),
      FestivalId.eid: (2, 27),
    },
    2029: {
      FestivalId.holi: (3, 1),
      FestivalId.rakshaBandhan: (8, 24),
      FestivalId.ganeshChaturthi: (9, 11),
      FestivalId.navratri: (10, 8),
      FestivalId.diwali: (11, 5),
      FestivalId.eid: (2, 15),
    },
    2030: {
      FestivalId.holi: (3, 20),
      FestivalId.rakshaBandhan: (8, 14),
      FestivalId.ganeshChaturthi: (9, 1),
      FestivalId.navratri: (9, 27),
      FestivalId.diwali: (10, 26),
      FestivalId.eid: (2, 5),
    },
  };

  /// Returns all active festival ranges for the given [year] (plus New Year spillover).
  static List<FestivalDateRange> rangesForYear(int year) {
    final ranges = <FestivalDateRange>[
      // Fixed-date festivals
      FestivalDateRange(
        id: FestivalId.newYear,
        start: DateTime(year, 1, 1),
        end: DateTime(year, 1, 3),
        priority: 2,
      ),
      FestivalDateRange(
        id: FestivalId.uttarayan,
        start: DateTime(year, 1, 13),
        end: DateTime(year, 1, 15),
        priority: 3,
      ),
      FestivalDateRange(
        id: FestivalId.republicDay,
        start: DateTime(year, 1, 24),
        end: DateTime(year, 1, 27),
        priority: 2,
      ),
      FestivalDateRange(
        id: FestivalId.valentinesDay,
        start: DateTime(year, 2, 12),
        end: DateTime(year, 2, 15),
        priority: 2,
      ),
      FestivalDateRange(
        id: FestivalId.independenceDay,
        start: DateTime(year, 8, 13),
        end: DateTime(year, 8, 16),
        priority: 2,
      ),
      FestivalDateRange(
        id: FestivalId.christmas,
        start: DateTime(year, 12, 20),
        end: DateTime(year, 12, 27),
        priority: 3,
      ),
      FestivalDateRange(
        id: FestivalId.newYear,
        start: DateTime(year, 12, 29),
        end: DateTime(year, 12, 31),
        priority: 3,
      ),
    ];

    final lunar = _indianLunarPeakDates[year];
    if (lunar != null) {
      for (final entry in lunar.entries) {
        final peak = DateTime(year, entry.value.$1, entry.value.$2);
        if (entry.key == FestivalId.navratri) {
          ranges.add(
            FestivalDateRange(
              id: FestivalId.navratri,
              start: peak,
              end: peak.add(const Duration(days: 8)),
              priority: 4,
            ),
          );
        } else if (entry.key == FestivalId.diwali) {
          ranges.add(
            FestivalDateRange(
              id: FestivalId.diwali,
              start: peak.subtract(const Duration(days: 3)),
              end: peak.add(const Duration(days: 2)),
              priority: 5,
            ),
          );
        } else {
          ranges.add(
            FestivalDateRange(
              id: entry.key,
              start: peak.subtract(const Duration(days: 2)),
              end: peak.add(const Duration(days: 1)),
              priority: 4,
            ),
          );
        }
      }
    }

    return ranges;
  }

  /// Resolves the highest-priority festival active on [date], or [FestivalId.none].
  static FestivalId resolveFestivalForDate(DateTime date) {
    final candidates = <FestivalDateRange>[
      ...customRanges.where((r) => r.includes(date)),
      ...rangesForYear(date.year).where((r) => r.includes(date)),
    ];

    if (candidates.isEmpty) return FestivalId.none;
    candidates.sort((a, b) => b.priority.compareTo(a.priority));
    return candidates.first.id;
  }
}
