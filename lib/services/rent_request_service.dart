import '../config/app_config.dart';
import '../models/rent_request_model.dart';
import 'api_service.dart';

class RentRequestService {
  final ApiService _api = ApiService();

  Future<Map<String, List<RentRequestModel>>> getRentRequests() async {
    final response = await _api.get(AppConfig.rentRequests);
    final data = response.data['data'];
    return {
      'sent': (data['sent'] as List)
          .map((e) => RentRequestModel.fromJson(e))
          .toList(),
      'received': (data['received'] as List)
          .map((e) => RentRequestModel.fromJson(e))
          .toList(),
    };
  }

  Future<RentRequestModel> getRentRequestById(String id) async {
    final response = await _api.get('${AppConfig.rentRequests}/$id');
    return RentRequestModel.fromJson(response.data);
  }

  Future<Map<String, dynamic>> createRentRequest({
    required int propertyId,
    required String checkInDate,
    required String checkOutDate,
    required String rentingType, // DAY or MONTH
  }) async {
    final response = await _api.post(
      AppConfig.rentRequests,
      data: {
        'property_id': propertyId,
        'check_in_date': checkInDate,
        'check_out_date': checkOutDate,
        'renting_type': rentingType,
      },
    );
    return response.data;
  }

  Future<Map<String, dynamic>> acceptRentRequest(String requestId) async {
    final response =
        await _api.post('${AppConfig.rentRequests}/$requestId/accept');
    return response.data;
  }

  Future<Map<String, dynamic>> rejectRentRequest(String requestId) async {
    final response =
        await _api.post('${AppConfig.rentRequests}/$requestId/reject');
    return response.data;
  }

  Future<Map<String, dynamic>> cancelRentRequest(String requestId) async {
    final response =
        await _api.post('${AppConfig.rentRequests}/$requestId/cancel');
    return response.data;
  }
}
