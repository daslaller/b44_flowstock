class TemplateVariable {
  const TemplateVariable({required this.key, required this.label, this.desc = ''});
  final String key;
  final String label;
  final String desc;
}

const cannedVariables = [
  TemplateVariable(key: 'customer_name', label: 'Customer Name', desc: "Customer's full name"),
  TemplateVariable(key: 'customer_phone', label: 'Customer Phone', desc: "Customer's phone number"),
  TemplateVariable(key: 'customer_email', label: 'Customer Email', desc: "Customer's email address"),
  TemplateVariable(key: 'ticket_id', label: 'Ticket ID', desc: 'Repair job ID (short)'),
  TemplateVariable(key: 'job_title', label: 'Job Title', desc: 'Job title / summary'),
  TemplateVariable(key: 'device_model', label: 'Device Model', desc: 'Device model'),
  TemplateVariable(key: 'device_type', label: 'Device Type', desc: 'Device type'),
  TemplateVariable(key: 'status', label: 'Status', desc: 'Current repair status'),
  TemplateVariable(key: 'due_date', label: 'Due Date', desc: 'Due / collection date'),
  TemplateVariable(key: 'shop_name', label: 'Shop Name', desc: 'Your shop name'),
];

const jobVariables = [
  ...cannedVariables,
  TemplateVariable(key: 'assignee', label: 'Assignee', desc: 'Assigned technician'),
  TemplateVariable(key: 'issue_description', label: 'Issue Description', desc: 'Initial issue notes'),
  TemplateVariable(key: 'priority', label: 'Priority', desc: 'Job priority'),
];

class StatusConfig {
  const StatusConfig(this.label, this.bg, this.fg);
  final String label;
  final ColorPair bg;
  final ColorPair fg;
}

class ColorPair {
  const ColorPair(this.color);
  final int color;
}

// Repair job status colors — matched to Tailwind classes in React
const repairStatusConfig = {
  'intake': StatusConfig('Intake', ColorPair(0xFFF1F5F9), ColorPair(0xFF334155)),
  'diagnosis': StatusConfig('Diagnosis', ColorPair(0xFFDBEAFE), ColorPair(0xFF1D4ED8)),
  'waiting_parts': StatusConfig('Waiting Parts', ColorPair(0xFFFEF9C3), ColorPair(0xFFA16207)),
  'in_repair': StatusConfig('In Repair', ColorPair(0xFFFFEDD5), ColorPair(0xFFC2410C)),
  'quality_check': StatusConfig('Quality Check', ColorPair(0xFFF3E8FF), ColorPair(0xFF7E22CE)),
  'ready': StatusConfig('Ready', ColorPair(0xFFDCFCE7), ColorPair(0xFF15803D)),
  'collected': StatusConfig('Collected', ColorPair(0xFFD1FAE5), ColorPair(0xFF059669)),
  'cancelled': StatusConfig('Cancelled', ColorPair(0xFFFEE2E2), ColorPair(0xFFB91C1C)),
};

const kanbanColumns = [
  ('intake', 'Intake', 0xFFE2E8F0),
  ('diagnosis', 'Diagnosis', 0xFFBFDBFE),
  ('waiting_parts', 'Waiting Parts', 0xFFFEF08A),
  ('in_repair', 'In Repair', 0xFFFED7AA),
  ('quality_check', 'Quality Check', 0xFFE9D5FF),
  ('ready', 'Ready', 0xFFBBF7D0),
];

const poStatusConfig = {
  'draft': ('Draft', 0xFFF1F5F9, 0xFF475569),
  'sent': ('Sent', 0xFFDBEAFE, 0xFF1D4ED8),
  'acknowledged': ('Acknowledged', 0xFFE0E7FF, 0xFF4338CA),
  'shipped': ('Shipped', 0xFFFEF9C3, 0xFFA16207),
  'received': ('Received', 0xFFDCFCE7, 0xFF15803D),
  'cancelled': ('Cancelled', 0xFFFEE2E2, 0xFFB91C1C),
};

const purchaseStatusConfig = {
  'in_queue': ('In Queue', 0xFFF1F5F9, 0xFF334155),
  'assessing': ('Assessing', 0xFFDBEAFE, 0xFF1D4ED8),
  'declined': ('Declined', 0xFFFEE2E2, 0xFFB91C1C),
  'approved_waiting_on_response': ('Approved — Waiting', 0xFFFEF9C3, 0xFFA16207),
  'resolved': ('Resolved', 0xFFDCFCE7, 0xFF15803D),
};

const cannedTriggers = [
  ('parts_arrived', 'Parts Arrived'),
  ('job_ready', 'Job Ready for Pickup'),
  ('job_received', 'Job Received / Intake'),
  ('custom', 'Custom / Manual'),
];
