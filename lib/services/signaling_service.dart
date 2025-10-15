
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';

class SignalingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  Stream<DocumentSnapshot> getCallStream(String callId) {
    return _firestore.collection('calls').doc(callId).snapshots();
  }

  Future<String> createCall(RTCSessionDescription offer) async {
    final callDocRef = _firestore.collection('calls').doc();
    await callDocRef.set({
      'offer': {'sdp': offer.sdp, 'type': offer.type},
      'callerCandidates': [],
      'calleeCandidates': [],
    });
    return callDocRef.id;
  }

  Future<void> joinCall(String callId, RTCSessionDescription answer) async {
    final callDocRef = _firestore.collection('calls').doc(callId);
    await callDocRef.update({'answer': {'sdp': answer.sdp, 'type': answer.type}});
  }

  Future<void> addCandidate(String callId, RTCIceCandidate candidate, bool isCaller) async {
    final callDocRef = _firestore.collection('calls').doc(callId);
    final field = isCaller ? 'callerCandidates' : 'calleeCandidates';
    await callDocRef.update({
      field: FieldValue.arrayUnion([{
        'candidate': candidate.candidate,
        'sdpMid': candidate.sdpMid,
        'sdpMLineIndex': candidate.sdpMLineIndex,
      }])
    });
  }

  Stream<QuerySnapshot> getCandidateStream(String callId, bool isCaller) {
    final field = isCaller ? 'calleeCandidates' : 'callerCandidates';
    return _firestore
        .collection('calls')
        .doc(callId)
        .collection(field)
        .snapshots();
  }

  Future<void> hangUp(String callId) async {
    final callDocRef = _firestore.collection('calls').doc(callId);
    // You might want to delete the document or mark it as ended
    await callDocRef.delete();
  }
}
