import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../constants/app_constants.dart';
import '../../models/models.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_colors.dart';
import '../../widgets/status_badges.dart';
import '../../widgets/ui/rx_widgets.dart';

const _statusFlow = ['in_queue', 'assessing', 'approved_waiting_on_response', 'declined', 'resolved'];
const _resolutions = [
  ('purchased', 'Purchased from customer'),
  ('resold', 'Resold to next customer'),
  ('returned', 'Returned to customer'),
  ('cancelled', 'Cancelled'),
];

class PurchaseFormModal extends ConsumerStatefulWidget {
  const PurchaseFormModal({super.key, required this.isOpen, this.purchase, required this.onClose, required this.onSave});
  final bool isOpen;
  final CustomerPurchase? purchase;
  final VoidCallback onClose;
  final VoidCallback onSave;

  @override
  ConsumerState<PurchaseFormModal> createState() => _PurchaseFormModalState();
}

class _PurchaseFormModalState extends ConsumerState<PurchaseFormModal> {
  CustomerPurchase _form = CustomerPurchase(id: '');
  bool _isAssessing = false;
  bool _isSaving = false;

  final _customerNameCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  final _deviceModelCtrl = TextEditingController();
  final _brandCtrl = TextEditingController();
  final _serialCtrl = TextEditingController();
  final _conditionCtrl = TextEditingController();
  final _offerCtrl = TextEditingController();
  final _resaleCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _deviceType = 'Phone';
  String _status = 'in_queue';
  String _resolution = '';

