import 'package:freezed_annotation/freezed_annotation.dart';

import '../domain/memory.dart';

part 'memory_dto.freezed.dart';
part 'memory_dto.g.dart';

int? _intOrNull(Object? value) => switch (value) {
  final int v => v,
  final String v => int.tryParse(v),
  _ => null,
};

String _text(Object? value) => value?.toString().trim() ?? '';

/// `GET /memories` item (also a queued offline memory).
@freezed
abstract class MemoryDto with _$MemoryDto {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory MemoryDto({
    @JsonKey(fromJson: _intOrNull) int? id,
    @JsonKey(fromJson: _text) @Default('') String rawText,
    @JsonKey(fromJson: _text) @Default('') String category,
    @JsonKey(fromJson: _text) @Default('') String imageData,
    @JsonKey(fromJson: _intOrNull) int? elderlyId,
    @JsonKey(fromJson: _text) @Default('') String elderlyFirstName,
    @JsonKey(fromJson: _text) @Default('') String elderlyLastName,
    @JsonKey(fromJson: _text) @Default('') String creatorRole,
  }) = _MemoryDto;

  factory MemoryDto.fromJson(Map<String, dynamic> json) =>
      _$MemoryDtoFromJson(json);

  const MemoryDto._();

  Memory toDomain({bool queued = false}) => Memory(
    id: queued || (id ?? 0) <= 0 ? null : id,
    text: rawText,
    category: MemoryCategory.fromWire(category),
    photo: imageData.isEmpty ? null : imageData,
    elderlyId: elderlyId,
    elderlyName: '$elderlyFirstName $elderlyLastName'.trim(),
    byCaregiver: creatorRole == 'Caregiver',
  );
}
