import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../theme/vupi_theme.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});
  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  static const sections = [
    ('Visão geral', Icons.grid_view_rounded),
    ('Empreendimentos', Icons.apartment_rounded),
    ('Empresas', Icons.business_rounded),
    ('Mapa imobiliário', Icons.map_outlined),
    ('Inteligência', Icons.insights_rounded),
    ('Central de coleta', Icons.sync_rounded),
    ('Documentos', Icons.folder_open_rounded),
    ('Usuários', Icons.group_rounded),
    ('Clientes', Icons.person_search_rounded),
    ('CRM e oportunidades', Icons.view_kanban_rounded),
    ('Agenda', Icons.calendar_month_rounded),
    ('Propostas', Icons.description_outlined),
    ('Auditoria', Icons.history_rounded),
  ];
  int selected = 0;
  bool expanded = true;
  late Future<Map<String,dynamic>> dashboard;

  @override
  void initState() {
    super.initState();
    dashboard = _load();
  }

  Future<Map<String,dynamic>> _load() async {
    final value = await Supabase.instance.client.rpc('vupi_admin_dashboard');
    if (value is! Map) throw const FormatException('Resposta inválida do painel.');
    return Map<String,dynamic>.from(value);
  }

  Future<void> _refresh() async {
    final next = _load();
    setState(() => dashboard = next);
    await next;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: Row(children: [
      AnimatedContainer(
        duration: const Duration(milliseconds:180),
        width: expanded ? 246 : 76,
        color: VupiTheme.sidebar,
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.all(18),
            child: Row(children: [
              const _Mark(),
              if (expanded) ...[
                const SizedBox(width:10),
                const Expanded(child: Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                  Text('VUPI',style:TextStyle(color:Colors.white,fontSize:21,fontWeight:FontWeight.w900,letterSpacing:1.5)),
                  Text('INTELIGÊNCIA IMOBILIÁRIA',style:TextStyle(color:VupiTheme.muted,fontSize:8,letterSpacing:1)),
                ])),
              ],
            ]),
          ),
          const Divider(height:1,color:VupiTheme.border),
          Expanded(child: ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: sections.length,
            itemBuilder: (context,index) {
              final item=sections[index], active=selected==index;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical:3),
                child: ListTile(
                  dense:true,
                  shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(11)),
                  selected:active,
                  selectedTileColor:VupiTheme.cyan.withValues(alpha:.15),
                  leading:Icon(item.$2,color:active?VupiTheme.cyan:VupiTheme.muted,size:19),
                  title:expanded?Text(item.$1,style:TextStyle(color:active?Colors.white:VupiTheme.muted,fontSize:12,fontWeight:active?FontWeight.w700:FontWeight.w500)):null,
                  onTap:()=>setState(()=>selected=index),
                ),
              );
            },
          )),
          IconButton(onPressed:()=>setState(()=>expanded=!expanded),icon:Icon(expanded?Icons.chevron_left:Icons.chevron_right,color:VupiTheme.muted)),
        ]),
      ),
      Expanded(child:Column(children:[
        Container(height:62,padding:const EdgeInsets.symmetric(horizontal:24),decoration:const BoxDecoration(color:VupiTheme.topbar,border:Border(bottom:BorderSide(color:VupiTheme.border))),
          child:Row(children:[
            Text('VUPI  /  ${sections[selected].$1}',style:const TextStyle(color:VupiTheme.muted,fontSize:12)),
            const Spacer(),
            IconButton(onPressed:_refresh,icon:const Icon(Icons.refresh,color:VupiTheme.muted)),
            const CircleAvatar(radius:15,backgroundColor:VupiTheme.panelRaised,child:Icon(Icons.person,color:VupiTheme.cyan,size:18)),
            const SizedBox(width:10),
            const Text('Administrador',style:TextStyle(color:Colors.white,fontSize:12)),
            IconButton(onPressed:()=>Supabase.instance.client.auth.signOut(),icon:const Icon(Icons.logout,color:VupiTheme.muted)),
          ]),
        ),
        Expanded(child:FutureBuilder<Map<String,dynamic>>(
          future:dashboard,
          builder:(context,snapshot){
            if(snapshot.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator());
            if(snapshot.hasError)return Center(child:Column(mainAxisSize:MainAxisSize.min,children:[
              const Text('Falha ao carregar os dados',style:TextStyle(color:Colors.white)),
              const SizedBox(height:8),Text(snapshot.error.toString(),style:const TextStyle(color:VupiTheme.muted)),
              FilledButton(onPressed:_refresh,child:const Text('Tentar novamente')),
            ]));
            final data=snapshot.data??{}, metrics=Map<String,dynamic>.from(data['metrics'] as Map? ?? {});
            if(selected==0)return _Overview(metrics:metrics,runs:data['collection_runs'] as List? ?? const [],onNavigate:(i)=>setState(()=>selected=i));
            if(selected==1)return _RecordList(title:'Empreendimentos',rows:_rows(data['developments']),subtitle:'Base consolidada do Radar Imobiliário.');
            if(selected==5)return _RecordList(title:'Central de coleta',rows:_rows(data['collection_runs']),subtitle:'Execuções recentes das rotinas automatizadas.');
            return _Module(title:sections[selected].$1,icon:sections[selected].$2);
          },
        )),
      ])),
    ])),
  );

  List<Map<String,dynamic>> _rows(dynamic v)=>v is List?v.whereType<Map>().map((e)=>Map<String,dynamic>.from(e)).toList():[];
}

