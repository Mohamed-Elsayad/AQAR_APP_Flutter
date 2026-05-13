import 'package:dio/dio.dart';
import '../config/app_config.dart';
import '../models/property_model.dart';
import 'api_service.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart';

class PropertyService {
  final ApiService _api = ApiService();

  Future<List<PropertyModel>> getProperties({
    String? location,
    double? minPrice,
    double? maxPrice,
    double? minSize,
    double? maxSize,
    int? bedrooms,
    int? bathrooms,
  }) async {
    final response = await _api.get(
      AppConfig.property,
      queryParams: {
        if (location != null) 'location': location,
        if (minPrice != null) 'minPrice': minPrice,
        if (maxPrice != null) 'maxPrice': maxPrice,
        if (minSize != null) 'minSize': minSize,
        if (maxSize != null) 'maxSize': maxSize,
        if (bedrooms != null) 'bedrooms': bedrooms,
        if (bathrooms != null) 'bathrooms': bathrooms,
      },
    );
    final List data = response.data;
    return data.map((e) => PropertyModel.fromJson(e)).toList();
  }

  Future<PropertyModel> getPropertyById(int id) async {
    final response = await _api.get('${AppConfig.property}/$id');
    return PropertyModel.fromJson(response.data);
  }

  Future<List<PropertyModel>> getMyProperties() async {
    final response = await _api.get(AppConfig.myProperties);
    final List data = response.data;
    return data.map((e) => PropertyModel.fromJson(e)).toList();
  }

  Future<Map<String, dynamic>> addProperty({
    required String propertyName,
    required String propertyDesc,
    required String location,
    required String pricingUnit,
    required double priceValue,
    required String size,
    required int bedroomsNumber,
    required int bedsNumber,
    required int bathroomsNumber,
    required bool isFurnished,
    required String propertyType,
    required List<XFile> imageFiles,
    required List<XFile> proofFiles,
    double? latitude,
    double? longitude,
  }) async {
    final formData = FormData.fromMap({
      'propertyName': propertyName,
      'propertyDesc': propertyDesc,
      'location': location,
      'pricingUnit': pricingUnit,
      'priceValue': priceValue,
      'size': size,
      'bedroomsNumber': bedroomsNumber,
      'bedsNumber': bedsNumber,
      'bathroomsNumber': bathroomsNumber,
      'is_furnished': isFurnished,
      'property_type': propertyType,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      'images': [
        for (final file in imageFiles)
          kIsWeb
              ? MultipartFile.fromBytes(await file.readAsBytes(), filename: file.name)
              : await MultipartFile.fromFile(file.path, filename: file.name),
      ],
      'ownershipProof': [
        for (final file in proofFiles)
          kIsWeb
              ? MultipartFile.fromBytes(await file.readAsBytes(), filename: file.name)
              : await MultipartFile.fromFile(file.path, filename: file.name),
      ],
    });

    final response = await _api.postForm(AppConfig.property, formData: formData);
    return response.data;
  }

  Future<Map<String, dynamic>> editPropertyInfo(
    int id, {
    String? propertyName,
    String? propertyDesc,
    String? location,
    double? pricePerDay,
    String? size,
    int? bedroomsNumber,
    int? bedsNumber,
    int? bathroomsNumber,
    double? latitude,
    double? longitude,
  }) async {
    final response = await _api.put(
      '${AppConfig.property}/$id',
      data: {
        if (propertyName != null) 'propertyName': propertyName,
        if (propertyDesc != null) 'propertyDesc': propertyDesc,
        if (location != null) 'location': location,
        if (pricePerDay != null) 'pricePerDay': pricePerDay,
        if (size != null) 'size': size,
        if (bedroomsNumber != null) 'bedroomsNumber': bedroomsNumber,
        if (bedsNumber != null) 'bedsNumber': bedsNumber,
        if (bathroomsNumber != null) 'bathroomsNumber': bathroomsNumber,
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
      },
    );
    return response.data;
  }

  Future<Map<String, dynamic>> deleteProperty(int id) async {
    final response = await _api.delete('${AppConfig.property}/$id');
    return response.data;
  }
}
