import 'package:async_redux/async_redux.dart';
import 'package:get_it/get_it.dart';
import 'package:shopping_list/data/entities/shopping_item.dart';
import 'package:shopping_list/data/repos/user_lists_repo.dart';
import 'package:shopping_list/state/app_state.dart';
import 'package:shopping_list/state/write_errors.dart';

/// Moves [item] from one list to the end of another.
class ItemListActionMove extends ReduxAction<AppState> {
  final ShoppingItem item;
  final String fromListId;
  final String toListId;

  ItemListActionMove(
    this.item, {
    required this.fromListId,
    required this.toListId,
  });

  @override
  AppState? reduce() {
    if (fromListId == toListId) return null;
    final repo = GetIt.I.get<ItemsListRepo>();
    reportWriteFailure(repo.moveItem(fromListId, toListId, item));

    final itemListState = state.itemListState;
    if (itemListState == null || itemListState.list.id != fromListId) {
      return null;
    }
    final items = itemListState.items.where((e) => e.id != item.id);
    return state.copyWith(
      itemListState: itemListState.copyWith(
        items: items.toList(growable: false),
      ),
    );
  }
}
