// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quotation_edit.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$QuotationEditCWProxy {
  QuotationEdit revision(int revision);

  QuotationEdit version(int version);

  QuotationEdit draft(QuotationDraft draft);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `QuotationEdit(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// QuotationEdit(...).copyWith(id: 12, name: "My name")
  /// ````
  QuotationEdit call({int revision, int version, QuotationDraft draft});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfQuotationEdit.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfQuotationEdit.copyWith.fieldName(...)`
class _$QuotationEditCWProxyImpl implements _$QuotationEditCWProxy {
  const _$QuotationEditCWProxyImpl(this._value);

  final QuotationEdit _value;

  @override
  QuotationEdit revision(int revision) => this(revision: revision);

  @override
  QuotationEdit version(int version) => this(version: version);

  @override
  QuotationEdit draft(QuotationDraft draft) => this(draft: draft);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `QuotationEdit(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// QuotationEdit(...).copyWith(id: 12, name: "My name")
  /// ````
  QuotationEdit call({
    Object? revision = const $CopyWithPlaceholder(),
    Object? version = const $CopyWithPlaceholder(),
    Object? draft = const $CopyWithPlaceholder(),
  }) {
    return QuotationEdit(
      revision: revision == const $CopyWithPlaceholder()
          ? _value.revision
          // ignore: cast_nullable_to_non_nullable
          : revision as int,
      version: version == const $CopyWithPlaceholder()
          ? _value.version
          // ignore: cast_nullable_to_non_nullable
          : version as int,
      draft: draft == const $CopyWithPlaceholder()
          ? _value.draft
          // ignore: cast_nullable_to_non_nullable
          : draft as QuotationDraft,
    );
  }
}

extension $QuotationEditCopyWith on QuotationEdit {
  /// Returns a callable class that can be used as follows: `instanceOfQuotationEdit.copyWith(...)` or like so:`instanceOfQuotationEdit.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$QuotationEditCWProxy get copyWith => _$QuotationEditCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

QuotationEdit _$QuotationEditFromJson(Map<String, dynamic> json) =>
    $checkedCreate('QuotationEdit', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['revision', 'version', 'draft']);
      final val = QuotationEdit(
        revision: $checkedConvert('revision', (v) => (v as num).toInt()),
        version: $checkedConvert('version', (v) => (v as num).toInt()),
        draft: $checkedConvert(
          'draft',
          (v) => QuotationDraft.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$QuotationEditToJson(QuotationEdit instance) =>
    <String, dynamic>{
      'revision': instance.revision,
      'version': instance.version,
      'draft': instance.draft.toJson(),
    };
