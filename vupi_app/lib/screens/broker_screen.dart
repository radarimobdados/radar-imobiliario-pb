import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/catalog_repository.dart';
import 'admin_dashboard_screen.dart';

class BrokerScreen extends StatefulWidget {
  const BrokerScreen({super.key});
  static const routeName = '/corretor';
  @override
  State<BrokerScreen> createState() => _BrokerScreenState();
}

class _BrokerScreenState extends State<BrokerScreen> {
  late final Future<String?> _role;
  @override
  void initState() {
    super.initState();
    _role = CatalogRepository(Supabase.instance.client).currentAccessRole();
  }
  @override
  Widget build(BuildContext context) => FutureBuilder<String?>(
    future: _role,
    builder: (context,snapshot) {
      if(snapshot.connectionState==ConnectionState.waiting) return const Scaffold(body:Center(child:CircularProgressIndicator()));
      if(snapshot.hasError) return const _Message(title:'Falha ao validar acesso',detail:'Confira sua conexão e tente novamente.');
      final role=snapshot.data;
      if(role=='admin'||role=='manager') return const AdminDashboardScreen();
      if(role=='broker') return const _Message(title:'Área do corretor',detail:'Seu perfil profissional está ativo.');
      return const _Message(title:'Área restrita',detail:'Esta conta não possui uma permissão profissional ativa.');
    },
  );
}
class _Message extends StatelessWidget {
  const _Message({required this.title,required this.detail});
  final String title,detail;
  @override
  Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Área profissional')),
    body:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:520),child:Card(child:Padding(padding:const EdgeInsets.all(28),child:Column(mainAxisSize:MainAxisSize.min,children:[
      const Icon(Icons.lock_outline_rounded,size:42),const SizedBox(height:16),
      Text(title,style:Theme.of(context).textTheme.titleLarge,textAlign:TextAlign.center),
      const SizedBox(height:8),Text(detail,textAlign:TextAlign.center),
    ]))))),
  );
}
