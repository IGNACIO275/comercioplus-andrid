import 'package:comercioplus/features/products/domain/entities/category.dart';
import 'package:comercioplus/features/products/presentation/providers/product_provider.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchData();
    });
  }

  void _fetchData() {
    final provider = context.read<ProductProvider>();
    provider.fetchCategories();
    provider.fetchProducts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Productos e Inventario'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchData,
          ),
        ],
      ),
      body: Consumer<ProductProvider>(
        builder: (context, provider, child) {
          final isInitialLoading = provider.isLoading && provider.products.isEmpty && provider.error == null;
          if (isInitialLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final isErrorState = provider.error != null && provider.products.isEmpty;
          if (isErrorState) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Error: ${provider.error}', style: const TextStyle(color: Colors.red)),
                  const SizedBox(height: 16),
                  ElevatedButton(onPressed: _fetchData, child: const Text('Reintentar'))
                ],
              ),
            );
          }

          // *** THE FINAL FIX ATTEMPT ***
          // The root cause is likely the interaction between SingleChildScrollView and widgets
          // that expand horizontally (like Rows with Expanded children).
          // The definitive solution is to constrain the width of the ENTIRE scrollable area.
          return RefreshIndicator(
            onRefresh: () async => _fetchData(),
            child: SingleChildScrollView(
              child: Container( // 1. Constrain the container
                width: MediaQuery.of(context).size.width,
                child: Padding( // 2. Keep the original padding
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Gestiona tu catalogo de productos y niveles de inventario.', style: TextStyle(color: Colors.grey)),
                      const SizedBox(height: 24),
                      _buildStats(context, provider),
                      const SizedBox(height: 24),
                      _buildNewProductBanner(context),
                      const SizedBox(height: 24),
                      _buildInventoryHeader(context),
                      const SizedBox(height: 16),
                      _buildSearchBar(provider),
                      const SizedBox(height: 16),
                      _buildProductList(provider),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // Original _buildStats widget
  Widget _buildStats(BuildContext context, ProductProvider provider) {
    final totalProducts = provider.products.length;
    final activeProducts = provider.products.where((p) => p.status == 'active').length;
    final outOfStock = provider.products.where((p) => p.stock <= 0).length;
    final catalogValue = provider.products.fold<double>(0, (sum, p) => sum + (p.price * p.stock));

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 800 ? 4 : 2;
        return GridView.count(
          crossAxisCount: crossAxisCount,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: constraints.maxWidth > 800 ? 2.5 : 2,
          children: [
            _buildStatCard('Total productos', totalProducts.toString(), 'Catalogo registrado', Icons.inventory_2, Colors.brown),
            _buildStatCard('Activos', activeProducts.toString(), 'Disponibles para venta', Icons.check_circle, Colors.green),
            _buildStatCard('Sin stock', outOfStock.toString(), 'Requieren reposicion', Icons.warning, Colors.orange),
            _buildStatCard('Valor catalogo', 'S/ ${catalogValue.toStringAsFixed(2)}', 'Suma de precios actuales', Icons.monetization_on, Colors.blue),
          ],
        );
      },
    );
  }

  Widget _buildStatCard(String title, String value, String subtitle, IconData icon, Color color) {
    return Card(
      elevation: 2.0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
                Icon(icon, color: color, size: 20),
              ],
            ),
            const SizedBox(height: 8),
            Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(subtitle, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  // Original _buildNewProductBanner widget
  Widget _buildNewProductBanner(BuildContext context) {
    return Card(
      color: Colors.orange[50],
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: Colors.orange.shade200)
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('NUEVO PRODUCTO', style: TextStyle(color: Colors.orange.shade800, fontWeight: FontWeight.bold, letterSpacing: 0.8)),
                  const SizedBox(height: 4),
                  const Text('Nuevo repuesto / accesorio', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  const Text('Escanea codigo, completa por bloques y publica en el catalogo.', style: TextStyle(fontSize: 14, color: Colors.black54)),
                ],
              ),
            ),
            const SizedBox(width: 24),
            ElevatedButton.icon(
              onPressed: () => context.push('/products/create'),
              icon: const Icon(Icons.add),
              label: const Text('Crear producto'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange.shade700,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInventoryHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Inventario de productos', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text('Filtra, edita y elimina productos de tu catalogo.', style: TextStyle(color: Colors.grey.shade600)),
      ],
    );
  }

  // Original _buildSearchBar widget
  Widget _buildSearchBar(ProductProvider provider) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 700) {
          return Column(
            children: [
              TextField(
                onChanged: (value) => provider.searchQuery = value,
                decoration: const InputDecoration(
                  hintText: 'Buscar por nombre, categoria...',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(8))),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.import_export),
                      label: const Text('Importar'),
                      style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 12)),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => context.push('/products/create'),
                      icon: const Icon(Icons.add),
                      label: const Text('Nuevo'),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.orange.shade700, padding: const EdgeInsets.symmetric(vertical: 12)),
                    ),
                  ),
                ],
              ),
            ],
          );
        } else {
          return Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: (value) => provider.searchQuery = value,
                  decoration: const InputDecoration(
                    hintText: 'Buscar por nombre, categoria, codigo o ID',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(8))),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.import_export),
                label: const Text('Importar inventario'),
                style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16)),
              ),
              const SizedBox(width: 16),
              ElevatedButton.icon(
                onPressed: () => context.push('/products/create'),
                icon: const Icon(Icons.add),
                label: const Text('Nuevo producto'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange.shade700, padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16)),
              ),
            ],
          );
        }
      },
    );
  }

  // Original _buildProductList widget, with the DataTable
  Widget _buildProductList(ProductProvider provider) {
    if (provider.filteredProducts.isEmpty) {
      if (provider.isLoading && provider.products.isEmpty) {
        return const SizedBox.shrink();
      }
      return Card(
        child: SizedBox(
          width: double.infinity,
          height: 200,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.inbox_outlined, size: 48, color: Colors.grey.shade400),
                const SizedBox(height: 16),
                const Text('No se encontraron productos.', style: TextStyle(fontSize: 16, color: Colors.grey)),
                Text(
                  provider.searchQuery.isEmpty ? 'Crea tu primer producto para empezar.' : 'Intenta con otra búsqueda.',
                  style: const TextStyle(color: Colors.grey)
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Card(
      elevation: 2.0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: const [
            DataColumn(label: Text('Producto')),
            DataColumn(label: Text('Categoria')),
            DataColumn(label: Text('Precio')),
            DataColumn(label: Text('Stock')),
            DataColumn(label: Text('Estado')),
            DataColumn(label: Text('Acciones')),
          ],
          rows: provider.filteredProducts.map((product) {
            final categoryName = provider.categories.firstWhere((cat) => cat.id == product.categoryId, orElse: () => Category(id: 'N/A', name: 'N/A', description: '')).name;
            final bool isActive = product.status.toLowerCase() == 'active';

            return DataRow(
              cells: [
                DataCell(Text(product.name)),
                DataCell(Text(categoryName)),
                DataCell(Text('S/ ${product.price.toStringAsFixed(2)}')), 
                DataCell(Text(product.stock.toString())),
                DataCell(Chip(label: Text(isActive ? 'Activo' : 'Inactivo'), backgroundColor: isActive ? Colors.green.shade100 : Colors.red.shade100, labelStyle: TextStyle(color: isActive ? Colors.green.shade800 : Colors.red.shade800), side: BorderSide.none)),
                DataCell(Row(mainAxisSize: MainAxisSize.min, children: [IconButton(icon: const Icon(Icons.edit), onPressed: () {}), IconButton(icon: const Icon(Icons.delete), onPressed: () {})])),
              ]
            );
          }).toList(),
        ),
      ),
    );
  }
}
