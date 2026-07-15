import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../utils/constants.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/siswa_viewmodel.dart';
import 'tabs/siswa_home_tab.dart';
import 'tabs/siswa_profil_tab.dart';
import 'tabs/siswa_riwayat_tab.dart';

class SiswaDashboardView extends StatefulWidget {
  const SiswaDashboardView({super.key});

  @override
  State<SiswaDashboardView> createState() => _SiswaDashboardViewState();
}

class _SiswaDashboardViewState extends State<SiswaDashboardView> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    // Fetch data when dashboard initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<SiswaViewModel>(context, listen: false).fetchData();
    });
  }

  void _onTabTapped(int index) {
    if (index == 3) {
      // Handle logout
      _showLogoutDialog();
      return;
    }

    setState(() {
      _currentIndex = index;
    });
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar Aplikasi'),
        content: const Text('Apakah Anda yakin ingin logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('BATAL', style: TextStyle(color: AppConstants.graphite)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppConstants.rejectRust),
            onPressed: () async {
              Navigator.pop(context);
              await Provider.of<AuthViewModel>(context, listen: false).logout();
            },
            child: const Text('LOGOUT'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // List of tabs
    final List<Widget> tabs = [
      const SiswaHomeTab(),
      const SiswaRiwayatTab(),
      const SiswaProfilTab(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: tabs,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _onTabTapped,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: AppConstants.inkNavy,
          unselectedItemColor: Colors.grey.shade400,
          showSelectedLabels: true,
          showUnselectedLabels: true,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.normal, fontSize: 12),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_rounded),
              label: 'Beranda',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.history_rounded),
              label: 'Riwayat',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_rounded),
              label: 'Profil',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.logout_rounded, color: AppConstants.rejectRust),
              label: 'Keluar',
            ),
          ],
        ),
      ),
    );
  }
}
