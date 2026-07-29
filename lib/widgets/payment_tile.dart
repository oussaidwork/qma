import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/payment.dart';
import '../theme.dart';

/// Universal tile for displaying a payment.
class PaymentTile extends StatelessWidget {
  final Payment payment;
  final String? shopName;
  final bool showActions;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final NumberFormat? currencyFormat;

  const PaymentTile({
    super.key,
    required this.payment,
    this.shopName,
    this.showActions = true,
    this.onEdit,
    this.onDelete,
    this.currencyFormat,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cf =
        currencyFormat ?? NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    final dateFormat = DateFormat('MMM dd, yyyy');

    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      margin: const EdgeInsets.only(bottom: 6),
      borderRadius: 16,
      child: Row(
        children: [
          // Icon badge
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
              child: Icon(Icons.payment,
                  color: theme.colorScheme.primary, size: 20),
            ),
          ),
          const SizedBox(width: 14),
          // Shop name + details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  shopName ?? 'Payment',
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 16),
                ),
                const SizedBox(height: 2),
                Text(
                  '${payment.paymentMethod} • ${dateFormat.format(payment.paymentDate)}${payment.note != null ? ' • ${payment.note}' : ''}',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          // Amount + actions
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(cf.format(payment.amount),
                  style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.primary)),
              if (showActions && (onEdit != null || onDelete != null)) ...[
                const SizedBox(height: 4),
                Row(mainAxisSize: MainAxisSize.min, children: [
                  if (onEdit != null)
                    IconButton(
                        icon: const Icon(Icons.edit_outlined, size: 16),
                        onPressed: onEdit,
                        visualDensity: VisualDensity.compact),
                  if (onDelete != null)
                    IconButton(
                        icon: const Icon(Icons.delete_outlined,
                            size: 16, color: Colors.red),
                        onPressed: onDelete,
                        visualDensity: VisualDensity.compact),
                ]),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
