import 'dart:async';

import 'package:get_it/get_it.dart';
import 'package:shopping_list/data/entities/new_shopping_item.dart';
import 'package:shopping_list/data/entities/shopping_item.dart';
import 'package:shopping_list/data/sources/list/db_items_store.dart';

class ItemsListRepo {
  DbItemsStore get _store => GetIt.I.get<DbItemsStore>();

  StreamSubscription? _subscription;

  Future<ShoppingItem> addItem(
    String listId,
    String itemName,
    int order,
  ) async {
    final item = NewShoppingItem(value: itemName, done: false, order: order);
    return _store.addItem(listId, item);
  }

  Future renameItem(String listId, String id, String name) async {
    return _store.renameItem(listId, id, name);
  }

  Future deleteItem(String listId, String id) async {
    return _store.deleteItem(listId, id);
  }

  Future<List<String>> checkedItemIds(String listId) =>
      _store.getCheckedItemIds(listId);

  Future deleteItems(String listId, List<String> ids) async {
    return _store.deleteItems(listId, ids);
  }

  Future moveItem(String fromListId, String toListId, ShoppingItem item) async {
    return _store.moveItem(fromListId, toListId, item);
  }

  void subscribeItems(String id, Function(List<ShoppingItem>) callback) {
    unsubscribeItems();
    _subscription = _store.getItems(id).listen((event) => callback(event));
  }

  void unsubscribeItems() {
    _subscription?.cancel();
    _subscription = null;
  }

  Future changeItemDone(String listId, String id, bool done) async {
    return _store.doneItem(listId, id, done);
  }

  Future orderItem(String listId, Map<String, int> reorders) async {
    return _store.orderItem(listId, reorders);
  }
}
