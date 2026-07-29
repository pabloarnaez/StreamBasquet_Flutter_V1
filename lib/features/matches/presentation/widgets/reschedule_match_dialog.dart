import 'package:flutter/material.dart';

import '../../domain/entities/match.dart';

class RescheduleMatchDialog extends StatefulWidget {
  final Match match;

  const RescheduleMatchDialog({super.key, required this.match});

  @override
  State<RescheduleMatchDialog> createState() => _RescheduleMatchDialogState();
}

class _RescheduleMatchDialogState extends State<RescheduleMatchDialog> {
  late DateTime _newDate;
  late TimeOfDay _newTime;
  late TextEditingController _venueController;

  @override
  void initState() {
    super.initState();
    _newDate = widget.match.scheduledAt;
    _newTime = TimeOfDay.fromDateTime(widget.match.scheduledAt);
    _venueController = TextEditingController(text: widget.match.venue);
  }

  @override
  void dispose() {
    _venueController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final newDateTime = DateTime(
      _newDate.year,
      _newDate.month,
      _newDate.day,
      _newTime.hour,
      _newTime.minute,
    );

    return AlertDialog(
      title: const Text('Reprogramar Partido'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${widget.match.homeTeamId} vs ${widget.match.awayTeamId}',
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          ListTile(
            title: const Text('Nueva fecha'),
            subtitle: Text(
              '${_newDate.day}/${_newDate.month}/${_newDate.year}',
            ),
            trailing: const Icon(Icons.calendar_today),
            onTap: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: _newDate,
                firstDate: DateTime(2020),
                lastDate: DateTime(2030),
              );
              if (date != null && mounted) {
                setState(() => _newDate = date);
              }
            },
          ),
          ListTile(
            title: const Text('Nueva hora'),
            subtitle: Text(_newTime.format(context)),
            trailing: const Icon(Icons.access_time),
            onTap: () async {
              final time = await showTimePicker(
                context: context,
                initialTime: _newTime,
              );
              if (time != null && mounted) {
                setState(() => _newTime = time);
              }
            },
          ),
          TextField(
            controller: _venueController,
            decoration: const InputDecoration(
              labelText: 'Sede (opcional)',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Volver'),
        ),
        FilledButton(
          onPressed:
              () => Navigator.of(context).pop({
                'scheduledAt': newDateTime,
                'venue':
                    _venueController.text.trim().isEmpty
                        ? null
                        : _venueController.text.trim(),
              }),
          child: const Text('Reprogramar'),
        ),
      ],
    );
  }
}
