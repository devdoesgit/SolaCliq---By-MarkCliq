// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_customer.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminCustomerCWProxy {
  AdminCustomer id(String id);

  AdminCustomer reference(String reference);

  AdminCustomer name(String name);

  AdminCustomer phone(String? phone);

  AdminCustomer place(String place);

  AdminCustomer systemKw(num? systemKw);

  AdminCustomer kycStatus(KycStatus kycStatus);

  AdminCustomer stage(AdminStage? stage);

  AdminCustomer agentName(String? agentName);

  AdminCustomer officeRegistrar(String? officeRegistrar);

  AdminCustomer advanceStatus(AdminPaymentStatus? advanceStatus);

  AdminCustomer commissionAmount(int? commissionAmount);

  AdminCustomer createdAt(DateTime createdAt);

  AdminCustomer email(String? email);

  AdminCustomer address(String address);

  AdminCustomer city(String? city);

  AdminCustomer pinCode(String? pinCode);

  AdminCustomer state(String? state);

  AdminCustomer discom(String? discom);

  AdminCustomer consumerNumber(String? consumerNumber);

  AdminCustomer sanctionedLoadKw(num? sanctionedLoadKw);

  AdminCustomer connectionType(ConnectionType? connectionType);

  AdminCustomer roof(RoofType? roof);

  AdminCustomer lat(num? lat);

  AdminCustomer lng(num? lng);

  AdminCustomer subsidyRequested(bool? subsidyRequested);

  AdminCustomer consentAt(DateTime? consentAt);

  AdminCustomer sourceLeadId(String? sourceLeadId);

  AdminCustomer suggestedSubsidy(int suggestedSubsidy);

  AdminCustomer rejectedNote(String? rejectedNote);

  AdminCustomer handedOverOn(String? handedOverOn);

  AdminCustomer documents(List<AdminDocument> documents);

  AdminCustomer price(AdminPrice? price);

  AdminCustomer payments(List<AdminPayment> payments);

  AdminCustomer commission(AdminCommission? commission);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AdminCustomer(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AdminCustomer(...).copyWith(id: 12, name: "My name")
  /// ````
  AdminCustomer call({
    String id,
    String reference,
    String name,
    String? phone,
    String place,
    num? systemKw,
    KycStatus kycStatus,
    AdminStage? stage,
    String? agentName,
    String? officeRegistrar,
    AdminPaymentStatus? advanceStatus,
    int? commissionAmount,
    DateTime createdAt,
    String? email,
    String address,
    String? city,
    String? pinCode,
    String? state,
    String? discom,
    String? consumerNumber,
    num? sanctionedLoadKw,
    ConnectionType? connectionType,
    RoofType? roof,
    num? lat,
    num? lng,
    bool? subsidyRequested,
    DateTime? consentAt,
    String? sourceLeadId,
    int suggestedSubsidy,
    String? rejectedNote,
    String? handedOverOn,
    List<AdminDocument> documents,
    AdminPrice? price,
    List<AdminPayment> payments,
    AdminCommission? commission,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAdminCustomer.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAdminCustomer.copyWith.fieldName(...)`
class _$AdminCustomerCWProxyImpl implements _$AdminCustomerCWProxy {
  const _$AdminCustomerCWProxyImpl(this._value);

  final AdminCustomer _value;

  @override
  AdminCustomer id(String id) => this(id: id);

  @override
  AdminCustomer reference(String reference) => this(reference: reference);

  @override
  AdminCustomer name(String name) => this(name: name);

  @override
  AdminCustomer phone(String? phone) => this(phone: phone);

  @override
  AdminCustomer place(String place) => this(place: place);

  @override
  AdminCustomer systemKw(num? systemKw) => this(systemKw: systemKw);

  @override
  AdminCustomer kycStatus(KycStatus kycStatus) => this(kycStatus: kycStatus);

  @override
  AdminCustomer stage(AdminStage? stage) => this(stage: stage);

  @override
  AdminCustomer agentName(String? agentName) => this(agentName: agentName);

  @override
  AdminCustomer officeRegistrar(String? officeRegistrar) =>
      this(officeRegistrar: officeRegistrar);

  @override
  AdminCustomer advanceStatus(AdminPaymentStatus? advanceStatus) =>
      this(advanceStatus: advanceStatus);

  @override
  AdminCustomer commissionAmount(int? commissionAmount) =>
      this(commissionAmount: commissionAmount);

  @override
  AdminCustomer createdAt(DateTime createdAt) => this(createdAt: createdAt);

  @override
  AdminCustomer email(String? email) => this(email: email);

  @override
  AdminCustomer address(String address) => this(address: address);

  @override
  AdminCustomer city(String? city) => this(city: city);

  @override
  AdminCustomer pinCode(String? pinCode) => this(pinCode: pinCode);

  @override
  AdminCustomer state(String? state) => this(state: state);

  @override
  AdminCustomer discom(String? discom) => this(discom: discom);

  @override
  AdminCustomer consumerNumber(String? consumerNumber) =>
      this(consumerNumber: consumerNumber);

  @override
  AdminCustomer sanctionedLoadKw(num? sanctionedLoadKw) =>
      this(sanctionedLoadKw: sanctionedLoadKw);

  @override
  AdminCustomer connectionType(ConnectionType? connectionType) =>
      this(connectionType: connectionType);

  @override
  AdminCustomer roof(RoofType? roof) => this(roof: roof);

  @override
  AdminCustomer lat(num? lat) => this(lat: lat);

  @override
  AdminCustomer lng(num? lng) => this(lng: lng);

  @override
  AdminCustomer subsidyRequested(bool? subsidyRequested) =>
      this(subsidyRequested: subsidyRequested);

  @override
  AdminCustomer consentAt(DateTime? consentAt) => this(consentAt: consentAt);

  @override
  AdminCustomer sourceLeadId(String? sourceLeadId) =>
      this(sourceLeadId: sourceLeadId);

  @override
  AdminCustomer suggestedSubsidy(int suggestedSubsidy) =>
      this(suggestedSubsidy: suggestedSubsidy);

  @override
  AdminCustomer rejectedNote(String? rejectedNote) =>
      this(rejectedNote: rejectedNote);

  @override
  AdminCustomer handedOverOn(String? handedOverOn) =>
      this(handedOverOn: handedOverOn);

  @override
  AdminCustomer documents(List<AdminDocument> documents) =>
      this(documents: documents);

  @override
  AdminCustomer price(AdminPrice? price) => this(price: price);

  @override
  AdminCustomer payments(List<AdminPayment> payments) =>
      this(payments: payments);

  @override
  AdminCustomer commission(AdminCommission? commission) =>
      this(commission: commission);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AdminCustomer(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AdminCustomer(...).copyWith(id: 12, name: "My name")
  /// ````
  AdminCustomer call({
    Object? id = const $CopyWithPlaceholder(),
    Object? reference = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? phone = const $CopyWithPlaceholder(),
    Object? place = const $CopyWithPlaceholder(),
    Object? systemKw = const $CopyWithPlaceholder(),
    Object? kycStatus = const $CopyWithPlaceholder(),
    Object? stage = const $CopyWithPlaceholder(),
    Object? agentName = const $CopyWithPlaceholder(),
    Object? officeRegistrar = const $CopyWithPlaceholder(),
    Object? advanceStatus = const $CopyWithPlaceholder(),
    Object? commissionAmount = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
    Object? email = const $CopyWithPlaceholder(),
    Object? address = const $CopyWithPlaceholder(),
    Object? city = const $CopyWithPlaceholder(),
    Object? pinCode = const $CopyWithPlaceholder(),
    Object? state = const $CopyWithPlaceholder(),
    Object? discom = const $CopyWithPlaceholder(),
    Object? consumerNumber = const $CopyWithPlaceholder(),
    Object? sanctionedLoadKw = const $CopyWithPlaceholder(),
    Object? connectionType = const $CopyWithPlaceholder(),
    Object? roof = const $CopyWithPlaceholder(),
    Object? lat = const $CopyWithPlaceholder(),
    Object? lng = const $CopyWithPlaceholder(),
    Object? subsidyRequested = const $CopyWithPlaceholder(),
    Object? consentAt = const $CopyWithPlaceholder(),
    Object? sourceLeadId = const $CopyWithPlaceholder(),
    Object? suggestedSubsidy = const $CopyWithPlaceholder(),
    Object? rejectedNote = const $CopyWithPlaceholder(),
    Object? handedOverOn = const $CopyWithPlaceholder(),
    Object? documents = const $CopyWithPlaceholder(),
    Object? price = const $CopyWithPlaceholder(),
    Object? payments = const $CopyWithPlaceholder(),
    Object? commission = const $CopyWithPlaceholder(),
  }) {
    return AdminCustomer(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      reference: reference == const $CopyWithPlaceholder()
          ? _value.reference
          // ignore: cast_nullable_to_non_nullable
          : reference as String,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      phone: phone == const $CopyWithPlaceholder()
          ? _value.phone
          // ignore: cast_nullable_to_non_nullable
          : phone as String?,
      place: place == const $CopyWithPlaceholder()
          ? _value.place
          // ignore: cast_nullable_to_non_nullable
          : place as String,
      systemKw: systemKw == const $CopyWithPlaceholder()
          ? _value.systemKw
          // ignore: cast_nullable_to_non_nullable
          : systemKw as num?,
      kycStatus: kycStatus == const $CopyWithPlaceholder()
          ? _value.kycStatus
          // ignore: cast_nullable_to_non_nullable
          : kycStatus as KycStatus,
      stage: stage == const $CopyWithPlaceholder()
          ? _value.stage
          // ignore: cast_nullable_to_non_nullable
          : stage as AdminStage?,
      agentName: agentName == const $CopyWithPlaceholder()
          ? _value.agentName
          // ignore: cast_nullable_to_non_nullable
          : agentName as String?,
      officeRegistrar: officeRegistrar == const $CopyWithPlaceholder()
          ? _value.officeRegistrar
          // ignore: cast_nullable_to_non_nullable
          : officeRegistrar as String?,
      advanceStatus: advanceStatus == const $CopyWithPlaceholder()
          ? _value.advanceStatus
          // ignore: cast_nullable_to_non_nullable
          : advanceStatus as AdminPaymentStatus?,
      commissionAmount: commissionAmount == const $CopyWithPlaceholder()
          ? _value.commissionAmount
          // ignore: cast_nullable_to_non_nullable
          : commissionAmount as int?,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
      email: email == const $CopyWithPlaceholder()
          ? _value.email
          // ignore: cast_nullable_to_non_nullable
          : email as String?,
      address: address == const $CopyWithPlaceholder()
          ? _value.address
          // ignore: cast_nullable_to_non_nullable
          : address as String,
      city: city == const $CopyWithPlaceholder()
          ? _value.city
          // ignore: cast_nullable_to_non_nullable
          : city as String?,
      pinCode: pinCode == const $CopyWithPlaceholder()
          ? _value.pinCode
          // ignore: cast_nullable_to_non_nullable
          : pinCode as String?,
      state: state == const $CopyWithPlaceholder()
          ? _value.state
          // ignore: cast_nullable_to_non_nullable
          : state as String?,
      discom: discom == const $CopyWithPlaceholder()
          ? _value.discom
          // ignore: cast_nullable_to_non_nullable
          : discom as String?,
      consumerNumber: consumerNumber == const $CopyWithPlaceholder()
          ? _value.consumerNumber
          // ignore: cast_nullable_to_non_nullable
          : consumerNumber as String?,
      sanctionedLoadKw: sanctionedLoadKw == const $CopyWithPlaceholder()
          ? _value.sanctionedLoadKw
          // ignore: cast_nullable_to_non_nullable
          : sanctionedLoadKw as num?,
      connectionType: connectionType == const $CopyWithPlaceholder()
          ? _value.connectionType
          // ignore: cast_nullable_to_non_nullable
          : connectionType as ConnectionType?,
      roof: roof == const $CopyWithPlaceholder()
          ? _value.roof
          // ignore: cast_nullable_to_non_nullable
          : roof as RoofType?,
      lat: lat == const $CopyWithPlaceholder()
          ? _value.lat
          // ignore: cast_nullable_to_non_nullable
          : lat as num?,
      lng: lng == const $CopyWithPlaceholder()
          ? _value.lng
          // ignore: cast_nullable_to_non_nullable
          : lng as num?,
      subsidyRequested: subsidyRequested == const $CopyWithPlaceholder()
          ? _value.subsidyRequested
          // ignore: cast_nullable_to_non_nullable
          : subsidyRequested as bool?,
      consentAt: consentAt == const $CopyWithPlaceholder()
          ? _value.consentAt
          // ignore: cast_nullable_to_non_nullable
          : consentAt as DateTime?,
      sourceLeadId: sourceLeadId == const $CopyWithPlaceholder()
          ? _value.sourceLeadId
          // ignore: cast_nullable_to_non_nullable
          : sourceLeadId as String?,
      suggestedSubsidy: suggestedSubsidy == const $CopyWithPlaceholder()
          ? _value.suggestedSubsidy
          // ignore: cast_nullable_to_non_nullable
          : suggestedSubsidy as int,
      rejectedNote: rejectedNote == const $CopyWithPlaceholder()
          ? _value.rejectedNote
          // ignore: cast_nullable_to_non_nullable
          : rejectedNote as String?,
      handedOverOn: handedOverOn == const $CopyWithPlaceholder()
          ? _value.handedOverOn
          // ignore: cast_nullable_to_non_nullable
          : handedOverOn as String?,
      documents: documents == const $CopyWithPlaceholder()
          ? _value.documents
          // ignore: cast_nullable_to_non_nullable
          : documents as List<AdminDocument>,
      price: price == const $CopyWithPlaceholder()
          ? _value.price
          // ignore: cast_nullable_to_non_nullable
          : price as AdminPrice?,
      payments: payments == const $CopyWithPlaceholder()
          ? _value.payments
          // ignore: cast_nullable_to_non_nullable
          : payments as List<AdminPayment>,
      commission: commission == const $CopyWithPlaceholder()
          ? _value.commission
          // ignore: cast_nullable_to_non_nullable
          : commission as AdminCommission?,
    );
  }
}

extension $AdminCustomerCopyWith on AdminCustomer {
  /// Returns a callable class that can be used as follows: `instanceOfAdminCustomer.copyWith(...)` or like so:`instanceOfAdminCustomer.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminCustomerCWProxy get copyWith => _$AdminCustomerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminCustomer _$AdminCustomerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'AdminCustomer',
  json,
  ($checkedConvert) {
    $checkKeys(
      json,
      requiredKeys: const [
        'id',
        'reference',
        'name',
        'place',
        'kyc_status',
        'created_at',
        'address',
        'suggested_subsidy',
        'documents',
        'payments',
      ],
    );
    final val = AdminCustomer(
      id: $checkedConvert('id', (v) => v as String),
      reference: $checkedConvert('reference', (v) => v as String),
      name: $checkedConvert('name', (v) => v as String),
      phone: $checkedConvert('phone', (v) => v as String?),
      place: $checkedConvert('place', (v) => v as String),
      systemKw: $checkedConvert('system_kw', (v) => v as num?),
      kycStatus: $checkedConvert(
        'kyc_status',
        (v) => $enumDecode(_$KycStatusEnumMap, v),
      ),
      stage: $checkedConvert(
        'stage',
        (v) =>
            v == null ? null : AdminStage.fromJson(v as Map<String, dynamic>),
      ),
      agentName: $checkedConvert('agent_name', (v) => v as String?),
      officeRegistrar: $checkedConvert('office_registrar', (v) => v as String?),
      advanceStatus: $checkedConvert(
        'advance_status',
        (v) => $enumDecodeNullable(_$AdminPaymentStatusEnumMap, v),
      ),
      commissionAmount: $checkedConvert(
        'commission_amount',
        (v) => (v as num?)?.toInt(),
      ),
      createdAt: $checkedConvert(
        'created_at',
        (v) => DateTime.parse(v as String),
      ),
      email: $checkedConvert('email', (v) => v as String?),
      address: $checkedConvert('address', (v) => v as String),
      city: $checkedConvert('city', (v) => v as String?),
      pinCode: $checkedConvert('pin_code', (v) => v as String?),
      state: $checkedConvert('state', (v) => v as String?),
      discom: $checkedConvert('discom', (v) => v as String?),
      consumerNumber: $checkedConvert('consumer_number', (v) => v as String?),
      sanctionedLoadKw: $checkedConvert('sanctioned_load_kw', (v) => v as num?),
      connectionType: $checkedConvert(
        'connection_type',
        (v) => $enumDecodeNullable(_$ConnectionTypeEnumMap, v),
      ),
      roof: $checkedConvert(
        'roof',
        (v) => $enumDecodeNullable(_$RoofTypeEnumMap, v),
      ),
      lat: $checkedConvert('lat', (v) => v as num?),
      lng: $checkedConvert('lng', (v) => v as num?),
      subsidyRequested: $checkedConvert('subsidy_requested', (v) => v as bool?),
      consentAt: $checkedConvert(
        'consent_at',
        (v) => v == null ? null : DateTime.parse(v as String),
      ),
      sourceLeadId: $checkedConvert('source_lead_id', (v) => v as String?),
      suggestedSubsidy: $checkedConvert(
        'suggested_subsidy',
        (v) => (v as num).toInt(),
      ),
      rejectedNote: $checkedConvert('rejected_note', (v) => v as String?),
      handedOverOn: $checkedConvert('handed_over_on', (v) => v as String?),
      documents: $checkedConvert(
        'documents',
        (v) => (v as List<dynamic>)
            .map((e) => AdminDocument.fromJson(e as Map<String, dynamic>))
            .toList(),
      ),
      price: $checkedConvert(
        'price',
        (v) =>
            v == null ? null : AdminPrice.fromJson(v as Map<String, dynamic>),
      ),
      payments: $checkedConvert(
        'payments',
        (v) => (v as List<dynamic>)
            .map((e) => AdminPayment.fromJson(e as Map<String, dynamic>))
            .toList(),
      ),
      commission: $checkedConvert(
        'commission',
        (v) => v == null
            ? null
            : AdminCommission.fromJson(v as Map<String, dynamic>),
      ),
    );
    return val;
  },
  fieldKeyMap: const {
    'systemKw': 'system_kw',
    'kycStatus': 'kyc_status',
    'agentName': 'agent_name',
    'officeRegistrar': 'office_registrar',
    'advanceStatus': 'advance_status',
    'commissionAmount': 'commission_amount',
    'createdAt': 'created_at',
    'pinCode': 'pin_code',
    'consumerNumber': 'consumer_number',
    'sanctionedLoadKw': 'sanctioned_load_kw',
    'connectionType': 'connection_type',
    'subsidyRequested': 'subsidy_requested',
    'consentAt': 'consent_at',
    'sourceLeadId': 'source_lead_id',
    'suggestedSubsidy': 'suggested_subsidy',
    'rejectedNote': 'rejected_note',
    'handedOverOn': 'handed_over_on',
  },
);

Map<String, dynamic> _$AdminCustomerToJson(AdminCustomer instance) =>
    <String, dynamic>{
      'id': instance.id,
      'reference': instance.reference,
      'name': instance.name,
      'phone': ?instance.phone,
      'place': instance.place,
      'system_kw': ?instance.systemKw,
      'kyc_status': _$KycStatusEnumMap[instance.kycStatus]!,
      'stage': ?instance.stage?.toJson(),
      'agent_name': ?instance.agentName,
      'office_registrar': ?instance.officeRegistrar,
      'advance_status': ?_$AdminPaymentStatusEnumMap[instance.advanceStatus],
      'commission_amount': ?instance.commissionAmount,
      'created_at': instance.createdAt.toIso8601String(),
      'email': ?instance.email,
      'address': instance.address,
      'city': ?instance.city,
      'pin_code': ?instance.pinCode,
      'state': ?instance.state,
      'discom': ?instance.discom,
      'consumer_number': ?instance.consumerNumber,
      'sanctioned_load_kw': ?instance.sanctionedLoadKw,
      'connection_type': ?_$ConnectionTypeEnumMap[instance.connectionType],
      'roof': ?_$RoofTypeEnumMap[instance.roof],
      'lat': ?instance.lat,
      'lng': ?instance.lng,
      'subsidy_requested': ?instance.subsidyRequested,
      'consent_at': ?instance.consentAt?.toIso8601String(),
      'source_lead_id': ?instance.sourceLeadId,
      'suggested_subsidy': instance.suggestedSubsidy,
      'rejected_note': ?instance.rejectedNote,
      'handed_over_on': ?instance.handedOverOn,
      'documents': instance.documents.map((e) => e.toJson()).toList(),
      'price': ?instance.price?.toJson(),
      'payments': instance.payments.map((e) => e.toJson()).toList(),
      'commission': ?instance.commission?.toJson(),
    };

const _$KycStatusEnumMap = {
  KycStatus.inReview: 'in_review',
  KycStatus.needsFix: 'needs_fix',
  KycStatus.approved: 'approved',
  KycStatus.rejected: 'rejected',
};

const _$AdminPaymentStatusEnumMap = {
  AdminPaymentStatus.due: 'due',
  AdminPaymentStatus.claimed: 'claimed',
  AdminPaymentStatus.paid: 'paid',
  AdminPaymentStatus.later: 'later',
};

const _$ConnectionTypeEnumMap = {
  ConnectionType.residential: 'residential',
  ConnectionType.commercial: 'commercial',
  ConnectionType.industrial: 'industrial',
};

const _$RoofTypeEnumMap = {
  RoofType.rcc: 'rcc',
  RoofType.tinShed: 'tin_shed',
  RoofType.other: 'other',
};
