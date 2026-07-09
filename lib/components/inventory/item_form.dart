import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../models/models.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_colors.dart';
import '../../widgets/ui/rx_widgets.dart';
import 'serial_number_manager.dart' show buildSerial;

const _categories = ['electronics', 'office_supplies', 'tools', 'consumables', 'spare_parts', 'software', 'other'];
const _typeLabels = {'part': 'Part', 'service': 'Service', 'repair': 'Repair Bundle'};

class ItemForm extends ConsumerStatefulWidget {
  const ItemForm({super.key, this.item, required this.onSave});
  final InventoryItem? item;
  final VoidCallback onSave;

  @override
  ConsumerState<ItemForm> createState() => _ItemFormState();
}

class _ItemFormState extends ConsumerState<ItemForm> {
  late Map<String, dynamic> _form;
  bool _isLoading = false;
  bool _isSplitting = false;
  List<InventoryItem> _parts = [];
  List<InventoryItem> _services = [];
  String _splitError = '';

  @override
  void initState() {
    super.initState();
    _form = _emptyForm();
    if (widget.item != null) {
      final i = widget.item!;
      _form = {
        'name': i.name,
        'sku': i.sku,
        'item_type': i.itemType,
        'category': i.category,
        'description': i.description,
        'current_stock': i.currentStock,
        'min_stock_level': i.minStockLevel,
        'unit_cost': i.unitCost,
        'sale_price': i.salePrice,
        'serial_mode': i.serialMode,
        'requires_serial': i.requiresSerial,
        'component_part_id': i.componentPartId,
        'component_service_id': i.componentServiceId,
        'part_price_share': i.partPriceShare,
        'service_price_share': i.servicePriceShare,
        'estimated_duration_minutes': i.estimatedDurationMinutes,
      };
    }
    _loadPartsServices();
  }

  Map<String, dynamic> _emptyForm() => {
        'name': '',
        'sku': '',
        'item_type': 'part',
        'category': 'other',
        'current_stock': 0,
        'min_stock_level': 10,
        'unit_cost': 0,
        'sale_price': 0,
        'serial_mode': 'auto',
        'requires_serial': true,
        'description': '',
      };

  Future<void> _loadPartsServices() async {
    final all = await ref.read(entityServiceProvider).listInventory();
    setState(() {
      _parts = all.where((i) => i.itemType == 'part').toList();
      _services = all.where((i) => i.itemType == 'service').toList();
    });
  }

  bool get _isPart => _form['item_type'] == 'part';
  bool get _isService => _form['item_type'] == 'service';
  bool get _isRepair => _form['item_type'] == 'repair';

  void _set(String field, dynamic value) => setState(() => _form[field] = value);

  void _handleTypeChange(String type) {
    final updates = <String, dynamic>{'item_type': type};
    if (type == 'part') updates['requires_serial'] = true;
    if (type != 'part') {
      updates['requires_serial'] = false;
      updates['current_stock'] = 0;
    }
    setState(() => _form.addAll(updates));
  }

  Future<void> _autoGenerateSerials(String itemId, int count, String sku) async {
    final service = ref.read(entityServiceProvider);
    final toCreate = List.generate(count, (i) => {
          'serial_number': buildSerial(sku, i + 1),
          'inventory_item_id': itemId,
          'status': 'in_stock',
          'custom_serial': false,
        });
    await service.bulkCreateSerials(toCreate);
  }

