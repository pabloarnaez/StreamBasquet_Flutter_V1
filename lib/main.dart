import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/router/router_container.dart';
import 'core/supabase/supabase_client.dart';
import 'core/supabase/supabase_remote_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseClientProvider.initialize();
  if (SupabaseClientProvider.isAvailable) {
    SupabaseRemoteStore.configure(SupabaseClientProvider.client);
  }
  runApp(
    UncontrolledProviderScope(
      container: routerContainer,
      child: const StreamBasquetApp(),
    ),
  );
}
