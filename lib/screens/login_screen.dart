import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../theme.dart';
import '../utils/validators.dart';
import '../widgets/carousel.dart';
import '../l10n/strings.dart';
import '../providers/locale_provider.dart';
import '../widgets/lang_toggle.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _pass2 = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final _auth = AuthService();
  bool _register = false;
  bool _busy = false;
  bool _showPass = false;
  String? _error;
  String? _info;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _pass.dispose();
    _pass2.dispose();
    super.dispose();
  }

  void _switchMode() {
    setState(() {
      _register = !_register;
      _error = null;
      _info = null;
      _pass2.clear();
      _formKey.currentState?.reset();
    });
  }

  Future<void> _forgot() async {
    final err = validateEmail(_email.text);
    if (err != null) {
      setState(() {
        _error = S.t('reset_need_email');
        _info = null;
      });
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _info = null;
    });
    try {
      await _auth.resetPassword(_email.text);
      setState(() => _info =
          S.t('reset_sent', {'email': _email.text.trim()}));
    } on FirebaseAuthException catch (e) {
      setState(() => _error = authErrorMessage(e.code));
    } catch (_) {
      setState(() => _error = S.t('generic_error'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _submit() async {
    if (_busy) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _busy = true;
      _error = null;
      _info = null;
    });
    try {
      if (_register) {
        await _auth.register(_name.text, _email.text, _pass.text);
      } else {
        await _auth.login(_email.text, _pass.text);
      }
    } on FirebaseAuthException catch (e) {
      setState(() => _error = authErrorMessage(e.code));
    } catch (_) {
      setState(() => _error = S.t('generic_error'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    context.watch<LocaleProvider>();
    return Scaffold(
      backgroundColor: Ds.ink,
      body: Stack(children: [
        const Positioned.fill(child: BackgroundCarousel()),
        SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Image.asset('assets/logo.png',
                    height: 150,
                    errorBuilder: (_, __, ___) => const Text('DeskFit',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 44,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -1))),
                const SizedBox(height: 10),
                Text(S.t('tagline'),
                    style: TextStyle(color: Colors.white70, fontSize: 15)),
                const SizedBox(height: 24),
                Container(
                  constraints: const BoxConstraints(maxWidth: 420),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xF5FFFFFF),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(_register ? S.t('new_account') : S.t('welcome'),
                            style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: Ds.ink,
                                letterSpacing: -0.5)),
                        const SizedBox(height: 16),
                        Form(
                          key: _formKey,
                          child: AutofillGroup(
                            child: Column(children: [
                              if (_register) ...[
                                TextFormField(
                                  controller: _name,
                                  textInputAction: TextInputAction.next,
                                  autofillHints: const [AutofillHints.name],
                                  validator: validateName,
                                  decoration: deskInput(S.t('name')),
                                ),
                                const SizedBox(height: 12),
                              ],
                              TextFormField(
                                controller: _email,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                autofillHints: const [AutofillHints.email],
                                validator: validateEmail,
                                decoration: deskInput(S.t('email')),
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _pass,
                                obscureText: !_showPass,
                                textInputAction: _register
                                    ? TextInputAction.next
                                    : TextInputAction.done,
                                onFieldSubmitted: (_) {
                                  if (!_register) _submit();
                                },
                                autofillHints: [
                                  _register
                                      ? AutofillHints.newPassword
                                      : AutofillHints.password
                                ],
                                validator: (v) =>
                                    validatePassword(v, forRegister: _register),
                                decoration: deskInput(S.t('password')).copyWith(
                                  suffixIcon: IconButton(
                                    tooltip: _showPass ? S.t('hide') : S.t('show'),
                                    icon: Icon(_showPass
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined),
                                    onPressed: () =>
                                        setState(() => _showPass = !_showPass),
                                  ),
                                ),
                              ),
                              if (_register) ...[
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _pass2,
                                  obscureText: !_showPass,
                                  textInputAction: TextInputAction.done,
                                  onFieldSubmitted: (_) => _submit(),
                                  validator: (v) =>
                                      validatePasswordMatch(v, _pass.text),
                                  decoration: deskInput(S.t('password_again')),
                                ),
                              ],
                            ]),
                          ),
                        ),
                        if (!_register)
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: _busy ? null : _forgot,
                              child: Text(S.t('forgot')),
                            ),
                          ),
                        const SizedBox(height: 8),
                        if (_error != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Text(_error!,
                                style: const TextStyle(color: Ds.error)),
                          ),
                        if (_info != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Text(_info!,
                                style: const TextStyle(color: Ds.ink)),
                          ),
                        FilledButton(
                          onPressed: _busy ? null : _submit,
                          child: _busy
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: Ds.ink))
                              : Text(_register ? S.t('register') : S.t('login')),
                        ),
                        const SizedBox(height: 4),
                        TextButton(
                          onPressed: _busy ? null : _switchMode,
                          child: Text(_register
                              ? S.t('have_account')
                              : S.t('create_account')),
                        ),
                      ]),
                ),
              ]),
            ),
          ),
        ),
        const SafeArea(
          child: Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: EdgeInsets.all(12),
              child: LangToggle(),
            ),
          ),
        ),
      ]),
    );
  }
}
