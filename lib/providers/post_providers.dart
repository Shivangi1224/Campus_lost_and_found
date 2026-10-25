import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/post.dart';
import 'auth_providers.dart';

/// Every post, new ones are will be seen first. Firestore pushes changes live.
final allPostsProvider = StreamProvider<List<Post>>((ref) {
  return FirebaseFirestore.instance
      .collection('posts')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snapshot) => snapshot.docs.map(Post.fromDoc).toList());
});

/// One post by its id (null if it does not exist any more).
final postByIdProvider =
Provider.family<AsyncValue<Post?>, String>((ref, id) {
  return ref.watch(allPostsProvider).whenData<Post?>((posts) {
    for (final p in posts) {
      if (p.id == id) return p;
    }
    return null;
  });
});

/// Posts created by the logged-in user.
final myPostsProvider = Provider<AsyncValue<List<Post>>>((ref) {
  final uid = ref.watch(currentUserProvider)?.uid;
  return ref.watch(allPostsProvider).whenData<List<Post>>(
          (posts) => posts.where((p) => p.ownerId == uid).toList());
});

/// What the screens call to change posts in Firestore.
class PostActions {
  final _posts = FirebaseFirestore.instance.collection('posts');

  Future<void> create(Post post) async {
    await _posts.add(post.toMap());
  }

  Future<void> update(Post post) async {
    await _posts.doc(post.id).update({
      'title': post.title,
      'description': post.description,
      'type': post.type,
      'category': post.category,
      'location': post.location,
      'date': Timestamp.fromDate(post.date),
      'photoUrl': post.photoUrl,
    });
  }

  Future<void> markResolved(String id) async {
    await _posts.doc(id).update({'status': 'resolved'});
  }

  Future<void> delete(String id) async {
    await _posts.doc(id).delete();
  }
}

final postActionsProvider = Provider<PostActions>((ref) => PostActions());