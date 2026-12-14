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
            if(selected==1)return const _DevelopmentsPanel();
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


class _DevelopmentsPanel extends StatefulWidget {
  const _DevelopmentsPanel();
  @override
  State<_DevelopmentsPanel> createState() => _DevelopmentsPanelState();
}

class _DevelopmentsPanelState extends State<_DevelopmentsPanel> {
  final _search = TextEditingController();
  final _min = TextEditingController();
  final _max = TextEditingController();
  String _neighborhood = 'Todos os bairros';
  String _stage = 'Todas as fases';
  final Set<String> _amenityFilter = {};
  List<Map<String,dynamic>> _items = [];
  List<Map<String,dynamic>> _amenities = [];
  List<Map<String,dynamic>> _developers = [];
  List<Map<String,dynamic>> _municipalities = [];
  bool _loading = true;

  static const stages = {'pre_launch':'Pré-lançamento','launch':'Lançamento','under_construction':'Em construção','ready_new_stock':'Pronto para morar','completed':'Concluído','planned':'Na planta'};
  static const sales = {'available':'Disponível','limited':'Poucas unidades','sold_out':'Esgotado','unknown':'Não informado'};
  static const types = {'residential':'Residencial','commercial':'Comercial','mixed_use':'Uso misto','horizontal_condominium':'Condomínio horizontal','vertical_condominium':'Condomínio vertical','lot':'Loteamento','house':'Casa','apartment':'Apartamento'};

  @override
  void initState(){super.initState();_load();}
  @override
  void dispose(){_search.dispose();_min.dispose();_max.dispose();super.dispose();}

