// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quotation_package_edit.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$QuotationPackageEditCWProxy {
  QuotationPackageEdit name(String name);

  QuotationPackageEdit offer(QuotationOffer offer);

  QuotationPackageEdit version(int version);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `QuotationPackageEdit(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// QuotationPackageEdit(...).copyWith(id: 12, name: "My name")
  /// ````
  QuotationPackageEdit call({String name, QuotationOffer offer, int version});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfQuotationPackageEdit.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfQuotationPackageEdit.copyWith.fieldName(...)`
class _$QuotationPackageEditCWProxyImpl
    implements _$QuotationPackageEditCWProxy {
  const _$QuotationPackageEditCWProxyImpl(this._value);

  final QuotationPackageEdit _value;

  @override
  QuotationPackageEdit name(String name) => this(name: name);

  @override
  QuotationPackageEdit offer(QuotationOffer offer) => this(offer: offer);

  @override
  QuotationPackageEdit version(int version) => this(version: version);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `QuotationPackageEdit(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// QuotationPackageEdit(...).copyWith(id: 12, name: "My name")
  /// ````
  QuotationPackageEdit call({
    Object? name = const $CopyWithPlaceholder(),
    Object? offer = const $CopyWithPlaceholder(),
    Object? version = const $CopyWithPlaceholder(),
  }) {
    return QuotationPackageEdit(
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

extension $QuotationPackageEditCopyWith on QuotationPackageEdit {
  /// Returns a callable class that can be used as follows: `instanceOfQuotationPackageEdit.copyWith(...)` or like so:`instanceOfQuotationPackageEdit.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$QuotationPackageEditCWProxy get copyWith =>
      _$QuotationPackageEditCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

QuotationPackageEdit _$QuotationPackageEditFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('QuotationPackageEdit', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['name', 'offer', 'version']);
  final val = QuotationPackageEdit(
    name: $checkedConvert('name', (v) => v as String),
    offer: $checkedConvert(
      'offer',
      (v) => QuotationOffer.fromJson(v as Map<String, dynamic>),
    ),
    version: $checkedConvert('version', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$QuotationPackageEditToJson(
  QuotationPackageEdit instance,
) => <String, dynamic>{
  'name': instance.name,
  'offer': instance.offer.toJson(),
  'version': instance.version,
};
