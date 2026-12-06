// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quotation_draft.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$QuotationDraftCWProxy {
  QuotationDraft recipient(QuotationRecipient recipient);

  QuotationDraft offer(QuotationOffer offer);

  QuotationDraft validUntil(String validUntil);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `QuotationDraft(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// QuotationDraft(...).copyWith(id: 12, name: "My name")
  /// ````
  QuotationDraft call({
    QuotationRecipient recipient,
    QuotationOffer offer,
    String validUntil,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfQuotationDraft.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfQuotationDraft.copyWith.fieldName(...)`
class _$QuotationDraftCWProxyImpl implements _$QuotationDraftCWProxy {
  const _$QuotationDraftCWProxyImpl(this._value);

  final QuotationDraft _value;

  @override
  QuotationDraft recipient(QuotationRecipient recipient) =>
      this(recipient: recipient);

  @override
  QuotationDraft offer(QuotationOffer offer) => this(offer: offer);

  @override
  QuotationDraft validUntil(String validUntil) => this(validUntil: validUntil);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `QuotationDraft(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// QuotationDraft(...).copyWith(id: 12, name: "My name")
  /// ````
  QuotationDraft call({
    Object? recipient = const $CopyWithPlaceholder(),
    Object? offer = const $CopyWithPlaceholder(),
    Object? validUntil = const $CopyWithPlaceholder(),
  }) {
    return QuotationDraft(
      recipient: recipient == const $CopyWithPlaceholder()
          ? _value.recipient
          // ignore: cast_nullable_to_non_nullable
          : recipient as QuotationRecipient,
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

extension $QuotationDraftCopyWith on QuotationDraft {
  /// Returns a callable class that can be used as follows: `instanceOfQuotationDraft.copyWith(...)` or like so:`instanceOfQuotationDraft.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$QuotationDraftCWProxy get copyWith => _$QuotationDraftCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

QuotationDraft _$QuotationDraftFromJson(Map<String, dynamic> json) =>
    $checkedCreate('QuotationDraft', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['recipient', 'offer', 'valid_until'],
      );
      final val = QuotationDraft(
        recipient: $checkedConvert(
          'recipient',
          (v) => QuotationRecipient.fromJson(v as Map<String, dynamic>),
        ),
        offer: $checkedConvert(
          'offer',
          (v) => QuotationOffer.fromJson(v as Map<String, dynamic>),
        ),
        validUntil: $checkedConvert('valid_until', (v) => v as String),
      );
      return val;
    }, fieldKeyMap: const {'validUntil': 'valid_until'});

Map<String, dynamic> _$QuotationDraftToJson(QuotationDraft instance) =>
    <String, dynamic>{
      'recipient': instance.recipient.toJson(),
      'offer': instance.offer.toJson(),
      'valid_until': instance.validUntil,
    };
