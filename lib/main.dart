import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'utils/theme.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/siswa_viewmodel.dart';
import 'viewmodels/guru_viewmodel.dart';
import 'views/auth/login_view.dart';
import 'views/siswa/siswa_dashboard_view.dart';
import 'views/guru/guru_dashboard_view.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel()..checkAuthStatus()),
        ChangeNotifierProvider(create: (_) => SiswaViewModel()),
        ChangeNotifierProvider(create: (_) => GuruViewModel()),
      ],
      child: MaterialApp(
        title: 'PKLin App',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: Consumer<AuthViewModel>(
          builder: (context, authVM, _) {
            // Show loading screen during initial boot check
            if (authVM.isLoading && authVM.currentUser == null) {
              return const Scaffold(
                body: Center(
                  child: CircularProgressIndicator(),
                ),
              );
            }

            // Route based on logged-in user role
            if (authVM.currentUser != null) {
              if (authVM.currentUser!.role == 'siswa') {
                return const SiswaDashboardView();
              } else if (authVM.currentUser!.role == 'guru') {
                return const GuruDashboardView();
              }
            }

            // Fallback to login screen
            return const LoginView();
          },
        ),
      ),
    );
  }
}
