// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quotation_line.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$QuotationLineCWProxy {
  QuotationLine description(String description);

  QuotationLine quantity(int quantity);

  QuotationLine unitPrice(int unitPrice);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `QuotationLine(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// QuotationLine(...).copyWith(id: 12, name: "My name")
  /// ````
  QuotationLine call({String description, int quantity, int unitPrice});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfQuotationLine.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfQuotationLine.copyWith.fieldName(...)`
class _$QuotationLineCWProxyImpl implements _$QuotationLineCWProxy {
  const _$QuotationLineCWProxyImpl(this._value);

  final QuotationLine _value;

  @override
  QuotationLine description(String description) =>
      this(description: description);

  @override
  QuotationLine quantity(int quantity) => this(quantity: quantity);

  @override
  QuotationLine unitPrice(int unitPrice) => this(unitPrice: unitPrice);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `QuotationLine(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// QuotationLine(...).copyWith(id: 12, name: "My name")
  /// ````
  QuotationLine call({
    Object? description = const $CopyWithPlaceholder(),
    Object? quantity = const $CopyWithPlaceholder(),
    Object? unitPrice = const $CopyWithPlaceholder(),
  }) {
    return QuotationLine(
      description: description == const $CopyWithPlaceholder()
          ? _value.description
          // ignore: cast_nullable_to_non_nullable
          : description as String,
      quantity: quantity == const $CopyWithPlaceholder()
          ? _value.quantity
          // ignore: cast_nullable_to_non_nullable
          : quantity as int,
      unitPrice: unitPrice == const $CopyWithPlaceholder()
          ? _value.unitPrice
          // ignore: cast_nullable_to_non_nullable
          : unitPrice as int,
    );
  }
}

extension $QuotationLineCopyWith on QuotationLine {
  /// Returns a callable class that can be used as follows: `instanceOfQuotationLine.copyWith(...)` or like so:`instanceOfQuotationLine.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$QuotationLineCWProxy get copyWith => _$QuotationLineCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

QuotationLine _$QuotationLineFromJson(Map<String, dynamic> json) =>
    $checkedCreate('QuotationLine', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['description', 'quantity', 'unit_price'],
      );
      final val = QuotationLine(
        description: $checkedConvert('description', (v) => v as String),
        quantity: $checkedConvert('quantity', (v) => (v as num).toInt()),
        unitPrice: $checkedConvert('unit_price', (v) => (v as num).toInt()),
      );
      return val;
    }, fieldKeyMap: const {'unitPrice': 'unit_price'});

Map<String, dynamic> _$QuotationLineToJson(QuotationLine instance) =>
    <String, dynamic>{
      'description': instance.description,
      'quantity': instance.quantity,
      'unit_price': instance.unitPrice,
    };
