import 'dart:io';

import 'package:comercioplus/features/products/domain/entities/category.dart';
import 'package:comercioplus/features/products/domain/entities/product.dart';
import 'package:comercioplus/features/products/domain/repositories/product_repository.dart';
import 'package:flutter/material.dart';

class ProductProvider with ChangeNotifier {
  final IProductRepository _productRepository;

  ProductProvider({required IProductRepository productRepository})
      : _productRepository = productRepository;

  // State management
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  // Products data
  List<Product> _products = [];
  List<Product> get products => _products;

  // Categories data
  List<Category> _categories = [];
  List<Category> get categories => _categories;

  // Search query
  String _searchQuery = '';
  String get searchQuery => _searchQuery; // Getter for the search query
  set searchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  List<Product> get filteredProducts {
    if (_searchQuery.isEmpty) {
      return _products;
    }
    final query = _searchQuery.toLowerCase();
    return _products.where((product) {
      final categoryName = _categories
          .firstWhere((cat) => cat.id == product.categoryId, orElse: () => Category(id: 'N/A', name: 'N/A', description: ''))
          .name
          .toLowerCase();

      return product.name.toLowerCase().contains(query) || 
             categoryName.contains(query) ||
             (product.id?.toLowerCase().contains(query) ?? false) || // Search by ID
             (product.barcode?.toLowerCase().contains(query) ?? false);
    }).toList();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? message) {
    _error = message;
    notifyListeners();
  }

  Future<void> fetchProducts() async {
    _setLoading(true);
    _setError(null);
    try {
      _products = await _productRepository.getProducts();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> fetchCategories() async {
    _setError(null);
    try {
      _categories = await _productRepository.getCategories();
    } catch (e) {
      _setError(e.toString());
    } finally {
      notifyListeners();
    }
  }

  Future<void> createProduct(Product product, File? imageFile) async {
    _setLoading(true);
    _setError(null);
    try {
      await _productRepository.createProduct(product, imageFile);
      await fetchProducts(); 
    } catch (e) {
      _setError(e.toString());
      rethrow; 
    } finally {
      _setLoading(false);
    }
  }

  Future<Category> createCategory(Category category) async {
    _setError(null);
    try {
      final newCategory = await _productRepository.createCategory(category);
      await fetchCategories(); 
      return newCategory;
    } catch (e) {
      _setError(e.toString());
      rethrow; 
    }
  }
}
