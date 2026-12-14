import 'package:async_redux/async_redux.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping_list/data/entities/user_list.dart';
import 'package:shopping_list/data/repos/lists_repo.dart';
import 'package:shopping_list/data/repos/user_lists_repo.dart';
import 'package:shopping_list/localization.dart';
import 'package:shopping_list/state/app_state.dart';
import 'package:shopping_list/ui/list/user_list/user_lists_view.dart';
import 'package:shopping_list/ui/widgets/widgets.dart';

class _FakeListsRepo extends ListsRepo {
  @override
  void subscribeLists(Function(List<UserList>) callback) => callback([
    UserList(id: "1", name: "Groceries", order: 0, members: ["a"]),
  ]);

  @override
  void unsubscribeItems() {}
}

class _FakeItemsRepo extends ItemsListRepo {
  final List<String> checked;
  final deleted = <(String, List<String>)>[];

  _FakeItemsRepo(this.checked);

  @override
  Future<List<String>> checkedItemIds(String listId) async => checked;

  @override
  Future deleteItems(String listId, List<String> ids) async =>
      deleted.add((listId, ids));
}

void main() {
  tearDown(() => GetIt.I.reset());

  Future<_FakeItemsRepo> clear(
    WidgetTester tester,
    List<String> checked,
  ) async {
    final repo = _FakeItemsRepo(checked);
    GetIt.I.registerSingleton<ItemsListRepo>(repo);
    GetIt.I.registerSingleton<ListsRepo>(_FakeListsRepo());
    await tester.pumpWidget(
      StoreProvider<AppState>(
        store: Store<AppState>(initialState: AppState.initialState()),
        child: MaterialApp(
          scaffoldMessengerKey: scaffoldMessengerKey,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const UserListsView(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(PopupMenuButton<VoidCallback>));
    await tester.pumpAndSettle();
    await tester.tap(find.text("Clear checked items"));
    await tester.pumpAndSettle();
    return repo;
  }

  testWidgets('deletes the checked items right away', (tester) async {
    final repo = await clear(tester, ["i1", "i3"]);

    expect(repo.deleted.single.$1, "1");
    expect(repo.deleted.single.$2, ["i1", "i3"]);
    expect(find.text("Checked items cleared"), findsOneWidget);
  });

  testWidgets('says so when nothing is checked', (tester) async {
    final repo = await clear(tester, []);

    expect(repo.deleted, isEmpty);
    expect(find.text("No checked items"), findsOneWidget);
  });
}
