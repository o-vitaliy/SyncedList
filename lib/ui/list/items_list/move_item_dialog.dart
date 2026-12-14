import 'package:material_ui/material_ui.dart';
import 'package:shopping_list/data/entities/user_list.dart';
import 'package:shopping_list/localization.dart';

/// Asks which of [lists] to move an item to; null when dismissed.
Future<UserList?> pickTargetList(BuildContext context, List<UserList> lists) {
  final l = AppLocalizations.of(context);
  return showDialog<UserList>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l.moveToList),
      contentPadding: const EdgeInsets.symmetric(vertical: 16),
      content: SizedBox(
        width: 320,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: lists.length,
          itemBuilder: (_, index) {
            final list = lists[index];
            return ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              leading: Icon(
                list.shared ? Icons.group_outlined : Icons.list_alt_outlined,
              ),
              title: Text(
                list.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              onTap: () => Navigator.of(dialogContext).pop(list),
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(l.cancel),
        ),
      ],
    ),
  );
}
