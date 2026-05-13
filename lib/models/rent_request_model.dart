class RentRequestModel {
  final String requestId;
  final int propertyId;
  final String renterId;
  final String rentingType; // DAY, MONTH
  final String requestState; // PENDING, ACCEPTED, REJECTED, CANCELLED, PAYMENT_PENDING, PAID
  final double totalPrice;
  final String checkInDate;
  final String checkOutDate;
  final String? paymentId;
  final DateTime? createdAt;
  final String? propertyName;
  final String? perspective; // SENT, RECEIVED
  final String? renterName;  // Joined from Users table

  RentRequestModel({
    required this.requestId,
    required this.propertyId,
    required this.renterId,
    required this.rentingType,
    required this.requestState,
    required this.totalPrice,
    required this.checkInDate,
    required this.checkOutDate,
    this.paymentId,
    this.createdAt,
    this.propertyName,
    this.perspective,
    this.renterName,
  });

  bool get isPending => requestState == 'PENDING';
  bool get isAccepted => requestState == 'ACCEPTED';
  bool get isRejected => requestState == 'REJECTED';
  bool get isCancelled => requestState == 'CANCELLED';
  bool get isPaid => requestState == 'PAID';
  bool get isSent => perspective == 'SENT';

  factory RentRequestModel.fromJson(Map<String, dynamic> json) {
    final firstName = json['renter_first_name']?.toString() ?? '';
    final secondName = json['renter_second_name']?.toString() ?? '';
    final joinedName = '$firstName $secondName'.trim();

    return RentRequestModel(
      requestId: json['request_id']?.toString() ?? '',
      propertyId: int.tryParse(json['property_id']?.toString() ?? '0') ?? 0,
      renterId: json['renter_id']?.toString() ?? '',
      rentingType: json['renting_type'] ?? 'DAY',
      requestState: json['request_state'] ?? 'PENDING',
      totalPrice: double.tryParse(json['total_price']?.toString() ?? '0') ?? 0,
      checkInDate: json['check_in_date'] ?? '',
      checkOutDate: json['check_out_date'] ?? '',
      paymentId: json['payment_id'],
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      propertyName: json['property_name'],
      perspective: json['perspective'],
      renterName: json['renter_name'] ?? (joinedName.isNotEmpty ? joinedName : null),
    );
  }
}
