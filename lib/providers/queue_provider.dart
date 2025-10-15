
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:secure_video_call/models/user.dart';
import 'package:secure_video_call/providers/call_provider.dart';

class QueueProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _queueCollection = 'queue';
  StreamSubscription? _queueSubscription;
  AppUser? _currentUser;

  void start(AppUser user, CallProvider callProvider) {
    _currentUser = user;
    _queueSubscription = _firestore
        .collection(_queueCollection)
        .orderBy('timestamp')
        .limit(2)
        .snapshots()
        .listen((snapshot) {
      if (snapshot.docs.length == 2) {
        final user1 = snapshot.docs[0].id;
        final user2 = snapshot.docs[1].id;
        if (_currentUser!.uid == user1 || _currentUser!.uid == user2) {
          _matchUsers(user1, user2, callProvider);
        }
      }
    });
  }

  void stop() {
    _queueSubscription?.cancel();
  }

  Future<void> joinQueue() async {
    if (_currentUser != null) {
      await _firestore.collection(_queueCollection).doc(_currentUser!.uid).set({
        'timestamp': FieldValue.serverTimestamp(),
      });
    }
  }

  Future<void> leaveQueue() async {
    if (_currentUser != null) {
      await _firestore.collection(_queueCollection).doc(_currentUser!.uid).delete();
    }
  }

  Future<void> _matchUsers(String user1Id, String user2Id, CallProvider callProvider) async {
    await callProvider.makeCall();
    final callId = callProvider.callId!;
    final batch = _firestore.batch();
    batch.delete(_firestore.collection(_queueCollection).doc(user1Id));
    batch.delete(_firestore.collection(_queueCollection).doc(user2Id));
    batch.set(_firestore.collection('calls').doc(callId), {
      'users': [user1Id, user2Id]
    });
    await batch.commit();
  }
}
