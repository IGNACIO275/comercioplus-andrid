import 'dart:io';

import 'package:comercioplus/core/api/api_client.dart';
import 'package:comercioplus/features/products/domain/entities/category.dart';
import 'package:comercioplus/features/products/domain/entities/product.dart';
import 'package:dio/dio.dart';

// Abstract interface
abstract class IProductRemoteDataSource {
  Future<List<Product>> fetchProducts();
  Future<List<Category>> fetchCategories();
  Future<void> createProduct(Product product, File? image);
  Future<Category> createCategory(Category category);
}

// Concrete implementation
class ProductRemoteDataSource implements IProductRemoteDataSource {
  final ApiClient _apiClient;

  // *** CORRECTION ***
  // The constructor now REQUIRES an ApiClient. 
  // This enforces proper dependency injection and prevents the creation
  // of a "phantom" ApiClient without authentication.
  ProductRemoteDataSource({required ApiClient apiClient}) : _apiClient = apiClient;

  @override
  Future<List<Product>> fetchProducts() async {
    try {
      final response = await _apiClient.get('/products');
      // Ensure the response has data and it's in the expected paginated format
      if (response != null && response['data'] is List) {
        return (response['data'] as List).map((e) => Product.fromJson(e)).toList();
      } else {
        // Handle cases where data is not in the expected format
        print('Error: Unexpected product response format');
        return [];
      }
    } catch (e) {
      print('Error fetching products: $e');
      // Re-throw or handle the error as appropriate for your app
      rethrow;
    }
  }

  @override
  Future<List<Category>> fetchCategories() async {
    try {
      final response = await _apiClient.get('/categories');
      // Ensure the response is a list
      if (response is List) {
        return (response).map((e) => Category.fromJson(e)).toList();
      } else {
        print('Error: Unexpected category response format');
        return [];
      }
    } catch (e) {
      print('Error fetching categories: $e');
      rethrow;
    }
  }

  @override
  Future<void> createProduct(Product product, File? image) async {
    final Map<String, dynamic> productData = product.toJson();

    if (image != null) {
      String fileName = image.path.split('/').last;
      productData['image'] = await MultipartFile.fromFile(image.path, filename: fileName);
    }
    
    final formData = FormData.fromMap(productData);

    await _apiClient.post('/products', data: formData);
  }

  @override
  Future<Category> createCategory(Category category) async {
    final response = await _apiClient.post('/categories', data: category.toJson());
    return Category.fromJson(response['data']);
  }
}
