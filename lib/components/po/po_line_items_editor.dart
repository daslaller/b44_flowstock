import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../models/models.dart';
import '../../theme/app_colors.dart';
import '../../widgets/ui/rx_widgets.dart';

class POLineItemsEditor extends StatelessWidget {
  const POLineItemsEditor({
    super.key,
    required this.items,
    required this.onChange,
    required this.inventory,
  });

  final List<POLineItem> items;
  final ValueChanged<List<POLineItem>> onChange;
  final List<InventoryItem> inventory;

  void _update(int idx, String field, dynamic value) {
    final next = items.asMap().entries.map((e) {
      if (e.key != idx) return e.value;
      final it = e.value;
      switch (field) {
        case 'item_name':
          it.itemName = value as String;
        case 'sku':
          it.sku = value as String;
        case 'quantity':
          it.quantity = num.tryParse(value.toString()) ?? 1;
        case 'unit_cost':
          it.unitCost = num.tryParse(value.toString()) ?? 0;
        case 'inventory_item_id':
          it.inventoryItemId = value as String;
          if (value.isNotEmpty) {
            final inv = inventory.cast<InventoryItem?>().firstWhere((x) => x?.id == value, orElse: () => null);
            if (inv != null) {
              it.itemName = inv.name;
              it.sku = inv.sku;
              it.unitCost = inv.unitCost;
            }
          }
      }
      it.totalCost = it.quantity * it.unitCost;
      return it;
    }).toList();
    onChange(next);
  }

  void _addLine() {
    onChange([...items, POLineItem()]);
  }

  void _remove(int idx) {
    onChange([for (var j = 0; j < items.length; j++) if (j != idx) items[j]]);
  }

  @override
  Widget build(BuildContext context) {
    final total = items.fold<num>(0, (s, l) => s + l.totalCost);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < items.length; i++) ...[
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: AppColors.slate50, borderRadius: BorderRadius.circular(8)),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(flex: 4, child: RxInput(hint: 'Item name', onChanged: (v) => _update(i, 'item_name', v))),
                    const SizedBox(width: 8),
                    Expanded(flex: 2, child: RxInput(hint: 'SKU', onChanged: (v) => _update(i, 'sku', v))),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: DropdownButtonFormField<String>(
                        value: items[i].inventoryItemId.isEmpty ? '__none__' : items[i].inventoryItemId,
                        items: [
                          const DropdownMenuItem(value: '__none__', child: Text('— New item —')),
                          ...inventory.map((inv) => DropdownMenuItem(value: inv.id, child: Text(inv.name))),
                        ],
                        onChanged: (v) => _update(i, 'inventory_item_id', v == '__none__' ? '' : (v ?? '')),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 64,
                      child: RxInput(hint: 'Qty', keyboardType: TextInputType.number, onChanged: (v) => _update(i, 'quantity', v)),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: RxInput(hint: 'Unit cost', keyboardType: const TextInputType.numberWithOptions(decimal: true), onChanged: (v) => _update(i, 'unit_cost', v))),
                    IconButton(icon: const Icon(LucideIcons.trash2, size: 14, color: AppColors.red400), onPressed: () => _remove(i)),
                  ],
                ),
                if (items[i].inventoryItemId.isEmpty && items[i].itemName.isNotEmpty)
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Will create a new inventory item on receive', style: TextStyle(fontSize: 12, color: AppColors.amber600)),
                  ),
              ],
            ),
          ),
        ],
        RxButton(
          label: 'Add line',
          variant: RxButtonVariant.outline,
          size: RxButtonSize.sm,
          icon: const Icon(LucideIcons.plus, size: 12),
          onPressed: _addLine,
        ),
        if (items.isNotEmpty)
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text('Total: \$${total.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
          ),
      ],
    );
  }
}