  Future<void> _handleAISplit() async {
    final part = _parts.cast<InventoryItem?>().firstWhere((p) => p!.id == _form['component_part_id'], orElse: () => null);
    final service = _services.cast<InventoryItem?>().firstWhere((s) => s!.id == _form['component_service_id'], orElse: () => null);
    final total = (_form['sale_price'] as num?)?.toDouble() ?? 0;
    if (part == null || service == null) {
      setState(() => _splitError = 'Select a part and a service first.');
      return;
    }
    if (total <= 0) {
      setState(() => _splitError = 'Enter a bundle sale price first.');
      return;
    }
    setState(() => _splitError = '');
    setState(() => _isSplitting = true);
    try {
      final res = await ref.read(entityServiceProvider).invokeLLM(
            prompt:
                'You are splitting a repair bundle total price between a part and a service. Part: "${part.name}" (typical unit cost \$${part.unitCost}). Service: "${service.name}" (typical unit cost \$${service.unitCost}). Bundle total: \$$total. Return a JSON object with part_price_share and service_price_share (both >= 0) that sum exactly to $total.',
          );
      _set('part_price_share', res['part_price_share'] ?? 0);
      _set('service_price_share', res['service_price_share'] ?? 0);
    } catch (_) {
      final pc = part.unitCost, sc = service.unitCost, sum = pc + sc;
      if (sum > 0) {
        _set('part_price_share', double.parse((total * pc / sum).toStringAsFixed(2)));
        _set('service_price_share', double.parse((total * sc / sum).toStringAsFixed(2)));
      } else {
        _set('part_price_share', double.parse((total / 2).toStringAsFixed(2)));
        _set('service_price_share', double.parse((total / 2).toStringAsFixed(2)));
      }
    }
    setState(() => _isSplitting = false);
  }

