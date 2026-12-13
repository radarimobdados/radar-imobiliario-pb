import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/catalog_repository.dart';

class BrokerScreen extends StatefulWidget {
  const BrokerScreen({super.key});
  static const routeName = '/corretor';

  @override
  State<BrokerScreen> createState() => _BrokerScreenState();
}

class _BrokerScreenState extends State<BrokerScreen> {
  late final Future<bool> _access;

  @override
  void initState() {
    super.initState();
    _access = CatalogRepository(Supabase.instance.client).hasBrokerAccess();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Área profissional')),
      body: FutureBuilder<bool>(
        future: _access,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const _AccessMessage(
              title: 'Acesso profissional ainda não configurado',
              detail: 'A permissão segura do usuário precisa ser liberada no banco. '
                  'O aplicativo não concede acesso por dados editáveis do cadastro.',
            );
          }
          if (snapshot.data != true) {
            return const _AccessMessage(
              title: 'Área restrita',
              detail: 'Esta conta ainda não possui uma permissão profissional ativa.',
            );
          }
          return const _AccessMessage(
            title: 'Bem-vindo à VUPI',
            detail: 'A fundação do portal profissional está pronta. '
                'Os módulos de empreendimentos, CRM e agenda serão conectados '
                'às estruturas próprias após a validação das permissões e migrations.',
          );
        },
      ),
    );
  }
}

class _AccessMessage extends StatelessWidget {
  const _AccessMessage({required this.title, required this.detail});
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Card(child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.lock_outline_rounded, size: 42),
            const SizedBox(height: 16),
            Text(title, style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(detail, textAlign: TextAlign.center),
          ]),
        )),
      ),
    ),
  );
}
