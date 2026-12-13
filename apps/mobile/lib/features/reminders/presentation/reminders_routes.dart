import 'package:go_router/go_router.dart';

import '../../../core/navigation/app_route.dart';
import 'modals/reminder_dialogs.dart';
import 'modals/reminder_sheet.dart';
import 'pages/reminders_page.dart';
import 'state/reminders_providers.dart';

int _id(GoRouterState state) =>
    int.tryParse(state.pathParameters['reminderId'] ?? '') ?? 0;

/// `reminders` under the caregiver's home tab (nav bar visible) or under the
/// elderly home (full screen), with add, edit and delete; the elderly mount
/// also has the due-reminder dialog. Literal `new` comes before `:reminderId`.
GoRoute remindersRoute(ReminderOwner owner) {
  final elderly = owner == ReminderOwner.elderly;
  return appRoute(
    path: 'reminders',
    showBottomNav: !elderly,
    builder: (_, _) => RemindersPage(owner: owner),
    routes: [
      appSheetRoute(
        path: 'new',
        builder: (_, _) => ReminderSheet(owner: owner),
        routes: [timePickerRoute()],
      ),
      appSheetRoute(
        path: ':reminderId/edit',
        builder: (_, s) => ReminderSheet(owner: owner, reminderId: _id(s)),
        routes: [timePickerRoute()],
      ),
      appDialogRoute(
        path: ':reminderId/delete',
        builder: (_, s) =>
            DeleteReminderDialog(owner: owner, reminderId: _id(s)),
      ),
      if (elderly)
        appDialogRoute(
          path: ':reminderId',
          builder: (_, s) => ReminderDueDialog(reminderId: _id(s)),
        ),
    ],
  );
}