  Future<void> _submit() async {
    if (_isRepair && (_form['component_part_id'] == null || _form['component_service_id'] == null)) {
      setState(() => _splitError = 'A Repair Bundle requires a linked Part and Service.');
      return;
    }
    setState(() => _isLoading = true);
    final service = ref.read(entityServiceProvider);
    final data = Map<String, dynamic>.from(_form);
    data['requires_serial'] = _isPart;
    if (!_isPart) data['current_stock'] = 0;
    for (final k in ['current_stock', 'min_stock_level', 'unit_cost', 'sale_price', 'part_price_share', 'service_price_share']) {
      if (data[k] != null) data[k] = double.tryParse(data[k].toString()) ?? 0;
    }

    final item = widget.item;
    final wasPart = item != null && item.itemType == 'part';
    final isTogglingToPart = item != null && item.itemType != 'part' && data['item_type'] == 'part';
    final isTogglingOffPart = wasPart && data['item_type'] != 'part';

    if (isTogglingOffPart) {
      final existing = await service.filterSerials({'inventory_item_id': item.id});
      for (final s in existing) {
        await service.deleteSerial(s.id);
      }
      data['current_stock'] = 0;
    }

    if (item != null) {
      await service.updateInventory(item.id, data);
      if (isTogglingToPart && data['serial_mode'] == 'auto' && item.currentStock > 0) {
        await _autoGenerateSerials(item.id, item.currentStock.toInt(), data['sku'] as String);
      }
    } else {
      final created = await service.createInventory(data);
      if (_isPart && data['serial_mode'] == 'auto' && (data['current_stock'] as num) > 0) {
        await _autoGenerateSerials(created.id, (data['current_stock'] as num).toInt(), data['sku'] as String);
      }
    }
    setState(() => _isLoading = false);
    widget.onSave();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Item Type', style: TextStyle(fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          Row(
            children: ['part', 'service', 'repair'].map((t) {
              final selected = _form['item_type'] == t;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Material(
                    color: selected ? AppColors.blue600 : AppColors.slate100,
                    borderRadius: BorderRadius.circular(8),
                    child: InkWell(
                      onTap: () => _handleTypeChange(t),
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Center(
                          child: Text(
                            _typeLabels[t]!,
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: selected ? Colors.white : AppColors.slate600),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          _field('Item Name', RxInput(
            hint: '',
            controller: TextEditingController(text: _form['name']?.toString() ?? '')..selection = TextSelection.collapsed(offset: (_form['name']?.toString() ?? '').length),
            onChanged: (v) => _set('name', v),
          )),
          Row(
            children: [
              Expanded(child: _field('SKU', RxInput(onChanged: (v) => _set('sku', v), hint: '', controller: TextEditingController(text: _form['sku']?.toString() ?? '')))),
              const SizedBox(width: 16),
              Expanded(
                child: _field(
                  'Category',
                  DropdownButtonFormField<String>(
                    value: _form['category'] as String?,
                    items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                    onChanged: (v) => _set('category', v),
                    decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppColors.radius))),
                  ),
                ),
              ),
            ],
          ),
          _field('Description', RxInput(maxLines: 3, onChanged: (v) => _set('description', v), hint: '')),
          if (_isPart) ...[
            Row(
              children: [
                Expanded(
                  child: _field(
                    'Serial Mode',
                    DropdownButtonFormField<String>(
                      value: _form['serial_mode'] as String? ?? 'auto',
                      items: const [
                        DropdownMenuItem(value: 'auto', child: Text('Auto-generate')),
                        DropdownMenuItem(value: 'manual', child: Text('Manual entry')),
                      ],
                      onChanged: (v) => _set('serial_mode', v),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _field(
                    'Current Stock',
                    RxInput(
                      readOnly: widget.item != null,
                      enabled: widget.item == null,
                      keyboardType: TextInputType.number,
                      onChanged: (v) => _set('current_stock', v),
                      hint: '0',
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (_isService)
            Row(
              children: [
                Expanded(child: _field('Typical Duration (min)', RxInput(keyboardType: TextInputType.number, onChanged: (v) => _set('estimated_duration_minutes', v), hint: '45'))),
                const SizedBox(width: 16),
                Expanded(child: _field('Service Price (\$)', RxInput(keyboardType: const TextInputType.numberWithOptions(decimal: true), onChanged: (v) => _set('sale_price', v), hint: '0'))),
              ],
            ),
          if (_isRepair) _repairSection(),
          if (!_isRepair)
            Row(
              children: [
                Expanded(child: _field('Unit Cost (\$)', RxInput(keyboardType: const TextInputType.numberWithOptions(decimal: true), onChanged: (v) => _set('unit_cost', v), hint: '0'))),
                const SizedBox(width: 16),
                Expanded(child: _field('Sale Price (\$)', RxInput(keyboardType: const TextInputType.numberWithOptions(decimal: true), onChanged: (v) => _set('sale_price', v), hint: '0'))),
              ],
            ),
          if (_isPart)
            _field('Min. Stock Level', RxInput(keyboardType: TextInputType.number, onChanged: (v) => _set('min_stock_level', v), hint: '10')),
          if (_splitError.isNotEmpty)
            Padding(padding: const EdgeInsets.only(top: 8), child: Text(_splitError, style: const TextStyle(fontSize: 12, color: AppColors.red600))),
          const SizedBox(height: 24),
          Align(
            alignment: Alignment.centerRight,
            child: RxButton(
              label: _isLoading ? 'Saving...' : 'Save Item',
              gradient: const LinearGradient(colors: [AppColors.blue500, AppColors.blue600]),
              onPressed: _isLoading ? null : _submit,
            ),
          ),
        ],
      ),
    );
  }

  Widget _repairSection() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.slate50,
        border: Border.all(color: AppColors.slate200),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _form['component_part_id'] as String?,
                  hint: const Text('Select part…'),
                  items: _parts.map((p) => DropdownMenuItem(value: p.id, child: Text(p.name))).toList(),
                  onChanged: (v) => _set('component_part_id', v),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _form['component_service_id'] as String?,
                  hint: const Text('Select service…'),
                  items: _services.map((s) => DropdownMenuItem(value: s.id, child: Text(s.name))).toList(),
                  onChanged: (v) => _set('component_service_id', v),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _field('Bundle Sale Price (\$)', RxInput(keyboardType: const TextInputType.numberWithOptions(decimal: true), onChanged: (v) => _set('sale_price', v), hint: '0')),
          const SizedBox(height: 8),
          Row(
            children: [
              RxButton(
                label: _isSplitting ? '' : 'Suggest split with AI',
                variant: RxButtonVariant.outline,
                size: RxButtonSize.sm,
                icon: _isSplitting ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(LucideIcons.sparkles, size: 14),
                onPressed: _isSplitting ? null : _handleAISplit,
              ),
              const SizedBox(width: 12),
              Text(
                'Part \$${(_form['part_price_share'] ?? 0).toStringAsFixed(2)} · Service \$${(_form['service_price_share'] ?? 0).toStringAsFixed(2)}',
                style: const TextStyle(fontSize: 14, color: AppColors.slate600),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _field(String label, Widget child) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
            const SizedBox(height: 4),
            child,
          ],
        ),
      );
}
