import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/app_providers.dart';
import '../../theme/app_colors.dart';
import '../../widgets/ui/rx_widgets.dart';

const _statuses = [
  ('intake', 'Intake'),
  ('diagnosis', 'Diagnosis'),
  ('waiting_parts', 'Waiting Parts'),
  ('in_repair', 'In Repair'),
  ('quality_check', 'Quality Check'),
  ('ready', 'Ready'),
  ('collected', 'Collected'),
  ('cancelled', 'Cancelled'),
];

const _priorities = ['low', 'medium', 'high', 'urgent'];

class RepairJobFormModal extends ConsumerStatefulWidget {
  const RepairJobFormModal({
    super.key,
    required this.isOpen,
    required this.onClose,
    required this.onSave,
    this.defaultStatus = 'intake',
  });

  final bool isOpen;
  final VoidCallback onClose;
  final VoidCallback onSave;
  final String defaultStatus;

  @override
  ConsumerState<RepairJobFormModal> createState() => _RepairJobFormModalState();
}

class _RepairJobFormModalState extends ConsumerState<RepairJobFormModal> {
  final _titleCtrl = TextEditingController();
  final _customerNameCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  final _deviceTypeCtrl = TextEditingController();
  final _deviceModelCtrl = TextEditingController();
  final _issueCtrl = TextEditingController();
  final _assigneeCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _status = 'intake';
  String _priority = 'medium';
  bool _isSaving = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _customerNameCtrl.dispose();
    _contactCtrl.dispose();
    _deviceTypeCtrl.dispose();
    _deviceModelCtrl.dispose();
    _issueCtrl.dispose();
    _assigneeCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _resetForm();
  }

  void _resetForm() {
    _titleCtrl.clear();
    _customerNameCtrl.clear();
    _contactCtrl.clear();
    _deviceTypeCtrl.clear();
    _deviceModelCtrl.clear();
    _issueCtrl.clear();
    _assigneeCtrl.clear();
    _notesCtrl.clear();
    _status = widget.defaultStatus;
    _priority = 'medium';
  }

  Future<void> _submit() async {
    if (_titleCtrl.text.trim().isEmpty) return;
    setState(() => _isSaving = true);
    final service = ref.read(entityServiceProvider);
    await service.createRepairJob({
      'title': _titleCtrl.text.trim(),
      'customer_name': _customerNameCtrl.text,
      'customer_contact': _contactCtrl.text,
      'device_type': _deviceTypeCtrl.text,
      'device_model': _deviceModelCtrl.text,
      'issue_description': _issueCtrl.text,
      'status': _status,
      'priority': _priority,
      'assignee': _assigneeCtrl.text,
      'notes': _notesCtrl.text,
    });
    setState(() => _isSaving = false);
    widget.onSave();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 576),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('New Repair Job', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.slate800)),
                const SizedBox(height: 16),
                _label('Job Title / Summary *'),
                RxInput(controller: _titleCtrl, hint: 'e.g. iPhone 13 screen replacement'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      _label('Customer Name'),
                      RxInput(controller: _customerNameCtrl, hint: 'John Doe'),
                    ])),
                    const SizedBox(width: 16),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      _label('Contact (phone / email)'),
                      RxInput(controller: _contactCtrl, hint: '+1 555 000 0000'),
                    ])),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      _label('Device Type'),
                      RxInput(controller: _deviceTypeCtrl, hint: 'Phone, Laptop…'),
                    ])),
                    const SizedBox(width: 16),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      _label('Device Model'),
                      RxInput(controller: _deviceModelCtrl, hint: 'iPhone 13 Pro'),
                    ])),
                  ],
                ),
                const SizedBox(height: 12),
                _label('Issue Description'),
                RxInput(controller: _issueCtrl, hint: 'Describe the fault…', maxLines: 3),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _dropdown('Status', _status, _statuses.map((e) => e.$1).toList(), _statuses.map((e) => e.$2).toList(), (v) => setState(() => _status = v))),
                    const SizedBox(width: 12),
                    Expanded(child: _dropdown('Priority', _priority, _priorities, _priorities.map((p) => p[0].toUpperCase() + p.substring(1)).toList(), (v) => setState(() => _priority = v))),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      _label('Assignee (email)'),
                      RxInput(controller: _assigneeCtrl, hint: 'tech@shop.com'),
                    ])),
                  ],
                ),
                const SizedBox(height: 12),
                _label('Internal Notes'),
                RxInput(controller: _notesCtrl, hint: 'Visible to technicians only…', maxLines: 2),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    RxButton(label: 'Cancel', variant: RxButtonVariant.outline, onPressed: widget.onClose),
                    const SizedBox(width: 8),
                    RxButton(
                      label: _isSaving ? 'Creating…' : 'Create Job',
                      onPressed: _isSaving || _titleCtrl.text.trim().isEmpty ? null : _submit,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Text(text, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
      );

  Widget _dropdown(String label, String value, List<String> values, List<String> labels, ValueChanged<String> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(label),
        DropdownButtonFormField<String>(
          value: value,
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.background,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppColors.radius)),
          ),
          items: List.generate(values.length, (i) => DropdownMenuItem(value: values[i], child: Text(labels[i]))),
          onChanged: (v) { if (v != null) onChanged(v); },
        ),
      ],
    );
  }
}
