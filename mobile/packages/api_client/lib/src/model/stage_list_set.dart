//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/stage_template_set.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'stage_list_set.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class StageListSet {
  /// Returns a new [StageListSet] instance.
  StageListSet({required this.stages, required this.version});

  /// The whole list, in order.
  @JsonKey(name: r'stages', required: true, includeIfNull: false)
  final List<StageTemplateSet> stages;

  /// The `version` of the list this was edited from.
  // minimum: 0
  @JsonKey(name: r'version', required: true, includeIfNull: false)
  final int version;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is StageListSet &&
            runtimeType == other.runtimeType &&
            equals([stages, version], [other.stages, other.version]);
  }

  @override
  int get hashCode =>
      runtimeType.hashCode ^ mapPropsToHashCode([stages, version]);

  factory StageListSet.fromJson(Map<String, dynamic> json) =>
      _$StageListSetFromJson(json);

  Map<String, dynamic> toJson() => _$StageListSetToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
