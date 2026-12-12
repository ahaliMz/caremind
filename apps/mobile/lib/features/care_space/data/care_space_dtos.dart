import 'package:freezed_annotation/freezed_annotation.dart';

import '../../auth/domain/app_user.dart';
import '../domain/care_space.dart';

part 'care_space_dtos.freezed.dart';
part 'care_space_dtos.g.dart';

int _int(Object? value) => switch (value) {
  final int v => v,
  final String v => int.tryParse(v) ?? 0,
  _ => 0,
};

int? _intOrNull(Object? value) => switch (value) {
  final int v => v,
  final String v => int.tryParse(v),
  _ => null,
};

String _text(Object? value) => value?.toString().trim() ?? '';

String? _optional(Object? value) {
  final text = _text(value);
  return text.isEmpty ? null : text;
}

/// `GET /care-spaces/current/elderly-list` item.
@freezed
abstract class ElderlyMemberDto with _$ElderlyMemberDto {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory ElderlyMemberDto({
    @JsonKey(fromJson: _int) required int id,
    @JsonKey(fromJson: _text) @Default('') String firstName,
    @JsonKey(fromJson: _text) @Default('') String lastName,
    @JsonKey(fromJson: _optional) String? email,
    @JsonKey(fromJson: _optional) String? phone,
    @JsonKey(fromJson: _intOrNull) int? age,
    @JsonKey(fromJson: _text) @Default('') String careLevel,
    @JsonKey(fromJson: _text) @Default('') String medicalNotes,
    @JsonKey(fromJson: _text) @Default('') String bloodGroup,
    @JsonKey(fromJson: _text) @Default('') String allergies,
    @JsonKey(fromJson: _text) @Default('') String chronicConditions,
    @JsonKey(fromJson: _text) @Default('') String emergencyContactName,
    @JsonKey(fromJson: _text) @Default('') String emergencyContactPhone,
    @JsonKey(fromJson: _text) @Default('') String primaryDoctorName,
    @JsonKey(fromJson: _text) @Default('') String primaryDoctorPhone,
  }) = _ElderlyMemberDto;

  factory ElderlyMemberDto.fromJson(Map<String, dynamic> json) =>
      _$ElderlyMemberDtoFromJson(json);

  const ElderlyMemberDto._();

  ElderlyMember toDomain() => ElderlyMember(
    id: id,
    firstName: firstName,
    lastName: lastName,
    email: email,
    phone: phone,
    age: age,
    careLevel: careLevel,
    medicalNotes: medicalNotes,
    bloodGroup: bloodGroup,
    allergies: allergies,
    chronicConditions: chronicConditions,
    emergencyContactName: emergencyContactName,
    emergencyContactPhone: emergencyContactPhone,
    primaryDoctorName: primaryDoctorName,
    primaryDoctorPhone: primaryDoctorPhone,
  );
}

/// `GET /care-spaces/current`.
@freezed
abstract class CareSpaceDto with _$CareSpaceDto {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory CareSpaceDto({
    @JsonKey(fromJson: _int) required int id,
    @JsonKey(fromJson: _text) @Default('') String name,
    @JsonKey(fromJson: _text) @Default('') String familyCode,
  }) = _CareSpaceDto;

  factory CareSpaceDto.fromJson(Map<String, dynamic> json) =>
      _$CareSpaceDtoFromJson(json);

  const CareSpaceDto._();

  CareSpace toDomain() => CareSpace(id: id, name: name, familyCode: familyCode);
}

/// `GET /care-spaces/current/members` item.
@freezed
abstract class CareMemberDto with _$CareMemberDto {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory CareMemberDto({
    @JsonKey(fromJson: _int) required int id,
    @JsonKey(fromJson: _text) @Default('') String role,
    @JsonKey(fromJson: _text) @Default('') String firstName,
    @JsonKey(fromJson: _text) @Default('') String lastName,
    @JsonKey(fromJson: _text) @Default('') String email,
    @JsonKey(fromJson: _optional) String? phone,
  }) = _CareMemberDto;

  factory CareMemberDto.fromJson(Map<String, dynamic> json) =>
      _$CareMemberDtoFromJson(json);

  const CareMemberDto._();

  CareMember toDomain() => CareMember(
    id: id,
    role: UserRole.fromWire(role),
    firstName: firstName,
    lastName: lastName,
    email: email,
    phone: phone,
  );
}
