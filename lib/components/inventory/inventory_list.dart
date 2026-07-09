import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../models/models.dart';
import '../../theme/app_colors.dart';
import '../../widgets/ui/rx_widgets.dart';
import 'serial_number_manager.dart';

const _categoryColors = {
  'electronics': (Color(0xFFDBEAFE), Color(0xFF1E40AF)),
  'office_supplies': (Color(0xFFF3E8FF), Color(0xFF6B21A8)),
  'tools': (Color(0xFFF3F4F6), Color(0xFF1F2937)),
  'consumables': (Color(0xFFFEF9C3), Color(0xFF854D0E)),
  'spare_parts': (Color(0xFFFEE2E2), Color(0xFF991B1B)),
  'software': (AppColors.green100, AppColors.green800),
  'other': (AppColors.slate100, AppColors.slate800),
};

const _typeColors = {
  'part': (AppColors.blue100, AppColors.blue700),
  'service': (Color(0xFFF3E8FF), AppColors.purple700),
  'repair': (AppColors.orange100, AppColors.orange700),
};

class InventoryList extends StatelessWidget {
  const InventoryList({
    super.key,
    required this.items,
    required this.onEdit,
    required this.onDataChange,
    this.viewMode = 'grid',
  });

  final List<InventoryItem> items;
  final ValueChanged<InventoryItem> onEdit;
  final VoidCallback onDataChange;
  final String viewMode;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 80),
        child: Column(
          children: const [
            Icon(LucideIcons.package, size: 64, color: AppColors.slate400),
            SizedBox(height: 16),
            Text('No inventory items found.', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: AppColors.slate500)),
            SizedBox(height: 4),
            Text('Click "Add New Item" to get started.', style: TextStyle(fontSize: 14, color: AppColors.slate500)),
          ],
        ),
      );
    }

    if (viewMode == 'list') {
      return Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(color: AppColors.slate100, borderRadius: BorderRadius.circular(8)),
        child: const Center(child: Text('List view coming soon!')),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 24,
        mainAxisSpacing: 24,
        childAspectRatio: 0.75,
      ),
      itemCount: items.length,
      itemBuilder: (context, i) => _ItemCard(item: items[i], onEdit: onEdit, onDataChange: onDataChange),
    );
  }
}

class _ItemCard extends ConsumerWidget {
  const _ItemCard({required this.item, required this.onEdit, required this.onDataChange});
  final InventoryItem item;
  final ValueChanged<InventoryItem> onEdit;
  final VoidCallback onDataChange;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLowStock = item.currentStock <= item.minStockLevel;
    final isPart = item.itemType == 'part';
    final typeColor = _typeColors[item.itemType] ?? _typeColors['part']!;
    final catColor = _categoryColors[item.category] ?? _categoryColors['other']!;

    return RxCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                    Text(item.sku, style: const TextStyle(fontSize: 14, color: AppColors.slate500)),
                  ],
                ),
              ),
              if (isPart)
                RxBadge(
                  label: '${item.currentStock} in stock',
                  bgColor: isLowStock ? AppColors.destructive : AppColors.muted,
                  fgColor: isLowStock ? Colors.white : AppColors.foreground,
                )
              else
                RxBadge(label: item.itemType, bgColor: typeColor.$1, fgColor: typeColor.$2),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              RxBadge(label: item.itemType, bgColor: typeColor.$1, fgColor: typeColor.$2),
              if (item.itemType == 'repair' && (item.partPriceShare != null || item.servicePriceShare != null))
                Text(
                  'Part \$${(item.partPriceShare ?? 0).toStringAsFixed(2)} · Svc \$${(item.servicePriceShare ?? 0).toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 12, color: AppColors.slate500),
                ),
              RxBadge(label: item.category, bgColor: catColor.$1, fgColor: catColor.$2),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Text(
              item.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 14, color: AppColors.slate600),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('\$${item.salePrice.toStringAsFixed(2)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              Row(
                children: [
                  if (isPart)
                    RxButton(
                      label: 'Serials',
                      variant: RxButtonVariant.outline,
                      size: RxButtonSize.sm,
                      onPressed: () => showSerialManagerDialog(context, item, onDataChange),
                    ),
                  const SizedBox(width: 8),
                  RxButton(
                    label: 'Edit',
                    size: RxButtonSize.sm,
                    icon: const Icon(LucideIcons.pencil, size: 14, color: Colors.white),
                    onPressed: () => onEdit(item),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

void showSerialManagerDialog(BuildContext context, InventoryItem item, VoidCallback onDataChange) {
  showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 672),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Manage Serial Numbers for ${item.name}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text('Add or auto-generate serial numbers. Current stock: ${item.currentStock}.', style: const TextStyle(fontSize: 14, color: AppColors.slate500)),
              const SizedBox(height: 16),
              SerialNumberManager(item: item, onSerialsChange: onDataChange),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: RxButton(label: 'Close', variant: RxButtonVariant.outline, onPressed: () => Navigator.pop(ctx)),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
