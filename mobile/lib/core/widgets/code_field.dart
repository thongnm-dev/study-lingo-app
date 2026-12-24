import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Entry for a 6-digit code, one box per digit. A single invisible text field
/// lies over the boxes, so pasting and one-time-code autofill work as usual.
class CodeField extends StatefulWidget {
  const CodeField({
    super.key,
    required this.label,
    required this.onChanged,
    this.onSubmitted,
    this.readOnly = false,
    this.hasError = false,
  });

  static const length = 6;

  final String label;
  final ValueChanged<String> onChanged;
  final VoidCallback? onSubmitted;
  final bool readOnly;
  final bool hasError;

  @override
  State<CodeField> createState() => _CodeFieldState();
}

class _CodeFieldState extends State<CodeField> {
  final _code = TextEditingController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _code.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: MediaQuery.textScalerOf(context).scale(32) + 24,
    child: Stack(
      children: [
        ExcludeSemantics(
          child: ListenableBuilder(
            listenable: Listenable.merge([_code, _focus]),
            builder: (context, _) => Row(
              children: [
                for (var i = 0; i < CodeField.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(child: _box(context, i)),
                ],
              ],
            ),
          ),
        ),
        Positioned.fill(
          child: Semantics(
            label: widget.label,
            child: TextSelectionTheme(
              // The handle would point at the invisible text.
              data: const TextSelectionThemeData(
                selectionHandleColor: Colors.transparent,
              ),
              child: TextField(
                controller: _code,
                focusNode: _focus,
                autofocus: true,
                expands: true,
                maxLines: null,
                readOnly: widget.readOnly,
                showCursor: false,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.oneTimeCode],
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(CodeField.length),
                ],
                style: const TextStyle(color: Colors.transparent),
                decoration: const InputDecoration(
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
                // Digits are always typed and deleted at the end.
                onTap: () => _code.selection = TextSelection.collapsed(
                  offset: _code.text.length,
                ),
                onChanged: widget.onChanged,
                onSubmitted: (_) => widget.onSubmitted?.call(),
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _box(BuildContext context, int i) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final code = _code.text;
    final next = _focus.hasFocus && i == code.length;
    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: widget.hasError
              ? scheme.error
              : next
              ? scheme.primary
              : scheme.outline,
          width: next ? 2 : 1,
        ),
      ),
      child: Text(
        i < code.length ? code[i] : '',
        style: theme.textTheme.headlineSmall,
      ),
    );
  }
}
