import 'package:caremind/features/calm/domain/calm.dart';
import 'package:caremind/features/calm/domain/calm_repository.dart';

/// In-memory calm backend.
class FakeCalmRepository implements CalmRepository {
  FakeCalmRepository({this.orientationValue = defaultOrientation});

  static const defaultOrientation = CalmOrientation(
    name: 'Rahim Uddin Chowdhury',
    contacts: [
      CalmContact(
        name: 'Nusrat Jahan Chowdhury',
        kind: ContactKind.family,
        phone: '01700000001',
      ),
      CalmContact(
        name: 'Dr. Abdul Karim Mazumder',
        kind: ContactKind.doctor,
        phone: '01700000002',
      ),
      CalmContact(name: 'Kamal (no phone)', kind: ContactKind.family),
    ],
  );

  CalmOrientation orientationValue;
  final List<({int cycles, int seconds, bool completed})> sessions = [];

  @override
  Future<CalmOrientation> orientation() async => orientationValue;

  @override
  Future<void> logBreathing({
    required int cycles,
    required int seconds,
    required bool completed,
  }) async =>
      sessions.add((cycles: cycles, seconds: seconds, completed: completed));
}
