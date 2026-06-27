import 'package:flutter/material.dart';
import '../models/user_account.dart';
import '../config/global_state.dart';
import 'cashier_dashboard_screen.dart';
import 'catalog_screen.dart';
import 'owner_dashboard_screen.dart';
import 'warehouse_screen.dart';
import 'login_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  final UserAccount user;
  const MainNavigationScreen({super.key, required this.user});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  List<_NavItem> get _navItems {
    switch (widget.user.role) {
      case UserRole.owner:
        return [
          _NavItem(Icons.point_of_sale_rounded, 'Kasir POS', const CashierDashboardScreen()),
          _NavItem(Icons.inventory_2_rounded, 'Katalog', const CatalogScreen()),
          _NavItem(Icons.warehouse_rounded, 'Gudang', const WarehouseScreen()),
          _NavItem(Icons.analytics_rounded, 'Dashboard', const OwnerDashboardScreen()),
        ];
      case UserRole.kasir:
        return [
          _NavItem(Icons.point_of_sale_rounded, 'Kasir POS', const CashierDashboardScreen()),
          _NavItem(Icons.inventory_2_rounded, 'Katalog', const CatalogScreen()),
        ];
      case UserRole.gudang:
        return [
          _NavItem(Icons.warehouse_rounded, 'Gudang', const WarehouseScreen()),
        ];
    }
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.red.shade50, shape: BoxShape.circle),
                child: const Icon(Icons.logout_rounded, color: Colors.redAccent, size: 32),
              ),
              const SizedBox(height: 16),
              const Text('Konfirmasi Logout', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(height: 8),
              Text('Yakin ingin logout sebagai ${widget.user.displayName}?', style: const TextStyle(color: Color(0xff64748b)), textAlign: TextAlign.center),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                      child: const Text('Batal'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                      onPressed: () {
                        currentUser = null;
                        Navigator.of(context).pushAndRemoveUntil(
                          PageRouteBuilder(
                            pageBuilder: (_, _, _) => const LoginScreen(),
                            transitionDuration: const Duration(milliseconds: 400),
                            transitionsBuilder: (_, anim, _, child) => FadeTransition(opacity: anim, child: child),
                          ),
                          (route) => false,
                        );
                      },
                      child: const Text('Logout'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _navItems;
    if (_currentIndex >= items.length) _currentIndex = 0;
    bool isWideScreen = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(color: const Color(0xff0d9488), borderRadius: BorderRadius.circular(8)),
              child: const Icon(Icons.build_circle_rounded, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'BENGKEL ASIA MOTOR',
                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: isWideScreen ? 16 : 14, letterSpacing: 0.5),
                  ),
                  const Text('Multiplatform POS & Stock Engine v2', style: TextStyle(color: Color(0xff94a3b8), fontSize: 10)),
                ],
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xff0f172a),
        elevation: 0,
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(color: const Color(0xff1e293b), borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xff334155))),
            child: Row(
              children: [
                Text(widget.user.role.icon, style: const TextStyle(fontSize: 13)),
                const SizedBox(width: 6),
                Text(widget.user.displayName, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          IconButton(icon: const Icon(Icons.logout_rounded, color: Color(0xff94a3b8)), tooltip: 'Logout', onPressed: _logout),
          const SizedBox(width: 8),
        ],
      ),
      backgroundColor: const Color(0xfff8fafc),
      body: isWideScreen
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  color: const Color(0xff0f172a),
                  child: NavigationRail(
                    backgroundColor: const Color(0xff0f172a),
                    selectedIndex: _currentIndex,
                    onDestinationSelected: (index) => setState(() => _currentIndex = index),
                    labelType: NavigationRailLabelType.all,
                    selectedIconTheme: const IconThemeData(color: Color(0xff0d9488)),
                    unselectedIconTheme: const IconThemeData(color: Color(0xff64748b)),
                    selectedLabelTextStyle: const TextStyle(color: Color(0xff0d9488), fontWeight: FontWeight.bold, fontSize: 11),
                    unselectedLabelTextStyle: const TextStyle(color: Color(0xff64748b), fontSize: 11),
                    destinations: items
                        .map((item) => NavigationRailDestination(
                              icon: Padding(padding: const EdgeInsets.only(bottom: 4), child: Icon(item.icon)),
                              label: Text(item.label),
                            ))
                        .toList(),
                  ),
                ),
                Expanded(child: items[_currentIndex].screen),
              ],
            )
          : items[_currentIndex].screen,
      bottomNavigationBar: isWideScreen || items.length <= 1
          ? null
          : BottomNavigationBar(
              backgroundColor: const Color(0xff0f172a),
              currentIndex: _currentIndex,
              onTap: (index) => setState(() => _currentIndex = index),
              selectedItemColor: const Color(0xff0d9488),
              unselectedItemColor: const Color(0xff64748b),
              showUnselectedLabels: true,
              type: BottomNavigationBarType.fixed,
              selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
              unselectedLabelStyle: const TextStyle(fontSize: 11),
              items: items.map((item) => BottomNavigationBarItem(icon: Icon(item.icon), label: item.label)).toList(),
            ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  final Widget screen;
  const _NavItem(this.icon, this.label, this.screen);
}