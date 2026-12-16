import 'dart:async';

import 'package:caremind/app/router.dart';
import 'package:caremind/core/navigation/app_paths.dart';
import 'package:caremind/core/utils/clock.dart';
import 'package:caremind/core/utils/photo_picker.dart';
import 'package:caremind/core/voice/speech_input.dart';
import 'package:caremind/core/voice/speech_output.dart';
import 'package:caremind/features/activities/data/activities_repository_impl.dart';
import 'package:caremind/features/admin/data/admin_repository_impl.dart';
import 'package:caremind/features/admin/domain/admin.dart';
import 'package:caremind/features/ai_chat/data/chat_repository_impl.dart';
import 'package:caremind/features/ai_chat/domain/chat_repository.dart';
import 'package:caremind/features/alerts/data/alerts_repository_impl.dart';
import 'package:caremind/features/alerts/data/device_sos_alarm.dart';
import 'package:caremind/features/alerts/domain/alerts_repository.dart';
import 'package:caremind/features/auth/data/auth_repository_impl.dart';
import 'package:caremind/features/auth/domain/app_user.dart';
import 'package:caremind/features/auth/domain/auth_repository.dart';
import 'package:caremind/features/auth/domain/session_state.dart';
import 'package:caremind/features/auth/presentation/state/session_controller.dart';
import 'package:caremind/features/calm/data/calm_repository_impl.dart';
import 'package:caremind/features/calm/domain/calm_repository.dart';
import 'package:caremind/features/care_space/data/care_space_repository_impl.dart';
import 'package:caremind/features/care_space/domain/care_space_repository.dart';
import 'package:caremind/features/caregiver_dashboard/data/dashboard_repository_impl.dart';
import 'package:caremind/features/caregiver_dashboard/domain/dashboard_snapshot.dart';
import 'package:caremind/features/medicines/data/device_medicine_alarms.dart';
import 'package:caremind/features/medicines/data/medicines_repository_impl.dart';
import 'package:caremind/features/medicines/domain/medicines_repository.dart';
import 'package:caremind/features/memories/data/memories_repository_impl.dart';
import 'package:caremind/features/memories/domain/memory.dart';
import 'package:caremind/features/mood/data/mood_repository_impl.dart';
import 'package:caremind/features/mood/domain/mood_repository.dart';
import 'package:caremind/features/profile/data/profile_repository_impl.dart';
import 'package:caremind/features/profile/domain/my_profile.dart';
import 'package:caremind/features/reminders/data/device_reminder_alarms.dart';
import 'package:caremind/features/reminders/data/reminders_repository_impl.dart';
import 'package:caremind/features/reminders/domain/reminders_repository.dart';
import 'package:caremind/features/reports/data/reports_repository_impl.dart';
import 'package:caremind/features/reports/domain/adherence_report.dart';
import 'package:caremind/features/sos/data/sos_repository_impl.dart';
import 'package:caremind/features/sos/domain/sos.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../helpers/activity_fakes.dart';
import '../helpers/auth_fakes.dart';
import '../helpers/caregiver_fakes.dart';
import '../helpers/chat_fakes.dart';
import '../helpers/medicine_fakes.dart';
import '../helpers/memory_fakes.dart';
import '../helpers/reminder_fakes.dart';
import '../helpers/test_app.dart';

/// Every call waits forever, so each screen stays on its loading state.
mixin _Hang {
  @override
  dynamic noSuchMethod(Invocation invocation) => Completer<Never>().future;
}

class _Admin with _Hang implements AdminRepository {}

class _Chat with _Hang implements ChatRepository {}

class _Alerts with _Hang implements AlertsRepository {}

class _Auth with _Hang implements AuthRepository {}

class _Calm with _Hang implements CalmRepository {}

class _CareSpace with _Hang implements CareSpaceRepository {}

class _Dashboard with _Hang implements DashboardRepository {}

class _Medicines with _Hang implements MedicinesRepository {}

class _Memories with _Hang implements MemoriesRepository {}

class _Mood with _Hang implements MoodRepository {}

class _Profile with _Hang implements ProfileRepository {}

class _Reminders with _Hang implements RemindersRepository {}

class _Reports with _Hang implements ReportsRepository {}

class _Sos with _Hang implements SosRepository {}

const admin = AppUser(
  id: 1,
  email: 'admin@caremind.app',
  role: UserRole.admin,
  firstName: 'Admin',
);

