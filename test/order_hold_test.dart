import 'package:async_redux/async_redux.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopping_list/data/entities/item_sort.dart';
import 'package:shopping_list/data/entities/shopping_item.dart';
import 'package:shopping_list/data/entities/user_list.dart';
import 'package:shopping_list/data/repos/sort_repo.dart';
import 'package:shopping_list/data/repos/suggestions_repo.dart';
import 'package:shopping_list/data/repos/user_lists_repo.dart';
import 'package:shopping_list/data/sources/prefs/prefs_data_source.dart';
import 'package:shopping_list/state/app_state.dart';
import 'package:shopping_list/state/item_list_state.dart';
import 'package:shopping_list/ui/list/items_list/actions/item_list_action_change_list.dart';
import 'package:shopping_list/ui/list/items_list/actions/item_list_action_done.dart';
import 'package:shopping_list/ui/list/items_list/sort/sort_action_auto.dart';

/// Answers a check with a snapshot right away, like Firestore's local cache.
class _FakeItemsRepo extends ItemsListRepo {
  late Store<AppState> store;
  List<ShoppingItem> items;

  _FakeItemsRepo(this.items);

  void emit() => store.dispatch(ItemListActionChangeList("1", items));

  @override
  Future changeItemDone(String listId, String id, bool done) async {
    items = [for (final e in items) e.id == id ? e.copyWith(done: done) : e];
    emit();
  }
}

void main() {
  tearDown(() => GetIt.I.reset());

  ShoppingItem item(String id) =>
      ShoppingItem(id: id, value: id, order: 0, done: false);

  (Store<AppState>, _FakeItemsRepo) setUpList() {
    SharedPreferences.setMockInitialValues({});
    final repo = _FakeItemsRepo([item("a"), item("b"), item("c")]);
    GetIt.I.registerSingleton(PrefsDataSource());
    GetIt.I.registerSingleton(SortRepo());
    GetIt.I.registerSingleton(SuggestionsRepo());
    GetIt.I.registerSingleton<ItemsListRepo>(repo);
    final list = UserList(id: "1", name: "L", order: 0, members: ["u"]);
    final store = Store<AppState>(
      initialState: AppState.initialState().copyWith(
        sorts: [ItemSort.done],
        itemListState: ItemListState(
          list: list,
          loading: false,
          items: repo.items,
        ),
      ),
    );
    repo.store = store;
    return (store, repo);
  }

  String order(Store<AppState> store) =>
      store.state.itemListState!.items.map((e) => e.id).join();

  void check(Store<AppState> store, String id) => store.dispatch(
    ItemListActionDone(
      store.state.itemListState!.items.firstWhere((e) => e.id == id),
      true,
    ),
  );

  testWidgets('a checked item moves 5 seconds later', (tester) async {
    final (store, _) = setUpList();
    check(store, "a");
    await tester.pump(const Duration(milliseconds: 4900));
    expect(order(store), "abc");
    expect(store.state.itemListState!.items.first.done, isTrue);

    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();
    expect(order(store), "bca");
    expect(store.state.itemListState!.orderHold, isNull);
  });

  testWidgets('every check restarts the wait', (tester) async {
    final (store, _) = setUpList();
    check(store, "a");
    await tester.pump(const Duration(seconds: 4));
    check(store, "b");
    await tester.pump(const Duration(seconds: 4));
    expect(order(store), "abc");

    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pump();
    expect(order(store), "cab");
  });

  testWidgets('others\' changes show up in place meanwhile', (tester) async {
    final (store, repo) = setUpList();
    check(store, "a");
    await tester.pump(const Duration(seconds: 1));
    // Someone removes b and adds d.
    repo.items = [repo.items[0], repo.items[2], item("d")];
    repo.emit();
    await tester.pump();
    expect(order(store), "acd");

    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    expect(order(store), "cda");
  });

  testWidgets('picking a sort applies right away', (tester) async {
    final (store, _) = setUpList();
    check(store, "a");
    await tester.pump(const Duration(seconds: 1));
    store.dispatch(SortActionAuto(ItemSort.name, true));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump();
    expect(order(store), "bca");
    await tester.pump(const Duration(seconds: 5));
  });
}
