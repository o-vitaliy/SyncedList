import 'package:shopping_list/data/entities/shopping_item.dart';
import 'package:shopping_list/data/entities/user_list.dart';

class ItemListState {
  final UserList list;
  final bool loading;
  final List<ShoppingItem> items;

  /// Set for a few seconds after an item is checked: items keep their places
  /// until it's released. Every check sets a new one, which restarts the wait.
  final Object? orderHold;

  factory ItemListState.initial(UserList list) {
    return ItemListState(loading: true, list: list, items: []);
  }

  //<editor-fold desc="Data Methods">

  const ItemListState({
    required this.list,
    required this.loading,
    required this.items,
    this.orderHold,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ItemListState &&
          runtimeType == other.runtimeType &&
          list == other.list &&
          loading == other.loading &&
          items == other.items &&
          orderHold == other.orderHold);

  @override
  int get hashCode =>
      list.hashCode ^ loading.hashCode ^ items.hashCode ^ orderHold.hashCode;

  @override
  String toString() {
    return 'ItemListState{'
        ' list: $list,'
        ' loading: $loading,'
        ' items: $items,'
        ' orderHold: $orderHold,'
        '}';
  }

  ItemListState copyWith({
    UserList? list,
    bool? loading,
    List<ShoppingItem>? items,
    Object? orderHold,
  }) {
    return ItemListState(
      list: list ?? this.list,
      loading: loading ?? this.loading,
      items: items ?? this.items,
      orderHold: orderHold ?? this.orderHold,
    );
  }

  /// [copyWith] can't set a field to null.
  ItemListState withoutOrderHold() =>
      ItemListState(list: list, loading: loading, items: items);

  Map<String, dynamic> toMap() {
    return {
      'list': list,
      'loading': loading,
      'items': items,
      'orderHold': orderHold,
    };
  }

  factory ItemListState.fromMap(Map<String, dynamic> map) {
    return ItemListState(
      list: map['list'] as UserList,
      loading: map['loading'] as bool,
      items: map['items'] as List<ShoppingItem>,
      orderHold: map['orderHold'],
    );
  }

  //</editor-fold>
}
