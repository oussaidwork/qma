import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/item.dart';
import '../theme.dart';

/// Universal tile for displaying a grocery item.
class ItemTile extends StatelessWidget {
  final GroceryItem item;
  final String? shopName;
  final bool showActions;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final NumberFormat? currencyFormat;

  const ItemTile({
    super.key,
    required this.item,
    this.shopName,
    this.showActions = true,
    this.onEdit,
    this.onDelete,
    this.currencyFormat,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cf = currencyFormat ?? NumberFormat.currency(symbol: '\$', decimalDigits: 2);

    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      margin: const EdgeInsets.only(bottom: 6),
      borderRadius: 16,
      child: Row(
        children: [
          // Quantity badge
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: context.isDark
                  ? const Color(0x33FFFFFF)
                  : const Color(0x33FFFFFF),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: context.isDark
                    ? const Color(0x33FFFFFF)
                    : const Color(0x4DFFFFFF),
              ),
            ),
            child: Center(
              child: Text(
                '${item.quantity.toInt()}x',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.secondary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          // Name + details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                const SizedBox(height: 2),
                Text(
                  '${cf.format(item.price)} each${item.category != null ? ' • ${item.category}' : ''}',
                  style: theme.textTheme.bodySmall,
                ),
                if (shopName != null)
                  Text(shopName!,
                      style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.primary, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
          // Price + actions
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(cf.format(item.totalPrice),
                  style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700, color: theme.colorScheme.primary)),
              if (showActions && (onEdit != null || onDelete != null)) ...[
                const SizedBox(height: 4),
                Row(mainAxisSize: MainAxisSize.min, children: [
                  if (onEdit != null)
                    IconButton(icon: const Icon(Icons.edit_outlined, size: 16), onPressed: onEdit, visualDensity: VisualDensity.compact),
                  if (onDelete != null)
                    IconButton(icon: const Icon(Icons.delete_outlined, size: 16, color: Colors.red), onPressed: onDelete, visualDensity: VisualDensity.compact),
                ]),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
