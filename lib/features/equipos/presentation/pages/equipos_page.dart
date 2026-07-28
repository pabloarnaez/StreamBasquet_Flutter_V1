import 'package:flutter/material.dart';

import '../../../../shared/widgets/appbar/sb_app_bar.dart';
import '../../../../shared/widgets/scaffold/sb_scaffold.dart';

class EquiposPage extends StatelessWidget {
  const EquiposPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SBScaffold(
      appBar: const SBAppBar(
        title: Text('Equipos'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_alt, size: 64, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              'Próximamente',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ],
        ),
      ),
    );
  }
}
