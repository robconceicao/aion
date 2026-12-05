import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../../../core/supabase_config.dart';

class RecoverPasswordScreen extends StatefulWidget {
  const RecoverPasswordScreen({super.key, required this.email});
  final String email;

  @override
  State<RecoverPasswordScreen> createState() => _RecoverPasswordScreenState();
}

class _RecoverPasswordScreenState extends State<RecoverPasswordScreen> {
  late final _email = TextEditingController(text: widget.email);
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _repeat = TextEditingController();
  // A sessão temporária de recuperação fica fora da sessão de login do Aion.
  final _client = Dio(BaseOptions(
    baseUrl: '${SupabaseConfig.url}/auth/v1',
    headers: {'apikey': SupabaseConfig.anonKey},
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 30),
  ));
  String? _recoveryToken;
  bool _sent = false;
  bool get _verified => _recoveryToken != null;
  bool _busy = false;
  String _message = '';

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    _password.dispose();
    _repeat.dispose();
    _client.close(force: true);
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    final email = _email.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      setState(() => _message = 'Informe o e-mail da conta.');
      return;
    }
    if (_sent && (_password.text.isEmpty || _password.text != _repeat.text || (!_verified && _code.text.trim().isEmpty))) {
      setState(() => _message = 'Preencha o código recebido e repita a nova senha exatamente.');
      return;
    }
    setState(() { _busy = true; _message = ''; });
    try {
      if (!_sent) {
        await _client.post('/recover', data: {'email': email});
        if (mounted) setState(() {
          _sent = true;
          _message = 'Se houver uma conta para esse endereço, você poderá receber um código. Confira também a pasta de spam.';
        });
        return;
      }
      if (!_verified) {
        final result = await _client.post<Map<String, dynamic>>('/verify',
          data: {'email': email, 'token': _code.text.trim(), 'type': 'recovery'});
        final token = result.data?['access_token'];
        if (token is! String || token.isEmpty) throw const FormatException();
        if (!mounted) return;
        setState(() => _recoveryToken = token);
      }
      await _client.put('/user', data: {'password': _password.text},
        options: Options(headers: {'Authorization': 'Bearer $_recoveryToken'}));
      if (mounted) Navigator.pop(context, true);
    } on DioException catch (e) {
      if (mounted) setState(() {
        final data = e.response?.data;
        _message = switch (data is Map ? data['error_code'] : null) {
          'otp_expired' => 'O código é inválido ou expirou. Volte e solicite outro.',
          'weak_password' => 'Escolha uma senha mais forte e tente novamente.',
          'same_password' => 'Escolha uma senha diferente da anterior.',
          'over_email_send_rate_limit' => 'Aguarde antes de solicitar outro e-mail.',
          _ => 'Não foi possível concluir. Confira os dados e tente novamente.',
        };
      });
    } catch (_) {
      if (mounted) setState(() => _message = 'Confira a conexão e tente novamente.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Recuperar senha')),
    body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 440),
      child: ListView(shrinkWrap: true, padding: const EdgeInsets.all(24), children: [
        TextField(controller: _email, enabled: !_sent && !_busy, keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: 'E-mail da conta')),
        if (_sent) ...[
          TextField(controller: _code, enabled: !_verified && !_busy, keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Código recebido por e-mail')),
          TextField(controller: _password, enabled: !_busy, obscureText: true,
            decoration: const InputDecoration(labelText: 'Nova senha')),
          TextField(controller: _repeat, enabled: !_busy, obscureText: true,
            decoration: const InputDecoration(labelText: 'Confirmar nova senha')),
        ],
        if (_message.isNotEmpty) Padding(padding: const EdgeInsets.symmetric(vertical: 12),
          child: Semantics(liveRegion: true, child: Text(_message))),
        const SizedBox(height: 20),
        ElevatedButton(onPressed: _busy ? null : _submit,
          child: Text(_busy ? 'Aguarde…' : _sent ? 'Salvar nova senha' : 'Enviar código')),
      ]),
    )),
  );
}
