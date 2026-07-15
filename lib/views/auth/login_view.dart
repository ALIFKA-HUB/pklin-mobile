import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../utils/constants.dart';
import '../../viewmodels/auth_viewmodel.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _nomorIndukController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nomorIndukController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      final authVM = Provider.of<AuthViewModel>(context, listen: false);
      final success = await authVM.login(
        _nomorIndukController.text.trim(),
        _passwordController.text,
      );

      if (success) {
        if (!mounted) return;
        
        final role = authVM.currentUser?.role;
        // Direct routing based on user role
        if (role == 'siswa') {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Login Berhasil sebagai Siswa! (Halaman Dashboard Siswa akan dibuka)')),
          );
        } else if (role == 'guru') {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Login Berhasil sebagai Guru! (Halaman Dashboard Guru akan dibuka)')),
          );
        }
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(authVM.errorMessage ?? 'Login gagal, periksa NIP/NISN & password.'),
            backgroundColor: AppConstants.rejectRust,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authVM = Provider.of<AuthViewModel>(context);

    return Scaffold(
      backgroundColor: AppConstants.paperMist,
      body: Stack(
        children: [
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // App Branding Section
                      const Icon(
                        Icons.school_outlined,
                        size: 72,
                        color: AppConstants.inkNavy,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'PKLin App',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                          color: AppConstants.inkNavy,
                          letterSpacing: -1.0,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Sistem Presensi & Jurnal Magang Terpadu',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppConstants.graphite,
                        ),
                      ),
                      const SizedBox(height: 48),

                      // NISN / NIP Input Field
                      TextFormField(
                        controller: _nomorIndukController,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'NISN / NIP',
                          hintText: 'Masukkan 10 digit NISN atau NIP Anda',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'NISN atau NIP wajib diisi';
                          }
                          if (value.trim().length < 5) {
                            return 'Karakter input terlalu pendek';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),

                      // Password Input Field
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _handleLogin(),
                        decoration: InputDecoration(
                          labelText: 'Password',
                          hintText: 'Masukkan password Anda',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Password wajib diisi';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 32),

                      // Submit Login Button
                      ElevatedButton(
                        onPressed: authVM.isLoading ? null : _handleLogin,
                        child: const Text('MASUK'),
                      ),
                      const SizedBox(height: 24),
                      
                      // Footer note
                      Text(
                        'Hubungi Admin Sekolah jika Anda lupa password.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          
          // Full Screen Modal Loading Barrier (barrierDismissible: false overlay)
          if (authVM.isLoading)
            Container(
              color: Colors.black.withValues(alpha: 0.4),
              child: Center(
                child: Card(
                  elevation: 6,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(
                          color: AppConstants.inkNavy,
                          strokeWidth: 3.5,
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Menghubungkan...',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppConstants.inkNavy,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
