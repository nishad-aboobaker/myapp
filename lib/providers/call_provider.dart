
import 'package:flutter/material.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:secure_video_call/services/signaling_service.dart';
import 'package:secure_video_call/services/encryption_service.dart';

class CallProvider with ChangeNotifier {
  final SignalingService _signalingService = SignalingService();
  final EncryptionService _encryptionService = EncryptionService('a_secure_key_that_is_32_bytes_long'); // WARNING: Use a secure key management system

  RTCPeerConnection? _peerConnection;
  MediaStream? _localStream;
  MediaStream? _remoteStream;
  String? _callId;

  MediaStream? get localStream => _localStream;
  MediaStream? get remoteStream => _remoteStream;
  String? get callId => _callId;

  Future<void> _createPeerConnection() async {
    _peerConnection = await createPeerConnection({
      'iceServers': [
        {'url': 'stun:stun.l.google.com:19302'},
      ]
    });

    _peerConnection!.onIceCandidate = (candidate) {
        _signalingService.addCandidate(_callId!, candidate, true);
    };

    _peerConnection!.onTrack = (event) {
      if (event.streams.isNotEmpty) {
        _remoteStream = event.streams[0];
        notifyListeners();
      }
    };

    _localStream = await navigator.mediaDevices.getUserMedia({
      'audio': true,
      'video': true,
    });

    _localStream!.getTracks().forEach((track) {
      _peerConnection!.addTrack(track, _localStream!);
    });
    notifyListeners();
  }

  Future<void> makeCall() async {
    await _createPeerConnection();
    RTCSessionDescription offer = await _peerConnection!.createOffer();
    await _peerConnection!.setLocalDescription(offer);

    final encryptedOffer = _encryptionService.encrypt(offer.sdp!);
    final offerWithEncryptedSdp = RTCSessionDescription(encryptedOffer, offer.type);

    _callId = await _signalingService.createCall(offerWithEncryptedSdp);

    _signalingService.getCandidateStream(_callId!, false).listen((snapshot) {
      for (var change in snapshot.docChanges) {
        if (change.type == DocumentChangeType.added) {
          final data = change.doc.data() as Map<String, dynamic>;
          _peerConnection!.addCandidate(RTCIceCandidate(
            data['candidate'],
            data['sdpMid'],
            data['sdpMLineIndex'],
          ));
        }
      }
    });

    _signalingService.getCallStream(_callId!).listen((snapshot) async {
      final data = snapshot.data() as Map<String, dynamic>;
      if (data.containsKey('answer') && data['answer'] != null) {
        final answerSdp = _encryptionService.decrypt(data['answer']['sdp']);
        final answer = RTCSessionDescription(answerSdp, data['answer']['type']);
        await _peerConnection!.setRemoteDescription(answer);
      }
    });
  }

  Future<void> joinCall(String callId) async {
    _callId = callId;
    await _createPeerConnection();

    final callSnapshot = await _signalingService.getCallStream(_callId!).first;
    final data = callSnapshot.data() as Map<String, dynamic>;
    final offerSdp = _encryptionService.decrypt(data['offer']['sdp']);
    final offer = RTCSessionDescription(offerSdp, data['offer']['type']);

    await _peerConnection!.setRemoteDescription(offer);

    RTCSessionDescription answer = await _peerConnection!.createAnswer();
    await _peerConnection!.setLocalDescription(answer);

    final encryptedAnswer = _encryptionService.encrypt(answer.sdp!);
    final answerWithEncryptedSdp = RTCSessionDescription(encryptedAnswer, answer.type);

    await _signalingService.joinCall(_callId!, answerWithEncryptedSdp);

    _signalingService.getCandidateStream(_callId!, true).listen((snapshot) {
      for (var change in snapshot.docChanges) {
        if (change.type == DocumentChangeType.added) {
          final data = change.doc.data() as Map<String, dynamic>;
          _peerConnection!.addCandidate(RTCIceCandidate(
            data['candidate'],
            data['sdpMid'],
            data['sdpMLineIndex'],
          ));
        }
      }
    });
  }

  void hangUp() {
    if (_callId != null) {
      _signalingService.hangUp(_callId!);
    }
    _peerConnection?.close();
    _localStream?.getTracks().forEach((track) => track.stop());
    _localStream?.dispose();
    _peerConnection = null;
    _localStream = null;
    _remoteStream = null;
    _callId = null;
    notifyListeners();
  }
}
