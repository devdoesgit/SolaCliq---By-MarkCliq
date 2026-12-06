//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/quotation_line.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'quotation_offer.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class QuotationOffer {
  /// Returns a new [QuotationOffer] instance.
  QuotationOffer({
    required this.items,

    required this.subsidy,

    required this.terms,
  });

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<QuotationLine> items;

  @JsonKey(name: r'subsidy', required: true, includeIfNull: false)
  final int subsidy;

  @JsonKey(name: r'terms', required: true, includeIfNull: false)
  final String terms;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is QuotationOffer &&
            runtimeType == other.runtimeType &&
            equals(
              [items, subsidy, terms],
              [other.items, other.subsidy, other.terms],
            );
  }

  @override
  int get hashCode =>
      runtimeType.hashCode ^ mapPropsToHashCode([items, subsidy, terms]);

  factory QuotationOffer.fromJson(Map<String, dynamic> json) =>
      _$QuotationOfferFromJson(json);

  Map<String, dynamic> toJson() => _$QuotationOfferToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
