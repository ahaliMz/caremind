import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/animations/staggered_reveal.dart';
import '../../../../core/animations/state_switcher.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/navigation/app_paths.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/local_digits.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../data/chat_repository_impl.dart';
import '../../domain/chat_message.dart';
import '../../domain/chat_repository.dart';
import '../state/chat_state.dart';

/// Search results for one query. One provider per query, so an older, slower
/// answer can never replace the results of the newer query.
final chatSearchProvider = FutureProvider.autoDispose
    .family<HistoryPage, String>(
      (ref, query) => ref
          .watch(chatRepositoryProvider)
          .history(query: query, limit: _resultLimit),
    );

const int _resultLimit = 50;

/// Search through earlier conversations. The text lives in `?q=`.
class ChatSearchPage extends ConsumerStatefulWidget {
  const ChatSearchPage({super.key, required this.scope, required this.query});

  final ChatScope scope;
  final String query;

  @override
  ConsumerState<ChatSearchPage> createState() => _ChatSearchPageState();
}

class _ChatSearchPageState extends ConsumerState<ChatSearchPage> {
  static const _debounce = Duration(milliseconds: 400);

  late final TextEditingController _text = TextEditingController(
    text: widget.query,
  );
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    _text.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _timer?.cancel();
    _timer = Timer(_debounce, () {
      if (!mounted) return;
      // The location always matches the screen, without adding back history.
      context.replace(
        AppPaths.chatSearch(
          widget.scope.owner,
          elderlyId: widget.scope.elderlyId,
          query: value.trim(),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final query = widget.query.trim();
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          controller: _text,
          autofocus: query.isEmpty,
          textInputAction: TextInputAction.search,
          onChanged: _onChanged,
          decoration: InputDecoration(
            hintText: l10n.chatSearchHint,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            filled: false,
          ),
        ),
      ),
      body: query.isEmpty
          ? AppEmptyView(
              icon: Iconsax.search_status,
              message: l10n.chatSearchEmpty,
            )
          : _Results(query: query),
    );
  }
}

class _Results extends ConsumerWidget {
  const _Results({required this.query});

  final String query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final results = ref.watch(chatSearchProvider(query));
    return AppStateSwitcher(
      state: ViewState.of(results),
      child: results.when(
        loading: () => AppSkeleton(
          child: ListView(
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              for (var i = 0; i < 4; i++) ...[
                _ResultTile(
                  message: ChatMessage(
                    id: 'skeleton-$i',
                    author: i.isEven ? ChatAuthor.user : ChatAuthor.assistant,
                    text: 'Xxxxx xxxx xxxxxxx xxxx xxxxx',
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
            ],
          ),
        ),
        error: (error, _) => AppErrorView(
          message: failureMessage(l10n, Failure.from(error)),
          onRetry: () => ref.invalidate(chatSearchProvider(query)),
        ),
        data: (page) {
          // Newest first.
          final messages = page.messages.reversed.toList();
          if (messages.isEmpty) {
            return AppEmptyView(
              icon: Iconsax.search_zoom_out,
              message: l10n.chatSearchNoResults(query),
            );
          }
          return RevealScope(
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: messages.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) => StaggeredReveal(
                key: ValueKey(messages[index].id),
                child: _ResultTile(message: messages[index]),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ResultTile extends StatelessWidget {
  const _ResultTile({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.isUser ? l10n.chatSearchYou : l10n.chatSearchAssistant,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              message.isUser ? message.text : withLocalDigits(message.text),
              style: theme.textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}
