import 'package:async_redux/async_redux.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping_list/data/entities/user_list.dart';
import 'package:shopping_list/localization.dart';
import 'package:shopping_list/state/app_state.dart';
import 'package:shopping_list/ui/list/new_list/new_list_form.dart';
import 'package:shopping_list/ui/account/account_sheet.dart';
import 'package:shopping_list/ui/push/push_banner.dart';
import 'package:shopping_list/ui/widgets/dialogs.dart';
import 'package:shopping_list/ui/widgets/widgets.dart';

import 'actions/new_list_action_clear_checked.dart';
import 'actions/new_list_action_delete.dart';
import 'actions/new_list_action_init.dart';
import 'actions/new_list_action_reorder.dart';
import 'actions/new_list_action_share.dart';
import 'actions/new_list_action_subscribe.dart';
import 'actions/new_list_action_unsubscribe.dart';
import 'user_list_empty_widget.dart';
import 'user_list_widget.dart';

typedef ItemAction<T> = Function(BuildContext context, T item);
typedef ReorderAction<T> = Function(T item, int oldPos, int newPos);

class UserListsView extends StatelessWidget {
  const UserListsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).yourLists),
        actions: const [AccountButton(), SizedBox(width: 8)],
      ),
      floatingActionButton: _createListButton(context),
      body: Column(
        children: [
          const PushBanner(),
          Expanded(
            child: StoreConnector<AppState, _ViewModel>(
              converter: _ViewModel.fromStore,
              onInitialBuild: (_, s, vm) => _modelChanged(context, vm),
              onDidChange: (_, s, vm) => _modelChanged(context, vm),
              onInit: (store) {
                store.dispatch(UserListActionInit());
                store.dispatch(UserListActionSubscribe());
              },
              onDispose: (store) {
                store.dispatch(UserListActionUnsubscribe());
              },
              builder: (BuildContext c, _ViewModel vm) => _content(c, vm),
            ),
          ),
        ],
      ),
    );
  }

  Widget _content(BuildContext c, _ViewModel vm) {
    if (vm.loading) {
      return const LoadingIndicator();
    } else if (vm.items.isEmpty) {
      return const UserListEmptyWidget();
    } else {
      return _list(c, vm);
    }
  }

  Widget _list(BuildContext c, _ViewModel vm) {
    return UserListsWidget(
      items: vm.items,
      delete: (c, i) => _delete(c, i, vm),
      share: (c, i) => _share(c, i, vm),
      rename: rename,
      clearChecked: (c, i) => _clearChecked(c, i, vm),
      reorder: (i, o, n) => vm.reorder(o, n),
    );
  }

  Widget _createListButton(BuildContext context) {
    return FloatingActionButton.extended(
      icon: const Icon(Icons.add),
      label: Text(AppLocalizations.of(context).newList),
      onPressed: () => _createListDialog(context),
    );
  }

  void _createListDialog(BuildContext context) {
    rename(context, null);
  }

  void _share(BuildContext context, UserList item, _ViewModel vm) {
    vm.share(item);
  }

  void _clearChecked(BuildContext context, UserList item, _ViewModel vm) {
    final l = AppLocalizations.of(context);
    vm.clearChecked(
      item,
      (count) => defaultToast(count == 0 ? l.noCheckedItems : l.checkedCleared),
    );
  }

  void _delete(BuildContext context, UserList item, _ViewModel vm) {
    final l = AppLocalizations.of(context);
    confirmDialog(context, l.deleteListConfirm, () {
      vm.delete(item);
    });
  }

  void _modelChanged(BuildContext context, _ViewModel vm) {
    final invite = vm.inviteEvent.consume();
    if (invite != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final msg = AppLocalizations.of(context)
            .invitedInToLists(invite.join(", "));
        defaultToast(msg);
      });
    }
  }

  void rename(BuildContext context, UserList? item) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(
          item == null
              ? AppLocalizations.of(context).newList
              : AppLocalizations.of(context).renameList,
        ),
        content: NewListForm(item?.id, item?.name),
      ),
    );
  }
}

class _ViewModel extends Vm {
  final bool loading;
  final List<UserList> items;
  final Function(UserList) share;
  final Function(UserList) delete;
  final Function(UserList, void Function(int count) onCleared) clearChecked;
  final Function(int oldPosition, int newPosition) reorder;
  final Event<List<String>> inviteEvent;

  _ViewModel({
    required this.loading,
    required this.items,
    required this.share,
    required this.delete,
    required this.clearChecked,
    required this.reorder,
    required this.inviteEvent,
  }) : super(equals: [loading, items, inviteEvent]);

  static _ViewModel fromStore(Store<AppState> store) {
    final loading = store.state.userListState?.loading ?? true;
    final items = store.state.userListState?.list ?? [];
    void share(UserList item) => store.dispatch(UserListActionShare(item));
    void delete(UserList item) => store.dispatch(UserListActionDelete(item));
    void clearChecked(UserList item, void Function(int) onCleared) =>
        store.dispatch(UserListActionClearChecked(item, onCleared: onCleared));

    void reorder(int oldPosition, int newPosition) =>
        store.dispatch(UserListActionReorder(oldPosition, newPosition));
    return _ViewModel(
      loading: loading,
      items: items,
      share: share,
      delete: delete,
      clearChecked: clearChecked,
      reorder: reorder,
      inviteEvent: store.state.joinedToList,
    );
  }
}
