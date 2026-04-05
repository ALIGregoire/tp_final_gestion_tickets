import 'package:flutter/material.dart';
import '../../main.dart';
import '../../models/ticket.dart';
import '../../services/ticket_service.dart';
import '../../services/auth_service.dart';
import 'ticket_detail_sheet.dart';

class TicketListScreen extends StatefulWidget {
  const TicketListScreen({super.key});
  @override
  State<TicketListScreen> createState() => _TicketListScreenState();
}

class _TicketListScreenState extends State<TicketListScreen> {
  final _service = TicketService();
  final _auth = AuthService();
  final _searchCtrl = TextEditingController();
  List<Ticket> _tickets = [];
  bool _loading = true;
  String? _error;
  String? _filtreStatut;
  String? _ordering;
  String _role = 'CITOYEN';

  final _filtres = [null, 'OUVERT', 'EN_COURS', 'RESOLU', 'CLOS'];
  final _filtreLabels = ['Tous', 'Ouvert', 'En cours', 'Résolu', 'Clos'];

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    _role = await _auth.getRole();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final t = await _service.listerTickets(
        statut: _filtreStatut,
        search: _searchCtrl.text,
        ordering: _ordering,
      );
      setState(() {
        _tickets = t;
        _error = null;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  void _openDetail(Ticket t) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TicketDetailScreen(ticketId: t.id, role: _role),
      ),
    );
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      // Filtres
      Container(
        color: Colors.white,
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: Row(children: [
              Expanded(
                child: TextField(
                  controller: _searchCtrl,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _load(),
                  decoration: const InputDecoration(
                    hintText: 'Rechercher…',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              PopupMenuButton<String>(
                tooltip: 'Trier',
                icon: const Icon(Icons.sort_rounded, color: AppColors.textMuted),
                onSelected: (v) {
                  setState(() => _ordering = v);
                  _load();
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: '-date_creation', child: Text('Date (récent)')),
                  PopupMenuItem(value: 'date_creation', child: Text('Date (ancien)')),
                  PopupMenuItem(value: 'priorite', child: Text('Priorité')),
                  PopupMenuItem(value: 'statut', child: Text('Statut')),
                ],
              ),
            ]),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: List.generate(_filtres.length, (i) {
                final active = _filtreStatut == _filtres[i];
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () {
                      setState(() => _filtreStatut = _filtres[i]);
                      _load();
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: active ? AppColors.primary : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: active ? AppColors.primary : AppColors.borderDark,
                        ),
                      ),
                      child: Text(_filtreLabels[i],
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: active ? Colors.white : AppColors.textMuted,
                          )),
                    ),
                  ),
                );
              }),
            ),
          ),
        ]),
      ),
      const Divider(height: 0, color: AppColors.border),
      // Liste
      Expanded(
        child: _loading
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.primary))
            : _error != null
                ? _ErrorState(message: _error!, onRetry: _load)
                : _tickets.isEmpty
                    ? _EmptyState()
                : RefreshIndicator(
                    onRefresh: _load,
                    color: AppColors.primary,
                    backgroundColor: Colors.white,
                    child: ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: _tickets.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (_, i) =>
                          _TicketCard(_tickets[i], () => _openDetail(_tickets[i])),
                    ),
                  ),
      ),
    ]);
  }
}

class _TicketCard extends StatelessWidget {
  final Ticket ticket;
  final VoidCallback onTap;
  const _TicketCard(this.ticket, this.onTap);

  Color _statutColor(String s) {
    switch (s) {
      case 'OUVERT': return AppColors.info;
      case 'EN_COURS': return AppColors.warning;
      case 'RESOLU': return AppColors.primary;
      default: return AppColors.textLight;
    }
  }

  Color _priorityColor(String p) {
    switch (p) {
      case 'CRITIQUE': return AppColors.error;
      case 'HAUTE': return AppColors.warning;
      case 'NORMALE': return AppColors.info;
      default: return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final sc = _statutColor(ticket.statut);
    final pc = _priorityColor(ticket.priorite);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(.04),
                blurRadius: 8, offset: const Offset(0, 2))
          ],
        ),
        child: IntrinsicHeight(
          child: Row(children: [
          // Accent bar
          Container(
            width: 4,
            margin: const EdgeInsets.only(left: 0),
            decoration: BoxDecoration(
              color: sc,
              borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(14),
                  bottomLeft: Radius.circular(14)),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(
                    child: Text(ticket.titre,
                        style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.text),
                        overflow: TextOverflow.ellipsis),
                  ),
                  const SizedBox(width: 8),
                  _Chip(ticket.statut.replaceAll('_', ' '), sc),
                ]),
                const SizedBox(height: 6),
                Text(ticket.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textLight,
                        height: 1.4)),
                const SizedBox(height: 10),
                Row(children: [
                  Icon(Icons.flag_rounded, size: 14, color: pc),
                  const SizedBox(width: 4),
                  Text(ticket.priorite,
                      style: TextStyle(
                          fontSize: 12,
                          color: pc,
                          fontWeight: FontWeight.w500)),
                  const SizedBox(width: 12),
                  const Icon(Icons.person_outline_rounded,
                      size: 14, color: AppColors.textLight),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(ticket.auteurNom,
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.textLight),
                        overflow: TextOverflow.ellipsis),
                  ),
                  Text(ticket.dateCreation.length >= 10
                          ? ticket.dateCreation.substring(0, 10)
                          : ticket.dateCreation,
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.textLight)),
                ]),
              ]),
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(right: 12),
            child: Icon(Icons.chevron_right_rounded,
                color: AppColors.textLight, size: 20),
          ),
        ]),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final Color color;
  const _Chip(this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(.4)),
      ),
      child: Text(label,
          style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: color)),
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 72, height: 72,
          decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(20)),
          child: const Icon(Icons.inbox_outlined,
              size: 36, color: AppColors.textLight),
        ),
        const SizedBox(height: 16),
        const Text('Aucun ticket trouvé',
            style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textMuted)),
        const SizedBox(height: 6),
        const Text('Créez votre premier ticket',
            style: TextStyle(fontSize: 13, color: AppColors.textLight)),
      ]),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
                color: AppColors.errorLight,
                borderRadius: BorderRadius.circular(20)),
            child: const Icon(Icons.wifi_off_rounded,
                size: 34, color: AppColors.error),
          ),
          const SizedBox(height: 16),
          const Text('Impossible de charger les tickets',
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMuted)),
          const SizedBox(height: 6),
          Text(
            message.replaceFirst('Exception: ', ''),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: AppColors.textLight),
          ),
          const SizedBox(height: 14),
          ElevatedButton(
            onPressed: onRetry,
            child: const Text('Réessayer'),
          ),
        ]),
      ),
    );
  }
}
