//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/quotation_draft.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'quotation_edit.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class QuotationEdit {
  /// Returns a new [QuotationEdit] instance.
  QuotationEdit({
    required this.revision,

    required this.version,

    required this.draft,
  });

  @JsonKey(name: r'revision', required: true, includeIfNull: false)
  final int revision;

  @JsonKey(name: r'version', required: true, includeIfNull: false)
  final int version;

  @JsonKey(name: r'draft', required: true, includeIfNull: false)
  final QuotationDraft draft;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is QuotationEdit &&
            runtimeType == other.runtimeType &&
            equals(
              [revision, version, draft],
              [other.revision, other.version, other.draft],
            );
  }

  @override
  int get hashCode =>
      runtimeType.hashCode ^ mapPropsToHashCode([revision, version, draft]);

  factory QuotationEdit.fromJson(Map<String, dynamic> json) =>
      _$QuotationEditFromJson(json);

  Map<String, dynamic> toJson() => _$QuotationEditToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
