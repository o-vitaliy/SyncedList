import 'package:material_ui/material_ui.dart';
import 'package:shopping_list/data/entities/shopping_item.dart';
import 'package:shopping_list/ui/list/user_list/user_lists_view.dart';
import 'package:shopping_list/ui/widgets/reorderable.dart';

import 'list_item_item.dart';

class ListItemList extends StatelessWidget {
  final List<ShoppingItem> items;
  final Function(ShoppingItem, bool) onItemChanged;
  final ItemAction<ShoppingItem> delete;
  final ItemAction<ShoppingItem> rename;
  final ItemAction<ShoppingItem>? move;
  final ReorderAction reorder;
  final bool reorderEnabled;

  const ListItemList({
    super.key,
    required this.items,
    required this.delete,
    required this.rename,
    required this.move,
    required this.onItemChanged,
    required this.reorder,
    required this.reorderEnabled,
  });

  @override
  Widget build(BuildContext context) {
    return ReorderableListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
      buildDefaultDragHandles: false,
      proxyDecorator: liftedProxyDecorator,
      itemCount: items.length,
      onReorderItem: (o, n) => reorder(items[o], o, n),
      itemBuilder: (context, index) {
        final item = items[index];
        return Padding(
          key: ValueKey(item.id),
          padding: const EdgeInsets.only(bottom: 8),
          child: ListItemItem(
            item,
            index,
            delete,
            rename,
            move,
            onItemChanged,
            reorderEnabled,
          ),
        );
      },
    );
  }
}
