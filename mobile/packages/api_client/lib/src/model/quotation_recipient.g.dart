// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quotation_recipient.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$QuotationRecipientCWProxy {
  QuotationRecipient name(String name);

  QuotationRecipient phone(String phone);

  QuotationRecipient email(String email);

  QuotationRecipient location(String location);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `QuotationRecipient(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// QuotationRecipient(...).copyWith(id: 12, name: "My name")
  /// ````
  QuotationRecipient call({
    String name,
    String phone,
    String email,
    String location,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfQuotationRecipient.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfQuotationRecipient.copyWith.fieldName(...)`
class _$QuotationRecipientCWProxyImpl implements _$QuotationRecipientCWProxy {
  const _$QuotationRecipientCWProxyImpl(this._value);

  final QuotationRecipient _value;

  @override
  QuotationRecipient name(String name) => this(name: name);

  @override
  QuotationRecipient phone(String phone) => this(phone: phone);

  @override
  QuotationRecipient email(String email) => this(email: email);

  @override
  QuotationRecipient location(String location) => this(location: location);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `QuotationRecipient(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// QuotationRecipient(...).copyWith(id: 12, name: "My name")
  /// ````
  QuotationRecipient call({
    Object? name = const $CopyWithPlaceholder(),
    Object? phone = const $CopyWithPlaceholder(),
    Object? email = const $CopyWithPlaceholder(),
    Object? location = const $CopyWithPlaceholder(),
  }) {
    return QuotationRecipient(
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      phone: phone == const $CopyWithPlaceholder()
          ? _value.phone
          // ignore: cast_nullable_to_non_nullable
          : phone as String,
      email: email == const $CopyWithPlaceholder()
          ? _value.email
          // ignore: cast_nullable_to_non_nullable
          : email as String,
      location: location == const $CopyWithPlaceholder()
          ? _value.location
          // ignore: cast_nullable_to_non_nullable
          : location as String,
    );
  }
}

extension $QuotationRecipientCopyWith on QuotationRecipient {
  /// Returns a callable class that can be used as follows: `instanceOfQuotationRecipient.copyWith(...)` or like so:`instanceOfQuotationRecipient.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$QuotationRecipientCWProxy get copyWith =>
      _$QuotationRecipientCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

QuotationRecipient _$QuotationRecipientFromJson(Map<String, dynamic> json) =>
    $checkedCreate('QuotationRecipient', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['name', 'phone', 'email', 'location'],
      );
      final val = QuotationRecipient(
        name: $checkedConvert('name', (v) => v as String),
        phone: $checkedConvert('phone', (v) => v as String),
        email: $checkedConvert('email', (v) => v as String),
        location: $checkedConvert('location', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$QuotationRecipientToJson(QuotationRecipient instance) =>
    <String, dynamic>{
      'name': instance.name,
      'phone': instance.phone,
      'email': instance.email,
      'location': instance.location,
    };
