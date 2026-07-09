import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../models/models.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_colors.dart';
import '../../widgets/ui/rx_widgets.dart';

String buildSerial(String sku, int seq) {
  final base = (sku.isEmpty ? 'ITEM' : sku).toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
  final trimmed = base.length > 6 ? base.substring(0, 6) : base;
  return '${trimmed.isEmpty ? 'ITEM' : trimmed}-${seq.toString().padLeft(4, '0')}';
}

class SerialNumberManager extends ConsumerStatefulWidget {
  const SerialNumberManager({super.key, required this.item, this.onSerialsChange});
  final InventoryItem item;
  final VoidCallback? onSerialsChange;

  @override
  ConsumerState<SerialNumberManager> createState() => _SerialNumberManagerState();
}

class _SerialNumberManagerState extends ConsumerState<SerialNumberManager> {
  List<SerialNumber> _serials = [];
  final _newSerialCtrl = TextEditingController();
  final _genCountCtrl = TextEditingController(text: '1');
  bool _isLoading = true;
  bool _isGenerating = false;

  @override
  void initState() {
    super.initState();
    _loadSerials();
  }

  @override
  void dispose() {
    _newSerialCtrl.dispose();
    _genCountCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadSerials() async {
    setState(() => _isLoading = true);
    final service = ref.read(entityServiceProvider);
    final fetched = await service.filterSerials({
      'inventory_item_id': widget.item.id,
      'status': 'in_stock',
    });
    setState(() {
      _serials = fetched;
      _isLoading = false;
    });
  }

  Future<void> _afterChange(int stockDelta) async {
    final service = ref.read(entityServiceProvider);
    final newStock = (widget.item.currentStock + stockDelta).clamp(0, double.infinity);
    await service.updateInventory(widget.item.id, {'current_stock': newStock});
    widget.item.currentStock = newStock;
    await _loadSerials();
    widget.onSerialsChange?.call();
  }

  Future<void> _addSerial() async {
    if (_newSerialCtrl.text.trim().isEmpty) return;
    final service = ref.read(entityServiceProvider);
    await service.createSerial({
      'serial_number': _newSerialCtrl.text.trim(),
      'inventory_item_id': widget.item.id,
      'status': 'in_stock',
      'custom_serial': true,
    });
    _newSerialCtrl.clear();
    await _afterChange(1);
  }

  Future<void> _autoGenerate() async {
    final count = int.tryParse(_genCountCtrl.text) ?? 1;
    final n = count < 1 ? 1 : count;
    setState(() => _isGenerating = true);
    final service = ref.read(entityServiceProvider);
    final startSeq = _serials.length + 1;
    final toCreate = List.generate(n, (i) => {
          'serial_number': buildSerial(widget.item.sku, startSeq + i),
          'inventory_item_id': widget.item.id,
          'status': 'in_stock',
          'custom_serial': false,
        });
    await service.bulkCreateSerials(toCreate);
    await _afterChange(n);
    setState(() => _isGenerating = false);
  }

  Future<void> _deleteSerial(String id) async {
    final service = ref.read(entityServiceProvider);
    await service.deleteSerial(id);
    await _afterChange(-1);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.item.serialMode != 'manual')
          Container(
            padding: const EdgeInsets.all(8),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: AppColors.blue50,
              border: Border.all(color: AppColors.blue100),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(LucideIcons.wand2, size: 16, color: AppColors.blue600),
                const SizedBox(width: 8),
                SizedBox(
                  width: 96,
                  child: RxInput(controller: _genCountCtrl, hint: 'Count', keyboardType: TextInputType.number),
                ),
                const SizedBox(width: 8),
                RxButton(
                  label: _isGenerating ? '' : 'Auto-generate',
                  icon: _isGenerating ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : null,
                  size: RxButtonSize.sm,
                  onPressed: _isGenerating ? null : _autoGenerate,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'From SKU: ${buildSerial(widget.item.sku, _serials.length + 1)}…',
                    style: const TextStyle(fontSize: 12, color: AppColors.slate500),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        Row(
          children: [
            Expanded(
              child: RxInput(
                controller: _newSerialCtrl,
                hint: 'Enter serial number manually',
                onSubmitted: (_) => _addSerial(),
              ),
            ),
            const SizedBox(width: 8),
            RxButton(
              label: 'Add',
              icon: const Icon(LucideIcons.plus, size: 14, color: Colors.white),
              onPressed: _addSerial,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          constraints: const BoxConstraints(maxHeight: 256),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(8),
          ),
          child: _isLoading
              ? const Center(child: Padding(padding: EdgeInsets.all(24), child: Text('Loading...')))
              : _serials.isEmpty
                  ? const Center(child: Padding(padding: EdgeInsets.all(24), child: Text("No 'in stock' serial numbers found.")))
                  : ListView.separated(
                      shrinkWrap: true,
                      itemCount: _serials.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, i) {
                        final s = _serials[i];
                        return ListTile(
                          dense: true,
                          title: Text(s.serialNumber, style: const TextStyle(fontFamily: 'monospace', fontSize: 12, fontWeight: FontWeight.w500)),
                          subtitle: Container(
                            margin: const EdgeInsets.only(top: 4),
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.green100,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(s.status.replaceAll('_', ' '), style: const TextStyle(fontSize: 12, color: AppColors.green800)),
                          ),
                          trailing: IconButton(
                            icon: const Icon(LucideIcons.trash2, size: 16, color: AppColors.red500),
                            onPressed: () => _deleteSerial(s.id),
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }
}
