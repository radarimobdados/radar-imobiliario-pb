import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _name = 'Usuário';
  @override
  void initState() { super.initState(); _loadProfile(); }

  Future<void> _loadProfile() async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) return;
      final row = await Supabase.instance.client.from('profiles').select('full_name').eq('id', user.id).maybeSingle();
      if (mounted && row != null) setState(() => _name = (row['full_name'] as String?)?.trim().isNotEmpty == true ? row['full_name'] as String : 'Usuário');
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(22),
    child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1450), child: Column(
      crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Olá, $_name', style: const TextStyle(color: Color(0xFF91A4BE), fontSize: 13)),
        const SizedBox(height: 5),
        const Text('Visão geral', style: TextStyle(fontSize: 29, fontWeight: FontWeight.w900)),
        const SizedBox(height: 6),
        const Text('Inteligência de imóveis novos para venda na Paraíba.', style: TextStyle(color: Color(0xFF91A4BE))),
        const SizedBox(height: 24),
        LayoutBuilder(builder: (context, c) {
          final count = c.maxWidth > 1000 ? 4 : c.maxWidth > 580 ? 2 : 1;
          return GridView.count(
            crossAxisCount: count, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: count == 1 ? 3.1 : 1.7,
            children: const [
              _Metric('Empreendimentos', '—', 'Aguardando integração de dados', Icons.apartment, Color(0xFF54B5FF)),
              _Metric('Empresas mapeadas', '—', 'Cadastro empresarial', Icons.business, Color(0xFF27C7D8)),
              _Metric('Ofertas monitoradas', '—', 'Preços e disponibilidade', Icons.sell, Color(0xFFFFB74D)),
              _Metric('Fontes integradas', '0', 'Conectores ainda não ativados', Icons.hub, Color(0xFFB49AFF)),
            ],
          );
        }),
        const SizedBox(height: 18),
        LayoutBuilder(builder: (context, c) {
          final map = const _Panel(title: 'Cobertura geográfica', icon: Icons.map_outlined, child: _CityList());
          final runs = const _Panel(title: 'Central de atualização', icon: Icons.sync, child: _RunStatus());
          if (c.maxWidth < 760) return Column(children: [map, const SizedBox(height: 14), runs]);
          return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(flex: 6, child: map), const SizedBox(width: 14), Expanded(flex: 4, child: runs)]);
        }),
        const SizedBox(height: 18),
        const Text('Os indicadores serão preenchidos após a integração dos coletores. Nenhum número fictício é exibido como dado real.',
          style: TextStyle(color: Color(0xFF7186A1), fontSize: 11)),
      ],
    ))),
  );
}

class _Metric extends StatelessWidget {
  final String title, value, subtitle;
  final IconData icon;
  final Color color;
  const _Metric(this.title, this.value, this.subtitle, this.icon, this.color);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(17),
    decoration: BoxDecoration(color: const Color(0xFF121E31), borderRadius: BorderRadius.circular(17), border: Border.all(color: const Color(0xFF21314A))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Icon(icon, color: color, size: 24),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(value, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
        Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, color: Color(0xFF8296B0))),
      ]),
    ]),
  );
}

class _Panel extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;
  const _Panel({required this.title, required this.icon, required this.child});
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity, padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(color: const Color(0xFF121E31), borderRadius: BorderRadius.circular(17), border: Border.all(color: const Color(0xFF21314A))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Icon(icon, color: const Color(0xFF54B5FF)), const SizedBox(width: 9), Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15))]),
      const SizedBox(height: 18), child,
    ]),
  );
}

class _CityList extends StatelessWidget {
  const _CityList();
  @override
  Widget build(BuildContext context) => Wrap(spacing: 8, runSpacing: 8, children: ['João Pessoa','Campina Grande','Santa Rita','Patos','Bayeux'].map((e) => Chip(
    avatar: const Icon(Icons.location_on_outlined, size: 15, color: Color(0xFF54B5FF)),
    label: Text(e, style: const TextStyle(fontSize: 11)),
    backgroundColor: const Color(0xFF1A2B43), side: BorderSide.none,
  )).toList());
}

class _RunStatus extends StatelessWidget {
  const _RunStatus();
  @override
  Widget build(BuildContext context) => Column(children: [
    for (final s in ['Receita Federal','CRECI-PB','Prefeituras','Construtoras e incorporadoras'])
      Padding(padding: const EdgeInsets.only(bottom: 14), child: Row(children: [
        const Icon(Icons.circle, color: Color(0xFFFFB74D), size: 8),
        const SizedBox(width: 9), Expanded(child: Text(s, style: const TextStyle(fontSize: 12))),
        const Text('Não integrado', style: TextStyle(fontSize: 10, color: Color(0xFF91A4BE))),
      ])),
    const Align(alignment: Alignment.centerLeft, child: Text('O agendador na nuvem executará as consultas depois da implantação dos conectores.',
      style: TextStyle(color: Color(0xFF91A4BE), fontSize: 11))),
  ]);
}
