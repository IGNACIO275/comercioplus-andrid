import 'package:comercioplus/features/store_settings/presentation/pages/contact_settings_page.dart';
import 'package:comercioplus/features/store_settings/presentation/pages/design_settings_page.dart';
import 'package:comercioplus/features/store_settings/presentation/pages/payment_settings_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:comercioplus/shared/widgets/custom_button.dart';
import 'package:comercioplus/shared/widgets/custom_input_field.dart';
import '../../domain/entities/store_settings.dart';
import '../providers/store_settings_provider.dart';

class StoreSettingsPage extends StatefulWidget {
  const StoreSettingsPage({super.key});

  @override
  State<StoreSettingsPage> createState() => _StoreSettingsPageState();
}

class _StoreSettingsPageState extends State<StoreSettingsPage> {
  // General
  late TextEditingController _nameController;
  late TextEditingController _categoryController;
  late TextEditingController _descriptionController;
  late TextEditingController _cityController;
  late TextEditingController _addressController;
  String? _selectedCurrency;
  bool _isPublic = false;

  // Contact
  late TextEditingController _telephoneController;
  late TextEditingController _whatsappController;
  late TextEditingController _emailController;
  late TextEditingController _openingHoursController;

  // Design
  String? _logo;
  String? _coverImage;

  // Payments
  bool _cash = false;
  bool _transfer = false;
  bool _mercadoPago = false;
  bool _cashOnDelivery = false;

  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    // General
    _nameController = TextEditingController();
    _categoryController = TextEditingController();
    _descriptionController = TextEditingController();
    _cityController = TextEditingController();
    _addressController = TextEditingController();

