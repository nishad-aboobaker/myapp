import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:secure_video_call/providers/queue_provider.dart';
import 'package:secure_video_call/ui/screens/call_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final queueProvider = Provider.of<QueueProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Secure Video Call'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () {
                queueProvider.joinQueue();
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const CallScreen()),
                );
              },
              child: const Text('Join Random Call'),
            ),
          ],
        ),
      ),
    );
  }
}
