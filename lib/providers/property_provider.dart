import 'package:flutter/material.dart';
import '../models/property_model.dart';
import '../services/property_service.dart';
import '../services/favorite_service.dart';

class PropertyProvider extends ChangeNotifier {
  final PropertyService _propertyService = PropertyService();
  final FavoriteService _favoriteService = FavoriteService();

  List<PropertyModel> _properties = [];
  List<PropertyModel> _myProperties = [];
  List<PropertyModel> _favorites = [];
  PropertyModel? _selectedProperty;

  bool _loading = false;
  bool _myPropsLoading = false;
  bool _favLoading = false;
  String? _error;

  List<PropertyModel> get properties => _properties;
  List<PropertyModel> get myProperties => _myProperties;
  List<PropertyModel> get favorites => _favorites;
  PropertyModel? get selectedProperty => _selectedProperty;
  bool get loading => _loading;
  bool get myPropsLoading => _myPropsLoading;
  bool get favLoading => _favLoading;
  String? get error => _error;

  Future<void> fetchProperties({
    String? location,
    double? minPrice,
    double? maxPrice,
    int? bedrooms,
    int? bathrooms,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _properties = await _propertyService.getProperties(
        location: location,
        minPrice: minPrice,
        maxPrice: maxPrice,
        bedrooms: bedrooms,
        bathrooms: bathrooms,
      );
    } catch (e) {
      _error = _extractError(e);
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> fetchPropertyById(int id) async {
    _loading = true;
    notifyListeners();
    try {
      _selectedProperty = await _propertyService.getPropertyById(id);
    } catch (e) {
      _error = _extractError(e);
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> fetchMyProperties() async {
    _myPropsLoading = true;
    notifyListeners();
    try {
      _myProperties = await _propertyService.getMyProperties();
    } catch (e) {
      _error = _extractError(e);
    }
    _myPropsLoading = false;
    notifyListeners();
  }

  Future<void> fetchFavorites() async {
    _favLoading = true;
    notifyListeners();
    try {
      _favorites = await _favoriteService.getFavorites();
    } catch (e) {
      _error = _extractError(e);
    }
    _favLoading = false;
    notifyListeners();
  }

  Future<bool> toggleFavorite(int propertyId) async {
    final isFav = _favorites.any((p) => p.propertyId == propertyId);
    try {
      if (isFav) {
        await _favoriteService.removeFromFavorites(propertyId);
        _favorites.removeWhere((p) => p.propertyId == propertyId);
      } else {
        await _favoriteService.addToFavorites(propertyId);
        await fetchFavorites();
      }
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  bool isFavorite(int propertyId) {
    return _favorites.any((p) => p.propertyId == propertyId);
  }

  Future<bool> deleteProperty(int id) async {
    try {
      await _propertyService.deleteProperty(id);
      _myProperties.removeWhere((p) => p.propertyId == id);
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  String _extractError(dynamic e) {
    try {
      final data = (e as dynamic).response?.data;
      if (data is Map) return data['msg'] ?? 'An error occurred';
    } catch (_) {}
    return e.toString();
  }
}
