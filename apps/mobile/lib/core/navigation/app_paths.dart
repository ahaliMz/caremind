/// Who a chat belongs to: the assistant is mounted under each role's home.
enum ChatOwner {
  elderly(AppPaths.elderlyHome),
  caregiver(AppPaths.caregiverHome);

  const ChatOwner(this.homePath);
  final String homePath;
}

/// The in-page tabs of the mood page.
enum MoodRange {
  week('week', 7),
  month('month', 30);

  const MoodRange(this.segment, this.days);
  final String segment;
  final int days;
}

/// Something the chat does by itself when it opens (from a home-screen card).
enum ChatStart {
  reminisce('reminisce'),

  /// The microphone starts at once (the home's "tap and speak").
  listen('listen'),

  /// The home's quick questions.
  askGlasses('glasses'),
  askMedicines('medicines'),
  askHowAreYou('how-are-you'),

  /// Proactive daily check-in (asks about doses and mood with quick replies).
  checkIn('check-in');

  const ChatStart(this.wire);
  final String wire;

  static ChatStart? fromQuery(String? value) =>
      values.where((s) => s.wire == value).firstOrNull;
}

/// The in-page tabs of the admin panel.
enum AdminTab {
  users('users'),
  audit('audit'),
  templates('templates');

  const AdminTab(this.segment);
  final String segment;
}

/// The two in-page tabs of the sign-in page.
enum AuthTab {
  signIn('sign-in'),
  signUp('sign-up');

  const AuthTab(this.segment);
  final String segment;
}

/// The steps of the password-reset dialog (`?step=`).
enum ResetStep {
  email('email'),
  reset('reset');

  const ResetStep(this.wire);
  final String wire;

  static ResetStep fromQuery(String? value) =>
      value == ResetStep.reset.wire ? ResetStep.reset : ResetStep.email;
}

/// Every location in the app. No path string is written outside `core/navigation`.
abstract final class AppPaths {
  static const splash = '/splash';
  static const login = '/login';

  static const elderlyHome = '/elderly';
  static const adminHome = '/admin';
  static String adminTab(AdminTab tab) => '$adminHome/${tab.segment}';

  /// The admin's profile and menu are mounted under every tab, so back
  /// returns to the tab they were opened from.
  static String adminProfile(AdminTab tab) => '${adminTab(tab)}/profile';
  static String adminMenu(AdminTab tab) => '${adminTab(tab)}/menu';
  static String adminMenuSignOut(AdminTab tab) => '${adminMenu(tab)}/sign-out';
  static String adminTemplateEdit(int templateId) =>
      '${adminTab(AdminTab.templates)}/$templateId/edit';

  /// Everything a caregiver can reach starts with this; it opens the home tab.
  static const caregiverArea = '/caregiver';

  // The caregiver's four bottom-navigation tabs (Decision Record order).
  static const caregiverHome = '$caregiverArea/home';
  static const caregiverMore = '$caregiverArea/more';

  // Elderly screens the assistant can open. They are the pre-migration screens,
  // mounted as routes so the assistant navigates through the router.
  static const elderlyMedicines = '$elderlyHome/medicines';
  static const elderlyMedicineNew = '$elderlyMedicines/new';

  /// "Take this dose" sheet (where a medicine reminder opens).
  static String elderlyDose(int logId) => '$elderlyMedicines/dose/$logId';

  /// Today's dose of a medicine schedule (where the phone's own daily
  /// medicine alarm opens; it knows the schedule, not today's log).
  static String elderlyScheduleDose(int scheduleId) =>
      '$elderlyMedicines/schedule/$scheduleId';
  static String elderlyDoseEdit(int logId) => '$elderlyMedicines/edit/$logId';
  static String elderlyDoseDelete(int logId) =>
      '$elderlyMedicines/delete/$logId';
  static const elderlyReminders = '$elderlyHome/reminders';
  static const elderlyReminderNew = '$elderlyReminders/new';

  /// A reminder's dialog (where a health-reminder notification opens).
  static String elderlyReminder(int reminderId) =>
      '$elderlyReminders/$reminderId';
  static String elderlyReminderEdit(int reminderId) =>
      '$elderlyReminders/$reminderId/edit';
  static String elderlyReminderDelete(int reminderId) =>
      '$elderlyReminders/$reminderId/delete';
  static const elderlyTimeline = '$elderlyHome/timeline';

