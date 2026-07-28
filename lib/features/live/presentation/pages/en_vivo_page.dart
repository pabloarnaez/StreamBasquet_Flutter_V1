import 'package:flutter/material.dart';

import '../../../../shared/widgets/appbar/sb_app_bar.dart';
import '../../../../shared/widgets/scaffold/sb_scaffold.dart';

class EnVivoPage extends StatelessWidget {
  const EnVivoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SBScaffold(
      appBar: const SBAppBar(
        title: Text('En Vivo'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.live_tv, size: 64, color: Theme.of(context).colorScheme.primary),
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
