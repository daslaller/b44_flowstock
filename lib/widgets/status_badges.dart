import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import 'ui/rx_widgets.dart';

class RepairStatusBadge extends StatelessWidget {
  const RepairStatusBadge({super.key, required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    final cfg = repairStatusConfig[status] ?? repairStatusConfig['intake']!;
    return RxBadge(
      label: cfg.label,
      bgColor: Color(cfg.bg.color),
      fgColor: Color(cfg.fg.color),
    );
  }
}

class POStatusBadge extends StatelessWidget {
  const POStatusBadge({super.key, required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    final cfg = poStatusConfig[status] ?? poStatusConfig['draft']!;
    return RxBadge(
      label: cfg.$1,
      bgColor: Color(cfg.$2),
      fgColor: Color(cfg.$3),
    );
  }
}

class PurchaseStatusBadge extends StatelessWidget {
  const PurchaseStatusBadge({super.key, required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    final cfg = purchaseStatusConfig[status] ??
        (status.isEmpty ? 'Unknown' : status, 0xFFF1F5F9, 0xFF334155);
    return RxBadge(
      label: cfg.$1,
      bgColor: Color(cfg.$2),
      fgColor: Color(cfg.$3),
    );
  }
}
