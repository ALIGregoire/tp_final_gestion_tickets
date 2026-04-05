import 'package:flutter/material.dart';

import '../../main.dart';
import '../../services/ticket_service.dart';
import 'ticket_detail_sheet.dart';

class NotificationsScreen extends StatefulWidget {
  final String role;

  const NotificationsScreen({super.key, required this.role});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _service = TicketService();
  List<Map<String, dynamic>> _notifications = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final items = await _service.listerNotifications();
      if (!mounted) return;
      setState(() {
        _notifications = items;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  Future<void> _markAllRead() async {
    await _service.marquerToutesNotificationsLues();
    await _load();
  }

  Future<void> _openNotification(Map<String, dynamic> notification) async {
    final id = notification['id'] as int?;
    final ticketId = notification['ticket'] as int?;
    if (id != null && notification['lue'] != true) {
      await _service.marquerNotificationLue(id);
    }
    if (!mounted) return;
    if (ticketId != null) {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              TicketDetailScreen(ticketId: ticketId, role: widget.role),
        ),
      );
    }
    await _load();
  }

  Color _typeColor(String type) {
    switch (type) {
      case 'STATUT':
        return AppColors.info;
      case 'ASSIGNATION':
        return AppColors.warning;
      case 'COMMENTAIRE':
        return AppColors.primary;
      case 'ARCHIVAGE':
        return AppColors.textMuted;
      default:
        return AppColors.primary;
    }
  }

  IconData _typeIcon(String type) {
    switch (type) {
      case 'STATUT':
        return Icons.sync_alt_rounded;
      case 'ASSIGNATION':
        return Icons.assignment_ind_rounded;
      case 'COMMENTAIRE':
        return Icons.chat_bubble_outline_rounded;
      case 'ARCHIVAGE':
        return Icons.archive_outlined;
      default:
        return Icons.notifications_none_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Suivi des evenements sur vos tickets',
                  style: TextStyle(
                    color: AppColors.textLight,
                    fontSize: 13,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: _notifications.isEmpty ? null : _markAllRead,
                icon: const Icon(Icons.done_all_rounded),
                label: const Text('Tout lire'),
              ),
            ],
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.primary))
              : _notifications.isEmpty
                  ? const Center(
                      child: Text(
                        'Aucune notification pour le moment.',
                        style: TextStyle(color: AppColors.textLight),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: _notifications.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (_, index) {
                          final item = _notifications[index];
                          final type =
                              (item['type_notification'] ?? 'INFO').toString();
                          final color = _typeColor(type);
                          final isRead = item['lue'] == true;
                          return InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () => _openNotification(item),
                            child: Ink(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isRead
                                      ? AppColors.border
                                      : color.withValues(alpha: .35),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF0F172A)
                                        .withValues(alpha: .04),
                                    blurRadius: 14,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: color.withValues(alpha: .12),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Icon(_typeIcon(type),
                                        color: color, size: 20),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                (item['titre'] ?? '')
                                                    .toString(),
                                                style: TextStyle(
                                                  color: AppColors.text,
                                                  fontSize: 14,
                                                  fontWeight: isRead
                                                      ? FontWeight.w600
                                                      : FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                            if (!isRead)
                                              Container(
                                                width: 8,
                                                height: 8,
                                                decoration: const BoxDecoration(
                                                  color: AppColors.primary,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          (item['message'] ?? '').toString(),
                                          style: const TextStyle(
                                            color: AppColors.textLight,
                                            fontSize: 12.5,
                                            height: 1.45,
                                          ),
                                        ),
                                        if ((item['ticket_titre'] ?? '')
                                            .toString()
                                            .isNotEmpty) ...[
                                          const SizedBox(height: 8),
                                          Text(
                                            (item['ticket_titre'] ?? '')
                                                .toString(),
                                            style: TextStyle(
                                              color: color,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
        ),
      ],
    );
  }
}
