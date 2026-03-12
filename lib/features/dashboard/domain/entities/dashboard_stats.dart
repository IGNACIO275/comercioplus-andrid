
import 'package:equatable/equatable.dart';

class DashboardStats extends Equatable {
  final double salesToday;
  final int ordersToday;
  final int totalProducts;
  final int totalCustomers;
  final List<double> weeklyEarnings;

  const DashboardStats({
    required this.salesToday,
    required this.ordersToday,
    required this.totalProducts,
    required this.totalCustomers,
    required this.weeklyEarnings,
  });

  // Factory para crear una instancia desde un JSON
  // ¡MODIFICADO! Ahora mapea la respuesta de la API real.
  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      // La API devuelve 'ingresos', lo mapeamos a 'salesToday'.
      salesToday: (json['ingresos'] as num? ?? 0).toDouble(),

      // La API devuelve 'ventas_pagadas', lo mapeamos a 'ordersToday'.
      ordersToday: json['ventas_pagadas'] as int? ?? 0,

      // --- Datos NO disponibles en este endpoint de la API ---
      // Por ahora, les asignaremos un valor por defecto (0).
      totalProducts: 0,
      totalCustomers: 0,

      // El gráfico de ganancias semanales no tiene datos de este endpoint.
      // Mostraremos un gráfico plano por ahora.
      weeklyEarnings: List.filled(7, 0.0),
    );
  }

  // Método para crear una instancia "vacía" o inicial
  factory DashboardStats.initial() {
    return DashboardStats(
      salesToday: 0.0,
      ordersToday: 0,
      totalProducts: 0,
      totalCustomers: 0,
      weeklyEarnings: List.filled(7, 0.0),
    );
  }

  @override
  List<Object?> get props => [
        salesToday,
        ordersToday,
        totalProducts,
        totalCustomers,
        weeklyEarnings,
      ];
}
