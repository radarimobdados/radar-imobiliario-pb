import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  static const _cities = [
    'Todas as cidades',
    'João Pessoa',
    'Campina Grande',
    'Santa Rita',
    'Bayeux',
    'Patos',
  ];

  final _search = TextEditingController();
  String _city = _cities.first;
  late Future<List<Map<String, dynamic>>> _items;

  @override
  void initState() {
    super.initState();
    _items = _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<List<Map<String, dynamic>>> _load() async {
    final rows = await Supabase.instance.client
        .from('app_published_developments')
        .select()
        .order('municipality_name')
        .order('name');
    return List<Map<String, dynamic>>.from(rows);
  }

  void _refresh() {
    setState(() => _items = _load());
  }

  String _money(dynamic value) {
    if (value == null) return 'Preço sob consulta';
    final amount = (value as num).toDouble();
    return 'R$ ${amount.toStringAsFixed(2).replaceAll('.', ',')}';
  }

  String _area(Map<String, dynamic> item) {
    final min = item['private_area_min_m2'];
    final max = item['private_area_max_m2'];
    if (min == null && max == null) return 'Área não informada';
    if (min != null && max != null && min != max) return '${min}–${max} m²';
    return '${min ?? max} m²';
  }

  String _bedrooms(Map<String, dynamic> item) {
    final min = item['bedrooms_min'];
    final max = item['bedrooms_max'];
    if (min == null && max == null) return 'Plantas não informadas';
    if (min != null && max != null && min != max) return '${min}–${max} quartos';
    return '${min ?? max} quartos';
  }

  String _status(String? value) {
    switch (value) {
      case 'pre_launch':
        return 'Pré-lançamento';
      case 'launch':
        return 'Lançamento';
      case 'under_construction':
        return 'Em construção';
      case 'ready_new_stock':
        return 'Pronto para morar';
      default:
        return 'Consulte a situação';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Empreendimentos', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900)),
                  SizedBox(height: 4),
                  Text('Catálogo público de imóveis novos verificados', style: TextStyle(color: Color(0xFF91A4BE))),
                ],
              ),
            ),
            IconButton(onPressed: _refresh, tooltip: 'Atualizar catálogo', icon: const Icon(Icons.refresh)),
          ]),
          const SizedBox(height: 18),
          LayoutBuilder(builder: (context, constraints) {
            final wide = constraints.maxWidth > 650;
            final search = TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText: 'Buscar empreendimento ou bairro',
                prefixIcon: Icon(Icons.search),
              ),
            );
            final city = DropdownButtonFormField<String>(
              value: _city,
              decoration: const InputDecoration(labelText: 'Município'),
              items: _cities.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (value) => setState(() => _city = value ?? _cities.first),
            );
            if (!wide) {
              return Column(children: [search, const SizedBox(height: 10), city]);
            }
            return Row(children: [
              Expanded(flex: 3, child: search),
              const SizedBox(width: 12),
              Expanded(flex: 2, child: city),
            ]);
          }),
          const SizedBox(height: 16),
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _items,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return _Message(
                    icon: Icons.cloud_off_outlined,
                    title: 'Não foi possível carregar o catálogo',
                    detail: 'Verifique sua conexão e as permissões de leitura do catálogo público.',
                    action: _refresh,
                  );
                }
                final query = _search.text.trim().toLowerCase();
                final filtered = (snapshot.data ?? []).where((item) {
                  final cityMatches = _city == _cities.first || item['municipality_name'] == _city;
                  final searchable = '${item['name'] ?? ''} ${item['neighborhood'] ?? ''} ${item['municipality_name'] ?? ''}'.toLowerCase();
                  return cityMatches && (query.isEmpty || searchable.contains(query));
                }).toList();

                if (filtered.isEmpty) {
                  return const _Message(
                    icon: Icons.apartment_outlined,
                    title: 'Nenhum empreendimento publicado',
                    detail: 'Novos registros só aparecem aqui depois da validação documental e liberação para o catálogo público.',
                  );
                }

                return LayoutBuilder(builder: (context, constraints) {
                  final columns = constraints.maxWidth > 1050 ? 3 : constraints.maxWidth > 650 ? 2 : 1;
                  return GridView.builder(
                    itemCount: filtered.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      crossAxisSpacing: 13,
                      mainAxisSpacing: 13,
                      childAspectRatio: columns == 1 ? 2.1 : 1.55,
                    ),
                    itemBuilder: (context, index) => _DevelopmentCard(
                      item: filtered[index],
                      status: _status(filtered[index]['sales_status'] as String?),
                      area: _area(filtered[index]),
                      bedrooms: _bedrooms(filtered[index]),
                    ),
                  );
                });
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _DevelopmentCard extends StatelessWidget {
  final Map<String, dynamic> item;
  final String status;
  final String area;
  final String bedrooms;

  const _DevelopmentCard({
    required this.item,
    required this.status,
    required this.area,
    required this.bedrooms,
  });

  @override
  Widget build(BuildContext context) {
    final neighborhood = item['neighborhood'] as String?;
    final city = item['municipality_name'] as String? ?? 'Paraíba';
    final units = item['total_units'];
    final delivery = item['expected_delivery_date'];

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: const Color(0xFF121E31),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFF263953)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.verified_rounded, color: Color(0xFF42D6A4), size: 17),
            const SizedBox(width: 6),
            const Expanded(child: Text('Cadastro verificado', style: TextStyle(color: Color(0xFF42D6A4), fontSize: 11, fontWeight: FontWeight.w700))),
            Text(status, style: const TextStyle(color: Color(0xFF9CB4D0), fontSize: 10)),
          ]),
          const SizedBox(height: 12),
          Text(item['name'] as String? ?? 'Empreendimento', maxLines: 2, overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          const SizedBox(height: 5),
          Row(children: [
            const Icon(Icons.location_on_outlined, size: 14, color: Color(0xFF54B5FF)),
            const SizedBox(width: 4),
            Expanded(child: Text([neighborhood, city].whereType<String>().where((s) => s.isNotEmpty).join(' · '),
                maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFF91A4BE), fontSize: 11))),
          ]),
          const Spacer(),
          Wrap(spacing: 12, runSpacing: 7, children: [
            _Fact(icon: Icons.square_foot, text: area),
            _Fact(icon: Icons.bed_outlined, text: bedrooms),
            if (units != null) _Fact(icon: Icons.apartment, text: '$units unidades declaradas'),
          ]),
          const SizedBox(height: 10),
          const Divider(color: Color(0xFF263953), height: 1),
          const SizedBox(height: 8),
          Row(children: [
            const Icon(Icons.event_outlined, size: 14, color: Color(0xFF91A4BE)),
            const SizedBox(width: 5),
            Expanded(child: Text(delivery == null ? 'Entrega não informada' : 'Previsão: $delivery',
                style: const TextStyle(color: Color(0xFF91A4BE), fontSize: 11))),
            const Text('Ver detalhes', style: TextStyle(color: Color(0xFF54B5FF), fontSize: 11, fontWeight: FontWeight.w700)),
          ]),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Fact({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
    Icon(icon, size: 14, color: const Color(0xFF54B5FF)),
    const SizedBox(width: 4),
    Text(text, style: const TextStyle(fontSize: 10, color: Color(0xFFB5C5D9))),
  ]);
}

class _Message extends StatelessWidget {
  final IconData icon;
  final String title;
  final String detail;
  final VoidCallback? action;

  const _Message({required this.icon, required this.title, required this.detail, this.action});

  @override
  Widget build(BuildContext context) => Center(child: ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 42, color: const Color(0xFF54B5FF)),
      const SizedBox(height: 12),
      Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
      const SizedBox(height: 7),
      Text(detail, textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFF91A4BE), fontSize: 12)),
      if (action != null) ...[
        const SizedBox(height: 14),
        OutlinedButton(onPressed: action, child: const Text('Tentar novamente')),
      ],
    ]),
  ));
}
