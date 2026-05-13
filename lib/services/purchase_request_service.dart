import '../config/app_config.dart';
import '../models/purchase_request_model.dart';
import 'api_service.dart';

class PurchaseRequestService {
  final ApiService _api = ApiService();

  Future<Map<String, dynamic>> sendPurchaseRequest({
    required int propertyId,
    String? message,
  }) async {
    final response = await _api.post(
      AppConfig.purchaseRequest,
      data: {
        'property_id': propertyId,
        if (message != null) 'message': message,
      },
    );
    return response.data;
  }

  Future<List<PurchaseRequestModel>> getMyRequests() async {
    final response = await _api.get('${AppConfig.purchaseRequest}/my');
    final List data = response.data is List ? response.data : response.data['data'] ?? [];
    return data.map((e) => PurchaseRequestModel.fromJson(e)).toList();
  }

  Future<List<PurchaseRequestModel>> getReceivedRequests() async {
    final response = await _api.get('${AppConfig.purchaseRequest}/received');
    final List data = response.data is List ? response.data : response.data['data'] ?? [];
    return data.map((e) => PurchaseRequestModel.fromJson(e)).toList();
  }

  Future<Map<String, dynamic>> updateRequestStatus(
    String requestId, {
    required String status, // ACCEPTED or REJECTED
  }) async {
    final response = await _api.put(
      '${AppConfig.purchaseRequest}/$requestId',
      data: {'status': status},
    );
    return response.data;
  }

  Future<Map<String, dynamic>> cancelRequest(String requestId) async {
    final response =
        await _api.put('${AppConfig.purchaseRequest}/$requestId/cancel');
    return response.data;
  }

  /// Marks a property as sold. Called by the seller after accepting a purchase request.
  Future<Map<String, dynamic>> markPropertyAsSold(int propertyId) async {
    final response = await _api.post(
      '${AppConfig.purchaseRequest}/property/$propertyId/sold',
    );
    return response.data;
  }
}
