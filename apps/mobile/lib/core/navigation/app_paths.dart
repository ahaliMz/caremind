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
  reminisce('reminisce');

  const ChatStart(this.wire);
  final String wire;

  static ChatStart? fromQuery(String? value) => switch (value) {
    'reminisce' => ChatStart.reminisce,
    _ => null,
  };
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
  static const caregiverHome = '/caregiver';
  static const adminHome = '/admin';

  // Elderly screens the assistant can open. They are the pre-migration screens,
  // mounted as routes so the assistant navigates through the router.
  static const elderlyMedicines = '$elderlyHome/medicines';
  static const elderlyReminders = '$elderlyHome/reminders';
  static const elderlyTimeline = '$elderlyHome/timeline';
  static const elderlyProfile = '$elderlyHome/profile';

  /// The calm space: orientation, breathing exercise, people to call.
  static const elderlyCalm = '$elderlyHome/calm';

  // Caregiver screens the assistant can open.
  static String caregiverMedicines({int? elderlyId}) =>
      _withElderly('$caregiverHome/medicines', elderlyId);
  static String caregiverMemories({int? elderlyId}) =>
      _withElderly('$caregiverHome/memories', elderlyId);
  static String caregiverReminders({int? elderlyId}) =>
      _withElderly('$caregiverHome/reminders', elderlyId);
  static String caregiverReport({int? elderlyId}) =>
      _withElderly('$caregiverHome/report', elderlyId);
  static const caregiverAlerts = '$caregiverHome/alerts';

  /// An elderly person's mood over 7 or 30 days (in-page tabs).
  static String caregiverMood({
    int? elderlyId,
    MoodRange range = MoodRange.week,
  }) => _withElderly('$caregiverHome/mood/${range.segment}', elderlyId);
  static const caregiverProfile = '$caregiverHome/profile';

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
