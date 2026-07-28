import 'package:flutter/material.dart';

/// Streaming screen.
///
/// Placeholder for live video streaming of basketball games.
class StreamingPage extends StatelessWidget {
  const StreamingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Streaming')),
      body: const Center(
        child: Text('Streaming - Placeholder'),
      ),
    );
  }
}
