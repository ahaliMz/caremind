import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';

/// The title of every app bar. A Material app bar cuts its title to one line
/// with "…"; this one wraps instead and, when the wrapped title is still
/// taller than the bar (large text, a narrow window), shrinks to fit, so the
/// whole title is always readable (CLAUDE.md 9A-B.5).
class AppBarTitle extends StatelessWidget {
  const AppBarTitle(this.title, {super.key, this.subtitle, this.trailing});

  final String title;

  /// A second, smaller line, for example "Welcome, Nira". It holds a user's
  /// name, so it may end in "…".
  final String? subtitle;

  /// A small widget after the title, for example a status dot.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final subtitle = this.subtitle;
        final trailing = this.trailing;
        final text = Text(
          title,
          softWrap: true,
          overflow: TextOverflow.visible,
        );
        final content = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (trailing == null)
              text
            else
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(child: text),
                  const SizedBox(width: AppSpacing.sm),
                  trailing,
                ],
              ),
            if (subtitle != null)
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall,
              ),
          ],
        );
        if (!constraints.hasBoundedWidth) return content;
        // The app bar lets its title grow taller than the bar, so the bar's
        // height is applied here. The title wraps at the bar's width first;
        // only then is it scaled down to the bar's height.
        final barHeight = constraints.hasBoundedHeight
            ? constraints.maxHeight
            : theme.appBarTheme.toolbarHeight ?? kToolbarHeight;
        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: barHeight),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: constraints.maxWidth),
              child: content,
            ),
          ),
        );
      },
    );
  }
}
