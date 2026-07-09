import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../models/models.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_colors.dart';
import '../../widgets/status_badges.dart';
import '../../widgets/ui/rx_widgets.dart';
import 'po_line_items_editor.dart';

const _statuses = ['draft', 'sent', 'acknowledged', 'shipped', 'received', 'cancelled'];

String resolveTemplate(String body, Map<String, String> vars) {
  return body.replaceAllMapped(RegExp(r'\{\{(\w+)\}\}'), (m) => vars[m.group(1)] ?? '');
}

class POFormModal extends ConsumerStatefulWidget {
  const POFormModal({super.key, required this.isOpen, this.po, required this.onClose, required this.onSave});
  final bool isOpen;
  final PurchaseOrder? po;
  final VoidCallback onClose;
  final VoidCallback onSave;

  @override
  ConsumerState<POFormModal> createState() => _POFormModalState();
}

class _POFormModalState extends ConsumerState<POFormModal> with SingleTickerProviderStateMixin {
  late TabController _tabs;
  PurchaseOrder _form = PurchaseOrder(id: '');
  List<InventoryItem> _inventory = [];
  bool _isSaving = false;
  bool _isParsing = false;
  bool _isReceiving = false;
  Map<String, dynamic>? _receiveResult;
  bool _confirmReceive = false;

