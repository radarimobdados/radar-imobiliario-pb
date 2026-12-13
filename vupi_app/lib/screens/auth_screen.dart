import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  static const routeName = '/entrar';

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  bool _register = false;
  bool _busy = false;
  String? _message;

  SupabaseClient get _client => Supabase.instance.client;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _busy = true; _message = null; });
    try {
      if (_register) {
        await _client.auth.signUp(
          email: _email.text.trim(),
          password: _password.text,
          data: {
            'full_name': _name.text.trim(),
            'phone': _phone.text.trim(),
            'account_type': 'customer',
          },
        );
        if (mounted) {
          setState(() => _message =
              'Cadastro enviado. Verifique seu e-mail caso a confirmação esteja habilitada.');
        }
      } else {
        await _client.auth.signInWithPassword(
          email: _email.text.trim(),
          password: _password.text,
        );
        if (mounted) Navigator.of(context).pop(true);
      }
    } on AuthException catch (error) {
      if (mounted) setState(() => _message = error.message);
    } catch (_) {
      if (mounted) setState(() => _message = 'Não foi possível concluir. Tente novamente.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Acesse a VUPI')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(_register ? 'Crie sua conta' : 'Bem-vindo de volta',
                          style: Theme.of(context).textTheme.headlineSmall),
                      const SizedBox(height: 20),
                      if (_register) ...[
                        _field(_name, 'Nome completo'),
                        const SizedBox(height: 12),
                        _field(_phone, 'WhatsApp', keyboard: TextInputType.phone),
                        const SizedBox(height: 12),
                      ],
                      _field(_email, 'E-mail', keyboard: TextInputType.emailAddress),
                      const SizedBox(height: 12),
                      _field(_password, 'Senha', obscure: true),
                      if (_register) ...[
                        const SizedBox(height: 12),
                        _field(_confirmPassword, 'Repita a senha', obscure: true,
                          validator: (value) => value != _password.text
                              ? 'As senhas não coincidem'
                              : null),
                      ],
                      if (_message != null) ...[
                        const SizedBox(height: 12),
                        Text(_message!, style: TextStyle(
                          color: Theme.of(context).colorScheme.primary)),
                      ],
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: _busy ? null : _submit,
                        child: Text(_busy ? 'Aguarde...' :
                          (_register ? 'Criar conta' : 'Entrar')),
                      ),
                      TextButton(
                        onPressed: _busy ? null : () => setState(() {
                          _register = !_register; _message = null;
                        }),
                        child: Text(_register
                          ? 'Já tenho conta · Entrar'
                          : 'Ainda não tenho conta · Cadastrar'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(TextEditingController controller, String label, {
    bool obscure = false,
    TextInputType? keyboard,
    String? Function(String?)? validator,
  }) => TextFormField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboard,
        decoration: InputDecoration(labelText: label),
        validator: validator ?? (value) =>
            value == null || value.trim().isEmpty ? 'Campo obrigatório' : null,
      );
}
