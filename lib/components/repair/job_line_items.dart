import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../models/models.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_colors.dart';
import '../../widgets/ui/rx_widgets.dart';

const _typeColors = {
  'part': (AppColors.blue100, AppColors.blue700),
  'service': (Color(0xFFF3E8FF), AppColors.purple700),
  'repair': (AppColors.orange100, AppColors.orange700),
};

class JobLineItems extends ConsumerStatefulWidget {
  const JobLineItems({super.key, required this.job, this.onUpdate});
  final RepairJob job;
  final ValueChanged<RepairJob>? onUpdate;

  @override
  ConsumerState<JobLineItems> createState() => _JobLineItemsState();
}

class _JobLineItemsState extends ConsumerState<JobLineItems> {
  List<InventoryItem> _inventory = [];
  List<LineItem> _lineItems = [];
  bool _adding = false;
  String _selectedItemId = '';
  num _qty = 1;
  bool _isSaving = false;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _lineItems = List.from(widget.job.lineItems);
    _loadInventory();
  }

  @override
  void didUpdateWidget(JobLineItems oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.job.lineItems != widget.job.lineItems) {
      _lineItems = List.from(widget.job.lineItems);
    }
  }

  Future<void> _loadInventory() async {
    final list = await ref.read(entityServiceProvider).listInventory();
    setState(() => _inventory = list);
  }

  List<InventoryItem> get _filtered => _inventory
      .where((i) =>
          i.name.toLowerCase().contains(_search.toLowerCase()) ||
          i.sku.toLowerCase().contains(_search.toLowerCase()))
      .toList();

  Future<void> _add() async {
    final item = _inventory.cast<InventoryItem?>().firstWhere((i) => i!.id == _selectedItemId, orElse: () => null);
    if (item == null) return;
    final newLine = LineItem(
      itemId: item.id,
      itemName: item.name,
      itemType: item.itemType,
      sku: item.sku,
      qty: _qty,
      unitPrice: item.salePrice,
      partPriceShare: item.itemType == 'repair' ? item.partPriceShare : null,
      servicePriceShare: item.itemType == 'repair' ? item.servicePriceShare : null,
    );
    final updated = [..._lineItems, newLine];
    setState(() => _isSaving = true);
    await ref.read(entityServiceProvider).updateRepairJob(widget.job.id, {
      'line_items': updated.map((e) => e.toJson()).toList(),
    });
    setState(() {
      _lineItems = updated;
      _adding = false;
      _selectedItemId = '';
      _qty = 1;
      _search = '';
      _isSaving = false;
    });
    widget.onUpdate?.call(widget.job.copyWith(patch: {'line_items': updated.map((e) => e.toJson()).toList()}));
  }

  Future<void> _remove(int idx) async {
    final updated = [for (var j = 0; j < _lineItems.length; j++) if (j != idx) _lineItems[j]];
    await ref.read(entityServiceProvider).updateRepairJob(widget.job.id, {
      'line_items': updated.map((e) => e.toJson()).toList(),
    });
    setState(() => _lineItems = updated);
    widget.onUpdate?.call(widget.job.copyWith(patch: {'line_items': updated.map((e) => e.toJson()).toList()}));
  }

  @override
  Widget build(BuildContext context) {
    final total = _lineItems.fold<num>(0, (s, l) => s + l.unitPrice * l.qty);

    return RxCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(LucideIcons.shoppingBag, size: 16, color: AppColors.blue500),
                  SizedBox(width: 8),
                  Text('Parts & Services', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                ],
              ),
              if (!_adding)
                RxButton(
                  label: 'Add Item',
                  variant: RxButtonVariant.outline,
                  size: RxButtonSize.sm,
                  icon: const Icon(LucideIcons.plus, size: 12),
                  onPressed: () => setState(() => _adding = true),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (_adding) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppColors.slate50, border: Border.all(color: AppColors.slate200), borderRadius: BorderRadius.circular(8)),
              child: Column(
                children: [
                  RxInput(hint: 'Search by name or SKU…', onChanged: (v) => setState(() => _search = v)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _selectedItemId.isEmpty ? null : _selectedItemId,
                    hint: const Text('Select item…'),
                    isExpanded: true,
                    items: _filtered.map((i) {
                      return DropdownMenuItem(
                        value: i.id,
                        child: Text('${i.itemType} — ${i.name} — \$${i.salePrice.toStringAsFixed(2)}'),
                      );
                    }).toList(),
                    onChanged: (v) => setState(() => _selectedItemId = v ?? ''),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Text('Qty', style: TextStyle(fontSize: 12, color: AppColors.slate500)),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 80,
                        child: RxInput(
                          keyboardType: TextInputType.number,
                          onChanged: (v) => _qty = num.tryParse(v) ?? 1,
                          hint: '1',
                        ),
                      ),
                      const Spacer(),
                      RxButton(label: 'Cancel', variant: RxButtonVariant.outline, size: RxButtonSize.sm, onPressed: () => setState(() { _adding = false; _search = ''; })),
                      const SizedBox(width: 8),
                      RxButton(label: _isSaving ? 'Adding…' : 'Add', size: RxButtonSize.sm, onPressed: _selectedItemId.isEmpty || _isSaving ? null : _add),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          if (_lineItems.isEmpty && !_adding)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: Text('No parts or services added yet.', style: TextStyle(color: AppColors.slate400))),
            )
          else ...[
            for (var i = 0; i < _lineItems.length; i++) ...[
              _LineRow(line: _lineItems[i], onRemove: () => _remove(i)),
            ],
            const Divider(),
            Align(
              alignment: Alignment.centerRight,
              child: Text('Total: \$${total.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
          ],
        ],
      ),
    );
  }
}

class _LineRow extends StatelessWidget {
  const _LineRow({required this.line, required this.onRemove});
  final LineItem line;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final c = _typeColors[line.itemType] ?? _typeColors['part']!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          RxBadge(label: line.itemType, bgColor: c.$1, fgColor: c.$2),
          const SizedBox(width: 8),
          Expanded(child: Text(line.itemName, style: const TextStyle(fontWeight: FontWeight.w500), overflow: TextOverflow.ellipsis)),
          Text('×${line.qty}', style: const TextStyle(fontSize: 12, color: AppColors.slate500)),
          const SizedBox(width: 12),
          Text('\$${(line.unitPrice * line.qty).toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w500)),
          IconButton(icon: const Icon(LucideIcons.trash2, size: 14, color: AppColors.red400), onPressed: onRemove),
        ],
      ),
    );
  }
}
