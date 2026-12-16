import 'dart:io';

import 'package:flutter/material.dart';

import '../models/item_model.dart';
import '../services/item_service.dart';
import '../services/notification_service.dart';
import '../utils/error_message.dart';

class ItemViewModel extends ChangeNotifier {
  static const double defaultMaxPrice = 500000;

  List<ItemModel> _catalogItems = [];
  List<ItemModel> _myItems = [];
  bool _isLoading = false;
  String _errorMessage = '';

  String _searchQuery = '';
  String _selectedCategory = 'Semua Kategori';
  String _selectedType = 'Semua Transaksi';
  double _minPrice = 0;
  double _maxPrice = defaultMaxPrice;

  List<ItemModel> get catalogItems => _catalogItems;
  List<ItemModel> get myItems => _myItems;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  String get selectedType => _selectedType;
  double get minPrice => _minPrice;
  double get maxPrice => _maxPrice;

  Future<T> _runTask<T>(
    Future<T> Function() action, {
    required T fallback,
  }) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();
    try {
      return await action();
    } catch (e) {
      _errorMessage = errorMessageOf(e);
      return fallback;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadCatalogSilent() async {
    final items = await ItemService.getCatalog(
      search: _searchQuery,
      category: _selectedCategory,
      type: _selectedType,
      minPrice: _minPrice,
      maxPrice: _maxPrice,
    );
    _catalogItems = items.where(_matchesFilter).toList();
  }

  Future<void> _loadMyItemsSilent() async {
    _myItems = await ItemService.getMyItems();
    NotificationService.checkStaleListings(_myItems);
  }

  Future<void> fetchCatalog() =>
      _runTask<void>(_loadCatalogSilent, fallback: null);

  Future<void> fetchMyItems() =>
      _runTask<void>(_loadMyItemsSilent, fallback: null);

  bool _matchesFilter(ItemModel item) {
    if (_selectedCategory != 'Semua Kategori' &&
        item.category != _selectedCategory) {
      return false;
    }

    if (_selectedType == 'Jual (COD Tunai)' && item.listingType != 'Jual') {
      return false;
    }
    if (_selectedType == 'Hibah (Rp0 Gratis)' && item.listingType != 'Hibah') {
      return false;
    }
    if (_selectedType == 'Terbuka Barter' && !item.isBarterOpen) {
      return false;
    }

    if (_searchQuery.trim().isNotEmpty) {
      final q = _searchQuery.trim().toLowerCase();
      final matchTitle = item.title.toLowerCase().contains(q);
      final matchDesc = item.description.toLowerCase().contains(q);
      if (!matchTitle && !matchDesc) return false;
    }

    if (item.listingType == 'Hibah') return true;

    if (_maxPrice < defaultMaxPrice && item.price > _maxPrice) {
      return false;
    }
    return item.price >= _minPrice;
  }

  void updateFilter({
    String? query,
    String? category,
    String? type,
    double? min,
    double? max,
  }) {
    if (query != null) _searchQuery = query;
    if (category != null) _selectedCategory = category;
    if (type != null) _selectedType = type;
    if (min != null) _minPrice = min;
    if (max != null) _maxPrice = max;
    fetchCatalog();
  }

  void resetFilter({String category = 'Semua Kategori'}) {
    _searchQuery = '';
    _selectedCategory = category;
    _selectedType = 'Semua Transaksi';
    _minPrice = 0;
    _maxPrice = defaultMaxPrice;
    fetchCatalog();
  }

  Future<bool> addListing(Map<String, dynamic> data, List<File> images) {
    return _runTask<bool>(() async {
      final success = await ItemService.createListing(data, images);
      if (success) {
        await _loadCatalogSilent();
        await _loadMyItemsSilent();
      }
      return success;
    }, fallback: false);
  }

  Future<bool> changeItemStatus(String id, String newStatus) {
    return _runTask<bool>(() async {
      if (newStatus == 'Archived') {
        await ItemService.archiveListing(id);
      } else if (newStatus == 'Available') {
        await ItemService.activateListing(id);
      }
      await _loadMyItemsSilent();
      await _loadCatalogSilent();
      return true;
    }, fallback: false);
  }

  Future<bool> deleteMyItem(String id) {
    return _runTask<bool>(() async {
      await ItemService.deleteListing(id);
      await _loadMyItemsSilent();
      await _loadCatalogSilent();
      return true;
    }, fallback: false);
  }

  Future<bool> updateListing(
    String id,
    Map<String, dynamic> data,
    List<File> images,
  ) {
    return _runTask<bool>(() async {
      final success = await ItemService.updateListing(id, data, images);
      if (success) {
        await _loadCatalogSilent();
        await _loadMyItemsSilent();
      }
      return success;
    }, fallback: false);
  }
}
