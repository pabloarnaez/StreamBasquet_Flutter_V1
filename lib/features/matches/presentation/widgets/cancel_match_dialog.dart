import 'package:flutter/material.dart';

import '../../domain/entities/match.dart';

class CancelMatchDialog extends StatefulWidget {
  final Match match;

  const CancelMatchDialog({super.key, required this.match});

  @override
  State<CancelMatchDialog> createState() => _CancelMatchDialogState();
}

class _CancelMatchDialogState extends State<CancelMatchDialog> {
  final _reasonController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Cancelar Partido'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '¿Estás seguro de cancelar este partido?',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            Text(
              '${widget.match.homeTeamId} vs ${widget.match.awayTeamId}',
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _reasonController,
              decoration: const InputDecoration(
                labelText: 'Motivo de cancelación *',
                hintText: 'Ej: Problemas de logística',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'El motivo es obligatorio';
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Volver'),
        ),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              Navigator.of(
                context,
              ).pop({'reason': _reasonController.text.trim()});
            }
          },
          style: FilledButton.styleFrom(backgroundColor: Colors.red),
          child: const Text('Cancelar partido'),
        ),
      ],
    );
  }
}
