//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'quotation_version.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class QuotationVersion {
  /// Returns a new [QuotationVersion] instance.
  QuotationVersion({required this.revision, required this.version});

  @JsonKey(name: r'revision', required: true, includeIfNull: false)
  final int revision;

  @JsonKey(name: r'version', required: true, includeIfNull: false)
  final int version;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is QuotationVersion &&
            runtimeType == other.runtimeType &&
            equals([revision, version], [other.revision, other.version]);
  }

  @override
  int get hashCode =>
      runtimeType.hashCode ^ mapPropsToHashCode([revision, version]);

  factory QuotationVersion.fromJson(Map<String, dynamic> json) =>
      _$QuotationVersionFromJson(json);

  Map<String, dynamic> toJson() => _$QuotationVersionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
