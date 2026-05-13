import '../config/app_config.dart';
import '../models/property_model.dart';
import 'api_service.dart';

class FavoriteService {
  final ApiService _api = ApiService();

  Future<List<PropertyModel>> getFavorites() async {
    final response = await _api.get(AppConfig.favorites);
    final List data = response.data is List ? response.data : response.data['favorites'] ?? [];
    return data.map((e) => PropertyModel.fromJson(e)).toList();
  }

  Future<Map<String, dynamic>> addToFavorites(int propertyId) async {
    final response = await _api.post('${AppConfig.favorites}/$propertyId');
    return response.data;
  }

  Future<Map<String, dynamic>> removeFromFavorites(int propertyId) async {
    final response = await _api.delete('${AppConfig.favorites}/$propertyId');
    return response.data;
  }
}
