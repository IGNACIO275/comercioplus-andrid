import 'package:comercioplus/shared/widgets/custom_input_field.dart';
import 'package:flutter/material.dart';

class ContactSettingsPage extends StatelessWidget {
  final TextEditingController telephoneController;
  final TextEditingController whatsappController;
  final TextEditingController emailController;
  final TextEditingController openingHoursController;

  const ContactSettingsPage({
    super.key,
    required this.telephoneController,
    required this.whatsappController,
    required this.emailController,
    required this.openingHoursController,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Datos de contacto', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const Text('Cómo pueden comunicarse contigo tus clientes.', style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 24),
          CustomInputField(
            controller: telephoneController,
            label: 'Teléfono',
            hint: 'Ej: 3001234567',
            prefixIcon: const Icon(Icons.phone),
          ),
          const SizedBox(height: 16),
          CustomInputField(
            controller: whatsappController,
            label: 'WhatsApp',
            hint: 'Ej: 3001234567',
            prefixIcon: const Icon(Icons.wechat),
          ),
          const SizedBox(height: 16),
          CustomInputField(
            controller: emailController,
            label: 'Correo electrónico',
            hint: 'contacto@tienda.com',
            prefixIcon: const Icon(Icons.email),
          ),
          const SizedBox(height: 16),
          CustomInputField(
            controller: openingHoursController,
            label: 'Horario de atención',
            hint: 'Lun-Vie 8am-6pm / Sáb 9am-1pm',
            prefixIcon: const Icon(Icons.schedule),
            maxLines: 2,
          ),
        ],
      ),
    );
  }
}
