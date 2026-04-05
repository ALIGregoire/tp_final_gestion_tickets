import 'package:flutter/material.dart';

import '../../main.dart';
import '../../services/ticket_service.dart';

class CreateTicketScreen extends StatefulWidget {
  const CreateTicketScreen({super.key});

  @override
  State<CreateTicketScreen> createState() => _CreateTicketScreenState();
}

class _CreateTicketScreenState extends State<CreateTicketScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titreCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _service = TicketService();

  bool _loading = false;
  bool _loadingConfig = true;
  List<Map<String, dynamic>> _types = [];
  List<Map<String, dynamic>> _priorites = [];
  String? _type;
  String? _priorite;

  @override
  void initState() {
    super.initState();
    _loadConfig();
  }

  Future<void> _loadConfig() async {
    try {
      final data = await _service.getPlatformConfig();
      final types =
          List<Map<String, dynamic>>.from(data['types_ticket'] ?? const []);
      final priorites =
          List<Map<String, dynamic>>.from(data['priorites'] ?? const []);
      if (!mounted) return;
      setState(() {
        _types = types;
        _priorites = priorites;
        _type = types.isNotEmpty
            ? (types.first['code'] ?? '').toString()
            : 'INCIDENT';
        _priorite = priorites.isNotEmpty
            ? (priorites.first['code'] ?? '').toString()
            : 'NORMALE';
        _loadingConfig = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _types = const [
          {'code': 'INCIDENT', 'label': 'Incident technique'},
          {'code': 'RECLAMATION', 'label': 'Reclamation'},
          {'code': 'DEMANDE', 'label': 'Demande de service'},
        ];
        _priorites = const [
          {'code': 'BASSE', 'label': 'Basse', 'delai_heures': 72},
          {'code': 'NORMALE', 'label': 'Normale', 'delai_heures': 48},
          {'code': 'HAUTE', 'label': 'Haute', 'delai_heures': 24},
          {'code': 'CRITIQUE', 'label': 'Critique', 'delai_heures': 4},
        ];
        _type = 'INCIDENT';
        _priorite = 'NORMALE';
        _loadingConfig = false;
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() ||
        _type == null ||
        _priorite == null) {
      return;
    }
    setState(() => _loading = true);
    try {
      await _service.creerTicket({
        'titre': _titreCtrl.text.trim(),
        'description': _descCtrl.text.trim(),
        'type_ticket': _type,
        'priorite': _priorite,
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ticket cree avec succes'),
          backgroundColor: AppColors.primary,
        ),
      );
      _titreCtrl.clear();
      _descCtrl.clear();
      setState(() {
        _type = _types.isNotEmpty
            ? (_types.first['code'] ?? '').toString()
            : 'INCIDENT';
        _priorite = _priorites.isNotEmpty
            ? (_priorites.first['code'] ?? '').toString()
            : 'NORMALE';
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur : $e'),
          backgroundColor: AppColors.error,
        ),
      );
    }
    if (mounted) {
      setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _titreCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Color _priorityColor(String code) {
    switch (code) {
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
    if (_loadingConfig) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.add_rounded,
                        color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Nouveau ticket',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryDark,
                          ),
                        ),
                        Text(
                          'Les types et priorites suivent la configuration de la plateforme.',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _buildCard(
              children: [
                const _Label('Titre *'),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _titreCtrl,
                  style: const TextStyle(fontSize: 14),
                  decoration: const InputDecoration(
                    hintText: 'Decrivez brievement le probleme...',
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Champ obligatoire'
                      : null,
                ),
                const SizedBox(height: 18),
                const _Label('Description *'),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _descCtrl,
                  maxLines: 5,
                  style: const TextStyle(fontSize: 14),
                  decoration: const InputDecoration(
                    hintText: 'Detaillez votre demande...',
                    alignLabelWithHint: true,
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Champ obligatoire'
                      : null,
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildCard(
              children: [
                const _Label('Type de ticket'),
                const SizedBox(height: 10),
                ..._types.map(
                  (type) => _RadioTile(
                    title: (type['label'] ?? '').toString(),
                    value: (type['code'] ?? '').toString(),
                    groupValue: _type ?? '',
                    onChanged: (value) => setState(() => _type = value),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildCard(
              children: [
                const _Label('Priorite et delai'),
                const SizedBox(height: 12),
                Column(
                  children: _priorites.map((priority) {
                    final code = (priority['code'] ?? '').toString();
                    final label = (priority['label'] ?? code).toString();
                    final delai = (priority['delai_heures'] ?? 0).toString();
                    final selected = _priorite == code;
                    final color = _priorityColor(code);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => setState(() => _priorite = code),
                        child: Ink(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: selected
                                ? color.withValues(alpha: .12)
                                : AppColors.bg,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: selected ? color : AppColors.border,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                selected
                                    ? Icons.radio_button_checked_rounded
                                    : Icons.radio_button_off_rounded,
                                color: selected ? color : AppColors.textLight,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      label,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.text,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Delai indicatif: $delai h',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: color,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : _submit,
                child: _loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Soumettre le ticket'),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildCard({required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;

  const _Label(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.textMuted,
      ),
    );
  }
}

class _RadioTile extends StatelessWidget {
  final String title;
  final String value;
  final String groupValue;
  final ValueChanged<String> onChanged;

  const _RadioTile({
    required this.title,
    required this.value,
    required this.groupValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final selected = value == groupValue;
    return GestureDetector(
      onTap: () => onChanged(value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryLight : AppColors.bg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
              color: selected ? AppColors.primary : AppColors.border),
        ),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: selected ? AppColors.primary : AppColors.borderDark,
              size: 18,
            ),
            const SizedBox(width: 10),
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: selected ? AppColors.primaryDark : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
