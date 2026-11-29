import 'package:async_redux/async_redux.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:shopping_list/data/entities/user_list.dart';
import 'package:shopping_list/data/repos/invites_repo.dart';
import 'package:shopping_list/data/repos/lists_repo.dart';
import 'package:shopping_list/state/app_state.dart';

/// Joins the lists of saved invites (share links).
///
/// Sequential: a share link that starts the app dispatches this both from
/// [NewListActionFromDeepLink] and from `CheckLoginAction`. One at a time,
/// the second finds the invites already joined and removed, so the list is
/// joined (and announced) once.
class NewListActionAddFromInvite extends ReduxAction<AppState>
    with Sequential<AppState> {
  @override
  Object? sequentialKeyParams() => runtimeType;

  @override
  Future<AppState?> reduce() async {
    final userList = GetIt.I.get<ListsRepo>();
    final invitesRepos = GetIt.I.get<InviteRepos>();

    final names = <String>[];
    UserList? item = await invitesRepos.first();
    while (item != null) {
      try {
        await userList.addUserList(item.id);
        await invitesRepos.remove(item.id);
        names.add(item.name);
        item = await invitesRepos.first();
      } catch (e) {
        debugPrint("$e");
        break;
      }
    }
    if (names.isNotEmpty) {
      // The current state, not the one from before the awaits: the lists
      // arrive meanwhile, and returning the older state would put the lists
      // screen back to loading for good.
      return state.copyWith(joinedToList: Event(names));
    }
    return null;
  }
}
