import 'package:async_redux/async_redux.dart';
import 'package:get_it/get_it.dart';
import 'package:shopping_list/data/entities/user_list.dart';
import 'package:shopping_list/data/repos/user_lists_repo.dart';
import 'package:shopping_list/state/app_state.dart';
import 'package:shopping_list/state/write_errors.dart';

/// Deletes every checked item of [list]. They are read from Firestore, since
/// the lists screen doesn't have the items.
class UserListActionClearChecked extends ReduxAction<AppState> {
  final UserList list;

  /// Called with how many items were cleared, which may be none.
  final void Function(int count) onCleared;

  UserListActionClearChecked(this.list, {required this.onCleared});

  @override
  Future<AppState?> reduce() async {
    reportWriteFailure(_clear());
    return null;
  }

  Future<void> _clear() async {
    final repo = GetIt.I.get<ItemsListRepo>();
    final ids = await repo.checkedItemIds(list.id);
    // Not awaited before reporting: offline, the write only completes once
    // back online.
    final write = ids.isEmpty ? null : repo.deleteItems(list.id, ids);
    onCleared(ids.length);
    await write;
  }
}