  /// "Record a memory" (full screen, voice and photo).
  static const elderlyRecordMemory = '$elderlyTimeline/new';
  static String elderlyMemoryEdit(int memoryId) =>
      '$elderlyTimeline/$memoryId/edit';
  static String elderlyMemoryDelete(int memoryId) =>
      '$elderlyTimeline/$memoryId/delete';
  static String elderlyMemoryPhoto(int memoryId) =>
      '$elderlyTimeline/$memoryId/photo';
  static const elderlyProfile = '$elderlyHome/profile';

  /// The elderly home's drawer and its sign-out confirmation.
  static const elderlyMenu = '$elderlyHome/menu';
  static const elderlyMenuSignOut = '$elderlyMenu/sign-out';

  /// The person's own emergency medical card (dialog over the home).
  static const elderlyMedicalCard = '$elderlyHome/medical-card';

  /// Asking for emergency help (sheet over the home).
  static const elderlySos = '$elderlyHome/sos';

  /// Join another care space with a family code (dialog over the profile).
  static const elderlyProfileSwitchSpace = '$elderlyProfile/switch-space';

  /// The calm space: orientation, breathing exercise, people to call.
  static const elderlyCalm = '$elderlyHome/calm';

  /// Brain exercises.
  static const elderlyBrain = '$elderlyHome/brain';

  /// Medicine tab root.
  static String caregiverMedicines({int? elderlyId}) =>
      _withElderly(caregiverMedicinesRoot, elderlyId);
  static const caregiverMedicinesRoot = '$caregiverArea/medicines';
  static const caregiverMedicineNew = '$caregiverMedicinesRoot/new';
  static String caregiverMedicineEdit(int medicineId) =>
      '$caregiverMedicinesRoot/$medicineId/edit';
  static String caregiverMedicineDelete(int medicineId) =>
      '$caregiverMedicinesRoot/$medicineId/delete';

  /// Memory tab root. [category]: the filter (`?category=`).
  static String caregiverMemories({int? elderlyId, String? category}) {
    final params = {
      if (elderlyId != null) elderlyParam: '$elderlyId',
      'category': ?category,
    };
    return Uri(
      path: caregiverMemoriesRoot,
      queryParameters: params.isEmpty ? null : params,
    ).toString();
  }

  static const caregiverMemoriesRoot = '$caregiverArea/memories';
  static const caregiverMemoryNew = '$caregiverMemoriesRoot/new';
  static String caregiverMemoryEdit(int memoryId) =>
      '$caregiverMemoriesRoot/$memoryId/edit';
  static String caregiverMemoryDelete(int memoryId) =>
      '$caregiverMemoriesRoot/$memoryId/delete';
  static String caregiverMemoryPhoto(int memoryId) =>
      '$caregiverMemoriesRoot/$memoryId/photo';

  // Screens of the home tab.
  static String caregiverReminders({int? elderlyId}) =>
      _withElderly(caregiverRemindersRoot, elderlyId);
  static const caregiverRemindersRoot = '$caregiverHome/reminders';
  static const caregiverReminderNew = '$caregiverRemindersRoot/new';
  static String caregiverReminderEdit(int reminderId) =>
      '$caregiverRemindersRoot/$reminderId/edit';
  static String caregiverReminderDelete(int reminderId) =>
      '$caregiverRemindersRoot/$reminderId/delete';
  static String caregiverReport({int? elderlyId}) =>
      _withElderly('$caregiverHome/report', elderlyId);

  /// An elderly person's emergency medical card (dialog over the dashboard).
  static String caregiverMedicalCard(int elderlyId) =>
      '$caregiverHome/medical-card/$elderlyId';

  /// The alert centre and the place each alert notification opens.
  static const caregiverAlerts = '$caregiverHome/alerts';
  static String caregiverSos(int alertId) => '$caregiverAlerts/sos/$alertId';
  static String caregiverMissedDose(int logId) =>
      '$caregiverAlerts/missed/$logId';
  static String caregiverConfusion(int eventId) =>
      '$caregiverAlerts/confusion/$eventId';

  /// A password-reset code sent to the caregiver for an elderly person.
  static String caregiverResetCode({required String code, String name = ''}) =>
      Uri(
        path: '$caregiverAlerts/reset-code',
        queryParameters: {'code': code, if (name.isNotEmpty) 'name': name},
      ).toString();

  /// An elderly person's mood over 7 or 30 days (in-page tabs).
  static String caregiverMood({
    int? elderlyId,
    MoodRange range = MoodRange.week,
  }) => _withElderly('$caregiverHome/mood/${range.segment}', elderlyId);

