class PropertyModel {
  final int propertyId;
  final String ownerId;
  final String propertyName;
  final String propertyDesc;
  final String location;
  final double? latitude;
  final double? longitude;
  final String pricingUnit; // DAY, MONTH, YEAR
  final double priceValue;
  final double pricePerDay;
  final String size;
  final int bedroomsNo;
  final int bedsNo;
  final int bathroomsNo;
  final List<String> images;
  final List<String> ownershipProofs;
  final bool isFurnished;
  final String propertyType; // for_sale, for_rent
  final bool isVerified;
  final bool isAvailable;
  final String? listingStatus;
  final double? rate;

  // Owner info (from joined query)
  final String? ownerFirstName;
  final String? ownerSecondName;
  final String? ownerEmail;

  PropertyModel({
    required this.propertyId,
    required this.ownerId,
    required this.propertyName,
    required this.propertyDesc,
    required this.location,
    this.latitude,
    this.longitude,
    required this.pricingUnit,
    required this.priceValue,
    required this.pricePerDay,
    required this.size,
    required this.bedroomsNo,
    required this.bedsNo,
    required this.bathroomsNo,
    required this.images,
    required this.ownershipProofs,
    this.isFurnished = false,
    this.propertyType = 'for_rent',
    this.isVerified = false,
    this.isAvailable = true,
    this.listingStatus,
    this.rate,
    this.ownerFirstName,
    this.ownerSecondName,
    this.ownerEmail,
  });

  String get ownerName =>
      (ownerFirstName != null && ownerSecondName != null)
          ? '$ownerFirstName $ownerSecondName'
          : 'Unknown Owner';

  bool get isForRent => propertyType == 'for_rent';
  bool get isForSale => propertyType == 'for_sale';

  String get displayPrice {
    if (pricingUnit == 'DAY') return '\$${priceValue.toStringAsFixed(0)}/day';
    if (pricingUnit == 'MONTH') return '\$${priceValue.toStringAsFixed(0)}/month';
    if (pricingUnit == 'YEAR') return '\$${priceValue.toStringAsFixed(0)}/year';
    return '\$${priceValue.toStringAsFixed(0)}';
  }

  String? get firstImage => images.isNotEmpty ? images[0] : null;

  factory PropertyModel.fromJson(Map<String, dynamic> json) {
    List<String> parseImages(dynamic raw) {
      if (raw == null) return [];
      if (raw is List) return raw.map((e) => e.toString()).toList();
      return [];
    }

    return PropertyModel(
      propertyId: json['property_id'] ?? 0,
      ownerId: json['owner_id'] ?? '',
      propertyName: json['property_name'] ?? '',
      propertyDesc: json['property_desc'] ?? '',
      location: json['location'] ?? '',
      latitude: double.tryParse(json['latitude']?.toString() ?? ''),
      longitude: double.tryParse(json['longitude']?.toString() ?? ''),
      pricingUnit: json['pricing_unit'] ?? 'DAY',
      priceValue: double.tryParse(json['price_value']?.toString() ?? '0') ?? 0,
      pricePerDay: double.tryParse(json['price_per_day']?.toString() ?? '0') ?? 0,
      size: json['size']?.toString() ?? '',
      bedroomsNo: int.tryParse(json['bedrooms_no']?.toString() ?? '0') ?? 0,
      bedsNo: int.tryParse(json['beds_no']?.toString() ?? '0') ?? 0,
      bathroomsNo: int.tryParse(json['bathrooms_no']?.toString() ?? '0') ?? 0,
      images: parseImages(json['images']),
      ownershipProofs: parseImages(json['ownership_proofs']),
      isFurnished: json['is_furnished'] == true || json['is_furnished'] == 1,
      propertyType: json['property_type'] ?? 'for_rent',
      isVerified: json['is_verified'] == true || json['is_verified'] == 1,
      isAvailable: json['is_available'] != false && json['is_available'] != 0,
      listingStatus: json['listing_status'],
      rate: double.tryParse(json['rate']?.toString() ?? ''),
      ownerFirstName: json['owner_first_name'],
      ownerSecondName: json['owner_second_name'],
      ownerEmail: json['owner_email'],
    );
  }
}
