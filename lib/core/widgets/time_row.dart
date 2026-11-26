import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/typography.dart';
import 'text_scale.dart';

/// A time (with a small caption under it) beside some content. The time column
/// grows with the phone's font size, and with a very large font size the time
/// moves above the content instead, so nothing overflows.
class TimeRow extends StatelessWidget {
  const TimeRow({
    super.key,
    required this.time,
    required this.caption,
    required this.child,
    this.timeColor,
    this.captionColor,
  });

  final String time;
  final String caption;
  final Widget child;
  final Color? timeColor;
  final Color? captionColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tt = theme.textTheme;
    final scheme = theme.colorScheme;

    final resolvedTimeColor = timeColor ?? scheme.primary;
    final resolvedCaptionColor = captionColor ?? scheme.onSurface.withValues(alpha: 0.65);

    final timeText = Text(time, style: heading(20, color: resolvedTimeColor));
    final captionText = Text(
      caption,
      style: tt.bodyMedium?.copyWith(fontWeight: FontWeight.w600, color: resolvedCaptionColor),
    );

    if (isLargeText(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [timeText, captionText],
          ),
          const SizedBox(height: 6),
          child,
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 74 * math.max(1.0, textScaleOf(context)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [timeText, captionText],
          ),
        ),
        Expanded(child: child),
      ],
    );
  }
}
