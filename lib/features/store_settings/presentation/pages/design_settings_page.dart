import 'package:flutter/material.dart';

class DesignSettingsPage extends StatelessWidget {
  const DesignSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Logo de la tienda', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const Text('Recomendado: 512x512 px, fondo transparente. Máximo 5 MB.', style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  shape: BoxShape.circle,
                  image: const DecorationImage(
                    image: NetworkImage('https://via.placeholder.com/100'), // Placeholder
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  OutlinedButton(onPressed: () {}, child: const Text('Cambiar logo')),
                  const SizedBox(height: 8),
                  TextButton(onPressed: () {}, child: const Text('Eliminar logo', style: TextStyle(color: Colors.red))),
                ],
              )
            ],
          ),
          const SizedBox(height: 24),
          const Text('Portada', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const Text('Recomendado: 1600x600 px. Se muestra como hero en tu tienda pública. Máximo 5 MB.', style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 16),
          Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
              image: const DecorationImage(
                image: NetworkImage('https://via.placeholder.com/600x200'), // Placeholder
                fit: BoxFit.cover,
              ),
            ),
            child: Align(
              alignment: Alignment.bottomRight,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.edit),
                  label: const Text('Cambiar portada'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.black.withOpacity(0.5)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
