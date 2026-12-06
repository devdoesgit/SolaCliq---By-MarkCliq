//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/quotation_revision.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'quotation_detail.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class QuotationDetail {
  /// Returns a new [QuotationDetail] instance.
  QuotationDetail({
    required this.id,

    required this.reference,

    this.leadId,

    required this.revisions,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'reference', required: true, includeIfNull: false)
  final String reference;

  @JsonKey(name: r'lead_id', required: false, includeIfNull: false)
  final String? leadId;

  @JsonKey(name: r'revisions', required: true, includeIfNull: false)
  final List<QuotationRevision> revisions;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is QuotationDetail &&
            runtimeType == other.runtimeType &&
            equals(
              [id, reference, leadId, revisions],
              [other.id, other.reference, other.leadId, other.revisions],
            );
  }

  @override
  int get hashCode =>
      runtimeType.hashCode ^
      mapPropsToHashCode([id, reference, leadId, revisions]);

  factory QuotationDetail.fromJson(Map<String, dynamic> json) =>
      _$QuotationDetailFromJson(json);

  Map<String, dynamic> toJson() => _$QuotationDetailToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
