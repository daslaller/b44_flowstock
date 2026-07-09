import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../models/models.dart';
import '../../theme/app_colors.dart';
import '../../widgets/ui/rx_widgets.dart';
import 'kanban_card.dart';

class KanbanColumn extends StatelessWidget {
  const KanbanColumn({
    super.key,
    required this.columnId,
    required this.title,
    required this.tickets,
    required this.onCardClick,
    required this.onAddCard,
    this.onDeleteCard,
    required this.headerColor,
    this.isLoading = false,
    this.onAcceptJob,
    this.draggingJobId,
  });

  final String columnId;
  final String title;
  final List<RepairJob> tickets;
  final ValueChanged<RepairJob> onCardClick;
  final VoidCallback onAddCard;
  final ValueChanged<String>? onDeleteCard;
  final Color headerColor;
  final bool isLoading;
  final void Function(RepairJob job)? onAcceptJob;
  final String? draggingJobId;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 224,
      constraints: const BoxConstraints(minWidth: 220),
      decoration: BoxDecoration(
        color: AppColors.slate100.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: headerColor,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.slate800)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${tickets.length}',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.slate600),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: DragTarget<RepairJob>(
              onWillAcceptWithDetails: (_) => true,
              onAcceptWithDetails: (details) => onAcceptJob?.call(details.data),
              builder: (context, candidate, rejected) {
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  color: candidate.isNotEmpty ? AppColors.blue100.withValues(alpha: 0.6) : Colors.transparent,
                  padding: const EdgeInsets.all(8),
                  child: isLoading
                      ? Column(
                          children: [
                            const RxSkeleton(width: double.infinity, height: 80),
                            const SizedBox(height: 8),
                            const RxSkeleton(width: double.infinity, height: 96),
                          ],
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          itemCount: tickets.length,
                          itemBuilder: (context, index) {
                            final ticket = tickets[index];
                            return LongPressDraggable<RepairJob>(
                              data: ticket,
                              feedback: Material(
                                color: Colors.transparent,
                                child: SizedBox(
                                  width: 200,
                                  child: Transform.scale(
                                    scale: 1.05,
                                    child: KanbanCard(
                                      job: ticket,
                                      onClick: () {},
                                      isDragging: true,
                                    ),
                                  ),
                                ),
                              ),
                              childWhenDragging: Opacity(
                                opacity: 0.4,
                                child: KanbanCard(
                                  job: ticket,
                                  onClick: () => onCardClick(ticket),
                                  onDelete: onDeleteCard,
                                ),
                              ),
                              child: KanbanCard(
                                job: ticket,
                                onClick: () => onCardClick(ticket),
                                onDelete: onDeleteCard,
                                isDragging: draggingJobId == ticket.id,
                              ),
                            );
                          },
                        ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.slate200)),
            ),
            child: InkWell(
              onTap: onAddCard,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(LucideIcons.plus, size: 14, color: AppColors.slate400),
                    SizedBox(width: 6),
                    Text('Add card', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.slate400)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