  Future<void> _load() async {
    setState(()=>_loading=true);
    try {
      final db=Supabase.instance.client;
      final data=await Future.wait([
        db.from('developments').select('*, developer:developers(trade_name,sales_phone,sales_whatsapp,sales_email,website_url), source:data_sources(name), municipality:municipalities(name,state_code), units:development_units(unit_code,unit_type,bedrooms,private_area_m2,asking_price,condominium_fee,iptu_annual), amenities:development_amenities(status,details,amenity:amenity_catalog(name))').order('name'),
        db.from('amenity_catalog').select('id,name').order('name'),
        db.from('developers').select('id,trade_name').order('trade_name'),
        db.from('municipalities').select('id,name,state_code').eq('is_active',true).order('name'),
      ]);
      if(!mounted)return;
      setState((){
        _items=List<Map<String,dynamic>>.from(data[0] as List);
        _amenities=List<Map<String,dynamic>>.from(data[1] as List);
        _developers=List<Map<String,dynamic>>.from(data[2] as List);
        _municipalities=List<Map<String,dynamic>>.from(data[3] as List);
        _loading=false;
      });
    } catch(e) {
      if(mounted){setState(()=>_loading=false);ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Falha ao carregar: '+e.toString())));}
    }
  }

  double? _number(String value) {
    final v=value.replaceAll('R\$', '').replaceAll(' ', '').replaceAll('.', '').replaceAll(',', '.');
    return double.tryParse(v);
  }
  String _money(dynamic value) {
    if(value==null)return 'A consultar';
    final n=value is num?value.toDouble():double.tryParse(value.toString());
    if(n==null)return 'A consultar';
    final p=n.toStringAsFixed(2).split('.');
    final whole=p[0].replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'),(m)=>'.');
    return 'R\$ '+whole+','+p[1];
  }
  String _label(Map<String,String> map,dynamic value)=>map[value?.toString()]??'Não informado';

  List<Map<String,dynamic>> get _filtered {
    final q=_search.text.trim().toLowerCase(), low=_number(_min.text), high=_number(_max.text);
    return _items.where((r){
      final d=r['developer'] as Map?;
      final text=(r['name'].toString()+' '+(r['neighborhood']??'').toString()+' '+(d?['trade_name']??'').toString()).toLowerCase();
      final units=(r['units'] as List? ?? const []).whereType<Map>().toList();
      final prices=units.map((u)=>u['asking_price']).whereType<num>().toList();
      final minPrice=prices.isEmpty?null:prices.reduce((a,b)=>a<b?a:b);
      final names=(r['amenities'] as List? ?? const []).map((a)=>a['amenity']?['name']?.toString()).whereType<String>().toSet();
      return (q.isEmpty||text.contains(q))&&(_neighborhood=='Todos os bairros'||r['neighborhood']==_neighborhood)&&(_stage=='Todas as fases'||r['construction_stage']==_stage)&&(low==null||(minPrice!=null&&minPrice>=low))&&(high==null||(minPrice!=null&&minPrice<=high))&&(_amenityFilter.isEmpty||_amenityFilter.every(names.contains));
    }).toList();
  }

  Future<void> _publish(Map<String,dynamic> r,bool value) async {
    try {
      await Supabase.instance.client.from('developments').update({'public_listing':value}).eq('id',r['id']);
      if(mounted){setState(()=>r['public_listing']=value);ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(value?'Publicado para clientes':'Oculto dos clientes')));}
    } catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Não foi possível alterar: '+e.toString())));}
  }

  Future<void> _edit([Map<String,dynamic>? row]) async {
    final name=TextEditingController(text:row?['name']?.toString()??'');
    final address=TextEditingController(text:row?['address']?.toString()??'');
    final neighborhood=TextEditingController(text:row?['neighborhood']?.toString()??'');
    final description=TextEditingController(text:row?['description']?.toString()??'');
    final towers=TextEditingController(text:row?['total_towers']?.toString()??'');
    final units=TextEditingController(text:row?['total_units']?.toString()??'');
    String? municipality=row?['municipality_id']?.toString();
    String? developer=row?['developer_id']?.toString();
    String type=row?['development_type']?.toString()??'residential';
    String stage=row?['construction_stage']?.toString()??'under_construction';
    String status=row?['sales_status']?.toString()??'available';
    final amenityIds=<String>{};
    for(final a in (row?['amenities'] as List? ?? const [])){
      final n=a['amenity']?['name'];
      final found=_amenities.where((x)=>x['name']==n);
      if(found.isNotEmpty)amenityIds.add(found.first['id'].toString());
    }
    final propertyTypes=<String>{...(row?['property_types'] as List? ?? const []).map((e)=>e.toString())};
    final key=GlobalKey<FormState>();
    final ok=await showDialog<bool>(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,setD)=>AlertDialog(
      backgroundColor:VupiTheme.panel,
      title:Text(row==null?'Cadastrar empreendimento':'Editar empreendimento',style:const TextStyle(color:Colors.white)),
      content:SizedBox(width:600,child:SingleChildScrollView(child:Form(key:key,child:Column(mainAxisSize:MainAxisSize.min,children:[
        _field(name,'Nome do empreendimento',required:true),
        DropdownButtonFormField<String>(initialValue:municipality,decoration:const InputDecoration(labelText:'Município'),items:_municipalities.map((m)=>DropdownMenuItem(value:m['id'].toString(),child:Text(m['name'].toString()+' - '+m['state_code'].toString()))).toList(),onChanged:(v)=>setD(()=>municipality=v),validator:(v)=>v==null?'Selecione o município':null),
        const SizedBox(height:10),
        DropdownButtonFormField<String>(initialValue:developer,decoration:const InputDecoration(labelText:'Construtora / incorporadora'),items:[const DropdownMenuItem<String>(value:null,child:Text('Não informada')),..._developers.map((d)=>DropdownMenuItem(value:d['id'].toString(),child:Text(d['trade_name'].toString())))],onChanged:(v)=>setD(()=>developer=v)),
        const SizedBox(height:10),
        DropdownButtonFormField<String>(initialValue:type,decoration:const InputDecoration(labelText:'Tipo de empreendimento'),items:types.entries.map((e)=>DropdownMenuItem(value:e.key,child:Text(e.value))).toList(),onChanged:(v)=>setD(()=>type=v??'residential')),
        const SizedBox(height:10),_field(address,'Endereço'),_field(neighborhood,'Bairro'),
        DropdownButtonFormField<String>(initialValue:stage,decoration:const InputDecoration(labelText:'Fase do empreendimento'),items:stages.entries.map((e)=>DropdownMenuItem(value:e.key,child:Text(e.value))).toList(),onChanged:(v)=>setD(()=>stage=v??'under_construction')),
        const SizedBox(height:10),
        DropdownButtonFormField<String>(initialValue:status,decoration:const InputDecoration(labelText:'Situação das vendas'),items:sales.entries.map((e)=>DropdownMenuItem(value:e.key,child:Text(e.value))).toList(),onChanged:(v)=>setD(()=>status=v??'available')),
        const SizedBox(height:12),const Align(alignment:Alignment.centerLeft,child:Text('Tipos de imóvel',style:TextStyle(color:VupiTheme.muted))),
        Wrap(spacing:5,children:['Apartamento','Casa','Cobertura','Studio','Terreno','Sala comercial','Loja'].map((p)=>FilterChip(label:Text(p),selected:propertyTypes.contains(p),onSelected:(v)=>setD(()=>v?propertyTypes.add(p):propertyTypes.remove(p)))).toList()),
        const SizedBox(height:12),const Align(alignment:Alignment.centerLeft,child:Text('Lazer e comodidades',style:TextStyle(color:VupiTheme.muted))),
        Wrap(spacing:5,runSpacing:4,children:_amenities.map((a)=>FilterChip(label:Text(a['name'].toString()),selected:amenityIds.contains(a['id'].toString()),onSelected:(v)=>setD(()=>v?amenityIds.add(a['id'].toString()):amenityIds.remove(a['id'].toString())))).toList()),
        Row(children:[Expanded(child:_field(towers,'Quantidade de torres',number:true)),const SizedBox(width:8),Expanded(child:_field(units,'Quantidade de unidades',number:true))]),
        _field(description,'Descrição',maxLines:3),
      ])))),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancelar')),FilledButton(onPressed:()=>Navigator.pop(ctx,key.currentState?.validate()==true),child:const Text('Salvar'))],
    )));
    if(ok==true){
      try{
        final m=_municipalities.firstWhere((x)=>x['id'].toString()==municipality);
        final payload=<String,dynamic>{'name':name.text.trim(),'municipality_id':municipality,'developer_id':developer,'development_type':type,'property_types':propertyTypes.toList(),'construction_stage':stage,'sales_status':status,'address':address.text.trim(),'neighborhood':neighborhood.text.trim(),'city':m['name'],'state_code':m['state_code'],'total_towers':int.tryParse(towers.text),'total_units':int.tryParse(units.text),'description':description.text.trim()};
        final db=Supabase.instance.client;
        dynamic id;
        if(row==null){payload['public_listing']=false;final result=await db.from('developments').insert(payload).select('id').single();id=result['id'];}
        else{await db.from('developments').update(payload).eq('id',row['id']);id=row['id'];}
        await db.from('development_amenities').delete().eq('development_id',id);
        if(amenityIds.isNotEmpty){await db.from('development_amenities').insert(amenityIds.map((a)=>{'development_id':id,'amenity_id':a,'status':'available'}).toList());}
        await _load();
      }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Erro ao salvar empreendimento: '+e.toString())));}
    }
    for(final x in [name,address,neighborhood,description,towers,units]){x.dispose();}
  }

  Widget _field(TextEditingController c,String label,{bool required=false,bool number=false,int maxLines=1})=>Padding(
    padding:const EdgeInsets.only(top:10),
    child:TextFormField(controller:c,maxLines:maxLines,keyboardType:number?TextInputType.number:TextInputType.text,decoration:InputDecoration(labelText:label),validator:required?(v)=>v==null||v.trim().isEmpty?'Campo obrigatório':null:null),
  );

  void _details(Map<String,dynamic> r){
    final dev=r['developer'] as Map?;
    final amenities=(r['amenities'] as List? ?? const []).whereType<Map>().map((a)=>a['amenity']?['name']?.toString()).whereType<String>().toList();
    final units=(r['units'] as List? ?? const []).whereType<Map>().toList();
    final auto=r['primary_source_id']!=null;
    showDialog(context:context,builder:(ctx)=>AlertDialog(
      backgroundColor:VupiTheme.panel,
      title:Row(children:[Icon(auto?Icons.cloud_sync_outlined:Icons.edit_note,color:auto?VupiTheme.cyan:VupiTheme.purple),const SizedBox(width:8),Expanded(child:Text(r['name'].toString(),style:const TextStyle(color:Colors.white)))]),
      content:SizedBox(width:580,child:SingleChildScrollView(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        _detail('Origem',auto?'Base automática':'Cadastro manual'),_detail('Endereço',r['address']),_detail('Bairro',r['neighborhood']),_detail('Cidade',r['city']),
        _detail('Construtora',dev?['trade_name']),_detail('Telefone',dev?['sales_phone']??dev?['sales_whatsapp']),_detail('E-mail',dev?['sales_email']),_detail('Site',dev?['website_url']),
        _detail('Tipo',types[r['development_type']]??r['development_type']),_detail('Tipos de imóvel',(r['property_types'] as List? ?? const []).join(', ')),
        _detail('Fase',_label(stages,r['construction_stage'])),_detail('Situação das vendas',_label(sales,r['sales_status'])),_detail('Torres',r['total_towers']),_detail('Unidades',r['total_units']),_detail('Descrição',r['description']),
        const SizedBox(height:12),const Text('Lazer e comodidades',style:TextStyle(color:VupiTheme.cyan,fontWeight:FontWeight.bold)),Wrap(spacing:5,children:amenities.map((a)=>Chip(label:Text(a))).toList()),
        const SizedBox(height:12),const Text('Unidades e valores',style:TextStyle(color:VupiTheme.cyan,fontWeight:FontWeight.bold)),
        ...units.map((u)=>Padding(padding:const EdgeInsets.symmetric(vertical:4),child:Text((u['unit_code']??u['unit_type']??'Unidade').toString()+' · '+(u['bedrooms']??'—').toString()+' quartos · '+(u['private_area_m2']??'—').toString()+' m² · '+_money(u['asking_price']),style:const TextStyle(color:VupiTheme.muted)))),
      ]))),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Fechar')),FilledButton.icon(onPressed:(){Navigator.pop(ctx);_edit(r);},icon:const Icon(Icons.edit),label:const Text('Editar informações'))],
    ));
  }

  Widget _detail(String label,dynamic value){if(value==null||value.toString().isEmpty||value.toString()=='null')return const SizedBox.shrink();return Padding(padding:const EdgeInsets.only(top:7),child:Text(label+': '+value.toString(),style:const TextStyle(color:VupiTheme.muted,fontSize:12)));}

  @override
  Widget build(BuildContext context){
    final neighborhoods=_items.map((r)=>r['neighborhood']?.toString()).whereType<String>().where((s)=>s.isNotEmpty).toSet().toList()..sort();
    return Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Padding(padding:const EdgeInsets.fromLTRB(26,22,26,12),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Row(children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('Empreendimentos',style:Theme.of(context).textTheme.headlineMedium?.copyWith(color:Colors.white,fontWeight:FontWeight.w800)),const Text('Cadastros automáticos e manuais. Você controla o que os clientes podem visualizar.',style:TextStyle(color:VupiTheme.muted))])),IconButton(onPressed:_load,icon:const Icon(Icons.refresh,color:VupiTheme.cyan)),FilledButton.icon(onPressed:()=>_edit(),icon:const Icon(Icons.add),label:const Text('Novo empreendimento'))]),
        const SizedBox(height:14),
        Wrap(spacing:8,runSpacing:8,children:[
          SizedBox(width:230,child:TextField(controller:_search,onChanged:(_)=>setState((){}),decoration:const InputDecoration(prefixIcon:Icon(Icons.search),labelText:'Buscar empreendimento'))),
          SizedBox(width:170,child:DropdownButtonFormField<String>(initialValue:_neighborhood,decoration:const InputDecoration(labelText:'Bairro'),items:['Todos os bairros',...neighborhoods].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>setState(()=>_neighborhood=v??'Todos os bairros'))),
          SizedBox(width:170,child:DropdownButtonFormField<String>(initialValue:_stage,decoration:const InputDecoration(labelText:'Fase'),items:['Todas as fases',...stages.keys].map((v)=>DropdownMenuItem(value:v,child:Text(v=='Todas as fases'?v:_label(stages,v)))).toList(),onChanged:(v)=>setState(()=>_stage=v??'Todas as fases'))),
          SizedBox(width:130,child:TextField(controller:_min,onChanged:(_)=>setState((){}),keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Preço mínimo'))),
          SizedBox(width:130,child:TextField(controller:_max,onChanged:(_)=>setState((){}),keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Preço máximo'))),
          OutlinedButton.icon(onPressed:()=>showDialog(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,setD)=>AlertDialog(backgroundColor:VupiTheme.panel,title:const Text('Comodidades desejadas'),content:SizedBox(width:420,child:SingleChildScrollView(child:Wrap(spacing:5,children:_amenities.map((a)=>FilterChip(label:Text(a['name'].toString()),selected:_amenityFilter.contains(a['name']),onSelected:(v){setD(()=>v?_amenityFilter.add(a['name'].toString()):_amenityFilter.remove(a['name'].toString()));setState((){});})).toList()))),actions:[TextButton(onPressed:(){setState(()=>_amenityFilter.clear());Navigator.pop(ctx);},child:const Text('Limpar')),FilledButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Aplicar'))]))),icon:const Icon(Icons.tune),label:Text(_amenityFilter.isEmpty?'Comodidades':_amenityFilter.length.toString()+' selecionadas')),
        ]),
        const SizedBox(height:8),const Wrap(spacing:14,children:[_OriginLegend(icon:Icons.cloud_sync_outlined,label:'Base automática'),_OriginLegend(icon:Icons.edit_note_rounded,label:'Cadastro manual')]),
      ])),
      Expanded(child:_loading?const Center(child:CircularProgressIndicator()):_filtered.isEmpty?const Center(child:Text('Nenhum empreendimento encontrado.',style:TextStyle(color:VupiTheme.muted))):ListView.builder(padding:const EdgeInsets.fromLTRB(22,4,22,24),itemCount:_filtered.length,itemBuilder:(context,i){
        final r=_filtered[i],auto=r['primary_source_id']!=null,dev=r['developer'] as Map?,amenities=(r['amenities'] as List? ?? const []).whereType<Map>().map((a)=>a['amenity']?['name']?.toString()).whereType<String>().toList();
        final unitRows=(r['units'] as List? ?? const []).whereType<Map>().toList();final prices=unitRows.map((u)=>u['asking_price']).whereType<num>().toList();final low=prices.isEmpty?null:prices.reduce((a,b)=>a<b?a:b);
        return Card(child:ExpansionTile(leading:Icon(auto?Icons.cloud_sync_outlined:Icons.edit_note_rounded,color:auto?VupiTheme.cyan:VupiTheme.purple,size:26),title:Text(r['name'].toString(),style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w700)),subtitle:Text((r['neighborhood']??'Bairro não informado').toString()+' · '+(dev?['trade_name']??'Construtora não informada').toString(),style:const TextStyle(color:VupiTheme.muted)),trailing:Row(mainAxisSize:MainAxisSize.min,children:[Text(r['public_listing']==true?'Publicado':'Oculto',style:const TextStyle(color:VupiTheme.muted,fontSize:10)),Switch(value:r['public_listing']==true,onChanged:(v)=>_publish(r,v),activeColor:VupiTheme.cyan)]),children:[Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Wrap(spacing:6,children:[Chip(label:Text(auto?'Coleta automática':'Cadastro manual')),Chip(label:Text(_label(stages,r['construction_stage']))),if(low!=null)Chip(label:Text('A partir de '+_money(low)))]),_detail('Endereço',r['address']),_detail('Construtora',dev?['trade_name']),_detail('Comodidades',amenities.join(' · ')),Align(alignment:Alignment.centerRight,child:Wrap(children:[TextButton.icon(onPressed:()=>_details(r),icon:const Icon(Icons.open_in_full),label:const Text('Ver informações')),FilledButton.tonalIcon(onPressed:()=>_edit(r),icon:const Icon(Icons.edit),label:const Text('Editar'))]))]))]));
      })),
    ]);
  }
}

class _OriginLegend extends StatelessWidget{
  const _OriginLegend({required this.icon,required this.label});
  final IconData icon;final String label;
  @override
  Widget build(BuildContext context)=>Row(mainAxisSize:MainAxisSize.min,children:[Icon(icon,size:16,color:VupiTheme.cyan),const SizedBox(width:5),Text(label,style:const TextStyle(color:VupiTheme.muted,fontSize:11))]);
}
