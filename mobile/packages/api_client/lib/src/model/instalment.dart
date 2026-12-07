//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'instalment.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Instalment {
  /// Returns a new [Instalment] instance.
  Instalment({this.id, required this.label, this.detail, required this.amount});

  /// An instalment already on the project; left out, a new one.
  @JsonKey(name: r'id', required: false, includeIfNull: false)
  final String? id;

  @JsonKey(name: r'label', required: true, includeIfNull: false)
  final String label;

  /// When it falls due.
  @JsonKey(name: r'detail', required: false, includeIfNull: false)
  final String? detail;

  /// Amount in paise (₹1 = 100). Never a float.
  @JsonKey(name: r'amount', required: true, includeIfNull: false)
  final int amount;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Instalment &&
            runtimeType == other.runtimeType &&
            equals(
              [id, label, detail, amount],
              [other.id, other.label, other.detail, other.amount],
            );
  }

  @override
  int get hashCode =>
      runtimeType.hashCode ^ mapPropsToHashCode([id, label, detail, amount]);

  factory Instalment.fromJson(Map<String, dynamic> json) =>
      _$InstalmentFromJson(json);

  Map<String, dynamic> toJson() => _$InstalmentToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
