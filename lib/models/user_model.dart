class UserModel {
  final String userId;
  final String firstName;
  final String secondName;
  final String email;
  final bool isOnline;
  final bool isVerified;
  final double balance;

  UserModel({
    required this.userId,
    required this.firstName,
    required this.secondName,
    required this.email,
    this.isOnline = false,
    this.isVerified = false,
    this.balance = 0.0,
  });

  String get fullName => '$firstName $secondName';

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userId: json['id'] ?? json['user_id'] ?? '',
      firstName: json['firstName'] ?? json['first_name'] ?? '',
      secondName: json['secondName'] ?? json['second_name'] ?? '',
      email: json['email'] ?? '',
      isOnline: json['is_online'] == true || json['is_online'] == 1,
      isVerified: json['is_verified'] == true || json['is_verified'] == 1,
      balance: double.tryParse(json['balance']?.toString() ?? '0') ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'firstName': firstName,
        'secondName': secondName,
        'email': email,
      };
}
