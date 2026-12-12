
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();

  bool _signup = false;
  bool _loading = false;
  bool _obscure = true;

  String? _error;

  Future<void> _submit() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final client = Supabase.instance.client;

      if (_signup) {
        await client.auth.signUp(
          email: _email.text.trim(),
          password: _password.text,
          data: {
            'full_name': _name.text.trim(),
          },
        );

        if (mounted) {
          setState(() {
            _error =
                'Cadastro enviado. Se a confirmação de e-mail estiver ativa, confirme seu endereço para entrar.';
            _signup = false;
          });
        }
      } else {
        await client.auth.signInWithPassword(
          email: _email.text.trim(),
          password: _password.text,
        );

        if (mounted) {
          context.go('/');
        }
      }
    } on AuthException catch (e) {
      if (mounted) {
        setState(() => _error = e.message);
      }
    } catch (e) {
      if (mounted) {
        setState(
          () => _error =
              'Não foi possível conectar. Confira a configuração do Supabase. Detalhe: $e',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF54B5FF),
                          Color(0xFF27C7D8),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(19),
                    ),
                    child: const Icon(
                      Icons.radar_rounded,
                      color: Color(0xFF07111F),
                      size: 36,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  'RADAR IMOBILIÁRIO PB',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                  ),
                ),

                const SizedBox(height: 5),

                const Text(
                  'INTELIGÊNCIA IMOBILIÁRIA DA PARAÍBA',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 10,
                    letterSpacing: 1.7,
                    color: Color(0xFF8CA2BE),
                  ),
                ),

                const SizedBox(height: 34),

                Text(
                  _signup ? 'Criar conta de cliente' : 'Acesse sua conta',
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 7),

                Text(
                  _signup
                      ? 'O cadastro público cria acesso de cliente.'
                      : 'Entre para acessar o Radar.',
                  style: const TextStyle(
                    color: Color(0xFF91A4BE),
                  ),
                ),

                const SizedBox(height: 22),

                if (_signup) ...[
                  TextField(
                    controller: _name,
                    decoration: const InputDecoration(
                      labelText: 'Nome completo',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                TextField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'E-mail',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                ),

                const SizedBox(height: 12),

                TextField(
                  controller: _password,
                  obscureText: _obscure,
                  decoration: InputDecoration(
                    labelText: 'Senha',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          _obscure = !_obscure;
                        });
                      },
                      icon: Icon(
                        _obscure
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                    ),
                  ),
                ),

                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    style: const TextStyle(
                      color: Color(0xFFFF9299),
                      fontSize: 12,
                    ),
                  ),
                ],

                const SizedBox(height: 20),

                FilledButton(
                  onPressed: _loading ? null : _submit,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _loading
                      ? const SizedBox(
                          width: 19,
                          height: 19,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          _signup ? 'Criar conta' : 'Entrar',
                        ),
                ),

                TextButton(
                  onPressed: () {
                    setState(() {
                      _signup = !_signup;
                      _error = null;
                    });
                  },
                  child: Text(
                    _signup
                        ? 'Já tenho uma conta · Entrar'
                        : 'Não tem conta? Criar cadastro',
                  ),
                ),

                const SizedBox(height: 18),

                const Text(
                  'A equipe interna recebe permissões por convite administrativo. O cadastro público nunca concede papel de corretor ou administrador.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0xFF7186A1),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