/// Every screen, sheet and dialog that shows a skeleton while it loads, with
/// the person who can open it.
final _locations = <(String, AppUser)>[
  // Caregiver
  (AppPaths.caregiverHome, nira),
  (AppPaths.caregiverAlerts, nira),
  (AppPaths.caregiverMissedDose(1), nira),
  (AppPaths.caregiverMedicalCard(5), nira),
  (AppPaths.caregiverReport(elderlyId: 5), nira),
  (AppPaths.caregiverMood(elderlyId: 5), nira),
  (AppPaths.caregiverMedicines(), nira),
  (AppPaths.caregiverMedicineEdit(11), nira),
  (AppPaths.caregiverReminders(), nira),
  (AppPaths.caregiverReminderEdit(7), nira),
  (AppPaths.caregiverMemories(), nira),
  (AppPaths.caregiverMemoryEdit(3), nira),
  (AppPaths.caregiverMembers, nira),
  (AppPaths.caregiverElderlyProfile(5), nira),
  (AppPaths.caregiverProfile, nira),
  (AppPaths.chatSearch(ChatOwner.caregiver, query: 'চশমা'), nira),
  (AppPaths.chatMessage(ChatOwner.caregiver, 'h1a'), nira),
  (AppPaths.chatPhoto(ChatOwner.caregiver, 3), nira),
  // Elderly
  (AppPaths.elderlyHome, rahim),
  (AppPaths.elderlyMedicines, rahim),
  (AppPaths.elderlyDose(101), rahim),
  (AppPaths.elderlyScheduleDose(21), rahim),
  (AppPaths.elderlyDoseEdit(101), rahim),
  (AppPaths.elderlyReminders, rahim),
  (AppPaths.elderlyReminder(7), rahim),
  (AppPaths.elderlyTimeline, rahim),
  (AppPaths.elderlyMemoryEdit(3), rahim),
  (AppPaths.elderlyProfile, rahim),
  (AppPaths.elderlyMedicalCard, rahim),
  (AppPaths.elderlyCalm, rahim),
  // Admin
  (AppPaths.adminTab(AdminTab.users), admin),
  (AppPaths.adminTab(AdminTab.audit), admin),
  (AppPaths.adminTab(AdminTab.templates), admin),
  (AppPaths.adminTemplateEdit(3), admin),
];

void main() {
  Widget app(String location, AppUser user, double scale) => routerTestApp(
    router: createAppRouter(
      session: ValueNotifier<SessionState>(SignedIn(user)),
      initialLocation: location,
    ),
    textScale: scale,
    overrides: [
      adminRepositoryProvider.overrideWithValue(_Admin()),
      chatRepositoryProvider.overrideWithValue(_Chat()),
      alertsRepositoryProvider.overrideWithValue(_Alerts()),
      authRepositoryProvider.overrideWithValue(_Auth()),
      calmRepositoryProvider.overrideWithValue(_Calm()),
      careSpaceRepositoryProvider.overrideWithValue(_CareSpace()),
      dashboardRepositoryProvider.overrideWithValue(_Dashboard()),
      medicinesRepositoryProvider.overrideWithValue(_Medicines()),
      memoriesRepositoryProvider.overrideWithValue(_Memories()),
      moodRepositoryProvider.overrideWithValue(_Mood()),
      activitiesRepositoryProvider.overrideWithValue(
        FakeActivitiesRepository(),
      ),
      profileRepositoryProvider.overrideWithValue(_Profile()),
      remindersRepositoryProvider.overrideWithValue(_Reminders()),
      reportsRepositoryProvider.overrideWithValue(_Reports()),
      sosRepositoryProvider.overrideWithValue(_Sos()),
      medicineAlarmsProvider.overrideWithValue(FakeMedicineAlarms()),
      reminderAlarmsProvider.overrideWithValue(FakeReminderAlarms()),
      sosAlarmProvider.overrideWithValue(FakeSosAlarm()),
      speechInputProvider.overrideWithValue(FakeSpeechInput()),
      speechOutputProvider.overrideWithValue(FakeSpeechOutput()),
      photoPickerProvider.overrideWithValue(FakePhotoPicker()),
      sessionEffectsProvider.overrideWithValue(FakeSessionEffects()),
      nowProvider.overrideWith((ref) => Stream.value(DateTime(2026, 12, 13))),
      tzOffsetProvider.overrideWithValue(() => 360),
    ],
  );

  for (final (location, user) in _locations) {
    testWidgets('loading $location fits every size and text scale', (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      for (final size in testSizes) {
        for (final scale in testScales) {
          useTestWindow(tester, size);
          await tester.pumpWidget(app(location, user, scale));
          // The shimmer never settles; let routes and reveals finish.
          for (var i = 0; i < 6; i++) {
            await tester.pump(const Duration(milliseconds: 200));
          }
          expect(
            tester.takeException(),
            isNull,
            reason: '$location $size x$scale',
          );
          if (size == testSizes.last && scale == testScales.first) {
            expect(
              find.byWidgetPredicate(
                (w) => w is Skeletonizer,
                skipOffstage: false,
              ),
              findsWidgets,
              reason: '$location shows a skeleton while loading',
            );
          }
          await tester.pumpWidget(const SizedBox.shrink());
        }
      }
    });
  }
}
