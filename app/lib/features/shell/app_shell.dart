import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../dashboard/dashboard_screen.dart';
import '../catalog/catalog_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selected = 0;
  final _items = const [
    (Icons.dashboard_rounded, 'Visão geral'),
    (Icons.apartment_rounded, 'Empreendimentos'),
    (Icons.business_rounded, 'Empresas'),
    (Icons.map_rounded, 'Mapa imobiliário'),
    (Icons.insights_rounded, 'Inteligência'),
    (Icons.sync_rounded, 'Central de coleta'),
    (Icons.folder_copy_rounded, 'Documentos'),
    (Icons.people_alt_rounded, 'Usuários'),
  ];

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 920;
    return Scaffold(
      appBar: AppBar(
        title: Row(children: [
          const Icon(Icons.radar_rounded, color: Color(0xFF54B5FF), size: 29),
          const SizedBox(width: 10),
          const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('RADAR IMOBILIÁRIO PB', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, letterSpacing: 1)),
            Text('INTELIGÊNCIA DE MERCADO', style: TextStyle(fontSize: 9, color: Color(0xFF8CA2BE), letterSpacing: 1.3)),
          ]),
        ]),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none)),
          IconButton(onPressed: () async {
            await Supabase.instance.client.auth.signOut();
            if (context.mounted) context.go('/login');
          }, icon: const Icon(Icons.logout)),
          const SizedBox(width: 8),
        ],
      ),
      body: Row(children: [
        if (wide) NavigationRail(
          extended: true,
          selectedIndex: _selected,
          onDestinationSelected: (v) => setState(() => _selected = v),
          backgroundColor: const Color(0xFF0D1728),
          destinations: _items.map((e) => NavigationRailDestination(icon: Icon(e.$1), label: Text(e.$2))).toList(),
        ),
        Expanded(
          child: _selected == 0
              ? const DashboardScreen()
              : _selected == 1
                  ? const CatalogScreen()
                  : _ModulePlaceholder(title: _items[_selected].$2),
        ),
      ]),
      bottomNavigationBar: wide ? null : NavigationBar(
        selectedIndex: _selected.clamp(0, 3),
        onDestinationSelected: (v) => setState(() => _selected = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'Início'),
          NavigationDestination(icon: Icon(Icons.apartment_outlined), label: 'Imóveis'),
          NavigationDestination(icon: Icon(Icons.map_outlined), label: 'Mapa'),
          NavigationDestination(icon: Icon(Icons.menu), label: 'Mais'),
        ],
      ),
    );
  }
}

class _ModulePlaceholder extends StatelessWidget {
  final String title;
  const _ModulePlaceholder({required this.title});
  @override
  Widget build(BuildContext context) => Center(child: Padding(
    padding: const EdgeInsets.all(24),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.construction_rounded, size: 44, color: Color(0xFF54B5FF)),
      const SizedBox(height: 14),
      Text(title, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
      const SizedBox(height: 7),
      const Text('Módulo previsto na arquitetura. A implementação funcional será feita nas próximas etapas.',
        textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF91A4BE))),
    ]),
  ));
}
