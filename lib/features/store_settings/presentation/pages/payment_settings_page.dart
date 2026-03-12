import 'package:flutter/material.dart';

class PaymentSettingsPage extends StatelessWidget {
  final bool cash;
  final bool transfer;
  final bool mercadoPago;
  final bool cashOnDelivery;
  final ValueChanged<bool> onCashChanged;
  final ValueChanged<bool> onTransferChanged;
  final ValueChanged<bool> onMercadoPagoChanged;
  final ValueChanged<bool> onCashOnDeliveryChanged;

  const PaymentSettingsPage({
    super.key,
    required this.cash,
    required this.transfer,
    required this.mercadoPago,
    required this.cashOnDelivery,
    required this.onCashChanged,
    required this.onTransferChanged,
    required this.onMercadoPagoChanged,
    required this.onCashOnDeliveryChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Métodos de pago', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const Text('Selecciona cómo recibirás pagos de tus clientes.', style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 24),
          _buildPaymentMethodTile(
            context,
            icon: Icons.money,
            title: 'Efectivo',
            subtitle: 'Pago en efectivo al entregar o en tienda',
            value: cash,
            onChanged: onCashChanged,
          ),
          const SizedBox(height: 16),
          _buildPaymentMethodTile(
            context,
            icon: Icons.compare_arrows,
            title: 'Transferencia',
            subtitle: 'Transferencia bancaria o depósito',
            value: transfer,
            onChanged: onTransferChanged,
          ),
          const SizedBox(height: 16),
          _buildPaymentMethodTile(
            context,
            icon: Icons.credit_card,
            title: 'MercadoPago',
            subtitle: 'Pagos online con tarjeta y más',
            value: mercadoPago,
            onChanged: onMercadoPagoChanged,
          ),
          const SizedBox(height: 16),
          _buildPaymentMethodTile(
            context,
            icon: Icons.local_shipping,
            title: 'Contraentrega',
            subtitle: 'El cliente paga al recibir el pedido',
            value: cashOnDelivery,
            onChanged: onCashOnDeliveryChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodTile(BuildContext context, {required IconData icon, required String title, required String subtitle, required bool value, required ValueChanged<bool> onChanged}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark ? Colors.grey[800] : Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.orange[700]),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: Colors.orange,
          ),
        ],
      ),
    );
  }
}
