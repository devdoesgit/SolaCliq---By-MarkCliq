//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/quotation_draft.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'quotation_revision.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class QuotationRevision {
  /// Returns a new [QuotationRevision] instance.
  QuotationRevision({
    required this.revision,

    required this.version,

    this.issuedAt,

    required this.draft,

    required this.total,
  });

  @JsonKey(name: r'revision', required: true, includeIfNull: false)
  final int revision;

  @JsonKey(name: r'version', required: true, includeIfNull: false)
  final int version;

  @JsonKey(name: r'issued_at', required: false, includeIfNull: false)
  final DateTime? issuedAt;

  @JsonKey(name: r'draft', required: true, includeIfNull: false)
  final QuotationDraft draft;

  @JsonKey(name: r'total', required: true, includeIfNull: false)
  final int total;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is QuotationRevision &&
            runtimeType == other.runtimeType &&
            equals(
              [revision, version, issuedAt, draft, total],
              [
                other.revision,
                other.version,
                other.issuedAt,
                other.draft,
                other.total,
              ],
            );
  }

  @override
  int get hashCode =>
      runtimeType.hashCode ^
      mapPropsToHashCode([revision, version, issuedAt, draft, total]);

  factory QuotationRevision.fromJson(Map<String, dynamic> json) =>
      _$QuotationRevisionFromJson(json);

  Map<String, dynamic> toJson() => _$QuotationRevisionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
