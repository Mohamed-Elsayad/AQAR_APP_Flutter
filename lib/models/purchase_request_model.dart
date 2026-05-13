class PurchaseRequestModel {
  final String requestId;
  final int propertyId;
  final String buyerId;
  final String ownerId;
  final String? message;
  final String status; // PENDING, ACCEPTED, REJECTED, CANCELLED
  final bool contactUnlocked;
  final DateTime? createdAt;

  // Joined fields
  final String? propertyName;
  final String? buyerName;
  final String? ownerName;
  final String? buyerEmail;

  PurchaseRequestModel({
    required this.requestId,
    required this.propertyId,
    required this.buyerId,
    required this.ownerId,
    this.message,
    required this.status,
    this.contactUnlocked = false,
    this.createdAt,
    this.propertyName,
    this.buyerName,
    this.ownerName,
    this.buyerEmail,
  });

  bool get isPending => status == 'PENDING';
  bool get isAccepted => status == 'ACCEPTED';

  factory PurchaseRequestModel.fromJson(Map<String, dynamic> json) {
    return PurchaseRequestModel(
      requestId: json['request_id']?.toString() ?? '',
      propertyId: int.tryParse(json['property_id']?.toString() ?? '0') ?? 0,
      buyerId: json['buyer_id']?.toString() ?? '',
      ownerId: json['owner_id']?.toString() ?? '',
      message: json['message'],
      status: json['status'] ?? 'PENDING',
      contactUnlocked:
          json['contact_unlocked'] == true || json['contact_unlocked'] == 1,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      propertyName: json['property_name'],
      // API returns first_name + second_name separately; combine them
      buyerName: json['buyer_name'] ??
          _joinName(json['buyer_first_name'], json['buyer_second_name']),
      ownerName: json['owner_name'] ??
          _joinName(json['owner_first_name'], json['owner_second_name']),
      buyerEmail: json['buyer_email'],
    );
  }

  static String? _joinName(dynamic first, dynamic second) {
    if (first == null && second == null) return null;
    return '${first ?? ''} ${second ?? ''}'.trim();
  }
}
