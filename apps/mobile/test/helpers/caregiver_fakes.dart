import 'package:caremind/core/error/failure.dart';
import 'package:caremind/core/utils/cached.dart';
import 'package:caremind/features/alerts/domain/alert.dart';
import 'package:caremind/features/alerts/domain/alerts_repository.dart';
import 'package:caremind/features/auth/domain/app_user.dart';
import 'package:caremind/features/care_space/domain/care_space.dart';
import 'package:caremind/features/care_space/domain/care_space_repository.dart';
import 'package:caremind/features/caregiver_dashboard/domain/dashboard_snapshot.dart';

const rahimElderly = ElderlyMember(
  id: 5,
  firstName: 'Rahim',
  lastName: 'Uddin',
  age: 74,
  bloodGroup: 'B+',
  allergies: 'Penicillin',
  emergencyContactName: 'Nira',
  emergencyContactPhone: '01700000000',
);

const karimElderly = ElderlyMember(id: 6, firstName: 'Karim');

class FakeCareSpaceRepository implements CareSpaceRepository {
  FakeCareSpaceRepository({
    this.people = const [rahimElderly, karimElderly],
    this.fromCache = false,
  });

  List<ElderlyMember> people;
  bool fromCache;
  Failure? elderlyFailure;

  @override
  Future<Cached<List<ElderlyMember>>> elderly() async {
    if (elderlyFailure case final failure?) throw failure;
    return Cached(people, fromCache: fromCache);
  }

  @override
  Future<CareSpace> current() async =>
      const CareSpace(id: 1, name: 'Rahman Family', familyCode: 'CARE-7KQ2PM');

  final medicalSaves = <int>[];

  @override
  Future<void> updateMedical(int elderlyId, MedicalDetails details) async {
    medicalSaves.add(elderlyId);
    people = [
      for (final p in people)
        if (p.id == elderlyId)
          p.copyWith(bloodGroup: details.bloodGroup)
        else
          p,
    ];
  }

  @override
  Future<List<CareMember>> members() async => const [
    CareMember(
      id: 2,
      role: UserRole.caregiver,
      firstName: 'Nira',
      phone: '01700000000',
    ),
    CareMember(id: 5, role: UserRole.elderly, firstName: 'Rahim'),
  ];
}

class FakeDashboardRepository implements DashboardRepository {
  final calls = <int?>[];

  @override
  Future<DashboardSnapshot> snapshot({int? elderlyId}) async {
    calls.add(elderlyId);
    return const DashboardSnapshot(
      dosesTaken: 2,
      dosesPending: 1,
      totalMemories: 12,
      latestMemories: ['ঈদে সবাই মিলে গ্রামের বাড়িতে গিয়েছিলাম'],
      dailySummary: 'আজ রহিম সাহেব সব ওষুধ সময়মতো খেয়েছেন।',
      reminders: [(title: 'Walk', time: '07:00')],
    );
  }
}

class FakeAlertsRepository implements AlertsRepository {
  FakeAlertsRepository([List<CareAlert>? items]) : items = items ?? [];

  List<CareAlert> items;
  Failure? acknowledgeFailure;
  final acknowledged = <(AlertKind, int)>[];

  @override
  Future<List<CareAlert>> alerts() async => List.of(items);

  @override
  Future<void> acknowledge(AlertKind kind, int id) async {
    if (acknowledgeFailure case final failure?) throw failure;
    acknowledged.add((kind, id));
  }
}

class FakeSosAlarm implements SosAlarm {
  final started = <int>[];
  final _done = <int>{};

  @override
  Future<void> start(
    CareAlert alert, {
    required String title,
    required String body,
  }) async => started.add(alert.id);

  @override
  void stop() {}

  @override
  void markAcknowledged(int alertId) => _done.add(alertId);

  @override
  void silence(int alertId) => _done.add(alertId);

  @override
  bool isAcknowledged(int alertId) => _done.contains(alertId);
}

const sosAlert = CareAlert(
  id: 41,
  kind: AlertKind.sos,
  active: true,
  patientName: 'Rahim Uddin',
  patientPhone: '01800000000',
);

const missedAlert = CareAlert(
  id: 77,
  kind: AlertKind.missedDose,
  active: true,
  patientName: 'Rahim Uddin',
  topic: 'Napa',
  dosage: '500mg',
);

const confusionAlert = CareAlert(
  id: 9,
  kind: AlertKind.confusion,
  active: false,
  patientName: 'Rahim Uddin',
  topic: 'চশমা',
  questionCount: 4,
);
