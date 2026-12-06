// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quotation_offer.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$QuotationOfferCWProxy {
  QuotationOffer items(List<QuotationLine> items);

  QuotationOffer subsidy(int subsidy);

  QuotationOffer terms(String terms);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `QuotationOffer(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// QuotationOffer(...).copyWith(id: 12, name: "My name")
  /// ````
  QuotationOffer call({List<QuotationLine> items, int subsidy, String terms});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfQuotationOffer.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfQuotationOffer.copyWith.fieldName(...)`
class _$QuotationOfferCWProxyImpl implements _$QuotationOfferCWProxy {
  const _$QuotationOfferCWProxyImpl(this._value);

  final QuotationOffer _value;

  @override
  QuotationOffer items(List<QuotationLine> items) => this(items: items);

  @override
  QuotationOffer subsidy(int subsidy) => this(subsidy: subsidy);

  @override
  QuotationOffer terms(String terms) => this(terms: terms);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `QuotationOffer(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// QuotationOffer(...).copyWith(id: 12, name: "My name")
  /// ````
  QuotationOffer call({
    Object? items = const $CopyWithPlaceholder(),
    Object? subsidy = const $CopyWithPlaceholder(),
    Object? terms = const $CopyWithPlaceholder(),
  }) {
    return QuotationOffer(
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<QuotationLine>,
      subsidy: subsidy == const $CopyWithPlaceholder()
          ? _value.subsidy
          // ignore: cast_nullable_to_non_nullable
          : subsidy as int,
      terms: terms == const $CopyWithPlaceholder()
          ? _value.terms
          // ignore: cast_nullable_to_non_nullable
          : terms as String,
    );
  }
}

extension $QuotationOfferCopyWith on QuotationOffer {
  /// Returns a callable class that can be used as follows: `instanceOfQuotationOffer.copyWith(...)` or like so:`instanceOfQuotationOffer.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$QuotationOfferCWProxy get copyWith => _$QuotationOfferCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

QuotationOffer _$QuotationOfferFromJson(Map<String, dynamic> json) =>
    $checkedCreate('QuotationOffer', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items', 'subsidy', 'terms']);
      final val = QuotationOffer(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => QuotationLine.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        subsidy: $checkedConvert('subsidy', (v) => (v as num).toInt()),
        terms: $checkedConvert('terms', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$QuotationOfferToJson(QuotationOffer instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'subsidy': instance.subsidy,
      'terms': instance.terms,
    };
