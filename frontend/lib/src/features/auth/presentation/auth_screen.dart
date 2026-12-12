import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../core/supabase_config.dart';
import '../../../core/api_service.dart';
import 'recover_password_screen.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme.dart';
import '../../dream/presentation/widgets/aion_logo.dart';
import '../../../core/widgets/cinematic_background.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, this.resumeDreamFor});
  final String? resumeDreamFor;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isLogin = true;
  bool _isLoading = false;
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmationController = TextEditingController();
  bool _showPassword = false;
  final _nameController = TextEditingController();
  String? _selectedGender;
  bool _awaitingGoogle = false;
  StreamSubscription<AuthState>? _authChanges;

  @override
  void initState() {
    super.initState();
    if (widget.resumeDreamFor == null && Supabase.instance.client.auth.currentSession != null) {
      _isLoading = true;
      _checkActiveSession();
    }
    _authChanges = Supabase.instance.client.auth.onAuthStateChange.listen((state) {
      if (_awaitingGoogle && mounted && state.event == AuthChangeEvent.signedIn && state.session != null) {
        _awaitingGoogle = false;
        _afterSignIn();
      }
    }, onError: (Object error) {
      if (_awaitingGoogle && mounted) {
        _awaitingGoogle = false;
        _notify('O Google não concluiu a entrada. Tente novamente.');
      }
    });
  }

  @override
  void dispose() {
    _authChanges?.cancel();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmationController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _selectLogin(bool login) {
    if (_isLogin == login || _isLoading) return;
    _switchMode(login);
  }

  void _switchMode(bool login) {
    _passwordController.clear();
    _confirmationController.clear();
    setState(() {
      _isLogin = login;
      _showPassword = false;
    });
  }

  void _afterSignIn() {
    final owner = widget.resumeDreamFor;
    if (owner == null) {
      Navigator.pushReplacementNamed(context, '/license');
    } else if (Supabase.instance.client.auth.currentUser?.id == owner) {
      Navigator.pop(context);
    } else {
      Navigator.pushNamedAndRemoveUntil(context, '/license', (_) => false);
    }
  }

  Future<void> _checkActiveSession() async {
    final auth = Supabase.instance.client.auth;
    try {
      final session = await ApiService.ensureFreshSession().timeout(const Duration(seconds: 15));
      if (session == null) return;
      final result = await auth.getUser(session.accessToken).timeout(const Duration(seconds: 15));
      if (mounted && result.user?.id == session.user.id && auth.currentUser?.id == session.user.id) {
        _afterSignIn();
      }
    } catch (_) {
      if (mounted) _notify('Não foi possível validar a sessão salva. Confira a conexão ou entre novamente.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AionTheme.darkVoid,
      body: CinematicBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const AionPulseLogo(size: 180),
                    const SizedBox(height: 16),
                    Text(
                      'MITO & PSIQUE',
                      style: GoogleFonts.ptSerif(
                        fontSize: 10,
                        letterSpacing: 6,
                        color: AionTheme.gold,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'AION',
                      style: theme.textTheme.displayLarge?.copyWith(
                        fontSize: 32,
                        letterSpacing: 8,
                        color: AionTheme.amber,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'O Diário do Sonho',
                      style: GoogleFonts.ptSerif(
                        fontSize: 13,
                        fontStyle: FontStyle.italic,
                        color: AionTheme.ghost,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 48),
                    Container(
                      decoration: const BoxDecoration(
                        border: Border(bottom: BorderSide(color: AionTheme.veil, width: 1)),
                      ),
                      child: Row(
                        children: [
                          _buildTab(context, 'ENTRAR', _isLogin, () => _selectLogin(true)),
                          if (widget.resumeDreamFor == null)
                            _buildTab(context, 'CADASTRAR', !_isLogin, () => _selectLogin(false)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    if (!_isLogin) ...[
                      _buildInput(controller: _nameController, hint: 'NOME COMPLETO'),
                      const SizedBox(height: 16),
                      _buildGenderDropdown(),
                      const SizedBox(height: 16),
                    ],
                    _buildInput(controller: _emailController, hint: 'E-MAIL'),
                    const SizedBox(height: 16),
                    _buildInput(controller: _passwordController, hint: 'SENHA', isPassword: true),
                    if (!_isLogin) ...[
                      const SizedBox(height: 16),
                      _buildInput(controller: _confirmationController, hint: 'CONFIRMAR SENHA', isPassword: true),
                    ],
                    if (_isLogin)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: _isLoading ? null : () async {
                            final changed = await Navigator.push<bool>(context, MaterialPageRoute(
                              builder: (_) => RecoverPasswordScreen(email: _emailController.text.trim()),
                            ));
                            if (changed == true && mounted) {
                              _passwordController.clear();
                              _notify('Senha atualizada. Entre com a nova senha.');
                            }
                          },
                          child: Text(
                            'Esqueci a senha',
                            style: theme.textTheme.bodySmall?.copyWith(color: AionTheme.silver),
                          ),
                        ),
                      ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _handleEmailAuth,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AionTheme.gold,
                          foregroundColor: AionTheme.darkVoid,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: const RoundedRectangleBorder(),
                        ),
                        child: _isLoading
                            ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(color: AionTheme.darkVoid, strokeWidth: 2))
                            : Text(_isLogin ? 'ENTRAR' : 'CADASTRAR'),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Row(
                      children: [
                        Expanded(child: Divider(color: AionTheme.veil)),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: Text('OU', style: TextStyle(color: AionTheme.silver, fontSize: 10, letterSpacing: 2)),
                        ),
                        Expanded(child: Divider(color: AionTheme.veil)),
                      ],
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _handleGoogleSignIn,
                        icon: Text(
                          'G',
                          style: GoogleFonts.roboto(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AionTheme.white,
                          ),
                        ),
                        label: Text(
                          _isLogin ? 'ENTRAR COM GOOGLE' : 'CADASTRAR COM GOOGLE',
                          style: const TextStyle(fontSize: 11, letterSpacing: 1),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AionTheme.silver,
                          side: const BorderSide(color: AionTheme.veil),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: const RoundedRectangleBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTab(BuildContext context, String text, bool active, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: active ? AionTheme.gold : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: active ? AionTheme.gold : AionTheme.silver,
              fontSize: 11,
              fontWeight: active ? FontWeight.bold : FontWeight.normal,
              letterSpacing: 2,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInput({
    required TextEditingController controller,
    required String hint,
    bool isPassword = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AionTheme.darkAbyss.withValues(alpha: 0.3),
        border: Border.all(color: AionTheme.veil),
      ),
      child: TextField(
        controller: controller,
        obscureText: isPassword && !(_isLogin && _showPassword),
        enableSuggestions: !isPassword,
        autocorrect: !isPassword,
        style: const TextStyle(color: AionTheme.white, fontSize: 14),
        decoration: InputDecoration(
          hintText: hint,
          suffixIcon: isPassword && _isLogin
              ? IconButton(
                  tooltip: _showPassword ? 'Ocultar senha' : 'Mostrar senha',
                  icon: Icon(_showPassword ? Icons.visibility_off : Icons.visibility),
                  onPressed: () => setState(() => _showPassword = !_showPassword),
                )
              : null,
          hintStyle: TextStyle(color: AionTheme.silver, fontSize: 11, letterSpacing: 2),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildGenderDropdown() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AionTheme.darkAbyss.withValues(alpha: 0.3),
        border: Border.all(color: AionTheme.veil),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedGender,
          hint: Text(
            'GÊNERO',
            style: TextStyle(
              color: AionTheme.silver,
              fontSize: 11,
              letterSpacing: 2,
            ),
          ),
          dropdownColor: AionTheme.darkAbyss,
          icon: const Icon(Icons.keyboard_arrow_down, color: AionTheme.silver),
          style: const TextStyle(color: AionTheme.white, fontSize: 14),
          isExpanded: true,
          items: const [
            DropdownMenuItem(value: 'Feminino', child: Text('Feminino')),
            DropdownMenuItem(value: 'Masculino', child: Text('Masculino')),
            DropdownMenuItem(value: 'Não-binário', child: Text('Não-binário')),
            DropdownMenuItem(value: 'Prefiro não responder', child: Text('Prefiro não responder')),
            DropdownMenuItem(value: 'Outro', child: Text('Outro')),
          ],
          onChanged: (val) {
            if (val != null) setState(() => _selectedGender = val);
          },
        ),
      ),
    );
  }

  Future<void> _handleEmailAuth() async {
    _awaitingGoogle = false;
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final name = _nameController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, preencha E-mail e Senha.')),
      );
      return;
    }

    if (!_isLogin && _confirmationController.text != _passwordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('As senhas devem ser iguais. Digite a confirmação novamente.')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      if (_isLogin) {
        await Supabase.instance.client.auth.signInWithPassword(
          email: email,
          password: password,
        );
        if (mounted) _afterSignIn();
      } else {
        if (name.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Por favor, preencha seu Nome Completo.')),
          );
          setState(() => _isLoading = false);
          return;
        }
        if (_selectedGender == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Por favor, selecione seu Gênero.')),
          );
          setState(() => _isLoading = false);
          return;
        }

        final response = await Supabase.instance.client.auth.signUp(
          email: email,
          password: password,
          data: {
            'nome': name,
            'sexo': _selectedGender,
          },
        );
        if (!mounted) return;
        if (response.session == null) {
          _switchMode(true);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Se o cadastro for novo, confira o e-mail de confirmação. Se já tem conta, entre ou use Esqueci a senha.')),
          );
          return;
        }
        Navigator.pushReplacementNamed(context, '/onboarding');
      }
    } on AuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(switch (e.code) {
            'invalid_credentials' => 'Confira o e-mail e a senha. Para trocar a senha de uma conta existente, use Esqueci a senha.',
            'email_not_confirmed' => 'Confirme seu endereço pelo e-mail de cadastro antes de entrar.',
            'over_email_send_rate_limit' => 'O limite de envio foi atingido. Aguarde antes de tentar novamente.',
            _ => e.message,
          }), backgroundColor: AionTheme.crimson),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro inesperado: $e'), backgroundColor: AionTheme.crimson),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _notify(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _handleGoogleSignIn() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    final http = Dio();
    try {
      final response = await http.get<Map<String, dynamic>>(
        '${SupabaseConfig.url}/auth/v1/settings',
        options: Options(headers: {'apikey': SupabaseConfig.anonKey}, receiveTimeout: const Duration(seconds: 10)),
      ).timeout(const Duration(seconds: 12));
      if (!mounted) return;
      if (response.data?['external']?['google'] != true) {
        _notify('O acesso com Google está indisponível. Use e-mail e senha.');
        return;
      }
      _awaitingGoogle = true;
      final opened = await Supabase.instance.client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: kIsWeb ? Uri.base.origin : 'com.tadeuapps.aion://auth-callback',
      );
      if (!opened && mounted) {
        _awaitingGoogle = false;
        _notify('Não foi possível abrir o Google.');
      }
    } catch (_) {
      _awaitingGoogle = false;
      if (mounted) _notify('Não foi possível iniciar o acesso com Google. Tente novamente.');
    } finally {
      http.close(force: true);
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
