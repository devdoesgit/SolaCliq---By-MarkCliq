//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/quotation_offer.dart';
import 'package:api_client/src/model/quotation_recipient.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'quotation_create.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class QuotationCreate {
  /// Returns a new [QuotationCreate] instance.
  QuotationCreate({
    this.leadId,

    this.recipient,

    required this.offer,

    required this.validUntil,
  });

  @JsonKey(name: r'lead_id', required: false, includeIfNull: false)
  final String? leadId;

  @JsonKey(name: r'recipient', required: false, includeIfNull: false)
  final QuotationRecipient? recipient;

  @JsonKey(name: r'offer', required: true, includeIfNull: false)
  final QuotationOffer offer;

  @JsonKey(name: r'valid_until', required: true, includeIfNull: false)
  final String validUntil;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is QuotationCreate &&
            runtimeType == other.runtimeType &&
            equals(
              [leadId, recipient, offer, validUntil],
              [other.leadId, other.recipient, other.offer, other.validUntil],
            );
  }

  @override
  int get hashCode =>
      runtimeType.hashCode ^
      mapPropsToHashCode([leadId, recipient, offer, validUntil]);

  factory QuotationCreate.fromJson(Map<String, dynamic> json) =>
      _$QuotationCreateFromJson(json);

  Map<String, dynamic> toJson() => _$QuotationCreateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
