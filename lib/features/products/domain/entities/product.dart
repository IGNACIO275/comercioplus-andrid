
import 'package:flutter/foundation.dart';

// A robust utility function to safely parse dynamic values into double.
double _parseDouble(dynamic value) {
  if (value == null) return 0.0;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}

// A robust utility function to safely parse dynamic values into int.
int _parseInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

class Product {
  final String? id;
  final String name;
  final String? slug;
  final String? categoryId;
  final String status;
  final String? barcodeType;
  final String? barcode;
  final double price;
  final int stock;
  final String? description;
  final String? imageUrl;

  Product({
    this.id,
    required this.name,
    this.slug,
    this.categoryId,
    required this.status,
    this.barcodeType,
    this.barcode,
    required this.price,
    required this.stock,
    this.description,
    this.imageUrl,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id']?.toString(),
      name: json['name'] as String,
      slug: json['slug'] as String?,
      categoryId: json['category_id']?.toString(),
      status: json['status'] as String,
      barcodeType: json['barcode_type'] as String?,
      barcode: json['barcode'] as String?,
      // Use robust parsing for numeric fields
      price: _parseDouble(json['price']),
      stock: _parseInt(json['stock']),
      description: json['description'] as String?,
      imageUrl: json['image_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
      'category_id': categoryId,
      'status': status,
      'barcode_type': barcodeType,
      'barcode': barcode,
      'price': price,
      'stock': stock,
      'description': description,
      'image_url': imageUrl,
    };
  }
}
