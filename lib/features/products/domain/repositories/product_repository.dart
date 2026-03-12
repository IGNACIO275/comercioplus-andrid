import 'dart:io';

import 'package:comercioplus/features/products/domain/entities/category.dart';
import 'package:comercioplus/features/products/domain/entities/product.dart';

abstract class IProductRepository {
  Future<List<Product>> getProducts();
  Future<List<Category>> getCategories();
  Future<void> createProduct(Product product, File? image);
  Future<Category> createCategory(Category category);
}
