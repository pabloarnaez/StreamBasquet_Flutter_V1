import 'package:flutter/material.dart';

/// Dashboard home screen (English alias for `/dashboard`).
///
/// Redirects to the Spanish [InicioPage] at `/inicio`.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text('HOME'),
      ),
    );
  }
}
