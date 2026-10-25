/// A request from a student saying "this item is mine" (or "I found it").
import 'package:cloud_firestore/cloud_firestore.dart';

class Claim {
  final String id;
  final String postId;
  final String postTitle;
  final String claimantId; // the Firebase Auth uid of the person claiming
  final String claimantName;
  final String message;
  final String status; // 'pending', 'accepted' or 'rejected'
  final DateTime createdAt;

  const Claim({
    required this.id,
    required this.postId,
    required this.postTitle,
    required this.claimantId,
    required this.claimantName,
    required this.message,
    required this.status,
    required this.createdAt,
  });

  bool get isPending => status == 'pending';

  Claim copyWith({String? message, String? status}) {
    return Claim(
      id: id,
      postId: postId,
      postTitle: postTitle,
      claimantId: claimantId,
      claimantName: claimantName,
      message: message ?? this.message,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }
  Map<String, dynamic> toMap() {
    return {
      'postId': postId,
      'postTitle': postTitle,
      'claimantId': claimantId,
      'claimantName': claimantName,
      'message': message,
      'status': status,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  factory Claim.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return Claim(
        id: doc.id,
        postId: d['postId'] as String,
        postTitle: d['postTitle'] as String,
        claimantId: d['claimantId'] as String,
        claimantName: d['claimantName'] as String,
        message: d['message'] as String,
        status: d['status'] as String,
        createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
