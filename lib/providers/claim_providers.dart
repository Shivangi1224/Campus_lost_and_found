import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/claim.dart';
import 'auth_providers.dart';

/// Claims made on one post (which the post owner reviews).
final claimsForPostProvider =
StreamProvider.family<List<Claim>, String>((ref, postId) {
  return FirebaseFirestore.instance
      .collection('claims')
      .where('postId', isEqualTo: postId)
      .snapshots()
      .map((snapshot) {
    final claims = snapshot.docs.map(Claim.fromDoc).toList();
    claims.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return claims;
  });
});

/// Claims made by the logged in user.
final myClaimsProvider = StreamProvider<List<Claim>>((ref) {
  final uid = ref.watch(currentUserProvider)?.uid;
  if (uid == null) return Stream.value(<Claim>[]);
  return FirebaseFirestore.instance
      .collection('claims')
      .where('claimantId', isEqualTo: uid)
      .snapshots()
      .map((snapshot) {
    final claims = snapshot.docs.map(Claim.fromDoc).toList();
    claims.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return claims;
  });
});

// What the screens call to change claims in Firestore
class ClaimActions {
  final _claims = FirebaseFirestore.instance.collection('claims');

  Future<void> create(Claim claim) async {
    await _claims.add(claim.toMap());
  }

  Future<void> updateMessage(String id, String message) async {
    await _claims.doc(id).update({'message': message});
  }

  Future<void> setStatus(String id, String status) async {
    await _claims.doc(id).update({'status': status});
  }

  // Withdraw means delete the claim.
  Future<void> withdraw(String id) async {
    await _claims.doc(id).delete();
  }
}

final claimActionsProvider = Provider<ClaimActions>((ref) => ClaimActions());