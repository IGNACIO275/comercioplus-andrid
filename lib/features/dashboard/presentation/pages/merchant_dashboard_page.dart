import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:go_router/go_router.dart'; // Importa GoRouter

import 'package:comercioplus/shared/constants/app_colors.dart';
import '../providers/dashboard_provider.dart';
import 'package:comercioplus/features/auth/presentation/providers/auth_provider.dart';

class MerchantDashboardPage extends StatefulWidget {
  const MerchantDashboardPage({super.key});

  @override
  State<MerchantDashboardPage> createState() => _MerchantDashboardPageState();
}

class _MerchantDashboardPageState extends State<MerchantDashboardPage> {

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DashboardProvider>().fetchDashboardData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currencyFormatter = NumberFormat.currency(locale: 'es_PE', symbol: 'S/ ');

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : const Color(0xFFF4F7FC),
      appBar: AppBar(
        title: const Text('Panel del Comerciante'),
        elevation: 0,
        backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<DashboardProvider>().fetchDashboardData();
            },
          ),
        ],
      ),
      drawer: _buildDrawer(context, isDark),
      body: Consumer<DashboardProvider>(
        builder: (context, provider, child) {
          switch (provider.state) {
            case DashboardState.loading:
            case DashboardState.initial:
              return const Center(child: CircularProgressIndicator());

            case DashboardState.error:
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Error al cargar el panel: ${provider.errorMessage}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.redAccent),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(onPressed: () => provider.fetchDashboardData(), child: const Text('Reintentar')),
                    ],
                  ),
                ),
              );

            case DashboardState.loaded:
              final stats = provider.stats;
              return SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Dashboard',
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, fontFamily: 'SpaceGrotesk'),
                    ),
                    const SizedBox(height: 24),
                    GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        _buildStatCard(title: 'Ventas de hoy', value: currencyFormatter.format(stats.salesToday), icon: Icons.monetization_on, color: AppColors.primary, context: context),
                        _buildStatCard(title: 'Pedidos para hoy', value: stats.ordersToday.toString(), icon: Icons.delivery_dining, color: const Color(0xFF5E5CE6), context: context),
                        _buildStatCard(title: 'Total Productos', value: stats.totalProducts.toString(), icon: Icons.inventory, color: const Color(0xFF34C759), context: context),
                        _buildStatCard(title: 'Total Clientes', value: stats.totalCustomers.toString(), icon: Icons.people, color: const Color(0xFFFF9500), context: context),
                      ],
                    ),
                    const SizedBox(height: 24),
                    _buildEarningsCard(context, isDark, stats.weeklyEarnings),
                  ],
                ),
              );
          }
        },
      ),
    );
  }

  Drawer _buildDrawer(BuildContext context, bool isDark) {
     return Drawer(
        backgroundColor: isDark ? const Color(0xFF1A1C2C) : const Color(0xFF1E263E),
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: <Widget>[
                  SizedBox(
                    height: 100,
                    child: DrawerHeader(
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1A1C2C) : const Color(0xFF1E263E),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40, height: 40,
                            color: Colors.white.withOpacity(0.1),
                            child: const Center(child: Icon(Icons.storefront, color: Colors.white, size: 20)),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'MOTOXAX\nPANEL DE VENTAS',
                            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                  _buildDrawerItem(text: 'Dashboard', icon: Icons.dashboard, isSelected: true, onTap: () => context.go('/dashboard')),
                  // Añadido onTap para navegar a la nueva ruta
                  _buildDrawerItem(text: 'Mi Tienda', icon: Icons.store, onTap: () => context.push('/my-store')),
                  _buildDrawerItem(text: 'Productos', icon: Icons.shopping_bag, onTap: () => context.push('/products')),
                  _buildDrawerItem(text: 'Pedidos', icon: Icons.receipt, onTap: () {}),
                  _buildDrawerItem(text: 'Clientes', icon: Icons.people, onTap: () {}),
                  _buildDrawerItem(text: 'Fiado', icon: Icons.credit_card, onTap: () {}),

                  const SizedBox(height: 20),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.0),
                    child: Text('GESTION', style: TextStyle(color: Colors.grey, fontSize: 12)),
                  ),
                  const SizedBox(height: 10),

                  _buildDrawerItem(text: 'Categorías', icon: Icons.category, onTap: () {}),
                  _buildDrawerItem(text: 'Inventario', icon: Icons.inventory_2, onTap: () => context.push('/products')),
                  _buildDrawerItem(text: 'Importar inventario', icon: Icons.file_upload, onTap: () {}),
                  _buildDrawerItem(text: 'Ingreso escaner', icon: Icons.qr_code_scanner, onTap: () {}),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.redAccent),
              title: const Text('Cerrar sesion', style: TextStyle(color: Colors.redAccent)),
              onTap: () {
                context.read<AuthProvider>().logout();
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      );
  }

  Widget _buildDrawerItem({required String text, required IconData icon, bool isSelected = false, VoidCallback? onTap}) {
     return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primary.withOpacity(0.2) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        leading: Icon(icon, color: isSelected ? AppColors.primary : Colors.white),
        title: Text(text, style: TextStyle(color: isSelected ? AppColors.primary : Colors.white, fontWeight: FontWeight.w600)),
        trailing: isSelected ? Container(width: 4, height: 24, color: AppColors.primary) : null,
        onTap: onTap, // Usamos el onTap proporcionado
      ),
    );
  }
  
  // ... el resto de los widgets de la página no cambian

  Widget _buildStatCard({required String title, required String value, required IconData icon, required Color color, required BuildContext context}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      color: isDark ? AppColors.darkSurface : Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            CircleAvatar(
              backgroundColor: color.withOpacity(0.1),
              child: Icon(icon, color: color),
            ),
            const SizedBox(height: 8),
            Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, fontFamily: 'SpaceGrotesk')),
            Text(title, style: TextStyle(fontSize: 14, color: isDark ? Colors.grey[400] : Colors.grey[600])),
          ],
        ),
      ),
    );
  }

  Widget _buildEarningsCard(BuildContext context, bool isDark, List<double> weeklyEarnings) {
    return Card(
      color: isDark ? AppColors.darkSurface : Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Ganancias', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: isDark ? Colors.grey[700]! : Colors.grey[300]!)
                  ),
                  child: const Row(
                    children: [
                      Text('Esta semana', style: TextStyle(fontWeight: FontWeight.w600)),
                      Icon(Icons.arrow_drop_down),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 25),
            SizedBox(
              height: 150,
              child: LineChart(
                _buildChartData(isDark, weeklyEarnings),
              ),
            ),
          ],
        ),
      ),
    );
  }

  LineChartData _buildChartData(bool isDark, List<double> weeklyEarnings) {
    final spots = weeklyEarnings.asMap().entries.map((entry) {
      return FlSpot(entry.key.toDouble(), entry.value);
    }).toList();

    final maxY = weeklyEarnings.isEmpty ? 7.0 : weeklyEarnings.reduce((a, b) => a > b ? a : b) * 1.2;

    final lineBarsData = [
      LineChartBarData(
        spots: spots,
        isCurved: true,
        gradient: const LinearGradient(colors: [AppColors.primary, Color(0xFF5E5CE6)]),
        barWidth: 4,
        isStrokeCapRound: true,
        dotData: const FlDotData(show: false),
        belowBarData: BarAreaData(
          show: true,
          gradient: LinearGradient(
            colors: [AppColors.primary.withOpacity(0.2), const Color(0xFF5E5CE6).withOpacity(0.0)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
      ),
    ];

    return LineChartData(
      gridData: const FlGridData(show: false),
      titlesData: FlTitlesData(
        leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 22,
            getTitlesWidget: (value, meta) {
              const style = TextStyle(fontWeight: FontWeight.bold, fontSize: 12);
              String text;
              switch (value.toInt()) {
                case 0: text = 'Lun'; break;
                case 1: text = 'Mar'; break;
                case 2: text = 'Mié'; break;
                case 3: text = 'Jue'; break;
                case 4: text = 'Vie'; break;
                case 5: text = 'Sáb'; break;
                case 6: text = 'Dom'; break;
                default: return Container();
              }
              return Text(text, style: style);
            },
          ),
        ),
      ),
      borderData: FlBorderData(show: false),
      lineBarsData: lineBarsData,
      minX: 0,
      maxX: 6,
      minY: 0,
      maxY: maxY.isNaN || maxY.isInfinite ? 7.0 : maxY,
    );
  }
}
