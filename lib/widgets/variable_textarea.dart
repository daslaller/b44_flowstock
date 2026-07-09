import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/app_constants.dart';
import '../theme/app_colors.dart';

class VariableTextarea extends StatefulWidget {
  const VariableTextarea({
    super.key,
    required this.value,
    required this.onChanged,
    required this.variables,
    this.onKeyDown,
    this.placeholder,
    this.rows = 4,
    this.className,
    this.id,
    this.controller,
    this.dropPosition = 'up',
    this.decoration,
  });

  final String value;
  final ValueChanged<String> onChanged;
  final void Function(KeyEvent)? onKeyDown;
  final List<TemplateVariable> variables;
  final String? placeholder;
  final int rows;
  final String? className;
  final String? id;
  final TextEditingController? controller;
  final String dropPosition;
  final InputDecoration? decoration;

  @override
  State<VariableTextarea> createState() => _VariableTextareaState();
}

class _VariableTextareaState extends State<VariableTextarea> {
  late TextEditingController _controller;
  bool _ownsController = false;
  bool _open = false;
  String _query = '';
  int? _start;
  int _active = 0;

  @override
  void initState() {
    super.initState();
    if (widget.controller != null) {
      _controller = widget.controller!;
    } else {
      _controller = TextEditingController(text: widget.value);
      _ownsController = true;
    }
  }

  @override
  void didUpdateWidget(VariableTextarea oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller == null && widget.value != _controller.text) {
      _controller.text = widget.value;
    }
  }

  @override
  void dispose() {
    if (_ownsController) _controller.dispose();
    super.dispose();
  }

  void _detect(String val, int cursor) {
    final upTo = val.substring(0, cursor.clamp(0, val.length));
    final match = RegExp(r'\{\{(\w*)$').firstMatch(upTo);
    if (match != null) {
      setState(() {
        _query = match.group(1) ?? '';
        _start = cursor - match.group(0)!.length;
        _open = true;
        _active = 0;
      });
    } else {
      setState(() => _open = false);
    }
  }

  void _handleChange(String val) {
    widget.onChanged(val);
    _detect(val, _controller.selection.baseOffset);
  }

  void _insertVar(String key) {
    if (_start == null) return;
    final before = widget.value.substring(0, _start!);
    final after = widget.value.substring(_start! + 2 + _query.length);
    final newVal = '$before{{$key}} $after';
    final newCursor = before.length + '{{$key}} '.length;
    setState(() => _open = false);
    _controller.value = TextEditingValue(
      text: newVal,
      selection: TextSelection.collapsed(offset: newCursor),
    );
    widget.onChanged(newVal);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.selection = TextSelection.collapsed(offset: newCursor);
      FocusScope.of(context).requestFocus();
    });
  }

  List<TemplateVariable> get _filtered => widget.variables
      .where((v) =>
          v.key.toLowerCase().contains(_query.toLowerCase()) ||
          v.label.toLowerCase().contains(_query.toLowerCase()))
      .toList();

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    if (_open && _filtered.isNotEmpty) {
      if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
        setState(() => _active = (_active + 1) % _filtered.length);
        return KeyEventResult.handled;
      }
      if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
        setState(() => _active = (_active - 1 + _filtered.length) % _filtered.length);
        return KeyEventResult.handled;
      }
      if ((event.logicalKey == LogicalKeyboardKey.enter || event.logicalKey == LogicalKeyboardKey.tab) &&
          !HardwareKeyboard.instance.isMetaPressed &&
          !HardwareKeyboard.instance.isControlPressed) {
        _insertVar(_filtered[_active].key);
        return KeyEventResult.handled;
      }
      if (event.logicalKey == LogicalKeyboardKey.escape) {
        setState(() => _open = false);
        return KeyEventResult.handled;
      }
    }
    widget.onKeyDown?.call(event);
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Focus(
          onKeyEvent: _handleKey,
          child: TextField(
            controller: _controller,
            onChanged: _handleChange,
            maxLines: widget.rows,
            decoration: widget.decoration ??
                InputDecoration(
                  hintText: widget.placeholder,
                  filled: true,
                  fillColor: AppColors.background,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppColors.radius),
                    borderSide: const BorderSide(color: AppColors.slate200),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppColors.radius),
                    borderSide: const BorderSide(color: AppColors.slate200),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppColors.radius),
                    borderSide: const BorderSide(color: AppColors.blue400),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
            style: const TextStyle(fontSize: 14),
          ),
        ),
        if (_open && _filtered.isNotEmpty)
          Positioned(
            left: 0,
            right: 0,
            bottom: widget.dropPosition == 'up' ? null : null,
            top: widget.dropPosition == 'down' ? null : null,
            child: widget.dropPosition == 'down'
                ? Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: _Dropdown(filtered: _filtered, active: _active, onSelect: _insertVar),
                  )
                : Transform.translate(
                    offset: Offset(0, -(widget.rows * 22.0 + 180)),
                    child: _Dropdown(filtered: _filtered, active: _active, onSelect: _insertVar),
                  ),
          ),
      ],
    );
  }
}

class _Dropdown extends StatelessWidget {
  const _Dropdown({required this.filtered, required this.active, required this.onSelect});
  final List<TemplateVariable> filtered;
  final int active;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 8,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 288,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.slate200),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: const BoxDecoration(
                color: AppColors.slate50,
                border: Border(bottom: BorderSide(color: AppColors.slate100)),
              ),
              child: const Text(
                'Insert variable',
                style: TextStyle(fontSize: 12, color: AppColors.slate500, fontWeight: FontWeight.w500),
              ),
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 176),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: filtered.length,
                itemBuilder: (context, i) {
                  final v = filtered[i];
                  final isActive = i == active;
                  return InkWell(
                    onTap: () => onSelect(v.key),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      color: isActive ? AppColors.blue50 : null,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(v.label, style: const TextStyle(fontSize: 14, color: AppColors.slate700)),
                          Text(
                            '{{${v.key}}}',
                            style: const TextStyle(fontSize: 12, fontFamily: 'monospace', color: AppColors.slate400),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
