import 'package:cloud_firestore/cloud_firestore.dart';

const postCategories = [
  'Electronics',
  'Books',
  'ID & Cards',
  'Clothing',
  'Keys',
  'Bags',
  'Other',
];

/// One lost or found item. (firestore document)
class Post {
  final String id;
  final String title;
  final String description;
  final String type; // 'lost' or 'found'
  final String category;
  final String location;
  final DateTime date;
  final String photoUrl; // empty string = no photo
  final String status; // 'active' or 'resolved'
  final String ownerId; // this is the Firebase Auth uid of the poster
  final String ownerName;
  final DateTime createdAt;

  const Post({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.category,
    required this.location,
    required this.date,
    required this.photoUrl,
    required this.status,
    required this.ownerId,
    required this.ownerName,
    required this.createdAt,
  });

  bool get isLost => type == 'lost';
  bool get isResolved => status == 'resolved';

  Post copyWith({
    String? title,
    String? description,
    String? type,
    String? category,
    String? location,
    DateTime? date,
    String? photoUrl,
    String? status,
  }) {
    return Post(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      type: type ?? this.type,
      category: category ?? this.category,
      location: location ?? this.location,
      date: date ?? this.date,
      photoUrl: photoUrl ?? this.photoUrl,
      status: status ?? this.status,
      ownerId: ownerId,
      ownerName: ownerName,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'type': type,
      'category': category,
      'location': location,
      'date': Timestamp.fromDate(date),
      'photoUrl': photoUrl,
      'status': status,
      'ownerId': ownerId,
      'ownerName': ownerName,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  /// A Firestore document -> a Post
  factory Post.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return Post(
      id: doc.id,
      title: d['title'] as String,
      description: d['description'] as String,
      type: d['type'] as String,
      category: d['category'] as String,
      location: d['location'] as String,
      date: (d['date'] as Timestamp).toDate(),
      photoUrl: (d['photoUrl'] as String?) ?? '',
      status: d['status'] as String,
      ownerId: d['ownerId'] as String,
      ownerName: d['ownerName'] as String,
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}