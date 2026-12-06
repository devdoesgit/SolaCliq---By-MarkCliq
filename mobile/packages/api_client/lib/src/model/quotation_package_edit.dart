//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/quotation_offer.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'quotation_package_edit.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class QuotationPackageEdit {
  /// Returns a new [QuotationPackageEdit] instance.
  QuotationPackageEdit({
    required this.name,

    required this.offer,

    required this.version,
  });

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'offer', required: true, includeIfNull: false)
  final QuotationOffer offer;

  @JsonKey(name: r'version', required: true, includeIfNull: false)
  final int version;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is QuotationPackageEdit &&
            runtimeType == other.runtimeType &&
            equals(
              [name, offer, version],
              [other.name, other.offer, other.version],
            );
  }

  @override
  int get hashCode =>
      runtimeType.hashCode ^ mapPropsToHashCode([name, offer, version]);

  factory QuotationPackageEdit.fromJson(Map<String, dynamic> json) =>
      _$QuotationPackageEditFromJson(json);

  Map<String, dynamic> toJson() => _$QuotationPackageEditToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
