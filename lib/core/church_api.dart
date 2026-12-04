import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ncsda_app/features/home/home_models.dart';
import 'package:ncsda_app/features/program/program_provider.dart';

import 'api_client.dart';

final apiClientProvider = Provider<ApiClient>((ref) {
  final client = ApiClient();
  ref.onDispose(client.close);
  return client;
});

final churchApiProvider = Provider<ChurchApi>(
  (ref) => ChurchApi(
    ref.watch(apiClientProvider),
    // Device language. If the app gets its own language switch, return that here.
    lang: () => PlatformDispatcher.instance.locale.languageCode,
  ),
);

class HomeApiPayload {
  const HomeApiPayload({
    required this.inSabbath,
    required this.programmeOut,
    required this.yearTheme,
    required this.quarterTheme,
    required this.monthTheme,
    required this.message,
    required this.messageDate,
    required this.nextSabbathDate,
    required this.nextSabbathBegins,
    required this.upcoming,
  });

  final bool inSabbath;
  final bool programmeOut;
  final PeriodTheme? yearTheme;
  final PeriodTheme? quarterTheme;
  final PeriodTheme? monthTheme;
  final SabbathMessage? message;
  final DateTime? messageDate;
  final DateTime? nextSabbathDate;
  final DateTime? nextSabbathBegins;
  final List<ProgramEvent> upcoming;
}

class EventsResult {
  const EventsResult({required this.events, required this.ministries});

  final List<ProgramEvent> events;
  final List<String> ministries;
}

class ChurchApi {
  ChurchApi(this._client, {String Function()? lang}) : _lang = lang;

  final ApiClient _client;
  final String Function()? _lang;

  String? get _langCode {
    final code = _lang?.call();
    return (code == 'en' || code == 'sw') ? code : null;
  }

  Future<EventsResult> fetchEvents({
    required DateTime from,
    required DateTime to,
  }) async {
    final data = await _client.getJson(
      '/events',
      queryParameters: {'from': _ymd(from), 'to': _ymd(to)},
      lang: _langCode,
    );

    return EventsResult(
      events: _parseEvents(data['events']),
      ministries: [
        for (final m in (data['ministries'] as List<dynamic>? ?? const []))
          if (m is String && m.isNotEmpty) m,
      ],
    );
  }

  /// The server decides "now" (Nairobi time), so no date is sent.
  Future<HomeApiPayload> fetchHome() async {
    final data = await _client.getJson('/home', lang: _langCode);

    final sabbath = _map(
      data['sabbath'],
    ); // in progress, or the most recent one
    final next = _map(data['next_sabbath']); // the one that has not started yet

    return HomeApiPayload(
      inSabbath: data['in_sabbath'] == true,
      programmeOut: data['programme_out'] == true,
      yearTheme: _theme(data['year_theme']),
      quarterTheme: _theme(data['quarter_theme']),
      monthTheme: _theme(data['month_theme']),
      message: _message(sabbath),
      messageDate: _date(sabbath?['sabbath_date']),
      nextSabbathDate: _date(next?['sabbath_date']),
      nextSabbathBegins: _instant(next?['sunset_start_at']),
      upcoming: _parseEvents(data['upcoming']),
    );
  }

  // ---- parsing helpers: one bad field must not sink the whole response ----

  Map<String, dynamic>? _map(dynamic v) => v is Map<String, dynamic> ? v : null;

  String? _str(dynamic v) => (v is String && v.isNotEmpty) ? v : null;

  PeriodTheme? _theme(dynamic raw) {
    final m = _map(raw);
    final title = _str(m?['title']);
    final scripture = _str(m?['scripture']);
    if (title == null || scripture == null) return null;
    return PeriodTheme(
      title: title,
      scripture: scripture,
      ellenWhiteQuotation: _str(m?['ellen_white_quotation']),
      description: _str(m?['description']) ?? _str(m?['blurb']),
    );
  }

  SabbathMessage? _message(Map<String, dynamic>? m) {
    final theme = _str(m?['theme']);
    final scripture = _str(m?['scripture']);
    final speaker = _str(m?['speaker']);
    if (theme == null || scripture == null || speaker == null) return null;
    return SabbathMessage(
      occasion: _str(m?['occasion']),
      theme: theme,
      scripture: scripture,
      speaker: speaker,
    );
  }

  /// A calendar date: keep year/month/day as written, ignore any time part.
  DateTime? _date(dynamic raw) {
    final s = _str(raw);
    final parsed = s == null ? null : DateTime.tryParse(s);
    return parsed == null
        ? null
        : DateTime(parsed.year, parsed.month, parsed.day);
  }

  DateTime? _instant(dynamic raw) {
    final s = _str(raw);
    return s == null ? null : DateTime.tryParse(s)?.toLocal();
  }

  List<ProgramEvent> _parseEvents(dynamic raw) {
    if (raw is! List) return const [];
    final out = <ProgramEvent>[];
    for (final item in raw) {
      try {
        out.add(ProgramEvent.fromJson(item as Map<String, dynamic>));
      } catch (e) {
        debugPrint('Skipping malformed event: $e ($item)');
      }
    }
    return out;
  }

  String _ymd(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
