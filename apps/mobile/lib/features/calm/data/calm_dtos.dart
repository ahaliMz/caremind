import 'package:freezed_annotation/freezed_annotation.dart';

import '../domain/calm.dart';

part 'calm_dtos.freezed.dart';
part 'calm_dtos.g.dart';

ContactKind _kind(String? value) => switch (value?.toLowerCase()) {
  'doctor' => ContactKind.doctor,
  'emergency' => ContactKind.emergency,
  _ => ContactKind.family,
};

@freezed
abstract class CalmContactDto with _$CalmContactDto {
  const factory CalmContactDto({
    @Default('') String name,
    String? kind,
    String? phone,
  }) = _CalmContactDto;

  factory CalmContactDto.fromJson(Map<String, dynamic> json) =>
      _$CalmContactDtoFromJson(json);
}

/// `GET /calm/orientation`
@freezed
abstract class OrientationDto with _$OrientationDto {
  const factory OrientationDto({
    @Default('') String name,
    @Default(<CalmContactDto>[]) List<CalmContactDto> family,
  }) = _OrientationDto;

  factory OrientationDto.fromJson(Map<String, dynamic> json) =>
      _$OrientationDtoFromJson(json);

  const OrientationDto._();

  CalmOrientation toDomain() => CalmOrientation(
    name: name.trim(),
    contacts: [
      for (final c in family)
        if (c.name.trim().isNotEmpty)
          CalmContact(
            name: c.name.trim(),
            kind: _kind(c.kind),
            phone: switch (c.phone?.trim()) {
              final p? when p.isNotEmpty => p,
              _ => null,
            },
          ),
    ],
  );
}

/// The phone's saved care contacts (written by the home screen): {name, role, phone}.
List<CalmContact> contactsFromCache(List<dynamic> cached) => [
  for (final c in cached)
    if (c is Map && '${c['name'] ?? ''}'.trim().isNotEmpty)
      CalmContact(
        name: '${c['name']}'.trim(),
        kind: _kind(c['role']?.toString()),
        phone: '${c['phone'] ?? ''}'.trim().isEmpty
            ? null
            : '${c['phone']}'.trim(),
      ),
];

/// The same format back, so the home screen and the offline assistant can use it.
List<Map<String, String?>> contactsToCache(List<CalmContact> contacts) => [
  for (final c in contacts)
    {
      'name': c.name,
      'role': switch (c.kind) {
        ContactKind.family => 'Caregiver',
        ContactKind.emergency => 'Emergency',
        ContactKind.doctor => 'Doctor',
      },
      'phone': c.phone,
    },
];
