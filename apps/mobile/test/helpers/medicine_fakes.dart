import 'package:caremind/core/error/failure.dart';
import 'package:caremind/core/utils/cached.dart';
import 'package:caremind/features/medicines/domain/medicine.dart';
import 'package:caremind/features/medicines/domain/medicines_repository.dart';

const napa = Medicine(
  id: 11,
  name: 'Napa',
  dosage: '500mg',
  elderlyId: 5,
  elderlyName: 'Rahim Uddin',
  schedules: [
    MedicineSchedule(id: 21, time: ClockTime(hour: 9, minute: 0)),
    MedicineSchedule(id: 22, time: ClockTime(hour: 21, minute: 0)),
  ],
);

const pendingDose = TodayDose(
  logId: 101,
  medicineId: 11,
  scheduleId: 21,
  name: 'Napa',
  dosage: '500mg',
  time: ClockTime(hour: 9, minute: 0),
  status: DoseStatus.pending,
);

const missedDose = TodayDose(
  logId: 102,
  medicineId: 12,
  scheduleId: 23,
  name: 'Seclo 20mg',
  dosage: '1 capsule',
  time: ClockTime(hour: 8, minute: 0),
  status: DoseStatus.missed,
);

class FakeMedicinesRepository implements MedicinesRepository {
  FakeMedicinesRepository({
    List<Medicine>? medicines,
    List<TodayDose>? doses,
    this.fromCache = false,
  }) : items = medicines ?? [napa],
       doses = doses ?? [pendingDose, missedDose];

  List<Medicine> items;
  List<TodayDose> doses;
  bool fromCache;
  Failure? failure;
  DoseRecording recording = DoseRecording.saved;
  AddMedicineResult addResult = const MedicineSaved([
    MedicineSchedule(id: 31, time: ClockTime(hour: 9, minute: 0)),
  ]);
  final calls = <String>[];
  MedicineDraft? lastDraft;

  @override
  Future<List<Medicine>> medicines() async => List.of(items);

  @override
  Future<Cached<List<TodayDose>>> today({int? elderlyId}) async =>
      Cached(List.of(doses), fromCache: fromCache);

  @override
  Future<AddMedicineResult> add(
    MedicineDraft draft, {
    bool queueOffline = false,
  }) async {
    calls.add('add');
    lastDraft = draft;
    if (failure case final f?) throw f;
    return addResult;
  }

  @override
  Future<void> update(
    int medicineId,
    MedicineDraft draft, {
    int? scheduleId,
  }) async {
    calls.add('update:$medicineId:$scheduleId');
    lastDraft = draft;
    if (failure case final f?) throw f;
  }

  @override
  Future<void> delete(int medicineId) async {
    calls.add('delete:$medicineId');
    if (failure case final f?) throw f;
    items = items.where((m) => m.id != medicineId).toList();
  }

  @override
  Future<DoseRecording> confirm(int logId, DoseStatus status) async {
    calls.add('confirm:$logId:${status.wire}');
    if (failure case final f?) throw f;
    doses = [
      for (final d in doses)
        if (d.logId == logId) d.copyWith(status: status) else d,
    ];
    return recording;
  }
}

class FakeMedicineAlarms implements MedicineAlarms {
  final calls = <String>[];

  @override
  Future<void> schedule({
    required int scheduleId,
    required String name,
    required String dosage,
    required ClockTime time,
  }) async => calls.add('schedule:$scheduleId:${time.wire}');

  @override
  Future<void> scheduleOffline({
    required String name,
    required String dosage,
    required ClockTime time,
  }) async => calls.add('offline:${time.wire}');

  @override
  Future<void> cancel(int scheduleId) async => calls.add('cancel:$scheduleId');

  @override
  Future<void> keepOnly(
    Set<int> scheduleIds, {
    bool dropOffline = false,
  }) async => calls.add('keep:${(scheduleIds.toList()..sort()).join(',')}');
}
