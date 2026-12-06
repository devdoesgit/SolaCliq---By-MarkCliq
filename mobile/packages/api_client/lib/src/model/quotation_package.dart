//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/quotation_offer.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'quotation_package.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class QuotationPackage {
  /// Returns a new [QuotationPackage] instance.
  QuotationPackage({
    required this.id,

    required this.name,

    required this.offer,

    required this.version,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'offer', required: true, includeIfNull: false)
  final QuotationOffer offer;

  @JsonKey(name: r'version', required: true, includeIfNull: false)
  final int version;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is QuotationPackage &&
            runtimeType == other.runtimeType &&
            equals(
              [id, name, offer, version],
              [other.id, other.name, other.offer, other.version],
            );
  }

  @override
  int get hashCode =>
      runtimeType.hashCode ^ mapPropsToHashCode([id, name, offer, version]);

  factory QuotationPackage.fromJson(Map<String, dynamic> json) =>
      _$QuotationPackageFromJson(json);

  Map<String, dynamic> toJson() => _$QuotationPackageToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
