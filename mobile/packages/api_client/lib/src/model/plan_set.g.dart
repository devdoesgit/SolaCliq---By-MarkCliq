// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'plan_set.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PlanSetCWProxy {
  PlanSet total(int total);

  PlanSet subsidy(int subsidy);

  PlanSet instalments(List<Instalment> instalments);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PlanSet(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PlanSet(...).copyWith(id: 12, name: "My name")
  /// ````
  PlanSet call({int total, int subsidy, List<Instalment> instalments});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfPlanSet.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfPlanSet.copyWith.fieldName(...)`
class _$PlanSetCWProxyImpl implements _$PlanSetCWProxy {
  const _$PlanSetCWProxyImpl(this._value);

  final PlanSet _value;

  @override
  PlanSet total(int total) => this(total: total);

  @override
  PlanSet subsidy(int subsidy) => this(subsidy: subsidy);

  @override
  PlanSet instalments(List<Instalment> instalments) =>
      this(instalments: instalments);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PlanSet(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PlanSet(...).copyWith(id: 12, name: "My name")
  /// ````
  PlanSet call({
    Object? total = const $CopyWithPlaceholder(),
    Object? subsidy = const $CopyWithPlaceholder(),
    Object? instalments = const $CopyWithPlaceholder(),
  }) {
    return PlanSet(
      total: total == const $CopyWithPlaceholder()
          ? _value.total
          // ignore: cast_nullable_to_non_nullable
          : total as int,
      subsidy: subsidy == const $CopyWithPlaceholder()
          ? _value.subsidy
          // ignore: cast_nullable_to_non_nullable
          : subsidy as int,
      instalments: instalments == const $CopyWithPlaceholder()
          ? _value.instalments
          // ignore: cast_nullable_to_non_nullable
          : instalments as List<Instalment>,
    );
  }
}

extension $PlanSetCopyWith on PlanSet {
  /// Returns a callable class that can be used as follows: `instanceOfPlanSet.copyWith(...)` or like so:`instanceOfPlanSet.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PlanSetCWProxy get copyWith => _$PlanSetCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlanSet _$PlanSetFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PlanSet', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['total', 'subsidy', 'instalments']);
      final val = PlanSet(
        total: $checkedConvert('total', (v) => (v as num).toInt()),
        subsidy: $checkedConvert('subsidy', (v) => (v as num).toInt()),
        instalments: $checkedConvert(
          'instalments',
          (v) => (v as List<dynamic>)
              .map((e) => Instalment.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$PlanSetToJson(PlanSet instance) => <String, dynamic>{
  'total': instance.total,
  'subsidy': instance.subsidy,
  'instalments': instance.instalments.map((e) => e.toJson()).toList(),
};
