//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'quotation_summary.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class QuotationSummary {
  /// Returns a new [QuotationSummary] instance.
  QuotationSummary({
    required this.id,

    required this.reference,

    required this.recipient,

    required this.revision,

    required this.total,

    required this.issued,

    required this.createdAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'reference', required: true, includeIfNull: false)
  final String reference;

  @JsonKey(name: r'recipient', required: true, includeIfNull: false)
  final String recipient;

  @JsonKey(name: r'revision', required: true, includeIfNull: false)
  final int revision;

  @JsonKey(name: r'total', required: true, includeIfNull: false)
  final int total;

  @JsonKey(name: r'issued', required: true, includeIfNull: false)
  final bool issued;

  @JsonKey(name: r'created_at', required: true, includeIfNull: false)
  final DateTime createdAt;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is QuotationSummary &&
            runtimeType == other.runtimeType &&
            equals(
              [id, reference, recipient, revision, total, issued, createdAt],
              [
                other.id,
                other.reference,
                other.recipient,
                other.revision,
                other.total,
                other.issued,
                other.createdAt,
              ],
            );
  }

  @override
  int get hashCode =>
      runtimeType.hashCode ^
      mapPropsToHashCode([
        id,
        reference,
        recipient,
        revision,
        total,
        issued,
        createdAt,
      ]);

  factory QuotationSummary.fromJson(Map<String, dynamic> json) =>
      _$QuotationSummaryFromJson(json);

  Map<String, dynamic> toJson() => _$QuotationSummaryToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
