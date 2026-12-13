import 'package:caremind/core/error/failure.dart';
import 'package:caremind/features/auth/domain/app_user.dart';
import 'package:caremind/features/profile/domain/my_profile.dart';

class FakeProfileRepository implements ProfileRepository {
  FakeProfileRepository(this.profile);

  MyProfile profile;
  final saves = <ProfileChanges>[];
  final joins = <String>[];
  Failure? saveError;
  Failure? joinError;

  @override
  Future<MyProfile> load() async => profile;

  @override
  Future<void> save(ProfileChanges changes) async {
    if (saveError case final e?) throw e;
    saves.add(changes);
  }

  @override
  Future<void> joinCareSpace(String familyCode) async {
    if (joinError case final e?) throw e;
    joins.add(familyCode);
  }
}

const elderlyProfile = MyProfile(
  email: 'rahim@caremind.app',
  role: UserRole.elderly,
  firstName: 'Rahim',
  lastName: 'Uddin',
  phone: '01700000000',
  careSpaceName: 'Rahman Family with a very long care space name indeed',
  familyCode: 'CARE-7KQ2PM',
  health: ElderlyHealth(
    bloodGroup: 'B+',
    medicalNotes: 'Mild memory loss',
    emergencyContactName: 'Nira',
  ),
);
