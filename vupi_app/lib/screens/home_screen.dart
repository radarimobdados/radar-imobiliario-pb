import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/catalog_repository.dart';
import '../services/whatsapp_service.dart';
import '../theme/vupi_theme.dart';
import 'auth_screen.dart';
import 'broker_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _search = TextEditingController();
  late final CatalogRepository _catalog;
  Future<List<Map<String, dynamic>>>? _future;

  @override
  void initState() {
    super.initState();
    _catalog = CatalogRepository(Supabase.instance.client);
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _load() {
    setState(() => _future = _catalog.fetchDevelopments(search: _search.text));
  }

  Future<void> _openBroker() async {
    final signedIn = Supabase.instance.client.auth.currentSession != null;
    if (!mounted) return;
    if (!signedIn) {
      await Navigator.of(context).pushNamed(AuthScreen.routeName);
    }
    if (!mounted || Supabase.instance.client.auth.currentSession == null) return;
    Navigator.of(context).pushNamed(BrokerScreen.routeName);
  }

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    return Scaffold(
      appBar: AppBar(
        title: const Text('VUPI.', style: TextStyle(
          fontWeight: FontWeight.w900, letterSpacing: -1.5,
          color: VupiTheme.navy, fontSize: 28)),
        actions: [
          IconButton(
            tooltip: 'Área do corretor',
            onPressed: _openBroker,
            icon: const Icon(Icons.work_outline_rounded),
          ),
          if (user == null)
            TextButton(
              onPressed: () async {
                await Navigator.of(context).pushNamed(AuthScreen.routeName);
                if (mounted) setState(() {});
              },
              child: const Text('Entrar'),
            )
          else
            IconButton(
              tooltip: 'Sair',
              onPressed: () async {
                await Supabase.instance.client.auth.signOut();
                if (mounted) setState(() {});
              },
              icon: const Icon(Icons.logout_rounded),
            ),
          const SizedBox(width: 12),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => _load(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
          children: [
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF142C3B), Color(0xFF34206E)],
                  begin: Alignment.topLeft, end: Alignment.bottomRight),
                borderRadius: BorderRadius.circular(26),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('VIU? GOSTOU? VUPI!',
                    style: TextStyle(color: Colors.white,
                      fontWeight: FontWeight.w900, fontSize: 28)),
                  const SizedBox(height: 8),
                  const Text('Descubra empreendimentos e encontre seu próximo imóvel.',
                    style: TextStyle(color: Colors.white70, fontSize: 15)),
                  const SizedBox(height: 22),
                  Row(children: [
                    Expanded(child: TextField(
                      controller: _search,
                      onSubmitted: (_) => _load(),
                      decoration: const InputDecoration(
                        hintText: 'Busque por empreendimento...',
                        prefixIcon: Icon(Icons.search),
                        fillColor: Colors.white,
                      ),
                    )),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: _load,
                      child: const Text('Buscar'),
                    ),
                  ]),
                ],
              ),
            ),
            const SizedBox(height: 28),
            Text('Empreendimentos para descobrir',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800, color: VupiTheme.navy)),
            const SizedBox(height: 14),
            FutureBuilder<List<Map<String, dynamic>>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (snapshot.hasError) {
                  return _InfoCard(
                    title: 'Não foi possível carregar o catálogo',
                    description: 'A conexão ou as permissões da view pública precisam ser verificadas.',
                  );
                }
                final rows = snapshot.data ?? [];
                if (rows.isEmpty) {
                  return const _InfoCard(
                    title: 'Estamos preparando as primeiras oportunidades',
                    description: 'O catálogo só mostra empreendimentos aprovados e publicados. Volte em breve.',
                  );
                }
                return LayoutBuilder(builder: (context, constraints) {
                  final columns = constraints.maxWidth > 1000 ? 3 :
                    constraints.maxWidth > 620 ? 2 : 1;
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: rows.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 1.2,
                    ),
                    itemBuilder: (context, index) {
                      final item = rows[index];
                      return _DevelopmentCard(
                        item: item,
                        onContact: () => WhatsappService.contactDevelopment(
                          developmentName: item['name']?.toString() ?? 'Imóvel',
                          developmentId: item['id']?.toString() ?? '',
                        ),
                      );
                    },
                  );
                });
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _DevelopmentCard extends StatelessWidget {
  const _DevelopmentCard({required this.item, required this.onContact});
  final Map<String, dynamic> item;
  final VoidCallback onContact;

  @override
  Widget build(BuildContext context) {
    final name = item['name']?.toString() ?? 'Empreendimento';
    final neighborhood = item['neighborhood']?.toString();
    final city = item['city']?.toString() ?? 'Campina Grande';
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.apartment_rounded, size: 30, color: VupiTheme.purple),
          const Spacer(),
          Text(name, maxLines: 2, overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          Text([neighborhood, city].whereType<String>().where((e) => e.isNotEmpty).join(' · '),
            style: const TextStyle(color: Colors.black54)),
          const SizedBox(height: 12),
          SizedBox(width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onContact,
              icon: const Icon(Icons.chat_outlined),
              label: const Text('Falar com corretor'),
            )),
        ]),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.title, required this.description});
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(children: [
        const Icon(Icons.home_work_outlined, size: 42, color: VupiTheme.purple),
        const SizedBox(height: 12),
        Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
          textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Text(description, textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.black54)),
      ]),
    ),
  );
}
