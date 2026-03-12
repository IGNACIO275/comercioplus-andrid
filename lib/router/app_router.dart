import 'package:comercioplus/features/products/presentation/pages/create_product_page.dart';
import 'package:comercioplus/features/products/presentation/pages/products_page.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:comercioplus/features/auth/presentation/pages/login_page.dart';
import 'package:comercioplus/features/auth/presentation/pages/register_page.dart';
import 'package:comercioplus/features/dashboard/presentation/pages/merchant_dashboard_page.dart';
import 'package:comercioplus/features/store_settings/presentation/pages/store_settings_page.dart'; 
import 'package:comercioplus/features/auth/presentation/providers/auth_provider.dart';

class AppRouter {
  final AuthProvider authProvider;

  AppRouter(this.authProvider);

  late final GoRouter router = GoRouter(
    initialLocation: '/login',
    refreshListenable: authProvider,
    
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const MerchantDashboardPage(),
      ),
      GoRoute(
        path: '/my-store',
        builder: (context, state) => const StoreSettingsPage(),
      ),
      GoRoute(
        path: '/products',
        builder: (context, state) => const ProductsPage(),
        routes: [
          GoRoute(
            path: 'create',
            builder: (context, state) => const CreateProductPage(),
          ),
        ]
      )
    ],

    redirect: (BuildContext context, GoRouterState state) {
      final isAuthenticated = authProvider.isAuthenticated;
      final isInitialized = authProvider.isInitialized;
      
      if (!isInitialized) {
        return null; 
      }

      final isLoggingIn = state.matchedLocation == '/login';
      final isRegistering = state.matchedLocation == '/register';

      if (!isAuthenticated && !isLoggingIn && !isRegistering) {
        return '/login';
      }

      if (isAuthenticated && (isLoggingIn || isRegistering)) {
        return '/dashboard';
      }

      return null;
    },
  );
}
