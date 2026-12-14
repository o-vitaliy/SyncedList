import 'dart:async';

import 'package:async_redux/async_redux.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopping_list/data/entities/shopping_item.dart';
import 'package:shopping_list/data/entities/user_list.dart';
import 'package:shopping_list/data/repos/push_repo.dart';
import 'package:shopping_list/data/repos/sort_repo.dart';
import 'package:shopping_list/data/repos/suggestions_repo.dart';
import 'package:shopping_list/data/repos/user_lists_repo.dart';
import 'package:shopping_list/data/sources/prefs/prefs_data_source.dart';
import 'package:shopping_list/localization.dart';
import 'package:shopping_list/state/app_state.dart';
import 'package:shopping_list/state/user_list_state.dart';
import 'package:shopping_list/ui/list/items_list/item_list_view.dart';
import 'package:shopping_list/ui/widgets/widgets.dart';

class _FakeItemsRepo extends ItemsListRepo {
  final moves = <(String, String, String)>[];

  @override
  void subscribeItems(String id, Function(List<ShoppingItem>) callback) =>
      scheduleMicrotask(
        () => callback([
          ShoppingItem(id: "i1", value: "Milk", order: 0, done: false),
          ShoppingItem(id: "i2", value: "Bread", order: 1, done: false),
        ]),
      );

  @override
  void unsubscribeItems() {}

  @override
  Future moveItem(String fromListId, String toListId, ShoppingItem item) async {
    moves.add((fromListId, toListId, item.id));
  }
}

class _FakePushRepo extends PushRepo {
  @override
  Future<void> markSeen(String listId) async {}
}

UserList _list(String id, String name) =>
    UserList(id: id, name: name, order: 0, members: ["a"]);

void main() {
  late _FakeItemsRepo repo;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    repo = _FakeItemsRepo();
    GetIt.I.registerSingleton(SortRepo());
    GetIt.I.registerSingleton(SuggestionsRepo());
    GetIt.I.registerSingleton<ItemsListRepo>(repo);
    GetIt.I.registerSingleton<PushRepo>(_FakePushRepo());
  });
  tearDown(() => GetIt.I.reset());

  Future<void> openMilkMenu(WidgetTester tester, List<UserList> lists) async {
    // Here, not in setUp: its future must belong to the test's fake-async zone.
    GetIt.I.registerSingleton(PrefsDataSource());
    final store = Store<AppState>(
      initialState: AppState.initialState().copyWith(
        userListState: UserListState(loading: false, list: lists),
      ),
    );
    await tester.pumpWidget(
      StoreProvider<AppState>(
        store: store,
        child: MaterialApp(
          scaffoldMessengerKey: scaffoldMessengerKey,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          onGenerateRoute: (_) => MaterialPageRoute(
            settings: RouteSettings(name: "/items", arguments: lists.first),
            builder: (_) => const ListItemsView(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey("i1")),
        matching: find.byType(PopupMenuButton<VoidCallback>),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('moves an item to the picked list', (tester) async {
    await openMilkMenu(tester, [
      _list("1", "Groceries"),
      _list("2", "Pharmacy"),
      _list("3", "Hardware"),
    ]);
    await tester.tap(find.text("Move to another list"));
    await tester.pumpAndSettle();

    // The open list isn't offered: its name is only in the app bar.
    expect(find.widgetWithText(ListTile, "Groceries"), findsNothing);
    expect(find.text("Hardware"), findsOneWidget);

    await tester.tap(find.text("Pharmacy"));
    await tester.pumpAndSettle();

    expect(repo.moves, [("1", "2", "i1")]);
    expect(find.text("Milk"), findsNothing);
    expect(find.text("Bread"), findsOneWidget);
    expect(find.text("Milk moved to Pharmacy"), findsOneWidget);
  });

  testWidgets('cancelling moves nothing', (tester) async {
    await openMilkMenu(tester, [_list("1", "Groceries"), _list("2", "Other")]);
    await tester.tap(find.text("Move to another list"));
    await tester.pumpAndSettle();
    await tester.tap(find.text("Cancel"));
    await tester.pumpAndSettle();

    expect(repo.moves, isEmpty);
    expect(find.text("Milk"), findsOneWidget);
  });

  testWidgets('is not offered without another list', (tester) async {
    await openMilkMenu(tester, [_list("1", "Groceries")]);

    expect(find.text("Rename"), findsOneWidget);
    expect(find.text("Move to another list"), findsNothing);
  });
}
