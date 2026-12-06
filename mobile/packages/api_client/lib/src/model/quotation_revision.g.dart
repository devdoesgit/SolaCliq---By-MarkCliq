// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quotation_revision.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$QuotationRevisionCWProxy {
  QuotationRevision revision(int revision);

  QuotationRevision version(int version);

  QuotationRevision issuedAt(DateTime? issuedAt);

  QuotationRevision draft(QuotationDraft draft);

  QuotationRevision total(int total);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `QuotationRevision(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// QuotationRevision(...).copyWith(id: 12, name: "My name")
  /// ````
  QuotationRevision call({
    int revision,
    int version,
    DateTime? issuedAt,
    QuotationDraft draft,
    int total,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfQuotationRevision.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfQuotationRevision.copyWith.fieldName(...)`
class _$QuotationRevisionCWProxyImpl implements _$QuotationRevisionCWProxy {
  const _$QuotationRevisionCWProxyImpl(this._value);

  final QuotationRevision _value;

  @override
  QuotationRevision revision(int revision) => this(revision: revision);

  @override
  QuotationRevision version(int version) => this(version: version);

  @override
  QuotationRevision issuedAt(DateTime? issuedAt) => this(issuedAt: issuedAt);

  @override
  QuotationRevision draft(QuotationDraft draft) => this(draft: draft);

  @override
  QuotationRevision total(int total) => this(total: total);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `QuotationRevision(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// QuotationRevision(...).copyWith(id: 12, name: "My name")
  /// ````
  QuotationRevision call({
    Object? revision = const $CopyWithPlaceholder(),
    Object? version = const $CopyWithPlaceholder(),
    Object? issuedAt = const $CopyWithPlaceholder(),
    Object? draft = const $CopyWithPlaceholder(),
    Object? total = const $CopyWithPlaceholder(),
  }) {
    return QuotationRevision(
      revision: revision == const $CopyWithPlaceholder()
          ? _value.revision
          // ignore: cast_nullable_to_non_nullable
          : revision as int,
      version: version == const $CopyWithPlaceholder()
          ? _value.version
          // ignore: cast_nullable_to_non_nullable
          : version as int,
      issuedAt: issuedAt == const $CopyWithPlaceholder()
          ? _value.issuedAt
          // ignore: cast_nullable_to_non_nullable
          : issuedAt as DateTime?,
      draft: draft == const $CopyWithPlaceholder()
          ? _value.draft
          // ignore: cast_nullable_to_non_nullable
          : draft as QuotationDraft,
      total: total == const $CopyWithPlaceholder()
          ? _value.total
          // ignore: cast_nullable_to_non_nullable
          : total as int,
    );
  }
}

extension $QuotationRevisionCopyWith on QuotationRevision {
  /// Returns a callable class that can be used as follows: `instanceOfQuotationRevision.copyWith(...)` or like so:`instanceOfQuotationRevision.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$QuotationRevisionCWProxy get copyWith =>
      _$QuotationRevisionCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

QuotationRevision _$QuotationRevisionFromJson(Map<String, dynamic> json) =>
    $checkedCreate('QuotationRevision', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['revision', 'version', 'draft', 'total'],
      );
      final val = QuotationRevision(
        revision: $checkedConvert('revision', (v) => (v as num).toInt()),
        version: $checkedConvert('version', (v) => (v as num).toInt()),
        issuedAt: $checkedConvert(
          'issued_at',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        draft: $checkedConvert(
          'draft',
          (v) => QuotationDraft.fromJson(v as Map<String, dynamic>),
        ),
        total: $checkedConvert('total', (v) => (v as num).toInt()),
      );
      return val;
    }, fieldKeyMap: const {'issuedAt': 'issued_at'});

Map<String, dynamic> _$QuotationRevisionToJson(QuotationRevision instance) =>
    <String, dynamic>{
      'revision': instance.revision,
      'version': instance.version,
      'issued_at': ?instance.issuedAt?.toIso8601String(),
      'draft': instance.draft.toJson(),
      'total': instance.total,
    };
