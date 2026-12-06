// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quotation_detail.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$QuotationDetailCWProxy {
  QuotationDetail id(String id);

  QuotationDetail reference(String reference);

  QuotationDetail leadId(String? leadId);

  QuotationDetail revisions(List<QuotationRevision> revisions);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `QuotationDetail(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// QuotationDetail(...).copyWith(id: 12, name: "My name")
  /// ````
  QuotationDetail call({
    String id,
    String reference,
    String? leadId,
    List<QuotationRevision> revisions,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfQuotationDetail.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfQuotationDetail.copyWith.fieldName(...)`
class _$QuotationDetailCWProxyImpl implements _$QuotationDetailCWProxy {
  const _$QuotationDetailCWProxyImpl(this._value);

  final QuotationDetail _value;

  @override
  QuotationDetail id(String id) => this(id: id);

  @override
  QuotationDetail reference(String reference) => this(reference: reference);

  @override
  QuotationDetail leadId(String? leadId) => this(leadId: leadId);

  @override
  QuotationDetail revisions(List<QuotationRevision> revisions) =>
      this(revisions: revisions);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `QuotationDetail(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// QuotationDetail(...).copyWith(id: 12, name: "My name")
  /// ````
  QuotationDetail call({
    Object? id = const $CopyWithPlaceholder(),
    Object? reference = const $CopyWithPlaceholder(),
    Object? leadId = const $CopyWithPlaceholder(),
    Object? revisions = const $CopyWithPlaceholder(),
  }) {
    return QuotationDetail(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      reference: reference == const $CopyWithPlaceholder()
          ? _value.reference
          // ignore: cast_nullable_to_non_nullable
          : reference as String,
      leadId: leadId == const $CopyWithPlaceholder()
          ? _value.leadId
          // ignore: cast_nullable_to_non_nullable
          : leadId as String?,
      revisions: revisions == const $CopyWithPlaceholder()
          ? _value.revisions
          // ignore: cast_nullable_to_non_nullable
          : revisions as List<QuotationRevision>,
    );
  }
}

extension $QuotationDetailCopyWith on QuotationDetail {
  /// Returns a callable class that can be used as follows: `instanceOfQuotationDetail.copyWith(...)` or like so:`instanceOfQuotationDetail.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$QuotationDetailCWProxy get copyWith => _$QuotationDetailCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

QuotationDetail _$QuotationDetailFromJson(Map<String, dynamic> json) =>
    $checkedCreate('QuotationDetail', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['id', 'reference', 'revisions']);
      final val = QuotationDetail(
        id: $checkedConvert('id', (v) => v as String),
        reference: $checkedConvert('reference', (v) => v as String),
        leadId: $checkedConvert('lead_id', (v) => v as String?),
        revisions: $checkedConvert(
          'revisions',
          (v) => (v as List<dynamic>)
              .map((e) => QuotationRevision.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    }, fieldKeyMap: const {'leadId': 'lead_id'});

Map<String, dynamic> _$QuotationDetailToJson(QuotationDetail instance) =>
    <String, dynamic>{
      'id': instance.id,
      'reference': instance.reference,
      'lead_id': ?instance.leadId,
      'revisions': instance.revisions.map((e) => e.toJson()).toList(),
    };