class _Mark extends StatelessWidget {
  const _Mark();
  @override
  Widget build(BuildContext context)=>Container(width:38,height:38,decoration:BoxDecoration(gradient:const LinearGradient(colors:[VupiTheme.cyan,Color(0xFF4B8CFF)]),borderRadius:BorderRadius.circular(11)),child:const Icon(Icons.real_estate_agent_rounded,color:VupiTheme.ink,size:24));
}

class _Overview extends StatelessWidget {
  const _Overview({required this.metrics,required this.runs,required this.onNavigate});
  final Map<String,dynamic> metrics; final List runs; final ValueChanged<int> onNavigate;
  @override
  Widget build(BuildContext context){
    final cards=[
      ('Empreendimentos','developments',Icons.apartment),
      ('Empresas mapeadas','developers',Icons.business),
      ('Unidades cadastradas','units',Icons.home_work_outlined),
      ('Candidatos para revisar','needs_review',Icons.fact_check_outlined),
      ('Leads recebidos','leads',Icons.person_add_alt),
      ('Visitas futuras','appointments',Icons.event_available),
      ('Propostas em andamento','proposals',Icons.description_outlined),
      ('Vendas registradas','sales',Icons.handshake_outlined),
    ];
    return ListView(padding:const EdgeInsets.all(28),children:[
      const Text('Olá, administrador',style:TextStyle(color:VupiTheme.muted,fontSize:12)),
      const SizedBox(height:6),
      Text('Visão geral',style:Theme.of(context).textTheme.headlineMedium?.copyWith(color:Colors.white,fontWeight:FontWeight.w800)),
      const SizedBox(height:6),
      const Text('Inteligência imobiliária e operação comercial em um só lugar.',style:TextStyle(color:VupiTheme.muted)),
      const SizedBox(height:22),
      LayoutBuilder(builder:(context,c){
        final n=c.maxWidth>1050?4:c.maxWidth>620?2:1;
        return GridView.builder(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),itemCount:cards.length,
          gridDelegate:SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:n,crossAxisSpacing:14,mainAxisSpacing:14,childAspectRatio:2.2),
          itemBuilder:(context,i){final x=cards[i];return Container(padding:const EdgeInsets.all(18),decoration:BoxDecoration(color:VupiTheme.panel,borderRadius:BorderRadius.circular(17),border:Border.all(color:VupiTheme.border)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Icon(x.$3,color:VupiTheme.cyan,size:22),const Spacer(),
            Text((metrics[x.$2]??0).toString(),style:const TextStyle(color:Colors.white,fontSize:26,fontWeight:FontWeight.w800)),
            Text(x.$1,style:const TextStyle(color:Colors.white,fontSize:12,fontWeight:FontWeight.w700)),
            const Text('Indicador calculado no banco',style:TextStyle(color:VupiTheme.muted,fontSize:9)),
          ]);});
      }),
      const SizedBox(height:20),
      LayoutBuilder(builder:(context,c){
        final left=Container(padding:const EdgeInsets.all(18),decoration:BoxDecoration(color:VupiTheme.panel,borderRadius:BorderRadius.circular(17),border:Border.all(color:VupiTheme.border)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          const Row(children:[Icon(Icons.map_outlined,color:VupiTheme.cyan),SizedBox(width:9),Text('Cobertura geográfica',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w700))]),
          const SizedBox(height:16),const Chip(label:Text('Campina Grande · PB')),
        ]));
        final right=Container(padding:const EdgeInsets.all(18),decoration:BoxDecoration(color:VupiTheme.panel,borderRadius:BorderRadius.circular(17),border:Border.all(color:VupiTheme.border)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          const Row(children:[Icon(Icons.sync,color:VupiTheme.cyan),SizedBox(width:9),Text('Central de atualização',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w700))]),
          const SizedBox(height:14),
          if(runs.isEmpty)const Text('Nenhuma execução registrada.',style:TextStyle(color:VupiTheme.muted))
          else ...runs.take(5).whereType<Map>().map((r)=>Padding(padding:const EdgeInsets.only(bottom:9),child:Row(children:[
            Icon(Icons.circle,size:7,color:r['status']=='failed'?Colors.redAccent:VupiTheme.cyan),
            const SizedBox(width:9),Expanded(child:Text(r['status']?.toString()??'—',style:const TextStyle(color:Colors.white,fontSize:11))),
            Text('${r['records_seen']??0} registros',style:const TextStyle(color:VupiTheme.muted,fontSize:10)),
          ]))),
        ]));
        if(c.maxWidth<760)return Column(children:[left,const SizedBox(height:12),right]);
        return Row(crossAxisAlignment:CrossAxisAlignment.start,children:[Expanded(flex:3,child:left),const SizedBox(width:14),Expanded(flex:2,child:right)]);
      }),
      const SizedBox(height:18),
      const Text('Acesso rápido',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w700)),
      const SizedBox(height:10),
      Wrap(spacing:8,runSpacing:8,children:[
        ActionChip(label:const Text('Empreendimentos'),onPressed:()=>onNavigate(1)),
        ActionChip(label:const Text('Empresas'),onPressed:()=>onNavigate(2)),
        ActionChip(label:const Text('CRM'),onPressed:()=>onNavigate(9)),
        ActionChip(label:const Text('Agenda'),onPressed:()=>onNavigate(10)),
        ActionChip(label:const Text('Propostas'),onPressed:()=>onNavigate(11)),
      ]),
    ]);
  }
}

