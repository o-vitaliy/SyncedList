import 'package:async_redux/async_redux.dart';
import 'package:get_it/get_it.dart';
import 'package:shopping_list/data/entities/item_sort.dart';
import 'package:shopping_list/data/entities/shopping_item.dart';
import 'package:shopping_list/data/repos/user_lists_repo.dart';
import 'package:shopping_list/state/app_state.dart';
import 'package:shopping_list/state/write_errors.dart';

import 'item_list_action_release_order.dart';

class ItemListActionDone extends ReduxAction<AppState> {
  final ShoppingItem item;
  final bool done;

  ItemListActionDone(this.item, this.done);

  @override
  AppState reduce() {
    final itemListState = state.itemListState!;
    final items = itemListState.items.map((e) {
      if (e.id == item.id) {
        return e.copyWith(done: done);
      } else {
        return e;
      }
    });
    final repo = GetIt.I.get<ItemsListRepo>();
    reportWriteFailure(
      repo.changeItemDone(itemListState.list.id, item.id, done),
    );

    // Sorted by done, the item would jump away right under the finger.
    final sorts = state.sorts ?? const [];
    final moves =
        sorts.contains(ItemSort.done) || sorts.contains(ItemSort.nameDone);
    final hold = moves ? Object() : null;
    if (hold != null) dispatch(ItemListActionReleaseOrder(hold));

    final s = itemListState.copyWith(
      items: items.toList(growable: false),
      orderHold: hold,
    );
    return state.copyWith(itemListState: s);
  }
}
