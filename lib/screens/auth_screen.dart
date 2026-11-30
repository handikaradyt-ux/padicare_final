import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/account_profile.dart';
import '../services/firebase_auth_service.dart';
import '../theme/app_theme.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.authService});

  final FirebaseAuthService authService;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _region = TextEditingController();
  final _institution = TextEditingController();
  final _landArea = TextEditingController();
  bool _registering = false;
  bool _busy = false;
  bool _hidePassword = true;
  AccountRole _role = AccountRole.petani;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _region.dispose();
    _institution.dispose();
    _landArea.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (_registering) {
        await widget.authService.register(
          name: _name.text,
          email: _email.text,
          phone: _phone.text,
          password: _password.text,
          role: _role,
          region: _region.text,
          institution: _role == AccountRole.penyuluh ? _institution.text : null,
          landArea: _role == AccountRole.petani ? _landArea.text : null,
        );
      } else {
        await widget.authService.signIn(
          email: _email.text,
          password: _password.text,
        );
      }
    } on FirebaseAuthException catch (error) {
      if (mounted) setState(() => _error = _authMessage(error));
    } catch (error) {
      if (mounted) {
        setState(
          () => _error =
              'Tidak dapat menyimpan data akun. Periksa koneksi dan coba lagi.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resetPassword() async {
    final email = _email.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      setState(
        () => _error = 'Isi email terlebih dahulu untuk menerima tautan reset.',
      );
      return;
    }
    try {
      await widget.authService.sendPasswordReset(email);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tautan reset kata sandi dikirim ke email.'),
          ),
        );
      }
    } on FirebaseAuthException catch (error) {
      if (mounted) setState(() => _error = _authMessage(error));
    }
  }

  String _authMessage(FirebaseAuthException error) => switch (error.code) {
    'invalid-email' => 'Format email tidak valid.',
    'user-not-found' ||
    'wrong-password' ||
    'invalid-credential' => 'Email atau kata sandi tidak sesuai.',
    'email-already-in-use' => 'Email sudah terdaftar. Silakan masuk.',
    'weak-password' => 'Kata sandi minimal 6 karakter.',
    'network-request-failed' => 'Koneksi internet bermasalah. Coba lagi.',
    'profile-not-found' => error.message ?? 'Profil akun tidak ditemukan.',
    'account-disabled' => error.message ?? 'Akun tidak aktif.',
    _ => error.message ?? 'Terjadi kesalahan. Coba lagi.',
  };

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool email = false,
    bool password = false,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        keyboardType:
            keyboardType ?? (email ? TextInputType.emailAddress : null),
        textInputAction: password ? TextInputAction.done : TextInputAction.next,
        obscureText: password && _hidePassword,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          suffixIcon: password
              ? IconButton(
                  onPressed: () =>
                      setState(() => _hidePassword = !_hidePassword),
                  icon: Icon(
                    _hidePassword ? Icons.visibility : Icons.visibility_off,
                  ),
                )
              : null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String? requiredText(String? value) =>
        value == null || value.trim().isEmpty ? 'Wajib diisi.' : null;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(
                      Icons.eco,
                      size: 54,
                      color: AgroColors.secondary,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _registering ? 'Buat akun PadiCare' : 'Masuk ke PadiCare',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _registering
                          ? 'Daftar untuk menyimpan profil dan menggunakan pemeriksaan daun padi.'
                          : 'Masuk untuk melanjutkan pemeriksaan daun padi.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AgroColors.textSecondary),
                    ),
                    const SizedBox(height: 24),
                    if (_registering) ...[
                      SegmentedButton<AccountRole>(
                        segments: const [
                          ButtonSegment(
                            value: AccountRole.petani,
                            label: Text('Petani'),
                            icon: Icon(Icons.agriculture),
                          ),
                          ButtonSegment(
                            value: AccountRole.penyuluh,
                            label: Text('Penyuluh'),
                            icon: Icon(Icons.support_agent),
                          ),
                        ],
                        selected: {_role},
                        onSelectionChanged: (selection) =>
                            setState(() => _role = selection.first),
                      ),
                      const SizedBox(height: 18),
                      _field(
                        controller: _name,
                        label: 'Nama lengkap',
                        icon: Icons.person_outline,
                        validator: requiredText,
                      ),
                      _field(
                        controller: _phone,
                        label: 'Nomor telepon',
                        icon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                        validator: requiredText,
                      ),
                      _field(
                        controller: _region,
                        label: 'Wilayah / Kabupaten',
                        icon: Icons.location_on_outlined,
                        validator: requiredText,
                      ),
                      if (_role == AccountRole.penyuluh)
                        _field(
                          controller: _institution,
                          label: 'Instansi / BPP',
                          icon: Icons.business_outlined,
                          validator: requiredText,
                        ),
                      if (_role == AccountRole.petani)
                        _field(
                          controller: _landArea,
                          label: 'Luas lahan (opsional)',
                          icon: Icons.landscape_outlined,
                        ),
                    ],
                    _field(
                      controller: _email,
                      label: 'Email',
                      icon: Icons.email_outlined,
                      email: true,
                      validator: (value) =>
                          value == null || !value.contains('@')
                          ? 'Masukkan email yang valid.'
                          : null,
                    ),
                    _field(
                      controller: _password,
                      label: 'Kata sandi',
                      icon: Icons.lock_outline,
                      password: true,
                      validator: (value) => value == null || value.length < 6
                          ? 'Minimal 6 karakter.'
                          : null,
                    ),
                    if (_error != null) ...[
                      Text(
                        _error!,
                        style: const TextStyle(color: AgroColors.error),
                      ),
                      const SizedBox(height: 12),
                    ],
                    FilledButton(
                      onPressed: _busy ? null : _submit,
                      child: _busy
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(_registering ? 'Daftar' : 'Masuk'),
                    ),
                    if (!_registering)
                      TextButton(
                        onPressed: _resetPassword,
                        child: const Text('Lupa kata sandi?'),
                      ),
                    TextButton(
                      onPressed: _busy
                          ? null
                          : () => setState(() {
                              _registering = !_registering;
                              _error = null;
                            }),
                      child: Text(
                        _registering
                            ? 'Sudah punya akun? Masuk'
                            : 'Belum punya akun? Daftar',
                      ),
                    ),
                    if (_registering && _role == AccountRole.penyuluh)
                      const Text(
                        'Akun penyuluh menunggu aktivasi administrator sebelum dapat menggunakan aplikasi.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AgroColors.textSecondary,
                          fontSize: 12,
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
}

class FirebaseSetupScreen extends StatelessWidget {
  const FirebaseSetupScreen({super.key, required this.message});
  final String message;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off_outlined,
                size: 54,
                color: AgroColors.secondary,
              ),
              const SizedBox(height: 16),
              const Text(
                'Sambungkan Firebase',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              const SelectableText(
                'Di terminal: cd padicare_final  lalu jalankan: flutterfire configure',
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
