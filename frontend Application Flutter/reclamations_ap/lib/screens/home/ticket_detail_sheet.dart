import 'package:flutter/material.dart';

import '../../main.dart';
import '../../models/ticket.dart';
import '../../services/ticket_service.dart';

class TicketDetailScreen extends StatefulWidget {
  final int ticketId;
  final String role;

  const TicketDetailScreen({
    super.key,
    required this.ticketId,
    required this.role,
  });

  @override
  State<TicketDetailScreen> createState() => _TicketDetailScreenState();
}

class _TicketDetailScreenState extends State<TicketDetailScreen> {
  final _service = TicketService();
  final _commentCtrl = TextEditingController();

  Ticket? _ticket;
  bool _loading = true;
  bool _saving = false;
  bool _autoAssigning = false;
  String? _selectedStatut;
  List<Map<String, dynamic>> _techniciens = [];
  bool _loadingTechs = false;
  int? _selectedTechnicienId;

  bool get _canChange => widget.role == 'ADMIN' || widget.role == 'TECHNICIEN';
  bool get _canAssign => widget.role == 'ADMIN';

  @override
  void initState() {
    super.initState();
    _load();
  }

  List<String> _nextStatuts(String current) {
    switch (current) {
      case 'OUVERT':
        return ['EN_COURS'];
      case 'EN_COURS':
        return ['RESOLU'];
      case 'RESOLU':
        return ['CLOS'];
      default:
        return [];
    }
  }

  List<String> get _statutOptions {
    final current = _ticket?.statut;
    if (current == null) return const [];
    return [current, ..._nextStatuts(current)];
  }

  Future<void> _load() async {
    try {
      final t = await _service.getTicket(widget.ticketId);
      if (!mounted) return;
      setState(() {
        _ticket = t;
        _selectedStatut = t.statut;
        _selectedTechnicienId = t.assigneAId;
        _loading = false;
      });
      if (_canAssign) {
        _loadTechniciens();
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  Future<void> _loadTechniciens() async {
    setState(() => _loadingTechs = true);
    try {
      final list = await _service.listerTechniciens();
      if (!mounted) return;
      setState(() {
        _techniciens = list;
        _loadingTechs = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingTechs = false);
    }
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final comment = _commentCtrl.text.trim();
      if (comment.isNotEmpty) {
        await _service.commenter(widget.ticketId, comment);
      }

      if (_canAssign && _selectedTechnicienId != _ticket?.assigneAId) {
        if (_selectedTechnicienId == null) {
          await _service.desassigner(widget.ticketId);
        } else {
          await _service.assigner(widget.ticketId, _selectedTechnicienId!);
        }
      }

      if (_canChange &&
          _selectedStatut != null &&
          _selectedStatut != _ticket?.statut) {
        await _service.changerStatut(widget.ticketId, _selectedStatut!);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Modifications enregistrees'),
          backgroundColor: AppColors.primary,
        ),
      );
      Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Erreur lors de l enregistrement'),
          backgroundColor: AppColors.error,
        ),
      );
    }
    if (mounted) {
      setState(() => _saving = false);
    }
  }

