import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../main.dart';
import '../../models/ticket.dart';
import '../../services/ticket_service.dart';
import '../../widgets/analytics_widgets.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _service = TicketService();
  Map<String, int> _stats = {};
  List<Ticket> _tickets = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final stats = await _service.getStats();
      final tickets = await _service.listerTickets(ordering: '-date_creation');
      if (!mounted) return;
      setState(() {
        _stats = stats;
        _tickets = tickets;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  List<Ticket> get _recent => _tickets.take(5).toList();

  List<ChartDatum> get _statusData => [
        ChartDatum(
          label: 'Ouverts',
          value: _stats['ouvert'] ?? 0,
          color: AppColors.info,
          icon: Icons.inbox_rounded,
          softColor: AppColors.infoLight,
        ),
        ChartDatum(
          label: 'En cours',
          value: _stats['en_cours'] ?? 0,
          color: AppColors.warning,
          icon: Icons.hourglass_top_rounded,
          softColor: AppColors.warningLight,
        ),
        ChartDatum(
          label: 'Resolus',
          value: _stats['resolu'] ?? 0,
          color: AppColors.primary,
          icon: Icons.check_circle_rounded,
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

  List<ChartDatum> get _priorityData {
    final counts = <String, int>{
      'Critique': 0,
      'Haute': 0,
      'Normale': 0,
      'Basse': 0,
    };
    for (final ticket in _tickets) {
      switch (ticket.priorite) {
        case 'CRITIQUE':
          counts['Critique'] = counts['Critique']! + 1;
          break;
        case 'HAUTE':
          counts['Haute'] = counts['Haute']! + 1;
          break;
        case 'NORMALE':
          counts['Normale'] = counts['Normale']! + 1;
          break;
        default:
          counts['Basse'] = counts['Basse']! + 1;
      }
    }
    return [
      ChartDatum(
        label: 'Critique',
        value: counts['Critique']!,
        color: AppColors.error,
        icon: Icons.priority_high_rounded,
        softColor: AppColors.errorLight,
      ),
      ChartDatum(
        label: 'Haute',
        value: counts['Haute']!,
        color: AppColors.warning,
        icon: Icons.flag_rounded,
        softColor: AppColors.warningLight,
      ),
      ChartDatum(
        label: 'Normale',
        value: counts['Normale']!,
        color: AppColors.info,
        icon: Icons.adjust_rounded,
        softColor: AppColors.infoLight,
      ),
      ChartDatum(
        label: 'Basse',
        value: counts['Basse']!,
        color: AppColors.primary,
        icon: Icons.south_rounded,
        softColor: AppColors.primaryLight,
      ),
    ];
  }

  int get _criticalCount => _stats['critique'] ?? 0;

  double get _resolutionRate {
    final total = _stats['total'] ?? 0;
    if (total == 0) return 0;
    return ((_stats['resolu'] ?? 0) + (_stats['clos'] ?? 0)) / total;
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
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        children: [
          DashboardHeroCard(
            eyebrow: 'Pilotage',
            title: 'Vue d ensemble des reclamations',
            subtitle:
                'Suivez l activite, les tickets critiques et la progression des resolutions avec un tableau de bord plus visuel et plus clair.',
            actions: [
              HeroMetricChip(
                label: 'Tickets total',
                value: '$total',
                icon: Icons.confirmation_number_rounded,
              ),
              HeroMetricChip(
                label: 'Resolution',
                value: '${(_resolutionRate * 100).round()}%',
                icon: Icons.insights_rounded,
              ),
              HeroMetricChip(
                label: 'Critiques',
                value: '$_criticalCount',
                icon: Icons.warning_amber_rounded,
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
                  Icon(Icons.auto_graph_rounded, color: Colors.white, size: 18),
                  SizedBox(width: 8),
                  Text(
                    'Live analytics',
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
            title: 'Indicateurs cles',
            subtitle:
                'Lecture rapide de la charge, du traitement en cours et des demandes sensibles.',
            trailing: MetricBadge(
              label: '${_recent.length} recents',
              color: AppColors.info,
              icon: Icons.schedule_rounded,
            ),
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: width > 1200
                ? 4
                : width > 700
                    ? 2
                    : 1,
            childAspectRatio: width > 700 ? 1.35 : .98,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            children: [
              StatSummaryCard(
                label: 'Tickets total',
                value: total,
                color: AppColors.info,
                softColor: AppColors.infoLight,
                icon: Icons.layers_rounded,
              ),
              StatSummaryCard(
                label: 'En cours',
                value: _stats['en_cours'] ?? 0,
                color: AppColors.warning,
                softColor: AppColors.warningLight,
                icon: Icons.pending_actions_rounded,
              ),
              StatSummaryCard(
                label: 'Resolus',
                value: _stats['resolu'] ?? 0,
                color: AppColors.primary,
                softColor: AppColors.primaryLight,
                icon: Icons.task_alt_rounded,
              ),
              StatSummaryCard(
                label: 'Priorite critique',
                value: _criticalCount,
                color: AppColors.error,
                softColor: AppColors.errorLight,
                icon: Icons.crisis_alert_rounded,
              ),
            ],
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              SizedBox(
                width: width > 1080 ? (width - 76) * .46 : double.infinity,
                child: InsightCard(
                  title: 'Pie chart par statut',
                  subtitle: 'Repartition instantanee des tickets par etat.',
                  child: DonutStatusChart(
                    data: _statusData,
                    centerLabel: 'Tickets',
                    centerValue: '$total',
                  ),
                ),
              ),
              SizedBox(
                width: width > 1080 ? (width - 76) * .54 : double.infinity,
                child: InsightCard(
                  title: 'Bar chart par priorite',
                  subtitle: 'Visualisez les volumes selon le niveau d urgence.',
                  child: StatusBarChart(data: _priorityData),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildRecentTicketsCard(),
        ],
      ),
    );
  }

  Widget _buildRecentTicketsCard() {
    return InsightCard(
      title: 'Tickets recents',
      subtitle: 'Les derniers dossiers ouverts ou mis a jour.',
      trailing: MetricBadge(
        label: '${_recent.length} elements',
        color: AppColors.primary,
        icon: Icons.history_rounded,
      ),
      child: _recent.isEmpty
          ? const Padding(
              padding: EdgeInsets.symmetric(vertical: 22),
              child: Center(
                child: Text(
                  'Aucun ticket disponible pour le moment.',
                  style: TextStyle(color: AppColors.textLight, fontSize: 12),
                ),
              ),
            )
          : Column(
              children:
                  _recent.map((ticket) => _RecentRow(ticket: ticket)).toList(),
            ),
    );
  }
}

class _RecentRow extends StatelessWidget {
  final Ticket ticket;

  const _RecentRow({required this.ticket});

  Color _statusColor(String value) {
    switch (value) {
      case 'OUVERT':
        return AppColors.info;
      case 'EN_COURS':
        return AppColors.warning;
      case 'RESOLU':
        return AppColors.primary;
      default:
        return AppColors.textLight;
    }
  }

  Color _priorityColor(String value) {
    switch (value) {
      case 'CRITIQUE':
        return AppColors.error;
      case 'HAUTE':
        return AppColors.warning;
      case 'NORMALE':
        return AppColors.info;
      default:
        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(ticket.statut);
    final priorityColor = _priorityColor(ticket.priorite);
    final date = DateTime.tryParse(ticket.dateCreation);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.bg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(14),
            ),
            child:
                Icon(Icons.description_outlined, color: statusColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ticket.titre,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.text,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  ticket.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textLight,
                    fontSize: 12,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _MiniPill(
                      label: ticket.statut.replaceAll('_', ' '),
                      color: statusColor,
                    ),
                    _MiniPill(
                      label: ticket.priorite,
                      color: priorityColor,
                    ),
                    _MiniPill(
                      label: date == null
                          ? 'Date inconnue'
                          : DateFormat('dd/MM/yyyy').format(date),
                      color: AppColors.textMuted,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniPill extends StatelessWidget {
  final String label;
  final Color color;

  const _MiniPill({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
