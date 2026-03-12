import 'package:flutter/foundation.dart';

/// Modelo que representa la configuración de la tienda, basado en el formulario de edición.
class StoreSettings {
  final String name;
  final String? category;
  final String? description;
  final String? city;
  final String? address;
  final String? currency;
  final bool isPublic;
  // Contact
  final String? telephone;
  final String? whatsapp;
  final String? email;
  final String? openingHours;

  // Design
  final String? logo;
  final String? coverImage;

  // Payments
  final bool? cash;
  final bool? transfer;
  final bool? mercadoPago;
  final bool? cashOnDelivery;


  StoreSettings({
    required this.name,
    this.category,
    this.description,
    this.city,
    this.address,
    this.currency,
    required this.isPublic,
    this.telephone,
    this.whatsapp,
    this.email,
    this.openingHours,
    this.logo,
    this.coverImage,
    this.cash,
    this.transfer,
    this.mercadoPago,
    this.cashOnDelivery,
  });

  /// Factory para crear una instancia de [StoreSettings] desde un mapa JSON proveniente de la API.
  factory StoreSettings.fromJson(Map<String, dynamic> json) {
    // Se busca el objeto de la tienda dentro de la respuesta, si no, se usa el objeto raíz.
    final data = json['store'] ?? json['data'] ?? json;

    if (data == null) {
      throw const FormatException('El JSON de configuración de la tienda es nulo.');
    }

    return StoreSettings(
      // El nombre es obligatorio.
      name: data['name'] as String? ?? 'Nombre no encontrado',
      category: data['category'] as String?,
      description: data['description'] as String?,
      city: data['city'] as String?,
      address: data['address'] as String?,
      currency: data['currency'] as String? ?? 'USD', // Moneda por defecto
      // El valor booleano puede venir como 0/1, por lo que se hace una verificación robusta.
      isPublic: data['is_public'] == true || data['is_public'] == 1,
      telephone: data['telephone'] as String?,
      whatsapp: data['whatsapp'] as String?,
      email: data['email'] as String?,
      openingHours: data['opening_hours'] as String?,
      logo: data['logo'] as String?,
      coverImage: data['cover_image'] as String?,
      cash: data['cash'] as bool?,
      transfer: data['transfer'] as bool?,
      mercadoPago: data['mercado_pago'] as bool?,
      cashOnDelivery: data['cash_on_delivery'] as bool?,
    );
  }

  /// Método para convertir una instancia de [StoreSettings] a un mapa JSON para enviar a la API.
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'category': category,
      'description': description,
      'city': city,
      'address': address,
      'currency': currency,
      'is_public': isPublic,
      'telephone': telephone,
      'whatsapp': whatsapp,
      'email': email,
      'opening_hours': openingHours,
      'logo': logo,
      'cover_image': coverImage,
      'cash': cash,
      'transfer': transfer,
      'mercado_pago': mercadoPago,
      'cash_on_delivery': cashOnDelivery,
    };
  }
}
