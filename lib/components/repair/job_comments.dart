import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../constants/app_constants.dart';
import '../../models/models.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_colors.dart';
import '../../widgets/ui/rx_widgets.dart';
import '../../widgets/variable_textarea.dart';

class JobComments extends ConsumerStatefulWidget {
  const JobComments({super.key, required this.jobId});
  final String jobId;

  @override
  ConsumerState<JobComments> createState() => _JobCommentsState();
}

class _JobCommentsState extends ConsumerState<JobComments> {
  List<Comment> _comments = [];
  final _bodyCtrl = TextEditingController();
  bool _submitting = false;
  AppUser? _currentUser;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  @override
  void dispose() {
    _bodyCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadAll() async {
    final service = ref.read(entityServiceProvider);
    final results = await Future.wait([
      service.me(),
      service.filterComments({'job_id': widget.jobId}, 'created_date'),
    ]);
    setState(() {
      _currentUser = results[0] as AppUser;
      _comments = results[1] as List<Comment>;
    });
  }

  Future<void> _submit() async {
    if (_bodyCtrl.text.trim().isEmpty) return;
    setState(() => _submitting = true);
    final body = _bodyCtrl.text.trim();
    final taggedUsers = RegExp(r'@\[([^\]]+)\]\(user:([^)]+)\)').allMatches(body).map((m) => m.group(2)!).toList();
    final taggedInventory = RegExp(r'@\[([^\]]+)\]\(inv:([^)]+)\)').allMatches(body).map((m) => m.group(2)!).toList();
    await ref.read(entityServiceProvider).createComment({
      'job_id': widget.jobId,
      'body': body,
      'author_id': _currentUser?.id,
      'author_name': _currentUser?.fullName ?? _currentUser?.email ?? 'Unknown',
      'tagged_users': taggedUsers,
      'tagged_inventory': taggedInventory,
    });
    _bodyCtrl.clear();
    setState(() => _submitting = false);
    await _loadAll();
  }

  Future<void> _delete(String id) async {
    await ref.read(entityServiceProvider).deleteComment(id);
    setState(() => _comments = _comments.where((c) => c.id != id).toList());
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Icon(LucideIcons.messageSquare, size: 16, color: AppColors.blue500),
            const SizedBox(width: 8),
            Text('Comments (${_comments.length})', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          ],
        ),
        const SizedBox(height: 12),
        if (_comments.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(child: Text('No comments yet. Start the conversation!', style: TextStyle(color: AppColors.slate400, fontStyle: FontStyle.italic))),
          ),
        for (final c in _comments)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Avatar(name: c.authorName),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(c.authorName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                          const SizedBox(width: 8),
                          Text(DateFormat('MMM d, h:mm a').format(c.createdDate), style: const TextStyle(fontSize: 12, color: AppColors.slate400)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      _CommentBody(body: c.body),
                    ],
                  ),
                ),
                if (c.authorId == _currentUser?.id)
                  IconButton(
                    icon: const Icon(LucideIcons.trash2, size: 14, color: AppColors.slate300),
                    onPressed: () => _delete(c.id),
                  ),
              ],
            ),
          ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Avatar(name: _currentUser?.fullName ?? _currentUser?.email ?? '?'),
            const SizedBox(width: 12),
            Expanded(
              child: VariableTextarea(
                controller: _bodyCtrl,
                value: _bodyCtrl.text,
                onChanged: (v) => _bodyCtrl.text = v,
                variables: jobVariables,
                rows: 2,
                dropPosition: 'up',
                placeholder: 'Add a comment… use {{ for variables',
              ),
            ),
            const SizedBox(width: 8),
            RxButton(
              size: RxButtonSize.sm,
              onPressed: _submitting || _bodyCtrl.text.trim().isEmpty ? null : _submit,
              icon: const Icon(LucideIcons.send, size: 14, color: Colors.white),
            ),
          ],
        ),
      ],
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.name});
  final String name;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: const BoxDecoration(
        gradient: LinearGradient(colors: [AppColors.blue400, AppColors.purple500]),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(name.isNotEmpty ? name[0].toUpperCase() : '?', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
    );
  }
}

class _CommentBody extends StatelessWidget {
  const _CommentBody({required this.body});
  final String body;

  @override
  Widget build(BuildContext context) {
    final parts = body.split(RegExp(r'(@\[[^\]]+\]\([^)]+\))'));
    return Wrap(
      children: parts.map((part) {
        final userMatch = RegExp(r'^@\[([^\]]+)\]\(user:[^)]+\)$').firstMatch(part);
        final invMatch = RegExp(r'^@\[([^\]]+)\]\(inv:[^)]+\)$').firstMatch(part);
        if (userMatch != null) {
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 2),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            decoration: BoxDecoration(color: AppColors.blue100, borderRadius: BorderRadius.circular(4)),
            child: Text(userMatch.group(1)!, style: const TextStyle(fontSize: 12, color: AppColors.blue700)),
          );
        }
        if (invMatch != null) {
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 2),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            decoration: BoxDecoration(color: AppColors.emerald100, borderRadius: BorderRadius.circular(4)),
            child: Text(invMatch.group(1)!, style: const TextStyle(fontSize: 12, color: AppColors.green800)),
          );
        }
        return Text(part, style: const TextStyle(fontSize: 14, color: AppColors.slate700));
      }).toList(),
    );
  }
}
