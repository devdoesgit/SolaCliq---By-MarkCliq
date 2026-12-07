//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/instalment.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'plan_set.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PlanSet {
  /// Returns a new [PlanSet] instance.
  PlanSet({
    required this.total,

    required this.subsidy,

    required this.instalments,
  });

  /// Amount in paise (₹1 = 100). Never a float.
  @JsonKey(name: r'total', required: true, includeIfNull: false)
  final int total;

  /// Amount in paise (₹1 = 100). Never a float.
  @JsonKey(name: r'subsidy', required: true, includeIfNull: false)
  final int subsidy;

  @JsonKey(name: r'instalments', required: true, includeIfNull: false)
  final List<Instalment> instalments;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is PlanSet &&
            runtimeType == other.runtimeType &&
            equals(
              [total, subsidy, instalments],
              [other.total, other.subsidy, other.instalments],
            );
  }

  @override
  int get hashCode =>
      runtimeType.hashCode ^ mapPropsToHashCode([total, subsidy, instalments]);

  factory PlanSet.fromJson(Map<String, dynamic> json) =>
      _$PlanSetFromJson(json);

  Map<String, dynamic> toJson() => _$PlanSetToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
