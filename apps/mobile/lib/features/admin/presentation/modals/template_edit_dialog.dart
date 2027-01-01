import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/animations/state_switcher.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/navigation/app_paths.dart';
import '../../../../core/navigation/app_route.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_dialog_content.dart';
import '../../../../core/widgets/app_inline_message.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/admin.dart';
import '../state/admin_providers.dart';

/// Editing one prompt template (`/admin/templates/:templateId/edit`).
class TemplateEditDialog extends ConsumerWidget {
  const TemplateEditDialog({super.key, required this.templateId});

  final int templateId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final template = ref.watch(promptTemplateProvider(templateId));
    return AppStateSwitcher(
      state: ViewState.of(template),
      child: switch (template) {
        AsyncValue(valueOrNull: final value?) => _Form(template: value),
        AsyncValue(hasValue: true) ||
        AsyncValue(hasError: true) => AppDialogContent(
          title: l10n.adminTemplateEdit,
          body: Text(l10n.alertsNotFound),
          actions: [
            AppTextButton(
              label: l10n.close,
              onPressed: () =>
                  popOrGo(context, AppPaths.adminTab(AdminTab.templates)),
            ),
          ],
        ),
        _ => AppDialogContent(
          title: l10n.adminTemplateEdit,
          body: const AppFormSkeleton(fields: 1, button: false),
          actions: const [],
        ),
      },
    );
  }
}

class _Form extends ConsumerStatefulWidget {
  const _Form({required this.template});

  final PromptTemplate template;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  late final _text = TextEditingController(text: widget.template.text);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _close() => popOrGo(context, AppPaths.adminTab(AdminTab.templates));

  Future<void> _save() async {
    final l10n = context.l10n;
    final saved = await ref
        .read(templateEditorProvider.notifier)
        .save(widget.template.id, _text.text);
    if (!saved || !mounted) return;
    showAppSnackBar(context, l10n.adminTemplateSaved);
    _close();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(templateEditorProvider);
    final message = switch (state) {
      (empty: true, failure: _, saving: _) => l10n.adminTemplateEmpty,
      (failure: final f?, empty: _, saving: _) => failureMessage(l10n, f),
      _ => null,
    };
    return AppDialogContent(
      title: widget.template.key,
      icon: Iconsax.edit,
      body: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.template.description.isNotEmpty) ...[
            Text(widget.template.description),
            const SizedBox(height: AppSpacing.md),
          ],
          AppTextField(
            controller: _text,
            label: l10n.adminTemplateText,
            minLines: 3,
            maxLines: 8,
            keyboardType: TextInputType.multiline,
            textInputAction: TextInputAction.newline,
          ),
          if (message != null) ...[
            const SizedBox(height: AppSpacing.md),
            AppInlineMessage(message: message),
          ],
        ],
      ),
      actions: [
        AppTextButton(
          label: l10n.cancel,
          onPressed: state.saving ? null : _close,
        ),
        AppFilledButton(
          label: l10n.adminTemplateSave,
          isLoading: state.saving,
          onPressed: _save,
        ),
      ],
    );
  }
}
