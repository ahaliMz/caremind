import 'package:caremind/core/error/failure.dart';
import 'package:caremind/core/utils/cached.dart';
import 'package:caremind/core/utils/clock_time.dart';
import 'package:caremind/features/reminders/domain/reminder.dart';
import 'package:caremind/features/reminders/domain/reminders_repository.dart';

const walk = HealthReminder(
  id: 7,
  title: 'বিকেলের হালকা হাঁটাহাঁটি',
  time: ClockTime(hour: 17, minute: 0),
  elderlyId: 5,
  elderlyName: 'Rahim Uddin',
);

const water = HealthReminder(
  id: 8,
  title: 'Drink enough water',
  time: ClockTime(hour: 11, minute: 0),
  repeat: RepeatType.weekly,
);

class FakeRemindersRepository implements RemindersRepository {
  FakeRemindersRepository({List<HealthReminder>? items, this.fromCache = false})
    : items = items ?? [walk, water];

  List<HealthReminder> items;
  bool fromCache;
  Failure? failure;
  AddReminderResult addResult = const ReminderSaved(9);
  final calls = <String>[];
  ReminderDraft? lastDraft;

  @override
  Future<Cached<List<HealthReminder>>> reminders() async =>
      Cached(List.of(items), fromCache: fromCache);

  @override
  Future<AddReminderResult> add(
    ReminderDraft draft, {
    bool queueOffline = false,
  }) async {
    calls.add('add');
    lastDraft = draft;
    if (failure case final f?) throw f;
    return addResult;
  }

  @override
  Future<void> update(int id, ReminderDraft draft) async {
    calls.add('update:$id');
    lastDraft = draft;
    if (failure case final f?) throw f;
  }

  @override
  Future<void> delete(int id) async {
    calls.add('delete:$id');
    if (failure case final f?) throw f;
    items = items.where((r) => r.id != id).toList();
  }
}

class FakeReminderAlarms implements ReminderAlarms {
  final calls = <String>[];

  @override
  Future<void> schedule({
    required int reminderId,
    required String title,
    required ClockTime time,
    required RepeatType repeat,
  }) async => calls.add('schedule:$reminderId:${time.wire}:${repeat.wire}');

  @override
  Future<void> scheduleOffline({
    required String title,
    required ClockTime time,
    required RepeatType repeat,
  }) async => calls.add('offline:${time.wire}');

  @override
  Future<void> cancel(int reminderId) async => calls.add('cancel:$reminderId');

  @override
  Future<void> keepOnly(
    Set<int> reminderIds, {
    bool dropOffline = false,
  }) async => calls.add('keep:${(reminderIds.toList()..sort()).join(',')}');
}
