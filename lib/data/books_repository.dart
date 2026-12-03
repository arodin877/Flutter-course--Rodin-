import 'package:cloud_firestore/cloud_firestore.dart';
import '../domain/entities/book.dart';

class BooksRepository {
  final FirebaseFirestore _firestore;

  BooksRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Stream<List<Book>> watchBooks() {
    return _firestore.collection('books').snapshots().map(
          (snapshot) => snapshot.docs.map(Book.fromFirestore).toList(),
        );
  }

  Future<void> addBook(Book book) async {
    await _firestore.collection('books').add(book.toJson());
  }

  Stream<Set<String>> watchUserFavorites(String uid) {
    return _firestore.collection('users').doc(uid).snapshots().map((doc) {
      final data = doc.data();
      final list = (data?['favorites'] as List?) ?? [];
      return list.map((e) => e.toString()).toSet();
    });
  }

  Future<void> toggleFavorite({
    required String uid,
    required String bookId,
    required bool isCurrentlyLiked,
  }) async {
    final docRef = _firestore.collection('users').doc(uid);
    if (isCurrentlyLiked) {
      await docRef.set({
        'favorites': FieldValue.arrayRemove([bookId]),
      }, SetOptions(merge: true));
    } else {
      await docRef.set({
        'favorites': FieldValue.arrayUnion([bookId]),
      }, SetOptions(merge: true));
    }
  }
}