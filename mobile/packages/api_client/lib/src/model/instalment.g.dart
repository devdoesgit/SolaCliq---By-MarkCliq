// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'instalment.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$InstalmentCWProxy {
  Instalment id(String? id);

  Instalment label(String label);

  Instalment detail(String? detail);

  Instalment amount(int amount);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Instalment(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Instalment(...).copyWith(id: 12, name: "My name")
  /// ````
  Instalment call({String? id, String label, String? detail, int amount});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfInstalment.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfInstalment.copyWith.fieldName(...)`
class _$InstalmentCWProxyImpl implements _$InstalmentCWProxy {
  const _$InstalmentCWProxyImpl(this._value);

  final Instalment _value;

  @override
  Instalment id(String? id) => this(id: id);

  @override
  Instalment label(String label) => this(label: label);

  @override
  Instalment detail(String? detail) => this(detail: detail);

  @override
  Instalment amount(int amount) => this(amount: amount);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Instalment(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Instalment(...).copyWith(id: 12, name: "My name")
  /// ````
  Instalment call({
    Object? id = const $CopyWithPlaceholder(),
    Object? label = const $CopyWithPlaceholder(),
    Object? detail = const $CopyWithPlaceholder(),
    Object? amount = const $CopyWithPlaceholder(),
  }) {
    return Instalment(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String?,
      label: label == const $CopyWithPlaceholder()
          ? _value.label
          // ignore: cast_nullable_to_non_nullable
          : label as String,
      detail: detail == const $CopyWithPlaceholder()
          ? _value.detail
          // ignore: cast_nullable_to_non_nullable
          : detail as String?,
      amount: amount == const $CopyWithPlaceholder()
          ? _value.amount
          // ignore: cast_nullable_to_non_nullable
          : amount as int,
    );
  }
}

extension $InstalmentCopyWith on Instalment {
  /// Returns a callable class that can be used as follows: `instanceOfInstalment.copyWith(...)` or like so:`instanceOfInstalment.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$InstalmentCWProxy get copyWith => _$InstalmentCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Instalment _$InstalmentFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Instalment', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['label', 'amount']);
      final val = Instalment(
        id: $checkedConvert('id', (v) => v as String?),
        label: $checkedConvert('label', (v) => v as String),
        detail: $checkedConvert('detail', (v) => v as String?),
        amount: $checkedConvert('amount', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$InstalmentToJson(Instalment instance) =>
    <String, dynamic>{
      'id': ?instance.id,
      'label': instance.label,
      'detail': ?instance.detail,
      'amount': instance.amount,
    };
