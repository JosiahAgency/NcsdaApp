import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ncsda_app/features/program/program_provider.dart';

import '../../core/clock.dart';

// Dummy values. Later: sunset time, themes and the message come from the API.
const _sabbathLength = Duration(hours: 23, minutes: 57);

enum HomeGreeting { morning, afternoon, evening, sabbath }

class SabbathMessage {
  const SabbathMessage({
    this.occasion,
    required this.theme,
    required this.scripture,
    required this.speaker,
  });

  /// Special-day tag, e.g. "Pathfinders Sabbath".
  final String? occasion;
  final String theme;
  final String scripture;
  final String speaker;
}

/// The theme of a quarter or a month.
class PeriodTheme {
  const PeriodTheme({required this.title, required this.scripture, required this.blurb});

  final String title;
  final String scripture;
  final String blurb;
}

class HomeState {
  const HomeState({
    required this.greeting,
    required this.quarter,
    required this.year,
    required this.quarterWeek,
    required this.quarterWeeks,
    required this.quarterEnd,
    required this.month,
    required this.monthSabbaths,
    required this.monthDaysLeft,
    required this.quarterTheme,
    required this.monthTheme,
    required this.messageIsCurrent,
    required this.messageDate,
    required this.message,
    required this.nextSabbathDate,
    required this.nextSabbathBegins,
    required this.programmeOut,
    required this.upcoming,
  });

  final HomeGreeting greeting;

  /// 1 to 4, the year it belongs to, which week of it we are in, and how many weeks it has.
  final int quarter;
  final int year;
  final int quarterWeek;
  final int quarterWeeks;
  final DateTime quarterEnd;

  /// First day of the current month, the day-of-month of every Sabbath in it,
  /// and how many days are left (today included).
  final DateTime month;
  final List<int> monthSabbaths;
  final int monthDaysLeft;

  final PeriodTheme quarterTheme;
  final PeriodTheme monthTheme;

  /// true during the Sabbath ("This Sabbath"), otherwise it is last Sabbath's message.
  final bool messageIsCurrent;
  final DateTime messageDate;
  final SabbathMessage message;
  final DateTime nextSabbathDate;

  /// Friday sunset that starts the next Sabbath.
  final DateTime nextSabbathBegins;
  final bool programmeOut;
  final List<ProgramEvent> upcoming;
}

DateTime _sabbathStartFor(DateTime now) {
  final daysToFriday = (DateTime.friday - now.weekday) % 7;
  var start = DateTime(now.year, now.month, now.day + daysToFriday, 18, 23);
  final previous = start.subtract(const Duration(days: 7));
  if (now.isBefore(previous.add(_sabbathLength))) start = previous;
  return start;
}

SabbathMessage _messageFor(DateTime sabbathDate) {
  if (sabbathDate.year == 2026 &&
      ((sabbathDate.month == 11 && sabbathDate.day == 28) ||
          sabbathDate.month == 12)) {
    final occasion = switch (sabbathDate.day) {
      28 when sabbathDate.month == 11 => 'Holy Communion Sabbath',
      5 when sabbathDate.month == 12 =>
        'Worship at Fountain of Hope Sabbath School',
      19 when sabbathDate.month == 12 => 'Children’s Ministry Graduation',
      _ => null,
    };

    return SabbathMessage(
      occasion: occasion,
      theme: 'Love Beyond Measure',
      scripture: 'Psalm 63:3',
      speaker: 'Pr. Melak A. Tsegaw',
    );
  }

  return const SabbathMessage(
    occasion: 'Pathfinders Sabbath',
    theme: 'Anchored in Hope',
    scripture: 'Hebrews 6:19',
    speaker: 'Pr. J. Mwangi',
  );
}

HomeState composeHome(DateTime now, List<ProgramEvent> events) {
  final start = _sabbathStartFor(now);
  final inSabbath = !now.isBefore(start);

  DateTime day(DateTime d, int offset) => DateTime(d.year, d.month, d.day + offset);

  final nextStart = inSabbath ? start.add(const Duration(days: 7)) : start;
  final nextDay = day(nextStart, 1);
  final messageDay = inSabbath ? day(start, 1) : day(start, 1 - 7);
  final wednesday = day(nextStart, -2);

  final greeting = inSabbath
      ? HomeGreeting.sabbath
      : now.hour < 12
      ? HomeGreeting.morning
      : now.hour < 17
      ? HomeGreeting.afternoon
      : HomeGreeting.evening;

  // Quarter: which week of it are we in?
  final today = DateTime(now.year, now.month, now.day);
  final quarter = (now.month - 1) ~/ 3 + 1;
  final quarterStart = DateTime(now.year, (quarter - 1) * 3 + 1, 1);
  final quarterEnd = DateTime(now.year, quarter * 3 + 1, 0); // last day of the quarter
  final quarterWeeks = ((quarterEnd.difference(quarterStart).inDays + 1) / 7).round();
  final quarterWeek = math.min(quarterWeeks, today.difference(quarterStart).inDays ~/ 7 + 1);

  // Month: every Sabbath (Saturday) in it, and days left.
  final monthEnd = DateTime(now.year, now.month + 1, 0);
  final monthSabbaths = [
    for (var d = 1; d <= monthEnd.day; d++)
      if (DateTime(now.year, now.month, d).weekday == DateTime.saturday) d,
  ];

  return HomeState(
    greeting: greeting,
    quarter: quarter,
    year: now.year,
    quarterWeek: quarterWeek,
    quarterWeeks: quarterWeeks,
    quarterEnd: quarterEnd,
    month: DateTime(now.year, now.month),
    monthSabbaths: monthSabbaths,
    monthDaysLeft: monthEnd.day - now.day + 1,
    quarterTheme: const PeriodTheme(
      title: 'Focused on the Mission',
      scripture: 'Matthew 28:19–20',
      blurb: 'A life transformed by Christ is a life sent on mission.',
    ),
    monthTheme: now.year == 2026 && now.month == 12
        ? const PeriodTheme(
            title: 'Emmanuel: God With Us',
            scripture: 'Matthew 1:23',
            blurb:
                'Celebrating Christ’s presence, grace, and hope at year’s end.',
          )
        : const PeriodTheme(
            title: 'Faithful Stewardship',
            scripture: '1 Peter 4:10',
            blurb: 'This month we remember that our time, talents and treasure all belong to God.',
          ),
    messageIsCurrent: inSabbath,
    messageDate: messageDay,
    message: _messageFor(messageDay),
    nextSabbathDate: nextDay,
    nextSabbathBegins: nextStart,
    programmeOut: !now.isBefore(wednesday),
    upcoming: events.where((e) => e.end.isAfter(now)).take(4).toList(),
  );
}

/// Single source of truth for Home. "Coming up" is read from the Programme
/// data, so both screens always agree.
class HomeViewModel extends Notifier<HomeState> {
  @override
  HomeState build() {
    final events = ref.watch(programViewModelProvider.select((s) => s.events));
    final timer = Timer.periodic(const Duration(minutes: 5), (_) => ref.invalidateSelf());
    ref.onDispose(timer.cancel);
    return composeHome(appNow(), events);
  }
}

final homeViewModelProvider = NotifierProvider<HomeViewModel, HomeState>(HomeViewModel.new);
