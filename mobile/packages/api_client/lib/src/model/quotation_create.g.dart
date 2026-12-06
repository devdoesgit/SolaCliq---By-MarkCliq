// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quotation_create.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$QuotationCreateCWProxy {
  QuotationCreate leadId(String? leadId);

  QuotationCreate recipient(QuotationRecipient? recipient);

  QuotationCreate offer(QuotationOffer offer);

  QuotationCreate validUntil(String validUntil);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `QuotationCreate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// QuotationCreate(...).copyWith(id: 12, name: "My name")
  /// ````
  QuotationCreate call({
    String? leadId,
    QuotationRecipient? recipient,
    QuotationOffer offer,
    String validUntil,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfQuotationCreate.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfQuotationCreate.copyWith.fieldName(...)`
class _$QuotationCreateCWProxyImpl implements _$QuotationCreateCWProxy {
  const _$QuotationCreateCWProxyImpl(this._value);

  final QuotationCreate _value;

  @override
  QuotationCreate leadId(String? leadId) => this(leadId: leadId);

  @override
  QuotationCreate recipient(QuotationRecipient? recipient) =>
      this(recipient: recipient);

  @override
  QuotationCreate offer(QuotationOffer offer) => this(offer: offer);

  @override
  QuotationCreate validUntil(String validUntil) => this(validUntil: validUntil);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `QuotationCreate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// QuotationCreate(...).copyWith(id: 12, name: "My name")
  /// ````
  QuotationCreate call({
    Object? leadId = const $CopyWithPlaceholder(),
    Object? recipient = const $CopyWithPlaceholder(),
    Object? offer = const $CopyWithPlaceholder(),
    Object? validUntil = const $CopyWithPlaceholder(),
  }) {
    return QuotationCreate(
      leadId: leadId == const $CopyWithPlaceholder()
          ? _value.leadId
          // ignore: cast_nullable_to_non_nullable
          : leadId as String?,
      recipient: recipient == const $CopyWithPlaceholder()
          ? _value.recipient
          // ignore: cast_nullable_to_non_nullable
          : recipient as QuotationRecipient?,
      offer: offer == const $CopyWithPlaceholder()
          ? _value.offer
          // ignore: cast_nullable_to_non_nullable
          : offer as QuotationOffer,
      validUntil: validUntil == const $CopyWithPlaceholder()
          ? _value.validUntil
          // ignore: cast_nullable_to_non_nullable
          : validUntil as String,
    );
  }
}

extension $QuotationCreateCopyWith on QuotationCreate {
  /// Returns a callable class that can be used as follows: `instanceOfQuotationCreate.copyWith(...)` or like so:`instanceOfQuotationCreate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$QuotationCreateCWProxy get copyWith => _$QuotationCreateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

QuotationCreate _$QuotationCreateFromJson(Map<String, dynamic> json) =>
    $checkedCreate('QuotationCreate', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['offer', 'valid_until']);
      final val = QuotationCreate(
        leadId: $checkedConvert('lead_id', (v) => v as String?),
        recipient: $checkedConvert(
          'recipient',
          (v) => v == null
              ? null
              : QuotationRecipient.fromJson(v as Map<String, dynamic>),
        ),
        offer: $checkedConvert(
          'offer',
          (v) => QuotationOffer.fromJson(v as Map<String, dynamic>),
        ),
        validUntil: $checkedConvert('valid_until', (v) => v as String),
      );
      return val;
    }, fieldKeyMap: const {'leadId': 'lead_id', 'validUntil': 'valid_until'});

Map<String, dynamic> _$QuotationCreateToJson(QuotationCreate instance) =>
    <String, dynamic>{
      'lead_id': ?instance.leadId,
      'recipient': ?instance.recipient?.toJson(),
      'offer': instance.offer.toJson(),
      'valid_until': instance.validUntil,
    };
