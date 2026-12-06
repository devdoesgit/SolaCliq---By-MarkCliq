// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quotation_version.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$QuotationVersionCWProxy {
  QuotationVersion revision(int revision);

  QuotationVersion version(int version);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `QuotationVersion(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// QuotationVersion(...).copyWith(id: 12, name: "My name")
  /// ````
  QuotationVersion call({int revision, int version});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfQuotationVersion.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfQuotationVersion.copyWith.fieldName(...)`
class _$QuotationVersionCWProxyImpl implements _$QuotationVersionCWProxy {
  const _$QuotationVersionCWProxyImpl(this._value);

  final QuotationVersion _value;

  @override
  QuotationVersion revision(int revision) => this(revision: revision);

  @override
  QuotationVersion version(int version) => this(version: version);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `QuotationVersion(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// QuotationVersion(...).copyWith(id: 12, name: "My name")
  /// ````
  QuotationVersion call({
    Object? revision = const $CopyWithPlaceholder(),
    Object? version = const $CopyWithPlaceholder(),
  }) {
    return QuotationVersion(
      revision: revision == const $CopyWithPlaceholder()
          ? _value.revision
          // ignore: cast_nullable_to_non_nullable
          : revision as int,
      version: version == const $CopyWithPlaceholder()
          ? _value.version
          // ignore: cast_nullable_to_non_nullable
          : version as int,
    );
  }
}

extension $QuotationVersionCopyWith on QuotationVersion {
  /// Returns a callable class that can be used as follows: `instanceOfQuotationVersion.copyWith(...)` or like so:`instanceOfQuotationVersion.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$QuotationVersionCWProxy get copyWith => _$QuotationVersionCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

QuotationVersion _$QuotationVersionFromJson(Map<String, dynamic> json) =>
    $checkedCreate('QuotationVersion', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['revision', 'version']);
      final val = QuotationVersion(
        revision: $checkedConvert('revision', (v) => (v as num).toInt()),
        version: $checkedConvert('version', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$QuotationVersionToJson(QuotationVersion instance) =>
    <String, dynamic>{
      'revision': instance.revision,
      'version': instance.version,
    };
