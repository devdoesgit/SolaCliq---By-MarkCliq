//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'quotation_recipient.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class QuotationRecipient {
  /// Returns a new [QuotationRecipient] instance.
  QuotationRecipient({
    required this.name,

    required this.phone,

    required this.email,

    required this.location,
  });

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'phone', required: true, includeIfNull: false)
  final String phone;

  @JsonKey(name: r'email', required: true, includeIfNull: false)
  final String email;

  @JsonKey(name: r'location', required: true, includeIfNull: false)
  final String location;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is QuotationRecipient &&
            runtimeType == other.runtimeType &&
            equals(
              [name, phone, email, location],
              [other.name, other.phone, other.email, other.location],
            );
  }

  @override
  int get hashCode =>
      runtimeType.hashCode ^ mapPropsToHashCode([name, phone, email, location]);

  factory QuotationRecipient.fromJson(Map<String, dynamic> json) =>
      _$QuotationRecipientFromJson(json);

  Map<String, dynamic> toJson() => _$QuotationRecipientToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