  final _supplierCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  final _poNumberCtrl = TextEditingController();
  final _orderDateCtrl = TextEditingController();
  final _expectedDateCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _currencyCtrl = TextEditingController(text: 'USD');

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    _supplierCtrl.dispose();
    _contactCtrl.dispose();
    _poNumberCtrl.dispose();
    _orderDateCtrl.dispose();
    _expectedDateCtrl.dispose();
    _notesCtrl.dispose();
    _currencyCtrl.dispose();
    super.dispose();
  }

  void _loadForm() {
    final po = widget.po;
    if (po != null) {
      _form = PurchaseOrder(
        id: po.id,
        supplier: po.supplier,
        supplierContact: po.supplierContact,
        poNumber: po.poNumber,
        orderDate: po.orderDate,
        expectedDate: po.expectedDate,
        receivedDate: po.receivedDate,
        notes: po.notes,
        status: po.status,
        items: List.from(po.items),
        currency: po.currency,
        totalAmount: po.totalAmount,
        aiParsed: po.aiParsed,
      );
    } else {
      _form = PurchaseOrder(id: '');
    }
    _supplierCtrl.text = _form.supplier;
    _contactCtrl.text = _form.supplierContact;
    _poNumberCtrl.text = _form.poNumber;
    _orderDateCtrl.text = _form.orderDate;
    _expectedDateCtrl.text = _form.expectedDate;
    _notesCtrl.text = _form.notes;
    _currencyCtrl.text = _form.currency;
    _receiveResult = null;
    ref.read(entityServiceProvider).listInventory().then((inv) => setState(() => _inventory = inv));
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles();
    if (result == null || result.files.isEmpty) return;
    setState(() => _isParsing = true);
    final service = ref.read(entityServiceProvider);
    try {
      await service.uploadFile(file: result.files.first);
      final parsed = await service.invokeLLM(prompt: 'You are a purchase order parser. Extract supplier, items, etc.');
      final matchedItems = ((parsed['items'] as List?) ?? []).map((line) {
        final m = Map<String, dynamic>.from(line as Map);
        final nameLower = (m['item_name'] as String? ?? '').toLowerCase();
        final match = _inventory.cast<InventoryItem?>().firstWhere(
              (inv) => inv != null && inv.name.toLowerCase() == nameLower,
              orElse: () => null,
            );
        return POLineItem(
          itemName: m['item_name'] as String? ?? '',
          sku: m['sku'] as String? ?? '',
          quantity: m['quantity'] as num? ?? 1,
          unitCost: m['unit_cost'] as num? ?? 0,
          totalCost: m['total_cost'] as num? ?? 0,
          inventoryItemId: match?.id ?? '',
        );
      }).toList();
      setState(() {
        _form.supplier = parsed['supplier'] as String? ?? _form.supplier;
        _form.supplierContact = parsed['supplier_contact'] as String? ?? _form.supplierContact;
        _form.poNumber = parsed['po_number'] as String? ?? _form.poNumber;
        _form.orderDate = parsed['order_date'] as String? ?? _form.orderDate;
        _form.items = matchedItems;
        _form.totalAmount = matchedItems.fold<num>(0, (s, l) => s + l.totalCost);
        _form.aiParsed = true;
        _supplierCtrl.text = _form.supplier;
        _contactCtrl.text = _form.supplierContact;
        _poNumberCtrl.text = _form.poNumber;
        _orderDateCtrl.text = _form.orderDate;
      });
    } catch (_) {}
    setState(() => _isParsing = false);
  }

  Map<String, dynamic> _payload() => {
        'supplier': _supplierCtrl.text,
        'supplier_contact': _contactCtrl.text,
        'po_number': _poNumberCtrl.text,
        'order_date': _orderDateCtrl.text,
        'expected_date': _expectedDateCtrl.text,
        'notes': _notesCtrl.text,
        'status': _form.status,
        'items': _form.items.map((e) => e.toJson()).toList(),
        'currency': _currencyCtrl.text,
        'total_amount': _form.totalAmount,
        'ai_parsed': _form.aiParsed,
      };

  Future<void> _save() async {
    if (_supplierCtrl.text.isEmpty) return;
    setState(() => _isSaving = true);
    final service = ref.read(entityServiceProvider);
    if (widget.po?.id != null) {
      await service.updatePurchaseOrder(widget.po!.id, _payload());
    } else {
      await service.createPurchaseOrder(_payload());
    }
    setState(() => _isSaving = false);
    widget.onSave();
  }

  Future<void> _receive() async {
    setState(() {
      _confirmReceive = false;
      _isReceiving = true;
    });
    final service = ref.read(entityServiceProvider);
    final notifications = <Map<String, dynamic>>[];
    try {
      for (final line in _form.items) {
        if (line.inventoryItemId.isNotEmpty) {
          final inv = _inventory.cast<InventoryItem?>().firstWhere((i) => i?.id == line.inventoryItemId, orElse: () => null);
          if (inv != null) {
            await service.updateInventory(line.inventoryItemId, {'current_stock': inv.currentStock + line.quantity});
          }
        } else if (line.itemName.isNotEmpty) {
          await service.createInventory({
            'name': line.itemName,
            'sku': line.sku.isEmpty ? 'AUTO-${DateTime.now().millisecondsSinceEpoch}' : line.sku,
            'current_stock': line.quantity,
            'unit_cost': line.unitCost,
            'sale_price': line.unitCost,
            'item_type': 'part',
            'category': 'spare_parts',
          });
        }
      }
      final waitingJobs = await service.filterRepairJobs({'status': 'waiting_parts'});
      final canned = await service.filterCannedMessages({'trigger': 'parts_arrived', 'is_active': true});
      final template = canned.isNotEmpty ? canned.first : null;
      for (final job in waitingJobs) {
        if (!job.autoNotify) continue;
        final poItemIds = _form.items.map((l) => l.inventoryItemId).where((id) => id.isNotEmpty).toSet();
        final hasMatch = job.lineItems.any((jl) => poItemIds.contains(jl.itemId));
        if (!hasMatch) continue;
        Customer? customer;
        if (job.customerId != null) {
          final all = await service.listCustomers();
          customer = all.cast<Customer?>().firstWhere((c) => c?.id == job.customerId, orElse: () => null);
        }
        final contactEmail = customer?.email ?? '';
        final contactName = job.customerName.isNotEmpty ? job.customerName : (customer?.name ?? 'Customer');
        if (template != null && contactEmail.isNotEmpty) {
          final vars = {
            'customer_name': contactName,
            'ticket_id': job.id.substring(job.id.length - 6).toUpperCase(),
            'job_title': job.title,
            'device_model': job.deviceModel,
          };
          await service.sendEmail(
            to: contactEmail,
            subject: resolveTemplate(template.subject.isEmpty ? 'Update on your repair' : template.subject, vars),
            body: resolveTemplate(template.body, vars),
          );
          notifications.add({'job': job, 'email': contactEmail});
        } else {
          notifications.add({'job': job, 'email': null});
        }
      }
      final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
      if (widget.po != null) {
        await service.updatePurchaseOrder(widget.po!.id, {'status': 'received', 'received_date': today});
      }
      setState(() {
        _form.status = 'received';
        _form.receivedDate = today;
        _receiveResult = {'notifications': notifications};
      });
    } catch (_) {}
    setState(() => _isReceiving = false);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _loadForm();
      });
    }
    if (!widget.isOpen) return const SizedBox.shrink();

    final isNew = widget.po?.id == null;
    final canReceive = !isNew && _form.status != 'received' && _form.status != 'cancelled' && _form.items.isNotEmpty;

    return Stack(
      children: [
        Dialog(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 768, maxHeight: 640),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Text(isNew ? 'New Purchase Order' : 'PO ${_form.poNumber.isNotEmpty ? _form.poNumber : widget.po!.id.substring(widget.po!.id.length - 6).toUpperCase()}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                      const SizedBox(width: 12),
                      if (!isNew) POStatusBadge(status: _form.status),
                      if (_form.aiParsed) const RxBadge(label: 'AI Parsed', bgColor: Color(0xFFF3E8FF), fgColor: AppColors.purple700),
                    ],
                  ),
                  TabBar(
                    controller: _tabs,
                    tabs: [
                      const Tab(text: 'Details'),
                      Tab(text: 'Line Items (${_form.items.length})'),
                    ],
                  ),
                  Expanded(
                    child: TabBarView(
                      controller: _tabs,
                      children: [
                        _detailsTab(),
                        POLineItemsEditor(
                          items: _form.items,
                          inventory: _inventory,
                          onChange: (items) => setState(() {
                            _form.items = items;
                            _form.totalAmount = items.fold<num>(0, (s, l) => s + l.totalCost);
                          }),
                        ),
                      ],
                    ),
                  ),
                  if (_receiveResult != null) _resultTab(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      RxButton(label: 'Close', variant: RxButtonVariant.outline, onPressed: widget.onClose),
                      if (canReceive) ...[
                        const SizedBox(width: 8),
                        RxButton(
                          label: _isReceiving ? 'Receiving…' : 'Mark as Received',
                          onPressed: _isReceiving ? null : () => setState(() => _confirmReceive = true),
                        ),
                      ],
                      const SizedBox(width: 8),
                      RxButton(label: _isSaving ? 'Saving…' : (isNew ? 'Create PO' : 'Save Changes'), onPressed: _supplierCtrl.text.isEmpty || _isSaving ? null : _save),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        if (_confirmReceive)
          AlertDialog(
            title: const Text('Mark as Received?'),
            content: const Text('This will add stock and send notifications to waiting customers.'),
            actions: [
              TextButton(onPressed: () => setState(() => _confirmReceive = false), child: const Text('Cancel')),
              TextButton(onPressed: _receive, child: const Text('Yes, receive it')),
            ],
          ),
      ],
    );
  }

  Widget _detailsTab() {
    return SingleChildScrollView(
      child: Column(
        children: [
          InkWell(
            onTap: _isParsing ? null : _pickFile,
            child: Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.slate50,
                border: Border.all(color: AppColors.slate200, style: BorderStyle.solid),
                borderRadius: BorderRadius.circular(12),
              ),
              child: _isParsing
                  ? const Row(mainAxisAlignment: MainAxisAlignment.center, children: [CircularProgressIndicator(), SizedBox(width: 8), Text('AI is parsing your invoice…')])
                  : const Column(children: [Icon(LucideIcons.sparkles), Text('Upload invoice to auto-fill with AI')]),
            ),
          ),
          Row(children: [
            Expanded(child: RxInput(controller: _supplierCtrl, hint: 'Supplier *')),
            const SizedBox(width: 12),
            Expanded(child: RxInput(controller: _contactCtrl, hint: 'Contact')),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: RxInput(controller: _poNumberCtrl, hint: 'PO Number')),
            const SizedBox(width: 12),
            Expanded(child: RxInput(controller: _orderDateCtrl, hint: 'Order Date')),
            const SizedBox(width: 12),
            Expanded(child: RxInput(controller: _expectedDateCtrl, hint: 'Expected Date')),
          ]),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _form.status,
            items: _statuses.map((s) => DropdownMenuItem(value: s, child: Text(s[0].toUpperCase() + s.substring(1)))).toList(),
            onChanged: (v) => setState(() => _form.status = v ?? 'draft'),
          ),
          const SizedBox(height: 12),
          RxInput(controller: _notesCtrl, hint: 'Notes', maxLines: 2),
        ],
      ),
    );
  }

  Widget _resultTab() {
    final notes = (_receiveResult!['notifications'] as List?) ?? [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Stock updated.', style: TextStyle(color: AppColors.green700, fontWeight: FontWeight.w600)),
        Text('${notes.length} customer notification(s)'),
      ],
    );
  }
}
