// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stage_list_set.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$StageListSetCWProxy {
  StageListSet stages(List<StageTemplateSet> stages);

  StageListSet version(int version);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `StageListSet(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// StageListSet(...).copyWith(id: 12, name: "My name")
  /// ````
  StageListSet call({List<StageTemplateSet> stages, int version});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfStageListSet.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfStageListSet.copyWith.fieldName(...)`
class _$StageListSetCWProxyImpl implements _$StageListSetCWProxy {
  const _$StageListSetCWProxyImpl(this._value);

  final StageListSet _value;

  @override
  StageListSet stages(List<StageTemplateSet> stages) => this(stages: stages);

  @override
  StageListSet version(int version) => this(version: version);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `StageListSet(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// StageListSet(...).copyWith(id: 12, name: "My name")
  /// ````
  StageListSet call({
    Object? stages = const $CopyWithPlaceholder(),
    Object? version = const $CopyWithPlaceholder(),
  }) {
    return StageListSet(
      stages: stages == const $CopyWithPlaceholder()
          ? _value.stages
          // ignore: cast_nullable_to_non_nullable
          : stages as List<StageTemplateSet>,
      version: version == const $CopyWithPlaceholder()
          ? _value.version
          // ignore: cast_nullable_to_non_nullable
          : version as int,
    );
  }
}

extension $StageListSetCopyWith on StageListSet {
  /// Returns a callable class that can be used as follows: `instanceOfStageListSet.copyWith(...)` or like so:`instanceOfStageListSet.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$StageListSetCWProxy get copyWith => _$StageListSetCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StageListSet _$StageListSetFromJson(Map<String, dynamic> json) =>
    $checkedCreate('StageListSet', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['stages', 'version']);
      final val = StageListSet(
        stages: $checkedConvert(
          'stages',
          (v) => (v as List<dynamic>)
              .map((e) => StageTemplateSet.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        version: $checkedConvert('version', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$StageListSetToJson(StageListSet instance) =>
    <String, dynamic>{
      'stages': instance.stages.map((e) => e.toJson()).toList(),
      'version': instance.version,
    };
