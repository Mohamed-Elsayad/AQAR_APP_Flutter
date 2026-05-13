class AppConfig {
  // Base URL from the plan
  static const String baseUrl = 'https://d989-156-211-73-231.ngrok-free.app';

  // Image base URL (for uploaded property images)
  static String imageUrl(String path) => '$baseUrl/$path';

  // Auth
  static const String signUp = '/auth/signup';
  static const String login = '/auth/login';
  static const String verifyOtp = '/auth/verify-otp';
  static const String requestOtp = '/auth/request-otp';
  static const String profile = '/auth/profile';
  static const String logout = '/auth/logout';
  static const String requestReset = '/auth/request-reset';
  static const String resetPassword = '/auth/reset-password';

  // Property
  static const String property = '/property';
  static const String myProperties = '/property/my-properties';

  // Favorites
  static const String favorites = '/favorites';
  static String favoriteItem(String id) => '/favorites/$id';
  static const String compareFavorites = '/favorites/compare';

  // Rent Requests
  static const String rentRequests = '/rent-requests';
  static String rentRequestDetails(String id) => '/rent-requests/$id';
  static String acceptRent(String id) => '/rent-requests/$id/accept';
  static String rejectRent(String id) => '/rent-requests/$id/reject';
  static String cancelRent(String id) => '/rent-requests/$id/cancel';

  // Purchase Requests
  static const String purchaseRequest = '/purchase-request';
  static const String myPurchaseRequests = '/purchase-request/my';
  static const String receivedPurchaseRequests = '/purchase-request/received';
  static String updatePurchaseRequest(String id) => '/purchase-request/$id';
  static String cancelPurchaseRequest(String id) => '/purchase-request/$id/cancel';
  static String markAsSold(int propertyId) => '/purchase-request/property/$propertyId/sold';

  // Chat
  static const String chatSend = '/chat/send';
  static const String chatInbox = '/chat/inbox';
  static String chatHistory(String chatId) => '/chat/history/$chatId';
  static String chatRead(String chatId) => '/chat/read/$chatId';

  // Notifications
  static const String notifications = '/api/notification';
  static String notificationDetails(String id) => '/api/notification/$id';

  // Payments
  static const String payment = '/api/payment';
  static const String withdrawal = '/api/payment/request-withdrawal';
}
