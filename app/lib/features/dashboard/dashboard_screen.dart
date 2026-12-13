import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _name = 'Usuário';
  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _cities = [];

  int get _candidates => _sum('candidate_count');
  int get _pending => _sum('pending_review_count');
  int get _developments => _sum('development_count');
  int get _verified => _sum('verified_development_count');
  int get _units => _sum('declared_unit_count');
  int get _offers => _sum('offer_count');

  int _sum(String key) => _cities.fold<int>(
    0,
    (total, row) => total + ((row[key] as num?)?.toInt() ?? 0),
  );

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final client = Supabase.instance.client;
      final user = client.auth.currentUser;
      if (user != null) {
        try {
          final profile = await client.from('profiles')
              .select('full_name').eq('id', user.id).maybeSingle();
          final fullName = profile?['full_name'] as String?;
          if (fullName != null && fullName.trim().isNotEmpty) _name = fullName;
        } catch (_) {}
      }
      final rows = await client.from('app_radar_city_summary')
          .select().eq('municipality_name', 'Campina Grande').order('municipality_name');
      _cities = List<Map<String, dynamic>>.from(rows);
    } catch (e) {
      _error = 'Os indicadores internos dependem de uma sessão com perfil autorizado.';
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: _loadDashboard,
    child: SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(22),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1450),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Olá, $_name', style: const TextStyle(color: Color(0xFF91A4BE), fontSize: 13)),
              const SizedBox(height: 5),
              const Text('Visão geral', style: TextStyle(fontSize: 29, fontWeight: FontWeight.w900)),
              const SizedBox(height: 6),
              const Text('Inteligência de imóveis novos para venda em Campina Grande–PB.', style: TextStyle(color: Color(0xFF91A4BE))),
              const SizedBox(height: 24),
              if (_loading)
                const LinearProgressIndicator()
              else if (_error != null)
                _InfoBanner(message: _error!, onRetry: _loadDashboard)
              else ...[
                LayoutBuilder(builder: (context, c) {
                  final count = c.maxWidth > 1000 ? 4 : c.maxWidth > 580 ? 2 : 1;
                  return GridView.count(
                    crossAxisCount: count,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: count == 1 ? 3.1 : 1.7,
                    children: [
                      _Metric('Candidatos', _candidates, 'Descobertas em Campina Grande', Icons.travel_explore, const Color(0xFF54B5FF)),
                      _Metric('Em revisão', _pending, 'Aguardando validação', Icons.fact_check_outlined, const Color(0xFFFFB74D)),
                      _Metric('Empreendimentos', _developments, '$_verified com verificação documental', Icons.apartment, const Color(0xFF27C7D8)),
                      _Metric('Unidades declaradas', _units, '$_offers ofertas individualizadas', Icons.home_work_outlined, const Color(0xFFB49AFF)),
                    ],
                  );
                }),
                const SizedBox(height: 18),
                _Panel(
                  title: 'Campina Grande — acompanhamento',
                  icon: Icons.map_outlined,
                  child: Column(children: _cities.map((row) {
                    final city = row['municipality_name'] as String? ?? 'Município';
                    final candidates = (row['candidate_count'] as num?)?.toInt() ?? 0;
                    final pending = (row['pending_review_count'] as num?)?.toInt() ?? 0;
                    final verified = (row['verified_development_count'] as num?)?.toInt() ?? 0;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 13),
                      child: Row(children: [
                        const Icon(Icons.location_on_outlined, color: Color(0xFF54B5FF), size: 18),
                        const SizedBox(width: 9),
                        Expanded(child: Text(city, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700))),
                        Text('$candidates descobertas', style: const TextStyle(fontSize: 11, color: Color(0xFFB5C5D9))),
                        const SizedBox(width: 12),
                        Text('$pending em revisão', style: const TextStyle(fontSize: 11, color: Color(0xFFFFB74D))),
                        const SizedBox(width: 12),
                        Text('$verified verificados', style: const TextStyle(fontSize: 11, color: Color(0xFF42D6A4))),
                      ]),
                    );
                  }).toList()),
                ),
                const SizedBox(height: 18),
                _Panel(
                  title: 'Qualidade e publicação',
                  icon: Icons.verified_outlined,
                  child: const Text(
                    'O painel interno contabiliza candidatos e empreendimentos. O catálogo público exibe somente registros liberados com verificação documental. Totais de unidades declaradas não representam estoque individual disponível.',
                    style: TextStyle(color: Color(0xFF91A4BE), fontSize: 12, height: 1.5),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              const Text('Atualize a tela puxando para baixo. Os indicadores são lidos diretamente das views do Supabase.',
                  style: TextStyle(color: Color(0xFF7186A1), fontSize: 11)),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Metric extends StatelessWidget {
  final String title, subtitle;
  final int value;
  final IconData icon;
  final Color color;
  const _Metric(this.title, this.value, this.subtitle, this.icon, this.color);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(17),
    decoration: BoxDecoration(
      color: const Color(0xFF121E31),
      borderRadius: BorderRadius.circular(17),
      border: Border.all(color: const Color(0xFF21314A)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Icon(icon, color: color, size: 24),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(value.toString(), style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
          Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 10, color: Color(0xFF8296B0))),
        ]),
      ],
    ),
  );
}

class _Panel extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;
  const _Panel({required this.title, required this.icon, required this.child});

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: const Color(0xFF121E31),
      borderRadius: BorderRadius.circular(17),
      border: Border.all(color: const Color(0xFF21314A)),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Icon(icon, color: const Color(0xFF54B5FF)),
        const SizedBox(width: 9),
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
      ]),
      const SizedBox(height: 18),
      child,
    ]),
  );
}

class _InfoBanner extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _InfoBanner({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: const Color(0xFF121E31),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0xFF344967)),
    ),
    child: Row(children: [
      const Icon(Icons.info_outline, color: Color(0xFFFFB74D)),
      const SizedBox(width: 12),
      Expanded(child: Text(message, style: const TextStyle(fontSize: 12, color: Color(0xFFB5C5D9)))),
      IconButton(onPressed: onRetry, icon: const Icon(Icons.refresh)),
    ]),
  );
}
