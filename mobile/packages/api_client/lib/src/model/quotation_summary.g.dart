// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quotation_summary.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$QuotationSummaryCWProxy {
  QuotationSummary id(String id);

  QuotationSummary reference(String reference);

  QuotationSummary recipient(String recipient);

  QuotationSummary revision(int revision);

  QuotationSummary total(int total);

  QuotationSummary issued(bool issued);

  QuotationSummary createdAt(DateTime createdAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `QuotationSummary(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// QuotationSummary(...).copyWith(id: 12, name: "My name")
  /// ````
  QuotationSummary call({
    String id,
    String reference,
    String recipient,
    int revision,
    int total,
    bool issued,
    DateTime createdAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfQuotationSummary.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfQuotationSummary.copyWith.fieldName(...)`
class _$QuotationSummaryCWProxyImpl implements _$QuotationSummaryCWProxy {
  const _$QuotationSummaryCWProxyImpl(this._value);

  final QuotationSummary _value;

  @override
  QuotationSummary id(String id) => this(id: id);

  @override
  QuotationSummary reference(String reference) => this(reference: reference);

  @override
  QuotationSummary recipient(String recipient) => this(recipient: recipient);

  @override
  QuotationSummary revision(int revision) => this(revision: revision);

  @override
  QuotationSummary total(int total) => this(total: total);

  @override
  QuotationSummary issued(bool issued) => this(issued: issued);

  @override
  QuotationSummary createdAt(DateTime createdAt) => this(createdAt: createdAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `QuotationSummary(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// QuotationSummary(...).copyWith(id: 12, name: "My name")
  /// ````
  QuotationSummary call({
    Object? id = const $CopyWithPlaceholder(),
    Object? reference = const $CopyWithPlaceholder(),
    Object? recipient = const $CopyWithPlaceholder(),
    Object? revision = const $CopyWithPlaceholder(),
    Object? total = const $CopyWithPlaceholder(),
    Object? issued = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
  }) {
    return QuotationSummary(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      reference: reference == const $CopyWithPlaceholder()
          ? _value.reference
          // ignore: cast_nullable_to_non_nullable
          : reference as String,
      recipient: recipient == const $CopyWithPlaceholder()
          ? _value.recipient
          // ignore: cast_nullable_to_non_nullable
          : recipient as String,
      revision: revision == const $CopyWithPlaceholder()
          ? _value.revision
          // ignore: cast_nullable_to_non_nullable
          : revision as int,
      total: total == const $CopyWithPlaceholder()
          ? _value.total
          // ignore: cast_nullable_to_non_nullable
          : total as int,
      issued: issued == const $CopyWithPlaceholder()
          ? _value.issued
          // ignore: cast_nullable_to_non_nullable
          : issued as bool,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
    );
  }
}

extension $QuotationSummaryCopyWith on QuotationSummary {
  /// Returns a callable class that can be used as follows: `instanceOfQuotationSummary.copyWith(...)` or like so:`instanceOfQuotationSummary.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$QuotationSummaryCWProxy get copyWith => _$QuotationSummaryCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

QuotationSummary _$QuotationSummaryFromJson(Map<String, dynamic> json) =>
    $checkedCreate('QuotationSummary', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'reference',
          'recipient',
          'revision',
          'total',
          'issued',
          'created_at',
        ],
      );
      final val = QuotationSummary(
        id: $checkedConvert('id', (v) => v as String),
        reference: $checkedConvert('reference', (v) => v as String),
        recipient: $checkedConvert('recipient', (v) => v as String),
        revision: $checkedConvert('revision', (v) => (v as num).toInt()),
        total: $checkedConvert('total', (v) => (v as num).toInt()),
        issued: $checkedConvert('issued', (v) => v as bool),
        createdAt: $checkedConvert(
          'created_at',
          (v) => DateTime.parse(v as String),
        ),
      );
      return val;
    }, fieldKeyMap: const {'createdAt': 'created_at'});

Map<String, dynamic> _$QuotationSummaryToJson(QuotationSummary instance) =>
    <String, dynamic>{
      'id': instance.id,
      'reference': instance.reference,
      'recipient': instance.recipient,
      'revision': instance.revision,
      'total': instance.total,
      'issued': instance.issued,
      'created_at': instance.createdAt.toIso8601String(),
    };
