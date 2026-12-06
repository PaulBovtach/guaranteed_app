import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/purchase.dart';

/// Contract for purchases data source (CRUD).
abstract interface class PurchaseRepository {
  /// Live list of the current user's purchases (realtime updates).
  Stream<List<Purchase>> watchAll();
  Future<List<Purchase>> fetchAll();
  Future<Purchase> create(Purchase purchase);
  Future<Purchase> update(Purchase purchase);
  Future<void> delete(String id);
}

/// Cloud Firestore implementation. Data lives in the subcollection
/// `users/{uid}/purchases`, so each user sees only their own items.
class FirestorePurchaseRepository implements PurchaseRepository {
  FirestorePurchaseRepository({FirebaseFirestore? db, FirebaseAuth? auth})
    : _db = db ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> get _collection {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw StateError('User is not authenticated');
    return _db.collection('users').doc(uid).collection('purchases');
  }

  @override
  Stream<List<Purchase>> watchAll() => _collection
      .orderBy('purchaseDate', descending: true)
      .snapshots()
      .map((s) => s.docs.map(Purchase.fromFirestore).toList());

  @override
  Future<List<Purchase>> fetchAll() async {
    final snapshot = await _collection
        .orderBy('purchaseDate', descending: true)
        .get();
    return snapshot.docs.map(Purchase.fromFirestore).toList();
  }

  @override
  Future<Purchase> create(Purchase purchase) async {
    final doc = await _collection.add({
      ...purchase.toFirestore(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return Purchase.fromFirestore(await doc.get());
  }

  @override
  Future<Purchase> update(Purchase purchase) async {
    final doc = _collection.doc(purchase.id);
    await doc.update({
      ...purchase.toFirestore(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return purchase;
  }

  @override
  Future<void> delete(String id) => _collection.doc(id).delete();
}

/// In-memory mock that imitates a remote database with network latency.
/// Used in tests and offline demos (lab 5).
class MockPurchaseRepository implements PurchaseRepository {
  MockPurchaseRepository({this.latency = const Duration(milliseconds: 600)});

  final Duration latency;
  int _nextId = 7;

  final List<Purchase> _items = [
    Purchase(
      id: '1',
      name: 'MacBook Pro 14"',
      store: 'Apple Store',
      purchaseDate: DateTime(2025, 3, 12),
      warrantyMonths: 24,
      category: PurchaseCategory.electronics,
      price: 1999,
    ),
    Purchase(
      id: '2',
      name: 'iPhone 15 Pro',
      store: 'Comfy',
      purchaseDate: DateTime(2024, 12, 22),
      warrantyMonths: 24,
      category: PurchaseCategory.phones,
      price: 1199,
    ),
    Purchase(
      id: '3',
      name: 'Sony WH-1000XM5',
      store: 'Rozetka',
      purchaseDate: DateTime(2022, 1, 5),
      warrantyMonths: 12,
      category: PurchaseCategory.audio,
      price: 399,
    ),
    Purchase(
      id: '4',
      name: 'Samsung Washing Machine',
      store: 'Foxtrot',
      purchaseDate: DateTime(2024, 1, 20),
      warrantyMonths: 36,
      category: PurchaseCategory.appliances,
      price: 650,
    ),
    Purchase(
      id: '5',
      name: 'Dyson V15 Vacuum',
      store: 'Dyson',
      purchaseDate: DateTime(2024, 12, 10),
      warrantyMonths: 24,
      category: PurchaseCategory.home,
      price: 749,
    ),
    Purchase(
      id: '6',
      name: 'Herman Miller Office Chair',
      store: 'Herman Miller',
      purchaseDate: DateTime(2021, 2, 14),
      warrantyMonths: 24,
      category: PurchaseCategory.furniture,
      price: 1395,
    ),
  ];

  @override
  Stream<List<Purchase>> watchAll() => Stream.fromFuture(fetchAll());

  @override
  Future<List<Purchase>> fetchAll() async {
    await Future.delayed(latency);
    return List.unmodifiable(_items);
  }

  @override
  Future<Purchase> create(Purchase purchase) async {
    await Future.delayed(latency);
    final created = Purchase(
      id: '${_nextId++}',
      name: purchase.name,
      store: purchase.store,
      purchaseDate: purchase.purchaseDate,
      warrantyMonths: purchase.warrantyMonths,
      category: purchase.category,
      price: purchase.price,
    );
    _items.add(created);
    return created;
  }

  @override
  Future<Purchase> update(Purchase purchase) async {
    await Future.delayed(latency);
    final index = _items.indexWhere((p) => p.id == purchase.id);
    if (index == -1) throw StateError('Purchase ${purchase.id} not found');
    _items[index] = purchase;
    return purchase;
  }

  @override
  Future<void> delete(String id) async {
    await Future.delayed(latency);
    _items.removeWhere((p) => p.id == id);
  }
}