  Future<void> _autoAssign() async {
    setState(() => _autoAssigning = true);
    try {
      await _service.assignerAuto(widget.ticketId);
      await _load();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Attribution automatique effectuee'),
          backgroundColor: AppColors.primary,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Erreur lors de l attribution automatique'),
          backgroundColor: AppColors.error,
        ),
      );
    }
    if (mounted) {
      setState(() => _autoAssigning = false);
    }
  }

  Color _statutColor(String s) {
    switch (s) {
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

  Color _priorityColor(String p) {
    switch (p) {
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
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_ticket?.titre ?? 'Detail ticket'),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            )
          : _ticket == null
              ? const Center(child: Text('Ticket introuvable'))
              : RefreshIndicator(
                  onRefresh: _load,
                  color: AppColors.primary,
                  backgroundColor: Colors.white,
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      Row(
                        children: [
                          _Chip(_ticket!.statut.replaceAll('_', ' '),
                              _statutColor(_ticket!.statut)),
                          const SizedBox(width: 8),
                          _Chip(_ticket!.priorite,
                              _priorityColor(_ticket!.priorite)),
                          const SizedBox(width: 8),
                          _Chip(_ticket!.typeTicket, AppColors.textLight),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _section('Description', _ticket!.description),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _infoTile('Auteur', _ticket!.auteurNom,
                                Icons.person_rounded),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _infoTile(
                              'Assigne a',
                              _ticket!.assigneA ?? 'Non assigne',
                              Icons.engineering_rounded,
                            ),
                          ),
                        ],
                      ),
                      if (_canAssign) ...[
                        const SizedBox(height: 14),
                        const Text(
                          'Assigner a un technicien',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (_loadingTechs)
                          const Center(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 8),
                              child: CircularProgressIndicator(
                                  color: AppColors.primary),
                            ),
                          )
                        else
                          DropdownButtonFormField<int?>(
                            initialValue: _selectedTechnicienId,
                            isExpanded: true,
                            items: [
                              const DropdownMenuItem<int?>(
                                value: null,
                                child: Text('Non assigne'),
                              ),
                              ..._techniciens.map((u) {
                                final id = u['id'] as int?;
                                final nom =
                                    '${u['first_name'] ?? ''} ${u['last_name'] ?? ''}'
                                        .trim();
                                final label = nom.isNotEmpty
                                    ? '$nom (${u['email'] ?? ''})'
                                    : (u['email'] ?? '').toString();
                                return DropdownMenuItem<int?>(
                                  value: id,
                                  child: Text(label,
                                      overflow: TextOverflow.ellipsis),
                                );
                              }),
                            ],
                            onChanged: (value) =>
                                setState(() => _selectedTechnicienId = value),
                            decoration: const InputDecoration(
                              hintText: 'Choisir un technicien',
                            ),
                          ),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: _autoAssigning ? null : _autoAssign,
                          icon: _autoAssigning
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.primary,
                                  ),
                                )
                              : const Icon(Icons.auto_fix_high_rounded),
                          label: const Text('Attribution automatique'),
                        ),
                        const SizedBox(height: 16),
                      ],
                      _infoTile(
                        'Date de creation',
                        _ticket!.dateCreation.length >= 10
                            ? _ticket!.dateCreation.substring(0, 10)
                            : _ticket!.dateCreation,
                        Icons.calendar_today_rounded,
                      ),
                      const SizedBox(height: 20),
                      if (_canChange && _statutOptions.length > 1) ...[
                        const Text(
                          'Changer le statut',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: _statutOptions.map((s) {
                            final selected = _selectedStatut == s;
                            final color = _statutColor(s);
                            return Expanded(
                              child: GestureDetector(
                                onTap: () =>
                                    setState(() => _selectedStatut = s),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  margin: const EdgeInsets.only(right: 6),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 8),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? color
                                        : color.withValues(alpha: .08),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: selected
                                          ? color
                                          : color.withValues(alpha: .3),
                                    ),
                                  ),
                                  child: Text(
                                    s.replaceAll('_', '\n'),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: selected ? Colors.white : color,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 20),
                      ],
                      const Text(
                        'Commentaires',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...(_ticket!.commentaires ?? [])
                          .map((c) => _CommentTile(c)),
                      if ((_ticket!.commentaires ?? []).isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            'Aucun commentaire',
                            style: TextStyle(
                                color: AppColors.textLight, fontSize: 13),
                          ),
                        ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _commentCtrl,
                        maxLines: 3,
                        style: const TextStyle(fontSize: 14),
                        decoration: const InputDecoration(
                          hintText: 'Ajouter un commentaire...',
                          alignLabelWithHint: true,
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Historique des actions',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...(_ticket!.historique ?? [])
                          .map((entry) => _HistoryTile(entry)),
                      if ((_ticket!.historique ?? []).isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            'Aucun historique disponible',
                            style: TextStyle(
                                color: AppColors.textLight, fontSize: 13),
                          ),
                        ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _saving ? null : _save,
                          child: _saving
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('Enregistrer'),
                        ),
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
    );
  }

  Widget _section(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textLight,
            letterSpacing: .5,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.bg,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.text,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }

  Widget _infoTile(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textLight,
                  ),
                ),
                Text(
                  value,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.text,
                  ),
                ),
              ],
            ),
          ),
        ],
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: .4)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _CommentTile extends StatelessWidget {
  final Map<String, dynamic> comment;

  const _CommentTile(this.comment);

  @override
  Widget build(BuildContext context) {
    final auteur = comment['auteur'] as Map<String, dynamic>?;
    final nom = auteur != null
        ? '${auteur["first_name"] ?? ""} ${auteur["last_name"] ?? ""}'.trim()
        : 'Inconnu';
    final date = (comment['date'] as String? ?? '').length >= 10
        ? (comment['date'] as String).substring(0, 10)
        : '';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.bg,
        borderRadius: BorderRadius.circular(10),
        border: const Border(
          left: BorderSide(color: AppColors.primary, width: 3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                nom,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                ),
              ),
              const Spacer(),
              Text(
                date,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textLight,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            comment['contenu'] ?? '',
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textMuted,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final Map<String, dynamic> entry;

  const _HistoryTile(this.entry);

  String _label(String value) {
    switch (value) {
      case 'OUVERT':
        return 'Ouvert';
      case 'EN_COURS':
        return 'En cours';
      case 'RESOLU':
        return 'Resolu';
      case 'CLOS':
        return 'Clos';
      default:
        return value;
    }
  }

  @override
  Widget build(BuildContext context) {
    final auteur = entry['modifie_par'] as Map<String, dynamic>?;
    final nom = auteur != null
        ? '${auteur["first_name"] ?? ""} ${auteur["last_name"] ?? ""}'.trim()
        : 'Systeme';
    final ancien = _label((entry['ancien_statut'] ?? '').toString());
    final nouveau = _label((entry['nouveau_statut'] ?? '').toString());
    final date = (entry['date_changement'] as String? ?? '').length >= 10
        ? (entry['date_changement'] as String).substring(0, 10)
        : '';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.timeline_rounded,
              size: 18,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$ancien -> $nouveau',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Modifie par $nom',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textLight,
                  ),
                ),
              ],
            ),
          ),
          Text(
            date,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textLight,
            ),
          ),
        ],
      ),
    );
  }
}
