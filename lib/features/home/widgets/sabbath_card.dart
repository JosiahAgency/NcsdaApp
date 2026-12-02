import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/surfaces.dart';
import '../../../core/theme/typography.dart';
import '../../../core/widgets/text_scale.dart';
import '../../../l10n/app_localizations.dart';
import '../home_providers.dart';

/// The hero card: one navy surface, one accent colour (gold), one type family.
///
/// Swipe between three pages that share one layout: the quarter's theme, the
/// month's theme, and this Sabbath's message. It opens on the month.
class SabbathCard extends StatefulWidget {
  const SabbathCard({
    super.key,
    required this.state,
    required this.onOrderOfService,
    required this.onBulletin,
  });

  final HomeState state;
  final VoidCallback onOrderOfService;
  final VoidCallback onBulletin;

  @override
  State<SabbathCard> createState() => _SabbathCardState();
}

class _SabbathCardState extends State<SabbathCard> {
  static const _monthPage = 1; // quarter = 0, month = 1, Sabbath = 2

  late final PageController _controller = PageController(initialPage: _monthPage);
  int _index = _monthPage;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int page) => _controller.animateToPage(
    page,
    duration: const Duration(milliseconds: 300),
    curve: Curves.easeOutCubic,
  );

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final s = widget.state;

    final shortDate = DateFormat('EEE d MMM', locale);
    final msg = s.message;
    final sabbathLine = s.messageIsCurrent
        ? t.homeThisSabbathOn(shortDate.format(s.messageDate))
        : t.homeLastSabbathOn(shortDate.format(s.messageDate));

    final pages = <Widget>[
      _Page(
        eyebrow: t.homeQuarterOf('${s.quarter}', '${s.year}'),
        title: s.quarterTheme.title,
        reference: s.quarterTheme.scripture,
        detail: s.quarterTheme.blurb,
      ),
      _Page(
        eyebrow: DateFormat.yMMMM(locale).format(s.month),
        title: s.monthTheme.title,
        reference: s.monthTheme.scripture,
        detail: s.monthTheme.blurb,
      ),
      _Page(
        eyebrow: sabbathLine,
        title: msg.theme,
        occasion: msg.occasion,
        reference: msg.scripture,
        detail: msg.speaker,
        detailIcon: Icons.person_outline_rounded,
      ),
    ];

    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(28), boxShadow: depth(2)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF13316A), AppColors.navy],
            ),
          ),
          child: Stack(
            children: [
              // Faint watermark bleeding off the corner.
              Positioned(
                right: -52,
                bottom: -60,
                child: IgnorePointer(
                  child: Opacity(
                    opacity: 0.07,
                    child: Image.asset(
                      'assets/images/round/adventist-symbol-circle--black.png',
                      width: 250,
                      color: Colors.white,
                      colorBlendMode: BlendMode.srcIn,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 26),
                  _EqualHeightPager(
                    controller: _controller,
                    onChanged: (i) => setState(() => _index = i),
                    pages: pages,
                  ),
                  Center(
                    child: _Dots(count: pages.length, index: _index, onTap: _goTo),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: _Link(
                            label: t.orderOfService,
                            onTap: widget.onOrderOfService,
                          ),
                        ),
                        Expanded(
                          child: _Link(
                            label: t.weeklyBulletin,
                            onTap: widget.onBulletin,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A swipeable pager whose pages all take the height of the tallest one, so the
/// card does not change height while you swipe. Invisible copies of every page
/// size the Stack; the real PageView fills it.
class _EqualHeightPager extends StatelessWidget {
  const _EqualHeightPager({required this.controller, required this.onChanged, required this.pages});

  final PageController controller;
  final ValueChanged<int> onChanged;
  final List<Widget> pages;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.passthrough,
      children: [
        for (final page in pages)
          Visibility(
            visible: false,
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            child: page,
          ),
        Positioned.fill(
          child: PageView(controller: controller, onPageChanged: onChanged, children: pages),
        ),
      ],
    );
  }
}

/// The one page layout: eyebrow, title, optional occasion, scripture chip, detail.
class _Page extends StatelessWidget {
  const _Page({
    required this.eyebrow,
    required this.title,
    required this.reference,
    required this.detail,
    this.occasion,
    this.detailIcon,
  });

  final String eyebrow;
  final String title;
  final String? occasion;
  final String reference;
  final String detail;
  final IconData? detailIcon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            eyebrow.toUpperCase(),
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.3,
              color: AppColors.gold,
            ),
          ),
          const SizedBox(height: 10),
          CappedTextScale(
            max: 1.25,
            child: Text(title, style: heading(30, color: Colors.white, height: 1.15)),
          ),
          if (occasion != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.auto_awesome, size: 16, color: AppColors.gold),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    occasion!,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.gold,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          _ScriptureChip(reference: reference),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (detailIcon != null) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(detailIcon, size: 18, color: Colors.white.withValues(alpha: 0.72)),
                ),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  detail,
                  style: TextStyle(
                    fontSize: 16,
                    height: 1.4,
                    color: Colors.white.withValues(alpha: 0.72),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The scripture reference as a quiet gold-outlined pill.
class _ScriptureChip extends StatelessWidget {
  const _ScriptureChip({required this.reference});

  final String reference;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.55)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.menu_book_outlined, size: 16, color: AppColors.gold),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                reference,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Page indicator: the current page is a gold capsule. Each dot is also a
/// generous tap target.
class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.index, required this.onTap});

  final int count;
  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < count; i++)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onTap(i),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: i == index ? 22 : 7,
                height: 7,
                decoration: BoxDecoration(
                  color: i == index ? AppColors.gold : Colors.white.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// A quiet text link in the card footer.
class _Link extends StatelessWidget {
  const _Link({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      style: TextButton.styleFrom(
        foregroundColor: Colors.white,
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
      onPressed: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: Text(label)),
          const SizedBox(width: 6),
          const Icon(Icons.arrow_forward_rounded, size: 18),
        ],
      ),
    );
  }
}