  @override
  void dispose() {
    _customerNameCtrl.dispose();
    _contactCtrl.dispose();
    _deviceModelCtrl.dispose();
    _brandCtrl.dispose();
    _serialCtrl.dispose();
    _conditionCtrl.dispose();
    _offerCtrl.dispose();
    _resaleCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _loadForm() {
    final p = widget.purchase;
    _form = p != null
        ? CustomerPurchase(
            id: p.id,
            companyId: p.companyId,
            customerId: p.customerId,
            customerName: p.customerName,
            customerContact: p.customerContact,
            deviceModel: p.deviceModel,
            brand: p.brand,
            deviceType: p.deviceType,
            serialNumber: p.serialNumber,
            conditionNotes: p.conditionNotes,
            intakeRaw: p.intakeRaw,
            aiParsed: p.aiParsed,
            aiAssessment: p.aiAssessment,
            aiEstimatedValue: p.aiEstimatedValue,
            aiEstimatedResale: p.aiEstimatedResale,
            offerPrice: p.offerPrice,
            isLostGoods: p.isLostGoods,
            status: p.status,
            resolution: p.resolution,
            resalePrice: p.resalePrice,
            tags: List.from(p.tags),
            notes: p.notes,
          )
        : CustomerPurchase(id: '');
    _customerNameCtrl.text = _form.customerName;
    _contactCtrl.text = _form.customerContact;
    _deviceModelCtrl.text = _form.deviceModel;
    _brandCtrl.text = _form.brand;
    _serialCtrl.text = _form.serialNumber;
    _conditionCtrl.text = _form.conditionNotes;
    _offerCtrl.text = _form.offerPrice?.toString() ?? '';
    _resaleCtrl.text = _form.resalePrice?.toString() ?? '';
    _notesCtrl.text = _form.notes;
    _deviceType = _form.deviceType;
    _status = _form.status;
    _resolution = _form.resolution;
  }

  Future<void> _assess() async {
    setState(() => _isAssessing = true);
    try {
      final result = await ref.read(entityServiceProvider).invokeLLM(
            prompt: 'You are a device trade-in assessor. Device: ${_deviceModelCtrl.text}. Condition: ${_conditionCtrl.text}',
          );
      setState(() {
        _form.deviceModel = result['device_model'] as String? ?? _form.deviceModel;
        _form.brand = result['brand'] as String? ?? _form.brand;
        _form.deviceType = result['device_type'] as String? ?? _form.deviceType;
        _form.aiAssessment = result['ai_assessment'] as String? ?? '';
        _form.aiEstimatedValue = result['ai_estimated_value'] as num?;
        _form.aiEstimatedResale = result['ai_estimated_resale'] as num?;
        _form.aiParsed = true;
        _form.offerPrice ??= _form.aiEstimatedValue;
        if (_form.status == 'in_queue') _status = 'assessing';
        _deviceModelCtrl.text = _form.deviceModel;
        _brandCtrl.text = _form.brand;
        _deviceType = _form.deviceType;
        _offerCtrl.text = _form.offerPrice?.toString() ?? '';
      });
    } catch (_) {}
    setState(() => _isAssessing = false);
  }

  void _handleOfferChange(String v) {
    final num? val = v.isEmpty ? null : num.tryParse(v);
    setState(() {
      _form.offerPrice = val;
      _form.isLostGoods = val == 0;
    });
  }

  Future<void> _save() async {
    if (_deviceModelCtrl.text.isEmpty && _conditionCtrl.text.isEmpty) return;
    setState(() => _isSaving = true);
    final company = ref.read(companyProvider).activeCompany;
    final service = ref.read(entityServiceProvider);
    Customer? customer;
    if (_customerNameCtrl.text.isNotEmpty && company != null) {
      final existing = await service.filterCustomers({'company_id': company.id, 'name': _customerNameCtrl.text});
      if (existing.isNotEmpty) {
        customer = existing.first;
      } else {
        customer = await service.createCustomer({
          'company_id': company.id,
          'name': _customerNameCtrl.text,
          if (_contactCtrl.text.contains('@')) 'email': _contactCtrl.text else 'phone': _contactCtrl.text,
        });
      }
    }
    final payload = {
      'company_id': company?.id,
      'customer_id': customer?.id,
      'customer_name': _customerNameCtrl.text,
      'customer_contact': _contactCtrl.text,
      'device_model': _deviceModelCtrl.text,
      'brand': _brandCtrl.text,
      'device_type': _deviceType,
      'serial_number': _serialCtrl.text,
      'condition_notes': _conditionCtrl.text,
      'ai_parsed': _form.aiParsed,
      'ai_assessment': _form.aiAssessment,
      'ai_estimated_value': _form.aiEstimatedValue,
      'ai_estimated_resale': _form.aiEstimatedResale,
      'offer_price': _form.offerPrice,
      'is_lost_goods': _form.offerPrice == 0,
      'status': _status,
      'resolution': _resolution,
      'resale_price': num.tryParse(_resaleCtrl.text),
      'tags': _form.tags,
      'notes': _notesCtrl.text,
    };
    if (widget.purchase?.id != null) {
      await service.updateCustomerPurchase(widget.purchase!.id, payload);
    } else {
      await service.createCustomerPurchase(payload);
    }
    setState(() => _isSaving = false);
    widget.onSave();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _loadForm();
      });
    }
    if (!widget.isOpen) return const SizedBox.shrink();

    final isNew = widget.purchase?.id == null;
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640, maxHeight: 720),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Text(isNew ? 'New Trade-In' : 'Trade-In · ${_deviceModelCtrl.text}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                    const SizedBox(width: 8),
                    if (!isNew) PurchaseStatusBadge(status: _status),
                    if (_form.aiParsed) const RxBadge(label: 'AI Assessed', bgColor: Color(0xFFF3E8FF), fgColor: AppColors.purple700),
                    if (_form.isLostGoods) const RxBadge(label: 'Lost Goods', bgColor: AppColors.amber100, fgColor: AppColors.amber800),
                  ],
                ),
                const SizedBox(height: 16),
                Row(children: [
                  Expanded(child: RxInput(controller: _customerNameCtrl, hint: 'Customer Name')),
                  const SizedBox(width: 12),
                  Expanded(child: RxInput(controller: _contactCtrl, hint: 'Phone or Email')),
                ]),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(flex: 2, child: RxInput(controller: _deviceModelCtrl, hint: 'Device Model')),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _deviceType,
                      items: ['Phone', 'Laptop', 'Tablet', 'Desktop', 'Other'].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                      onChanged: (v) => setState(() => _deviceType = v ?? 'Phone'),
                    ),
                  ),
                ]),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(child: RxInput(controller: _brandCtrl, hint: 'Brand')),
                  const SizedBox(width: 12),
                  Expanded(child: RxInput(controller: _serialCtrl, hint: 'Serial / IMEI')),
                ]),
                const SizedBox(height: 12),
                RxInput(controller: _conditionCtrl, hint: 'Condition notes', maxLines: 3),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: AppColors.slate50, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.slate200)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('AI Assessment', style: TextStyle(fontWeight: FontWeight.w600)),
                          RxButton(
                            label: _form.aiParsed ? 'Re-assess' : 'Assess',
                            variant: RxButtonVariant.outline,
                            size: RxButtonSize.sm,
                            onPressed: _isAssessing ? null : _assess,
                          ),
                        ],
                      ),
                      if (_form.aiParsed) ...[
                        Text(_form.aiAssessment),
                        Text('Est. Trade-in: €${_form.aiEstimatedValue?.toStringAsFixed(0) ?? '0'}'),
                        Text('Est. Resale: €${_form.aiEstimatedResale?.toStringAsFixed(0) ?? '0'}'),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(child: RxInput(controller: _offerCtrl, hint: 'Offer (€)', keyboardType: TextInputType.number, onChanged: _handleOfferChange)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _status,
                      items: _statusFlow.map((s) {
                        final cfg = purchaseStatusConfig[s]!;
                        return DropdownMenuItem(value: s, child: Text(cfg.$1));
                      }).toList(),
                      onChanged: (v) => setState(() {
                        _status = v ?? 'in_queue';
                        if (_status != 'resolved') _resolution = '';
                      }),
                    ),
                  ),
                ]),
                if (_form.isLostGoods)
                  Container(
                    margin: const EdgeInsets.only(top: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: AppColors.amber50, border: Border.all(color: AppColors.amber200), borderRadius: BorderRadius.circular(8)),
                    child: const Text('Lost Goods (0€ offer) — manual designation only.', style: TextStyle(color: AppColors.amber800)),
                  ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: _statusFlow.map((s) {
                    final cfg = purchaseStatusConfig[s]!;
                    final selected = _status == s;
                    return InkWell(
                      onTap: () => setState(() => _status = s),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: selected ? Color(cfg.$2) : AppColors.slate50,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: AppColors.slate200),
                        ),
                        child: Text(cfg.$1, style: TextStyle(fontSize: 12, color: selected ? Color(cfg.$3) : AppColors.slate500)),
                      ),
                    );
                  }).toList(),
                ),
                if (_status == 'resolved') ...[
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _resolution.isEmpty ? null : _resolution,
                    hint: const Text('Resolution'),
                    items: _resolutions.map((r) => DropdownMenuItem(value: r.$1, child: Text(r.$2))).toList(),
                    onChanged: (v) => setState(() => _resolution = v ?? ''),
                  ),
                  RxInput(controller: _resaleCtrl, hint: 'Resale Price (€)', keyboardType: TextInputType.number),
                ],
                const SizedBox(height: 12),
                RxInput(controller: _notesCtrl, hint: 'Internal notes', maxLines: 2),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    RxButton(label: 'Cancel', variant: RxButtonVariant.outline, onPressed: widget.onClose),
                    const SizedBox(width: 8),
                    RxButton(label: _isSaving ? 'Saving…' : (isNew ? 'Create Trade-In' : 'Save Changes'), onPressed: _isSaving ? null : _save),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
