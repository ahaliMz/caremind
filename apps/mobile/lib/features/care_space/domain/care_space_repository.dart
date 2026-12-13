import 'care_space.dart';
import '../../../core/utils/cached.dart';

/// The caregiver's care space. Every method throws a `Failure` on error.
abstract interface class CareSpaceRepository {
  /// The elderly people of the care space. Offline, the saved copy (if any).
  Future<Cached<List<ElderlyMember>>> elderly();

  Future<CareSpace> current();

  Future<List<CareMember>> members();

  /// Saves an elderly person's medical card details.
  Future<void> updateMedical(int elderlyId, MedicalDetails details);
}

/// The editable part of an elderly person's medical card.
class MedicalDetails {
  const MedicalDetails({
    this.bloodGroup = '',
    this.allergies = '',
    this.chronicConditions = '',
    this.emergencyContactName = '',
    this.emergencyContactPhone = '',
    this.primaryDoctorName = '',
    this.primaryDoctorPhone = '',
    this.medicalNotes = '',
  });

  factory MedicalDetails.of(ElderlyMember e) => MedicalDetails(
    bloodGroup: e.bloodGroup,
    allergies: e.allergies,
    chronicConditions: e.chronicConditions,
    emergencyContactName: e.emergencyContactName,
    emergencyContactPhone: e.emergencyContactPhone,
    primaryDoctorName: e.primaryDoctorName,
    primaryDoctorPhone: e.primaryDoctorPhone,
    medicalNotes: e.medicalNotes,
  );

  final String bloodGroup;
  final String allergies;
  final String chronicConditions;
  final String emergencyContactName;
  final String emergencyContactPhone;
  final String primaryDoctorName;
  final String primaryDoctorPhone;
  final String medicalNotes;
}