  // Screens of the more tab.
  static const caregiverProfile = '$caregiverMore/profile';
  static const caregiverMembers = '$caregiverMore/members';
  static const caregiverSignOut = '$caregiverMore/sign-out';
  static String caregiverElderlyProfile(int elderlyId) =>
      '$caregiverMore/elderly/$elderlyId';
  static String caregiverElderlyMedicalEdit(int elderlyId) =>
      '${caregiverElderlyProfile(elderlyId)}/edit';

  /// Query parameter naming the elderly person a caregiver screen is about.
  static const elderlyParam = 'elderly';

  // ---------------------------------------------------------------------------
  // AI assistant chat. A caregiver's chat carries the person selected on the
  // dashboard (?elderly=) on every chat location, so the chat page beneath a
  // dialog or search screen keeps the same person.

  static String chat(ChatOwner owner, {int? elderlyId, ChatStart? start}) {
    final params = {
      if (elderlyId != null) elderlyParam: '$elderlyId',
      if (start != null) 'start': start.wire,
    };
    return Uri(
      path: '${owner.homePath}/chat',
      queryParameters: params.isEmpty ? null : params,
    ).toString();
  }

  /// Chat search; the search text lives in `?q=`.
  static String chatSearch(
    ChatOwner owner, {
    int? elderlyId,
    String query = '',
  }) {
    final params = {
      if (elderlyId != null) elderlyParam: '$elderlyId',
      if (query.isNotEmpty) 'q': query,
    };
    return Uri(
      path: '${owner.homePath}/chat/search',
      queryParameters: params.isEmpty ? null : params,
    ).toString();
  }

  /// "Start a new chat?" confirmation dialog.
  static String chatNew(ChatOwner owner, {int? elderlyId}) =>
      _withElderly('${owner.homePath}/chat/new', elderlyId);

  /// A saved memory's photo, opened from an answer.
  static String chatPhoto(ChatOwner owner, int memoryId, {int? elderlyId}) =>
      _withElderly('${owner.homePath}/chat/photo/$memoryId', elderlyId);

  /// Actions for one message (read aloud, copy, ask again).
  static String chatMessage(
    ChatOwner owner,
    String messageId, {
    int? elderlyId,
  }) => _withElderly(
    '${owner.homePath}/chat/message/${Uri.encodeComponent(messageId)}',
    elderlyId,
  );

  /// The part of the app a role may use (every location starts with it).
  static String? areaFor(String? role) => switch (role) {
    'Elderly' => elderlyHome,
    'Caregiver' => caregiverArea,
    'Admin' => adminHome,
    _ => null,
  };

  /// A time picker over the form at [formPath]; it returns the chosen time.
  static String timePicker(
    String formPath, {
    required int hour,
    required int minute,
  }) => Uri(
    path: '$formPath/time',
    queryParameters: {
      'at':
          '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}',
    },
  ).toString();

  /// The home screen for a signed-in role, or null for roles without an app home.
  static String? homeFor(String? role) => switch (role) {
    'Elderly' => elderlyHome,
    'Caregiver' => caregiverHome,
    'Admin' => adminHome,
    _ => null,
  };

  static String loginFrom(String? from) => _withFrom(login, from);

  /// A tab of the sign-in page, keeping where the person was going ([from]).
  static String loginTab(AuthTab tab, {String? from}) =>
      _withFrom('$login/${tab.segment}', from);

  /// "Forgot password?" dialog over the sign-in tab.
  static String forgotPassword({ResetStep step = ResetStep.email}) => Uri(
    path: '$login/${AuthTab.signIn.segment}/forgot-password',
    queryParameters: step == ResetStep.email ? null : {'step': step.wire},
  ).toString();
  static String splashFrom(String? from) => _withFrom(splash, from);

  /// True for an in-app location: a single leading slash, never a scheme or host.
  static bool isInternal(String? location) =>
      location != null &&
      location.startsWith('/') &&
      !location.startsWith('//') &&
      !location.contains('://');

  static String _withFrom(String path, String? from) =>
      isInternal(from) && !_isEntry(from)
      ? Uri(path: path, queryParameters: {'from': from}).toString()
      : path;

  /// The splash and sign-in pages: never a place to return to after sign-in.
  static bool _isEntry(String? location) {
    final path = Uri.tryParse(location ?? '')?.path ?? '';
    return path == splash || path == login || path.startsWith('$login/');
  }

  static String _withElderly(String path, int? elderlyId) => elderlyId == null
      ? path
      : Uri(
          path: path,
          queryParameters: {elderlyParam: '$elderlyId'},
        ).toString();
}
