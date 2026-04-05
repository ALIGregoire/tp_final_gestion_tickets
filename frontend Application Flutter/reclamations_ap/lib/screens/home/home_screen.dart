import 'package:flutter/material.dart';

import '../../main.dart';
import '../../services/auth_service.dart';
import '../auth/login_screen.dart';
import 'admin_dashboard_screen.dart';
import 'create_ticket_screen.dart';
import 'dashboard_screen.dart';
import 'notifications_screen.dart';
import 'ticket_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _auth = AuthService();
  int _idx = 0;
  String _role = 'CITOYEN';
  String _nom = '';
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    _role = await _auth.getRole();
    _nom = await _auth.getNom();
    if (!mounted) return;
    setState(() => _ready = true);
  }

  Future<void> _logout() async {
    await _auth.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  List<_NavItem> get _items {
    final items = [
      const _NavItem(
        icon: Icons.space_dashboard_outlined,
        iconActive: Icons.space_dashboard_rounded,
        label: 'Dashboard',
        caption: 'Synthese et tendances',
      ),
      const _NavItem(
        icon: Icons.confirmation_number_outlined,
        iconActive: Icons.confirmation_number_rounded,
        label: 'Mes tickets',
        caption: 'Historique complet',
      ),
      const _NavItem(
        icon: Icons.notifications_none_rounded,
        iconActive: Icons.notifications_rounded,
        label: 'Notifications',
        caption: 'Suivi en temps reel',
      ),
      const _NavItem(
        icon: Icons.add_circle_outline_rounded,
        iconActive: Icons.add_circle_rounded,
        label: 'Nouveau ticket',
        caption: 'Creer une demande',
      ),
    ];

    if (_role == 'ADMIN') {
      items.add(
        const _NavItem(
          icon: Icons.admin_panel_settings_outlined,
          iconActive: Icons.admin_panel_settings_rounded,
          label: 'Administration',
          caption: 'Supervision globale',
        ),
      );
    }
    return items;
  }

  List<Widget> get _pages {
    final pages = <Widget>[
      const DashboardScreen(),
      const TicketListScreen(),
      NotificationsScreen(role: _role),
      const CreateTicketScreen(),
    ];
    if (_role == 'ADMIN') {
      pages.add(const AdminDashboardScreen());
    }
    return pages;
  }

  Color _roleColor() {
    if (_role == 'ADMIN') return AppColors.error;
    if (_role == 'TECHNICIEN') return AppColors.info;
    return AppColors.primary;
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return const Scaffold(
        body:
            Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }

    final wide = MediaQuery.of(context).size.width >= 900;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8FB),
      drawer: wide ? null : _buildDrawer(),
      body: Stack(
        children: [
          Positioned(
            top: -120,
            right: -60,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withValues(alpha: .08),
              ),
            ),
          ),
          Positioned(
            top: 180,
            left: -120,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.info.withValues(alpha: .06),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  if (wide) _buildSidebar(),
                  if (wide) const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      children: [
                        _buildTopBar(wide: wide),
                        const SizedBox(height: 14),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(28),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: .62),
                                borderRadius: BorderRadius.circular(28),
                                border: Border.all(color: Colors.white),
                              ),
                              child: _pages[_idx],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: wide ? null : _buildBottomNav(),
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 280,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFF102A43), Color(0xFF134E4A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: .16),
            blurRadius: 30,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 18),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .08),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white.withValues(alpha: .08)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.primary, Color(0xFF14B8A6)],
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.shield_moon_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'MJL Reclamations',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Plateforme de suivi propre, moderne et lisible.',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: .62),
                            fontSize: 11.5,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              children: [
                const _SidebarLabel(title: 'Navigation'),
                const SizedBox(height: 8),
                ..._items.asMap().entries.map(
                      (entry) => _SideItem(
                        item: entry.value,
                        active: _idx == entry.key,
                        onTap: () => setState(() => _idx = entry.key),
                      ),
                    ),
              ],
            ),
          ),
          Container(
            margin: const EdgeInsets.all(14),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .08),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: Colors.white.withValues(alpha: .08)),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: _roleColor(),
                  child: Text(
                    _nom.isNotEmpty ? _nom[0].toUpperCase() : '?',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _nom,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        _role,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: .58),
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: _logout,
                  icon: Icon(
                    Icons.logout_rounded,
                    color: Colors.white.withValues(alpha: .74),
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: const Color(0xFF10243A),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(18),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .08),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.primary, Color(0xFF14B8A6)],
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child:
                          const Icon(Icons.shield_rounded, color: Colors.white),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'MJL Reclamations',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: _items.asMap().entries.map((entry) {
                  return _SideItem(
                    item: entry.value,
                    active: _idx == entry.key,
                    onTap: () {
                      setState(() => _idx = entry.key);
                      Navigator.pop(context);
                    },
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar({required bool wide}) {
    final item = _items[_idx];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .9),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: Colors.white),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: .05),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          if (!wide)
            Builder(
              builder: (drawerContext) => Container(
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: IconButton(
                  onPressed: () => Scaffold.of(drawerContext).openDrawer(),
                  icon:
                      const Icon(Icons.menu_rounded, color: AppColors.primary),
                ),
              ),
            ),
          if (!wide) const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.label,
                  style: const TextStyle(
                    color: AppColors.text,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.caption,
                  style: const TextStyle(
                    color: AppColors.textLight,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              color: _roleColor().withValues(alpha: .1),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.verified_user_rounded,
                    color: _roleColor(), size: 16),
                const SizedBox(width: 8),
                Text(
                  _role,
                  style: TextStyle(
                    color: _roleColor(),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: NavigationBar(
          selectedIndex: _idx.clamp(0, _items.length - 1),
          onDestinationSelected: (index) => setState(() => _idx = index),
          backgroundColor: Colors.white,
          indicatorColor: AppColors.primaryLight,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: _items
              .map(
                (item) => NavigationDestination(
                  icon: Icon(item.icon, color: AppColors.textLight),
                  selectedIcon: Icon(item.iconActive, color: AppColors.primary),
                  label: item.label,
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final IconData iconActive;
  final String label;
  final String caption;

  const _NavItem({
    required this.icon,
    required this.iconActive,
    required this.label,
    required this.caption,
  });
}

class _SidebarLabel extends StatelessWidget {
  final String title;

  const _SidebarLabel({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          color: Colors.white.withValues(alpha: .34),
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _SideItem extends StatelessWidget {
  final _NavItem item;
  final bool active;
  final VoidCallback onTap;

  const _SideItem({
    required this.item,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            color: active
                ? Colors.white.withValues(alpha: .12)
                : Colors.transparent,
            border: Border.all(
              color: active
                  ? Colors.white.withValues(alpha: .12)
                  : Colors.transparent,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: active
                      ? Colors.white.withValues(alpha: .12)
                      : Colors.white.withValues(alpha: .05),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  active ? item.iconActive : item.icon,
                  color: active
                      ? Colors.white
                      : Colors.white.withValues(alpha: .72),
                  size: 21,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.label,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: active ? 1 : .84),
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      item.caption,
                      style: TextStyle(
                        color:
                            Colors.white.withValues(alpha: active ? .72 : .48),
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              if (active)
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
