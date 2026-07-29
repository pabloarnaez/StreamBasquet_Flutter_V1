import 'package:flutter/material.dart';

class StreamingPage extends StatelessWidget {
  const StreamingPage({super.key, this.streamId});

  final String? streamId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Streaming')),
      body: Center(
        child: Text(
          'Streaming - Placeholder${streamId != null ? ' (ID: $streamId)' : ''}',
        ),
      ),
    );
  }
}
