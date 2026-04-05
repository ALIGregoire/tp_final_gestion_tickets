import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../main.dart';
import '../../services/api_config.dart';
import '../../services/auth_service.dart';
import '../../services/ticket_service.dart';
import '../../widgets/analytics_widgets.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final _auth = AuthService();
  final _ticketService = TicketService();
  static String get _base => ApiConfig.baseUrl;

  Map<String, int> _stats = {};
  List<Map<String, dynamic>> _users = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final token = await _auth.getValidAccessToken();
      if (token == null || token.isEmpty) {
        if (!mounted) return;
        setState(() => _loading = false);
        return;
      }
      final headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      };
      _stats = await _ticketService.getStats();

      var response = await http.get(
        Uri.parse('$_base/auth/utilisateurs/'),
        headers: headers,
      );
      if (response.statusCode == 401) {
        final ok = await _auth.refreshToken();
        if (ok) {
          final refreshedToken = await _auth.getValidAccessToken();
          if (refreshedToken != null && refreshedToken.isNotEmpty) {
            response = await http.get(
              Uri.parse('$_base/auth/utilisateurs/'),
              headers: {
                'Content-Type': 'application/json',
                'Authorization': 'Bearer $refreshedToken',
              },
            );
          }
        }
      }

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        _users = List<Map<String, dynamic>>.from(decoded['results'] ?? decoded);
      }
    } catch (_) {}

    if (!mounted) return;
    setState(() => _loading = false);
  }

  Future<void> _editUserRole(Map<String, dynamic> user) async {
    final id = user['id'];
    if (id is! int) return;

    final current = (user['role'] ?? 'CITOYEN').toString();
    String selected = current;

    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Modifier le role'),
        content: DropdownButtonFormField<String>(
          initialValue: selected,
          items: const [
            DropdownMenuItem(value: 'CITOYEN', child: Text('CITOYEN')),
            DropdownMenuItem(value: 'TECHNICIEN', child: Text('TECHNICIEN')),
            DropdownMenuItem(value: 'ADMIN', child: Text('ADMIN')),
          ],
          onChanged: (value) => selected = value ?? current,
          decoration: const InputDecoration(labelText: 'Role'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );

    if (ok != true || selected == current) return;

    try {
      var token = await _auth.getValidAccessToken();
      if (token == null || token.isEmpty) return;

      var response = await http.patch(
        Uri.parse('$_base/auth/utilisateurs/$id/'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'role': selected}),
      );

      if (response.statusCode == 401) {
        final refreshed = await _auth.refreshToken();
        if (refreshed) {
          token = await _auth.getValidAccessToken();
          if (token != null && token.isNotEmpty) {
            response = await http.patch(
              Uri.parse('$_base/auth/utilisateurs/$id/'),
              headers: {
                'Content-Type': 'application/json',
                'Authorization': 'Bearer $token',
              },
              body: jsonEncode({'role': selected}),
            );
          }
        }
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        _load();
      }
    } catch (_) {}
  }

  List<ChartDatum> get _statusData => [
        ChartDatum(
          label: 'Ouverts',
          value: _stats['ouvert'] ?? 0,
          color: AppColors.info,
          icon: Icons.mark_email_unread_rounded,
          softColor: AppColors.infoLight,
        ),
        ChartDatum(
          label: 'En cours',
          value: _stats['en_cours'] ?? 0,
          color: AppColors.warning,
          icon: Icons.manage_history_rounded,
          softColor: AppColors.warningLight,
        ),
        ChartDatum(
          label: 'Resolus',
          value: _stats['resolu'] ?? 0,
          color: AppColors.primary,
          icon: Icons.task_alt_rounded,
          softColor: AppColors.primaryLight,
        ),
        ChartDatum(
          label: 'Clos',
          value: _stats['clos'] ?? 0,
          color: AppColors.textLight,
          icon: Icons.archive_rounded,
          softColor: AppColors.border,
        ),
      ];

  List<ChartDatum> get _userRoleData {
    final admin = _users.where((user) => user['role'] == 'ADMIN').length;
    final tech = _users.where((user) => user['role'] == 'TECHNICIEN').length;
    final citizen = _users.where((user) => user['role'] == 'CITOYEN').length;
    return [
      ChartDatum(
        label: 'Admins',
        value: admin,
        color: AppColors.error,
        icon: Icons.admin_panel_settings_rounded,
        softColor: AppColors.errorLight,
      ),
      ChartDatum(
        label: 'Techniciens',
        value: tech,
        color: AppColors.info,
        icon: Icons.build_circle_rounded,
        softColor: AppColors.infoLight,
      ),
      ChartDatum(
        label: 'Citoyens',
        value: citizen,
        color: AppColors.primary,
        icon: Icons.people_alt_rounded,
        softColor: AppColors.primaryLight,
      ),
    ];
  }

  List<TrendDatum> get _funnelData => [
        TrendDatum('Ouverts', _stats['ouvert'] ?? 0),
        TrendDatum('En cours', _stats['en_cours'] ?? 0),
        TrendDatum('Resolus', _stats['resolu'] ?? 0),
        TrendDatum('Clos', _stats['clos'] ?? 0),
      ];

  double get _adminCoverage {
    if (_users.isEmpty) return 0;
    final elevated = _users
        .where((user) => user['role'] == 'ADMIN' || user['role'] == 'TECHNICIEN')
        .length;
    return elevated / _users.length;
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    final width = MediaQuery.of(context).size.width;
    final total = _stats['total'] ?? 0;

    return RefreshIndicator(
      onRefresh: _load,
      color: AppColors.primary,
      backgroundColor: Colors.white,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        children: [
          DashboardHeroCard(
            eyebrow: 'Administration',
            title: 'Centre de pilotage et supervision',
            subtitle:
                'Suivez les statuts de traitement, la repartition des profils et gardez la main sur la gouvernance des reclamations.',
            actions: [
              HeroMetricChip(
                label: 'Tickets suivis',
                value: '$total',
                icon: Icons.stacked_bar_chart_rounded,
              ),
              HeroMetricChip(
                label: 'Utilisateurs',
                value: '${_users.length}',
                icon: Icons.groups_rounded,
              ),
              HeroMetricChip(
                label: 'Profils elevés',
                value: '${(_adminCoverage * 100).round()}%',
                icon: Icons.verified_user_rounded,
              ),
            ],
            badge: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .12),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white.withValues(alpha: .12)),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.security_rounded, color: Colors.white, size: 18),
                  SizedBox(width: 8),
                  Text(
                    'Admin control',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          AnalyticsSectionTitle(
            title: 'Vue manager',
            subtitle: 'KPI globaux pour decider vite et orienter les ressources.',
            trailing: MetricBadge(
              label: '${(_adminCoverage * 100).round()}% roles actifs',
              color: AppColors.error,
              icon: Icons.support_agent_rounded,
            ),
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: width > 1200 ? 4 : width > 700 ? 2 : 1,
            childAspectRatio: width > 700 ? 1.35 : .98,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            children: [
              StatSummaryCard(
                label: 'Tickets total',
                value: total,
                footnote: 'Base de tickets actuellement suivie.',
                color: AppColors.info,
                softColor: AppColors.infoLight,
                icon: Icons.layers_rounded,
              ),
              StatSummaryCard(
                label: 'Ouverts',
                value: _stats['ouvert'] ?? 0,
                footnote: 'Flux entrant qui attend une prise en charge.',
                color: AppColors.warning,
                softColor: AppColors.warningLight,
                icon: Icons.move_to_inbox_rounded,
              ),
              StatSummaryCard(
                label: 'Resolus',
                value: _stats['resolu'] ?? 0,
                footnote: 'Demandes effectivement traitees.',
                color: AppColors.primary,
                softColor: AppColors.primaryLight,
                icon: Icons.check_circle_rounded,
              ),
              StatSummaryCard(
                label: 'Utilisateurs',
                value: _users.length,
                footnote: 'Profils actifs dans l espace d administration.',
                color: AppColors.error,
                softColor: AppColors.errorLight,
                icon: Icons.people_alt_rounded,
              ),
            ],
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              SizedBox(
                width: width > 1080 ? (width - 76) * .45 : double.infinity,
                child: InsightCard(
                  title: 'Pie chart des tickets',
                  subtitle: 'Distribution des dossiers selon leur statut.',
                  child: DonutStatusChart(
                    data: _statusData,
                    centerLabel: 'Tickets',
                    centerValue: '$total',
                  ),
                ),
              ),
              SizedBox(
                width: width > 1080 ? (width - 76) * .55 : double.infinity,
                child: InsightCard(
                  title: 'Bar chart des roles',
                  subtitle: 'Equilibre entre supervision, execution et citoyens.',
                  child: StatusBarChart(data: _userRoleData),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              SizedBox(
                width: width > 1080 ? (width - 76) * .42 : double.infinity,
                child: InsightCard(
                  title: 'Pipeline de traitement',
                  subtitle: 'Un graphique complementaire pour suivre la chaine de resolution.',
                  child: PriorityTrendChart(
                    points: _funnelData,
                    color: AppColors.info,
                  ),
                ),
              ),
              SizedBox(
                width: width > 1080 ? (width - 76) * .58 : double.infinity,
                child: _buildUsersCard(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUsersCard() {
    return InsightCard(
      title: 'Gestion des utilisateurs',
      subtitle: 'Cliquez sur un profil pour modifier son role.',
      trailing: MetricBadge(
        label: '${_users.length} comptes',
        color: AppColors.primary,
        icon: Icons.manage_accounts_rounded,
      ),
      child: _users.isEmpty
          ? Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.bg,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: const Text(
                'Endpoint /api/auth/utilisateurs/ non disponible. Ajoutez-le cote Django pour afficher la gestion des comptes.',
                style: TextStyle(
                  color: AppColors.textLight,
                  fontSize: 12,
                  height: 1.6,
                ),
              ),
            )
          : ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _users.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, index) => _UserTile(
                _users[index],
                onTap: () => _editUserRole(_users[index]),
              ),
            ),
    );
  }
}

class _UserTile extends StatelessWidget {
  final Map<String, dynamic> user;
  final VoidCallback? onTap;

  const _UserTile(this.user, {this.onTap});

  Color _roleColor(String role) {
    if (role == 'ADMIN') return AppColors.error;
    if (role == 'TECHNICIEN') return AppColors.info;
    return AppColors.primary;
  }

  @override
  Widget build(BuildContext context) {
    final role = (user['role'] ?? 'CITOYEN').toString();
    final firstName = (user['first_name'] ?? '').toString();
    final lastName = (user['last_name'] ?? '').toString();
    final name = '$firstName $lastName'.trim();
    final email = (user['email'] ?? '').toString();
    final initial = name.isNotEmpty ? name[0].toUpperCase() : (email.isNotEmpty ? email[0].toUpperCase() : '?');
    final color = _roleColor(role);

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Ink(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.bg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: color.withValues(alpha: .14),
              child: Text(
                initial,
                style: TextStyle(
                  color: color,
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
                    name.isNotEmpty ? name : email,
                    style: const TextStyle(
                      color: AppColors.text,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    email,
                    style: const TextStyle(
                      color: AppColors.textLight,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: color.withValues(alpha: .1),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                role,
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textLight,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
