import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:collection/collection.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shopping_list/data/entities/new_shopping_item.dart';
import 'package:shopping_list/data/entities/shopping_item.dart';

const _items = "items";
const _products = "products";

class DbItemsStore {
  FirebaseFirestore get _store => FirebaseFirestore.instance;

  /// Written with every add, rename and check-off, so the push notification
  /// function (functions/src/index.ts) knows who changed the item and
  /// doesn't notify them about their own changes.
  Map<String, dynamic> get _author => <String, dynamic>{
    "updatedBy": FirebaseAuth.instance.currentUser?.uid,
  };

  Stream<List<ShoppingItem>> getItems(String listId) {
    final doc = _store.collection("$_items/$listId/$_products");
    return doc.snapshots().map((s) => fromQuerySnapshot(s));
  }

  Future<ShoppingItem> addItem(String listId, NewShoppingItem newItem) async {
    final id = _store.collection("$_items/$listId/$_products").doc().id;
    final doc = _store.doc("$_items/$listId/$_products/$id");
    final item = ShoppingItem(
      id: id,
      value: newItem.value,
      order: newItem.order,
      done: newItem.done,
    );
    await doc.set({...item.toMap(), ..._author});

    return item;
  }

  Future renameItem(String listId, String itemId, String itemName) async {
    final doc = _store.doc("$_items/$listId/$_products/$itemId");
    await doc.update(<String, dynamic>{"value": itemName, ..._author});
  }

  Future deleteItem(String listId, String itemId) async {
    final doc = _store.doc("$_items/$listId/$_products/$itemId");
    await doc.delete();
  }

  /// One-off read of the checked items' ids; from the cache while offline.
  Future<List<String>> getCheckedItemIds(String listId) async {
    final snapshot = await _store
        .collection("$_items/$listId/$_products")
        .where("done", isEqualTo: true)
        .get();
    return [for (final doc in snapshot.docs) doc.id];
  }

  Future deleteItems(String listId, List<String> ids) async {
    // A Firestore batch holds at most 500 writes.
    await Future.wait([
      for (final chunk in ids.slices(500))
        () {
          final batch = _store.batch();
          for (final id in chunk) {
            batch.delete(_store.doc("$_items/$listId/$_products/$id"));
          }
          return batch.commit();
        }(),
    ]);
  }

  /// Puts [item] at the end of the other list and removes it from this one,
  /// in one batch so it can't end up in both lists or neither.
  Future moveItem(String fromListId, String toListId, ShoppingItem item) async {
    final from = _store.doc("$_items/$fromListId/$_products/${item.id}");
    final to = _store.doc("$_items/$toListId/$_products/${item.id}");
    final moved = item.copyWith(order: DateTime.now().millisecondsSinceEpoch);
    final batch = _store.batch()
      ..set(to, <String, dynamic>{...moved.toMap(), ..._author})
      ..delete(from);
    await batch.commit();
  }

  Future doneItem(String listId, String itemId, bool done) async {
    final doc = _store.doc("$_items/$listId/$_products/$itemId");
    await doc.update(<String, dynamic>{"done": done, ..._author});
  }

  Future orderItem(String listId, Map<String, int> reorders) async {
    final batch = _store.batch();

    reorders.forEach((key, value) {
      final docRef = _store.doc("$_items/$listId/$_products/$key");
      batch.update(docRef, <String, dynamic>{"order": value});
    });
    await batch.commit();
  }

  static List<ShoppingItem> fromQuerySnapshot(QuerySnapshot snapshot) {
    try {
      return snapshot.docs.expand((element) => fromSnapshot(element)).toList();
    } catch (e) {
      return <ShoppingItem>[];
    }
  }

  static List<ShoppingItem> fromSnapshot(DocumentSnapshot snapshot) {
    try {
      if (snapshot.exists) {
        return ShoppingItem.from(snapshot.data());
      } else {
        return <ShoppingItem>[];
      }
    } catch (e) {
      return <ShoppingItem>[];
    }
  }
}