    // Contact
    _telephoneController = TextEditingController();
    _whatsappController = TextEditingController();
    _emailController = TextEditingController();
    _openingHoursController = TextEditingController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StoreSettingsProvider>().fetchStoreSettings();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    _descriptionController.dispose();
    _cityController.dispose();
    _addressController.dispose();
    _telephoneController.dispose();
    _whatsappController.dispose();
    _emailController.dispose();
    _openingHoursController.dispose();
    super.dispose();
  }

  void _populateForm(StoreSettings settings) {
    // General
    _nameController.text = settings.name;
    _categoryController.text = settings.category ?? '';
    _descriptionController.text = settings.description ?? '';
    _cityController.text = settings.city ?? '';
    _addressController.text = settings.address ?? '';
    _selectedCurrency = settings.currency;
    _isPublic = settings.isPublic;

    // Contact
    _telephoneController.text = settings.telephone ?? '';
    _whatsappController.text = settings.whatsapp ?? '';
    _emailController.text = settings.email ?? '';
    _openingHoursController.text = settings.openingHours ?? '';

    // Design
    _logo = settings.logo;
    _coverImage = settings.coverImage;

    // Payments
    _cash = settings.cash ?? false;
    _transfer = settings.transfer ?? false;
    _mercadoPago = settings.mercadoPago ?? false;
    _cashOnDelivery = settings.cashOnDelivery ?? false;
  }

  void _onSaveChanges() {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, corrige los errores del formulario.'), backgroundColor: Colors.red),
      );
      return;
    }

    final updatedSettings = StoreSettings(
      name: _nameController.text,
      category: _categoryController.text,
      description: _descriptionController.text,
      city: _cityController.text,
      address: _addressController.text,
      currency: _selectedCurrency,
      isPublic: _isPublic,
      telephone: _telephoneController.text,
      whatsapp: _whatsappController.text,
      email: _emailController.text,
      openingHours: _openingHoursController.text,
      logo: _logo,
      coverImage: _coverImage,
      cash: _cash,
      transfer: _transfer,
      mercadoPago: _mercadoPago,
      cashOnDelivery: _cashOnDelivery,
    );

    context.read<StoreSettingsProvider>().saveStoreSettings(updatedSettings).then((success) {
      if (mounted) {
        final message = success ? '¡Tienda actualizada con éxito!' : 'Error al guardar: ${context.read<StoreSettingsProvider>().errorMessage}';
        final color = success ? Colors.green : Colors.red;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), backgroundColor: color));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Configuración de Mi Tienda'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'General'),
              Tab(text: 'Contacto'),
              Tab(text: 'Diseño'),
              Tab(text: 'Pagos'),
            ],
          ),
        ),
        body: Consumer<StoreSettingsProvider>(
          builder: (context, provider, child) {
            if (provider.state == StoreSettingsState.loading && provider.settings == null) {
              return const Center(child: CircularProgressIndicator());
            }

            if (provider.state == StoreSettingsState.error && provider.settings == null) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(provider.errorMessage ?? 'Ocurrió un error desconocido.', style: const TextStyle(color: Colors.red)),
                    const SizedBox(height: 16),
                    ElevatedButton(onPressed: provider.fetchStoreSettings, child: const Text('Reintentar')),
                  ],
                ),
              );
            }

            if (provider.settings != null) {
              _populateForm(provider.settings!);
            }

            return Stack(
              children: [
                TabBarView(
                  children: [
                    SingleChildScrollView(
                      padding: const EdgeInsets.all(24.0),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Información general', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            const Text('Datos principales de tu tienda.', style: TextStyle(color: Colors.grey)),
                            const SizedBox(height: 24),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: CustomInputField(controller: _nameController, label: 'Nombre de la tienda *', validator: (v) => v!.isEmpty ? 'El nombre es obligatorio' : null)),
                                const SizedBox(width: 16),
                                Expanded(child: CustomInputField(controller: _categoryController, label: 'Categoría', hint: 'Ej: Alimentos, Ropa...')),
                              ],
                            ),
                            const SizedBox(height: 16),
                            CustomInputField(controller: _descriptionController, label: 'Descripción', maxLines: 3),
                            const SizedBox(height: 16),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: CustomInputField(controller: _cityController, label: 'Ciudad', hint: 'Ej: Bogotá, Medellín...')),
                                const SizedBox(width: 16),
                                Expanded(child: CustomInputField(controller: _addressController, label: 'Dirección')),
                              ],
                            ),
                            const SizedBox(height: 16),
                            _buildCurrencySelector(),
                            const SizedBox(height: 24),
                            _buildPublicStoreSwitch(),
                          ],
                        ),
                      ),
                    ),
                    ContactSettingsPage(
                      telephoneController: _telephoneController,
                      whatsappController: _whatsappController,
                      emailController: _emailController,
                      openingHoursController: _openingHoursController,
                    ),
                    const DesignSettingsPage(),
                    PaymentSettingsPage(
                      cash: _cash,
                      transfer: _transfer,
                      mercadoPago: _mercadoPago,
                      cashOnDelivery: _cashOnDelivery,
                      onCashChanged: (value) => setState(() => _cash = value),
                      onTransferChanged: (value) => setState(() => _transfer = value),
                      onMercadoPagoChanged: (value) => setState(() => _mercadoPago = value),
                      onCashOnDeliveryChanged: (value) => setState(() => _cashOnDelivery = value),
                    ),
                  ],
                ),
                if (provider.state == StoreSettingsState.saving)
                  Container(
                    color: Colors.black.withOpacity(0.5),
                    child: const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 16),
                          Text('Guardando cambios...', style: TextStyle(color: Colors.white, fontSize: 16)),
                        ],
                      ),
                    ),
                  ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: CustomButton(label: 'Guardar cambios', onPressed: _onSaveChanges),
                  ),
                )
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildCurrencySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Moneda', style: TextStyle(fontWeight: FontWeight.bold)),
        const Text('Se usará en precios y reportes.', style: TextStyle(color: Colors.grey, fontSize: 12)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _selectedCurrency,
          items: ['COP', 'USD', 'EUR', 'MXN'].map((currency) => DropdownMenuItem(value: currency, child: Text(currency))).toList(),
          onChanged: (value) => setState(() => _selectedCurrency = value),
          decoration: const InputDecoration(border: OutlineInputBorder()),
        ),
      ],
    );
  }

  Widget _buildPublicStoreSwitch() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark ? Colors.grey[800] : Colors.orange[50],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(Icons.storefront, color: Colors.orange[700]),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Tienda pública', style: TextStyle(fontWeight: FontWeight.bold)),
                Text('Permite que tus clientes visiten tu tienda en línea.', style: TextStyle(fontSize: 12)),
              ],
            ),
          ),
          Switch(
            value: _isPublic,
            onChanged: (value) => setState(() => _isPublic = value),
            activeColor: Colors.orange,
          ),
        ],
      ),
    );
  }
}
