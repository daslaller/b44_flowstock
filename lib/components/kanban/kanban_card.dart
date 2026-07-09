import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../models/models.dart';
import '../../theme/app_colors.dart';
import '../../widgets/ui/rx_widgets.dart';

const _priorityBorder = {
  'low': AppColors.green500,
  'medium': AppColors.yellow500,
  'high': AppColors.orange500,
  'urgent': AppColors.red500,
};

const _deviceColors = {
  'phone': (AppColors.blue100, AppColors.blue700),
  'laptop': (Color(0xFFE0E7FF), AppColors.indigo700),
  'tablet': (Color(0xFFF3E8FF), AppColors.purple700),
  'desktop': (AppColors.green100, AppColors.green700),
};

class KanbanCard extends StatelessWidget {
  const KanbanCard({
    super.key,
    required this.job,
    required this.onClick,
    this.onDelete,
    this.isDragging = false,
  });

  final RepairJob job;
  final VoidCallback onClick;
  final ValueChanged<String>? onDelete;
  final bool isDragging;

  @override
  Widget build(BuildContext context) {
    final border = _priorityBorder[job.priority] ?? AppColors.slate300;
    final lineItemCount = job.lineItems.length;
    final deviceKey = job.deviceType.toLowerCase();
    final deviceColor = _deviceColors[deviceKey] ?? (AppColors.slate100, AppColors.slate600);

    return Material(
      color: Colors.white,
      elevation: isDragging ? 8 : 1,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onClick,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border(left: BorderSide(color: border, width: 4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      job.title,
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.slate800),
                    ),
                  ),
                  if (onDelete != null)
                    IconButton(
                      onPressed: () => onDelete!(job.id),
                      icon: const Icon(LucideIcons.trash2, size: 14, color: AppColors.slate300),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                ],
              ),
              if (job.customerName.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(job.customerName, style: const TextStyle(fontSize: 12, color: AppColors.slate500)),
                ),
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: [
                  if (job.deviceType.isNotEmpty)
                    RxBadge(
                      label: job.deviceType,
                      bgColor: deviceColor.$1,
                      fgColor: deviceColor.$2,
                    ),
                  for (final tag in job.tags)
                    RxBadge(label: tag, bgColor: AppColors.muted, fgColor: AppColors.foreground),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      if (lineItemCount > 0) ...[
                        const Icon(LucideIcons.package, size: 12, color: AppColors.slate400),
                        const SizedBox(width: 2),
                        Text('$lineItemCount', style: const TextStyle(fontSize: 12, color: AppColors.slate400)),
                        const SizedBox(width: 8),
                      ],
                      if (job.estimatedDurationMinutes > 0)
                        Text('${job.estimatedDurationMinutes}m', style: const TextStyle(fontSize: 12, color: AppColors.slate400)),
                    ],
                  ),
                  Row(
                    children: [
                      _PriorityIcon(priority: job.priority),
                      if (job.assignee.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        Container(
                          width: 20,
                          height: 20,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(colors: [AppColors.blue400, AppColors.purple500]),
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            job.assignee[0].toUpperCase(),
                            style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PriorityIcon extends StatelessWidget {
  const _PriorityIcon({required this.priority});
  final String priority;

  @override
  Widget build(BuildContext context) {
    return switch (priority) {
      'low' => const Icon(LucideIcons.arrowDown, size: 14, color: AppColors.green500),
      'medium' => const Icon(LucideIcons.minus, size: 14, color: AppColors.yellow500),
      'high' => const Icon(LucideIcons.arrowUp, size: 14, color: AppColors.orange500),
      'urgent' => const Icon(LucideIcons.chevronsUp, size: 14, color: AppColors.red500),
      _ => const Icon(LucideIcons.minus, size: 14, color: AppColors.slate400),
    };
  }
}
