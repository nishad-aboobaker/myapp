import 'package:flutter/material.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:provider/provider.dart';
import 'package:secure_video_call/providers/call_provider.dart';

class CallScreen extends StatelessWidget {
  const CallScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final callProvider = Provider.of<CallProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Call'),
      ),
      body: Stack(
        children: [
          if (callProvider.remoteStream != null)
            RTCVideoView(
              callProvider.remoteStream! as RTCVideoRenderer,
              objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
            ),
          if (callProvider.localStream != null)
            Positioned(
              top: 20,
              right: 20,
              width: 100,
              height: 150,
              child: RTCVideoView(
                callProvider.localStream! as RTCVideoRenderer,
                mirror: true,
                objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          callProvider.hangUp();
          Navigator.pop(context);
        },
        child: const Icon(Icons.call_end),
      ),
    );
  }
}
