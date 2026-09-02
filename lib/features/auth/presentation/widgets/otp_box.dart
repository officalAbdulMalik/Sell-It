import 'package:cell_it/configs/color/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class OtpBox extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;
  final int length;
  final ValueChanged<String>? onChanged;
  final bool autoFocus;

  const OtpBox({
    super.key,
    required this.controller,
    this.focusNode,
    this.length = 6,
    this.onChanged,
    this.autoFocus = true,
  });

  @override
  State<OtpBox> createState() => _OtpBoxState();
}

class _OtpBoxState extends State<OtpBox> {
  late FocusNode _focusNode;
  bool _isInternalFocusNode = false;

  @override
  void initState() {
    super.initState();
    if (widget.focusNode == null) {
      _focusNode = FocusNode();
      _isInternalFocusNode = true;
    } else {
      _focusNode = widget.focusNode!;
    }
    _focusNode.addListener(_onFocusChange);
    widget.controller.addListener(_onControllerChange);
  }

  @override
  void didUpdateWidget(covariant OtpBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusNode != oldWidget.focusNode) {
      if (_isInternalFocusNode) {
        _focusNode.removeListener(_onFocusChange);
        _focusNode.dispose();
      } else {
        oldWidget.focusNode?.removeListener(_onFocusChange);
      }
      if (widget.focusNode == null) {
        _focusNode = FocusNode();
        _isInternalFocusNode = true;
      } else {
        _focusNode = widget.focusNode!;
        _isInternalFocusNode = false;
      }
      _focusNode.addListener(_onFocusChange);
    }
    if (widget.controller != oldWidget.controller) {
      oldWidget.controller.removeListener(_onControllerChange);
      widget.controller.addListener(_onControllerChange);
    }
  }

  void _onFocusChange() {
    if (mounted) setState(() {});
  }

  void _onControllerChange() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    widget.controller.removeListener(_onControllerChange);
    if (_isInternalFocusNode) {
      _focusNode.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = widget.controller.text;
    final isFocused = _focusNode.hasFocus;

    return Stack(
      children: [
        // Invisible input field that receives all keyboard events and text changes
        SizedBox(
          width: double.infinity,
          height: 63.r,
          child: Opacity(
            opacity: 0.0,
            child: TextField(
              controller: widget.controller,
              focusNode: _focusNode,
              autofocus: widget.autoFocus,
              keyboardType: TextInputType.number,
              enableSuggestions: false,
              autocorrect: false,
              showCursor: false,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(widget.length),
              ],
              onChanged: (val) {
                widget.onChanged?.call(val);
              },
            ),
          ),
        ),
        // Visual Cells
        GestureDetector(
          onTap: () {
            _focusNode.requestFocus();
            widget.controller.selection = TextSelection.fromPosition(
              TextPosition(offset: widget.controller.text.length),
            );
          },
          behavior: HitTestBehavior.opaque,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(widget.length, (index) {
              final isCellFocused = isFocused &&
                  ((index == text.length) ||
                      (index == widget.length - 1 && text.length == widget.length));
              final hasChar = index < text.length;
              final char = hasChar ? text[index] : '';

              return Container(
                width: 48.r,
                height: 63.r,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.whiteColor,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: isCellFocused
                        ? AppColors.stepperTextColor
                        : const Color(0xFFE6E6E6),
                    width: isCellFocused ? 1.5 : 1.0,
                  ),
                ),
                child: Text(
                  hasChar ? char : '○',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: hasChar ? 16.sp : 10.sp,
                    fontWeight: hasChar ? FontWeight.w600 : FontWeight.normal,
                    color: hasChar
                        ? AppColors.titleTextColor
                        : AppColors.TextFieldHintColor,
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}
