import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';

class InlineEditField extends StatefulWidget {
  const InlineEditField({
    super.key,
    this.value,
    required this.onSave,
    this.type = 'text',
    this.placeholder = '—',
    this.display,
    this.className,
    this.multiline = false,
  });

  final dynamic value;
  final ValueChanged<dynamic> onSave;
  final String type;
  final String placeholder;
  final Widget Function(dynamic value)? display;
  final String? className;
  final bool multiline;

  @override
  State<InlineEditField> createState() => _InlineEditFieldState();
}

class _InlineEditFieldState extends State<InlineEditField> {
  bool _editing = false;
  late TextEditingController _controller;
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: _stringValue(widget.value));
    _focusNode.addListener(() {
      if (!_focusNode.hasFocus && _editing && !widget.multiline) {
        _commit();
      }
    });
  }

  @override
  void didUpdateWidget(InlineEditField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_editing) {
      _controller.text = _stringValue(widget.value);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  String _stringValue(dynamic v) => v?.toString() ?? '';

  void _startEditing() {
    setState(() {
      _editing = true;
      _controller.text = _stringValue(widget.value);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  void _commit() {
    setState(() => _editing = false);
    final draft = _controller.text;
    if (draft != _stringValue(widget.value)) {
      if (widget.type == 'number') {
        widget.onSave(int.tryParse(draft) ?? 0);
      } else {
        widget.onSave(draft);
      }
    }
  }

  void _cancel() {
    _controller.text = _stringValue(widget.value);
    setState(() => _editing = false);
  }

  TextInputType get _keyboardType {
    if (widget.type == 'number') return TextInputType.number;
    if (widget.type == 'datetime-local') return TextInputType.datetime;
    return TextInputType.text;
  }

  @override
  Widget build(BuildContext context) {
    if (_editing) {
      if (widget.multiline) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _controller,
              focusNode: _focusNode,
              maxLines: 3,
              style: const TextStyle(fontSize: 14),
              decoration: InputDecoration(
                filled: true,
                fillColor: AppColors.background,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppColors.radius)),
              ),
              onSubmitted: (_) => _commit(),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                IconButton(
                  onPressed: _commit,
                  icon: const Icon(LucideIcons.check, size: 16, color: AppColors.blue600),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                IconButton(
                  onPressed: _cancel,
                  icon: const Icon(LucideIcons.x, size: 16, color: AppColors.slate400),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ],
        );
      }

      return SizedBox(
        height: 32,
        child: TextField(
          controller: _controller,
          focusNode: _focusNode,
          keyboardType: _keyboardType,
          style: const TextStyle(fontSize: 14),
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.background,
            contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppColors.radius)),
          ),
          onSubmitted: (_) => _commit(),
        ),
      );
    }

    final displayChild = widget.display != null
        ? widget.display!(widget.value)
        : (widget.value != null && widget.value.toString().isNotEmpty)
            ? Text(
                widget.value.toString(),
                style: const TextStyle(fontSize: 14, color: AppColors.foreground),
              )
            : Text(
                widget.placeholder,
                style: const TextStyle(fontSize: 14, color: AppColors.slate400, fontStyle: FontStyle.italic),
              );

    return GestureDetector(
      onTap: _startEditing,
      child: MouseRegion(
        cursor: SystemMouseCursors.text,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
          ),
          child: displayChild,
        ),
      ),
    );
  }
}
