import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../theme/app_spacing.dart';
import 'app_buttons.dart';

/// The bottom of a paged list: a "load more" button, an inline loader while
/// the next page loads, or a retry after a failure. The list above stays.
class AppLoadMoreFooter extends StatelessWidget {
  const AppLoadMoreFooter({
    super.key,
    required this.label,
    required this.onLoadMore,
    this.loading = false,
    this.failedMessage,
  });

  final String label;
  final VoidCallback onLoadMore;
  final bool loading;

  /// Set after a failed attempt; the button then retries.
  final String? failedMessage;

  @override
  Widget build(BuildContext context) {
    final failed = failedMessage;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (failed != null) ...[
            Text(
              failed,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
          AppOutlinedButton(
            label: label,
            icon: failed == null
                ? Iconsax.arrow_down_2
                : Iconsax.refresh,
            onPressed: loading ? null : onLoadMore,
          ),
          if (loading) ...[
            const SizedBox(height: AppSpacing.sm),
            const SizedBox.square(
              dimension: AppSizes.iconMd,
              child: CircularProgressIndicator.adaptive(strokeWidth: 2),
            ),
          ],
        ],
      ),
    );
  }
}
