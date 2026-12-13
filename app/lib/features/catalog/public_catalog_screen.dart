import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'catalog_screen.dart';

class PublicCatalogScreen extends StatelessWidget {
  const PublicCatalogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: const Row(
          children: [
            Icon(Icons.radar_rounded, color: Color(0xFF54B5FF), size: 28),
            SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('RADAR IMOBILIÁRIO PB',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, letterSpacing: 1)),
                Text('INTELIGÊNCIA DE MERCADO',
                    style: TextStyle(fontSize: 9, color: Color(0xFF8CA2BE), letterSpacing: 1.2)),
              ],
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () => context.go('/login'),
            icon: const Icon(Icons.lock_outline, size: 17),
            label: const Text('Área da equipe'),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: const CatalogScreen(),
    );
  }
}
