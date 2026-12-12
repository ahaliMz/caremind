import 'package:freezed_annotation/freezed_annotation.dart';

import '../../auth/domain/app_user.dart';

part 'care_space.freezed.dart';

/// An elderly person in the caregiver's care space, with the medical details
/// the emergency card shows.
@freezed
abstract class ElderlyMember with _$ElderlyMember {
  const factory ElderlyMember({
    required int id,
    @Default('') String firstName,
    @Default('') String lastName,
    String? email,
    String? phone,
    int? age,
    @Default('') String careLevel,
    @Default('') String medicalNotes,
    @Default('') String bloodGroup,
    @Default('') String allergies,
    @Default('') String chronicConditions,
    @Default('') String emergencyContactName,
    @Default('') String emergencyContactPhone,
    @Default('') String primaryDoctorName,
    @Default('') String primaryDoctorPhone,
  }) = _ElderlyMember;

  const ElderlyMember._();

  String get fullName => '$firstName $lastName'.trim();
}

/// The family's care space and the code an elderly person joins it with.
@freezed
abstract class CareSpace with _$CareSpace {
  const factory CareSpace({
    required int id,
    @Default('') String name,
    @Default('') String familyCode,
  }) = _CareSpace;
}

/// Someone in the care space: family, caregiver or doctor.
@freezed
abstract class CareMember with _$CareMember {
  const factory CareMember({
    required int id,
    required UserRole role,
    @Default('') String firstName,
    @Default('') String lastName,
    @Default('') String email,
    String? phone,
  }) = _CareMember;

  const CareMember._();

  String get fullName => '$firstName $lastName'.trim();
}

/// A list that may come from the phone's copy while offline.
class Cached<T> {
  const Cached(this.value, {this.fromCache = false});

  final T value;

  /// True when the server could not be reached and this is the saved copy.
  final bool fromCache;
}
