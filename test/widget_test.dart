
// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:comercioplus/core/api/api_client.dart';
import 'package:comercioplus/core/auth/token_storage.dart';
import 'package:comercioplus/features/auth/presentation/providers/auth_provider.dart';
import 'package:comercioplus/features/dashboard/data/datasources/dashboard_remote_data_source.dart';
import 'package:comercioplus/features/dashboard/data/repositories/dashboard_repository_impl.dart';
import 'package:comercioplus/features/dashboard/presentation/providers/dashboard_provider.dart';
import 'package:comercioplus/features/products/data/datasources/product_remote_data_source.dart';
import 'package:comercioplus/features/products/data/repositories/product_repository.dart';
import 'package:comercioplus/features/products/presentation/providers/product_provider.dart';
import 'package:comercioplus/features/store_settings/presentation/providers/store_settings_provider.dart';
import 'package:comercioplus/router/app_router.dart';
import 'package:comercioplus/shared/providers/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:comercioplus/main.dart';
import 'package:provider/provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() {
  // Este test asegura que la app compile y muestre la pantalla de login por defecto.
  testWidgets('App smoke test - Muestra la página de login', (WidgetTester tester) async {
    // Debemos cargar el archivo .env para que el ApiClient (y los providers) funcionen.
    await dotenv.load(fileName: ".env");

    // --- CONFIGURACIÓN DE DEPENDENCIAS (VERSIÓN FINAL, CORREGIDA Y HUMILDE) ---

    // 1. Core dependencies
    final tokenStorage = TokenStorage();
    final apiClient = ApiClient();

    // 2. AuthProvider
    final authProvider = AuthProvider(tokenStorage: tokenStorage);
    await authProvider.initialize();

    // 3. Router
    final appRouter = AppRouter(authProvider);

    // 4. Feature DataSources
    // CORREGIDO: DashboardRemoteDataSource no necesita apiClient.
    final dashboardDataSource = DashboardRemoteDataSource();
    final productRemoteDataSource = ProductRemoteDataSource(apiClient: apiClient);

    // 5. Se construye la app, envuelta en el MultiProvider.
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: authProvider),
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
          ChangeNotifierProvider(
            create: (_) => DashboardProvider(
              DashboardRepositoryImpl(
                remoteDataSource: dashboardDataSource,
              ),
            ),
          ),
          ChangeNotifierProvider(
            create: (_) => ProductProvider(
              productRepository: ProductRepository(
                remoteDataSource: productRemoteDataSource,
              ),
            ),
          ),
          ChangeNotifierProvider(create: (_) => StoreSettingsProvider()),
        ],
        child: MyApp(router: appRouter.router),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Iniciar Sesión'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
  });
}
