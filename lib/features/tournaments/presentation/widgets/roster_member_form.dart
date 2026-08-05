import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/form/sb_form_section.dart';
import '../../../../shared/widgets/inputs/sb_input.dart';
import '../../../players/domain/entities/player.dart';
import '../../domain/entities/roster_membership.dart';
import '../../domain/enums/roster_membership_status.dart';
import '../../domain/enums/roster_role.dart';

class RosterMemberForm extends StatefulWidget {
  final RosterMembership? membership;
  final List<Player> availablePlayers;
  final List<int> existingShirtNumbers;
  final void Function(RosterMembership membership) onSaved;
  final String organizationId;

  const RosterMemberForm({
    super.key,
    this.membership,
    required this.availablePlayers,
    required this.existingShirtNumbers,
    required this.onSaved,
    required this.organizationId,
  });

  @override
  State<RosterMemberForm> createState() => _RosterMemberFormState();
}

class _RosterMemberFormState extends State<RosterMemberForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _shirtNumberController;
  String? _playerId;
  RosterRole _role = RosterRole.player;

  @override
  void initState() {
    super.initState();
    final m = widget.membership;
    _shirtNumberController = TextEditingController(
      text: m?.shirtNumber?.toString() ?? '',
    );
    _playerId = m?.playerId;
    _role = m?.role ?? RosterRole.player;
  }

  @override
  void dispose() {
    _shirtNumberController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_playerId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Debe seleccionar un jugador')),
      );
      return;
    }
    final number = int.tryParse(_shirtNumberController.text);
    if (number != null && widget.existingShirtNumbers.contains(number)) {
      if (widget.membership == null ||
          widget.membership!.shirtNumber != number) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('El dorsal ya está asignado en este plantel'),
          ),
        );
        return;
      }
    }
    final membership = RosterMembership(
      id:
          widget.membership?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      organizationId: widget.organizationId,
      rosterId: widget.membership?.rosterId ?? '',
      playerId: _playerId!,
      shirtNumber: number,
      role: _role,
      joinedAt: widget.membership?.joinedAt ?? DateTime.now(),
      leftAt: widget.membership?.leftAt,
      status: widget.membership?.status ?? RosterMembershipStatus.active,
      isActive: widget.membership?.isActive ?? true,
      createdAt: widget.membership?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
    );
    widget.onSaved(membership);
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          SBFormSection(
            title:
                widget.membership != null
                    ? 'Editar Miembro'
                    : 'Agregar Jugador',
            child: Column(
              children: [
                DropdownButtonFormField<String>(
                  value: _playerId,
                  decoration: const InputDecoration(labelText: 'Jugador'),
                  items:
                      widget.availablePlayers
                          .map(
                            (p) => DropdownMenuItem(
                              value: p.id,
                              child: Text(p.person.fullName),
                            ),
                          )
                          .toList(),
                  onChanged: (v) => setState(() => _playerId = v),
                  validator:
                      (v) => v == null ? 'Debe seleccionar un jugador' : null,
                ),
                const SizedBox(height: AppSpacing.md),
                SBInput(
                  label: 'Dorsal',
                  controller: _shirtNumberController,
                  hintText: '7',
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<RosterRole>(
                  value: _role,
                  decoration: const InputDecoration(labelText: 'Rol'),
                  items:
                      [RosterRole.player]
                          .map(
                            (r) => DropdownMenuItem(
                              value: r,
                              child: Text(r.displayName),
                            ),
                          )
                          .toList(),
                  onChanged:
                      (v) => setState(() => _role = v ?? RosterRole.player),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton.icon(
            onPressed: _submit,
            icon: const Icon(Icons.save),
            label: Text(widget.membership != null ? 'Actualizar' : 'Agregar'),
          ),
        ],
      ),
    );
  }
}
