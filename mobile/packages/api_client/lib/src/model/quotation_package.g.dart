// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quotation_package.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$QuotationPackageCWProxy {
  QuotationPackage id(String id);

  QuotationPackage name(String name);

  QuotationPackage offer(QuotationOffer offer);

  QuotationPackage version(int version);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `QuotationPackage(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// QuotationPackage(...).copyWith(id: 12, name: "My name")
  /// ````
  QuotationPackage call({
    String id,
    String name,
    QuotationOffer offer,
    int version,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfQuotationPackage.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfQuotationPackage.copyWith.fieldName(...)`
class _$QuotationPackageCWProxyImpl implements _$QuotationPackageCWProxy {
  const _$QuotationPackageCWProxyImpl(this._value);

  final QuotationPackage _value;

  @override
  QuotationPackage id(String id) => this(id: id);

  @override
  QuotationPackage name(String name) => this(name: name);

  @override
  QuotationPackage offer(QuotationOffer offer) => this(offer: offer);

  @override
  QuotationPackage version(int version) => this(version: version);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `QuotationPackage(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// QuotationPackage(...).copyWith(id: 12, name: "My name")
  /// ````
  QuotationPackage call({
    Object? id = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? offer = const $CopyWithPlaceholder(),
    Object? version = const $CopyWithPlaceholder(),
  }) {
    return QuotationPackage(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      offer: offer == const $CopyWithPlaceholder()
          ? _value.offer
          // ignore: cast_nullable_to_non_nullable
          : offer as QuotationOffer,
      version: version == const $CopyWithPlaceholder()
          ? _value.version
          // ignore: cast_nullable_to_non_nullable
          : version as int,
    );
  }
}

extension $QuotationPackageCopyWith on QuotationPackage {
  /// Returns a callable class that can be used as follows: `instanceOfQuotationPackage.copyWith(...)` or like so:`instanceOfQuotationPackage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$QuotationPackageCWProxy get copyWith => _$QuotationPackageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

QuotationPackage _$QuotationPackageFromJson(Map<String, dynamic> json) =>
    $checkedCreate('QuotationPackage', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['id', 'name', 'offer', 'version']);
      final val = QuotationPackage(
        id: $checkedConvert('id', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        offer: $checkedConvert(
          'offer',
          (v) => QuotationOffer.fromJson(v as Map<String, dynamic>),
        ),
        version: $checkedConvert('version', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$QuotationPackageToJson(QuotationPackage instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'offer': instance.offer.toJson(),
      'version': instance.version,
    };
