import '../config/app_config.dart';
import 'api_service.dart';

class PaymentService {
  final ApiService _api = ApiService();

  /// Gets a Kashier payment URL for an accepted rent request.
  /// [requestId] is the rent request ID.
  /// [redirect] is the URL Kashier redirects to after payment (can be any valid URL).
  Future<String> getPaymentLink({
    required String requestId,
    String redirect = 'https://estatehub.app/payment/complete',
  }) async {
    final response = await _api.post(
      AppConfig.payment,
      data: {
        'request_id': requestId,
        'redirect': redirect,
      },
    );
    final url = response.data['url'];
    if (url == null) throw Exception('No payment URL returned');
    return url.toString();
  }
}
