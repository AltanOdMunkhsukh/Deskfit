import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../theme.dart';
import '../widgets/carousel.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _auth = AuthService();
  bool _register = false;
  bool _busy = false;
  String? _error;

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (_register) {
        await _auth.register(_name.text, _email.text, _pass.text);
      } else {
        await _auth.login(_email.text, _pass.text);
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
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
                const Text('Өндөр, зайд тохирсон ширээ',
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
                        Text(_register ? 'Шинэ бүртгэл' : 'Тавтай морил',
                            style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: Ds.ink,
                                letterSpacing: -0.5)),
                        const SizedBox(height: 16),
                        if (_register) ...[
                          TextField(
                              controller: _name,
                              decoration: deskInput('Нэр')),
                          const SizedBox(height: 12),
                        ],
                        TextField(
                            controller: _email,
                            keyboardType: TextInputType.emailAddress,
                            decoration: deskInput('И-мэйл')),
                        const SizedBox(height: 12),
                        TextField(
                            controller: _pass,
                            obscureText: true,
                            decoration: deskInput('Нууц үг')),
                        const SizedBox(height: 16),
                        if (_error != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Text(_error!,
                                style: const TextStyle(color: Ds.error)),
                          ),
                        FilledButton(
                          onPressed: _busy ? null : _submit,
                          child: Text(_register ? 'Бүртгүүлэх' : 'Нэвтрэх'),
                        ),
                        const SizedBox(height: 4),
                        TextButton(
                          onPressed: () =>
                              setState(() => _register = !_register),
                          child: Text(_register
                              ? 'Бүртгэлтэй юу? Нэвтрэх'
                              : 'Шинээр бүртгүүлэх'),
                        ),
                      ]),
                ),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}