class _RecordList extends StatelessWidget {
  const _RecordList({required this.title,required this.subtitle,required this.rows});
  final String title,subtitle; final List<Map<String,dynamic>> rows;
  @override
  Widget build(BuildContext context)=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Padding(padding:const EdgeInsets.fromLTRB(28,24,28,14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(title,style:Theme.of(context).textTheme.headlineMedium?.copyWith(color:Colors.white,fontWeight:FontWeight.w800)),
      Text(subtitle,style:const TextStyle(color:VupiTheme.muted)),
    ])),
    Expanded(child:rows.isEmpty?const Center(child:Text('Nenhum registro disponível.',style:TextStyle(color:VupiTheme.muted))):ListView.builder(padding:const EdgeInsets.all(18),itemCount:rows.length,itemBuilder:(context,i){
      final r=rows[i];return Card(child:ListTile(title:Text(r['name']?.toString()??r['candidate_name']?.toString()??'Execução ${r['status']??''}'),subtitle:Text([r['developer_name'],r['neighborhood'],r['sales_status'],r['construction_stage'],r['review_status']].where((v)=>v!=null).join(' · ')),trailing:Text(r['completeness_percent']?.toString()??'')));
    })),
  ]);
}

class _Module extends StatelessWidget {
  const _Module({required this.title,required this.icon});
  final String title; final IconData icon;
  @override
  Widget build(BuildContext context)=>Center(child:Container(padding:const EdgeInsets.all(28),constraints:const BoxConstraints(maxWidth:500),decoration:BoxDecoration(color:VupiTheme.panel,borderRadius:BorderRadius.circular(18),border:Border.all(color:VupiTheme.border)),child:Column(mainAxisSize:MainAxisSize.min,children:[
    Icon(icon,color:VupiTheme.cyan,size:42),const SizedBox(height:16),
    Text(title,style:const TextStyle(color:Colors.white,fontSize:20,fontWeight:FontWeight.w800)),
    const SizedBox(height:8),const Text('Módulo previsto na especificação funcional. As operações de gravação e gestão serão habilitadas após a validação das permissões específicas.',textAlign:TextAlign.center,style:TextStyle(color:VupiTheme.muted)),
  ])));
}
