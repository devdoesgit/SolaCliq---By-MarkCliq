//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'quotation_line.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class QuotationLine {
  /// Returns a new [QuotationLine] instance.
  QuotationLine({
    required this.description,

    required this.quantity,

    required this.unitPrice,
  });

  @JsonKey(name: r'description', required: true, includeIfNull: false)
  final String description;

  @JsonKey(name: r'quantity', required: true, includeIfNull: false)
  final int quantity;

  @JsonKey(name: r'unit_price', required: true, includeIfNull: false)
  final int unitPrice;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is QuotationLine &&
            runtimeType == other.runtimeType &&
            equals(
              [description, quantity, unitPrice],
              [other.description, other.quantity, other.unitPrice],
            );
  }

  @override
  int get hashCode =>
      runtimeType.hashCode ^
      mapPropsToHashCode([description, quantity, unitPrice]);

  factory QuotationLine.fromJson(Map<String, dynamic> json) =>
      _$QuotationLineFromJson(json);

  Map<String, dynamic> toJson() => _$QuotationLineToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
