// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quotation_page.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$QuotationPageCWProxy {
  QuotationPage items(List<QuotationSummary> items);

  QuotationPage page(PageInfo page);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `QuotationPage(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// QuotationPage(...).copyWith(id: 12, name: "My name")
  /// ````
  QuotationPage call({List<QuotationSummary> items, PageInfo page});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfQuotationPage.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfQuotationPage.copyWith.fieldName(...)`
class _$QuotationPageCWProxyImpl implements _$QuotationPageCWProxy {
  const _$QuotationPageCWProxyImpl(this._value);

  final QuotationPage _value;

  @override
  QuotationPage items(List<QuotationSummary> items) => this(items: items);

  @override
  QuotationPage page(PageInfo page) => this(page: page);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `QuotationPage(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// QuotationPage(...).copyWith(id: 12, name: "My name")
  /// ````
  QuotationPage call({
    Object? items = const $CopyWithPlaceholder(),
    Object? page = const $CopyWithPlaceholder(),
  }) {
    return QuotationPage(
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<QuotationSummary>,
      page: page == const $CopyWithPlaceholder()
          ? _value.page
          // ignore: cast_nullable_to_non_nullable
          : page as PageInfo,
    );
  }
}

extension $QuotationPageCopyWith on QuotationPage {
  /// Returns a callable class that can be used as follows: `instanceOfQuotationPage.copyWith(...)` or like so:`instanceOfQuotationPage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$QuotationPageCWProxy get copyWith => _$QuotationPageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

QuotationPage _$QuotationPageFromJson(Map<String, dynamic> json) =>
    $checkedCreate('QuotationPage', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items', 'page']);
      final val = QuotationPage(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => QuotationSummary.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        page: $checkedConvert(
          'page',
          (v) => PageInfo.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$QuotationPageToJson(QuotationPage instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'page': instance.page.toJson(),
    };
