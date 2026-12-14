import 'package:async_redux/async_redux.dart';
import 'package:shopping_list/state/app_state.dart';

import 'item_list_action_change_list.dart';

/// How long checked items stay in place before the list is sorted again.
const orderHoldDuration = Duration(seconds: 5);

/// Sorts the list again [orderHoldDuration] after an item was checked, unless
/// another check replaced [hold] in the meantime: that one starts over.
class ItemListActionReleaseOrder extends ReduxAction<AppState> {
  final Object hold;

  ItemListActionReleaseOrder(this.hold);

  @override
  Future<AppState?> reduce() async {
    await Future.delayed(orderHoldDuration);

    final itemListState = state.itemListState;
    if (!identical(itemListState?.orderHold, hold)) return null;

    // By id, as Firestore returns them, so the next snapshot sorts the same.
    final items = itemListState!.items.toList()
      ..sort((a, b) => a.id.compareTo(b.id));
    dispatch(ItemListActionChangeList(itemListState.list.id, items));
    return state.copyWith(itemListState: itemListState.withoutOrderHold());
  }
}
