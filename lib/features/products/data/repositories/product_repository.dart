import 'dart:io';

import 'package:comercioplus/features/products/data/datasources/product_remote_data_source.dart';
import 'package:comercioplus/features/products/domain/entities/category.dart';
import 'package:comercioplus/features/products/domain/entities/product.dart';
import 'package:comercioplus/features/products/domain/repositories/product_repository.dart';

class ProductRepository implements IProductRepository {
  final IProductRemoteDataSource remoteDataSource;

  // *** CORRECTION ***
  // The constructor now REQUIRES a remoteDataSource. 
  // This ensures that the repository cannot be created with a default (and now broken)
  // data source, enforcing a clean dependency chain.
  ProductRepository({required this.remoteDataSource});

  @override
  Future<List<Product>> getProducts() {
    // Delegates the call to the remote data source
    return remoteDataSource.fetchProducts();
  }

  @override
  Future<void> createProduct(Product product, File? image) {
    // Delegates the call to the remote data source
    return remoteDataSource.createProduct(product, image);
  }
  
  @override
  Future<List<Category>> getCategories() {
    // Delegates the call to the remote data source
    return remoteDataSource.fetchCategories();
  }

  @override
  Future<Category> createCategory(Category category) {
    // Delegates the call to the remote data source
    return remoteDataSource.createCategory(category);
  }
}
