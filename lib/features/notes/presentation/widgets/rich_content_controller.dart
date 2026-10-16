import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Formatter that automatically continues or terminates bullet, numbered, checklist,
/// and quote lists on Enter, matching Google Docs behavior.
class RichListTextInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return RichContentController.formatNewline(oldValue, newValue);
  }
}

/// Custom rich text editing controller that renders WYSIWYG formatted text
/// without showing raw markdown syntax tokens, supports multi-line list selection,
/// handles intelligent list continuation on Enter, and maintains full undo/redo history.
class RichContentController extends TextEditingController {
  final List<TextEditingValue> _undoStack = [];
  final List<TextEditingValue> _redoStack = [];
  static const int _maxHistory = 60;
  bool _isHistoryOperation = false;

  static const TextStyle _hiddenSyntaxStyle = TextStyle(
    fontSize: 0.0001,
    color: Colors.transparent,
    letterSpacing: 0,
    height: 0.0001,
  );

  /// Returns the human-readable text with markdown syntax delimiters,
  /// list prefixes, and heading symbols stripped away.
  static String getVisibleText(String content) {
    if (content.isEmpty) return '';

    final lines = content.split('\n');
    final strippedLines = <String>[];

    for (final line in lines) {
      String stripped = line;

      // Strip heading & block prefixes
      if (stripped.startsWith('### ')) {
        stripped = stripped.substring(4);
      } else if (stripped.startsWith('## ')) {
        stripped = stripped.substring(3);
      } else if (stripped.startsWith('# ')) {
        stripped = stripped.substring(2);
      } else if (stripped.startsWith('> ')) {
        stripped = stripped.substring(2);
      } else if (stripped.startsWith('- [ ] ') || stripped.startsWith('- [x] ') || stripped.startsWith('- [X] ')) {
        stripped = stripped.substring(6);
      } else if (stripped.startsWith('- ') || stripped.startsWith('* ') || stripped.startsWith('• ')) {
        stripped = stripped.substring(2);
      } else {
        final numMatch = RegExp(r'^\d+\.\s').firstMatch(stripped);
        if (numMatch != null) {
          stripped = stripped.substring(numMatch.group(0)!.length);
        }
      }

      // Strip images: ![alt](url) -> alt
      stripped = stripped.replaceAllMapped(RegExp(r'!\[(.*?)\]\(.*?\)'), (m) => m.group(1) ?? '');
      // Strip links: [label](url) -> label
      stripped = stripped.replaceAllMapped(RegExp(r'\[(.*?)\]\(.*?\)'), (m) => m.group(1) ?? '');

      // Strip inline formatting (multiple passes to handle nested formatting e.g. **<u>text</u>**)
      for (int i = 0; i < 3; i++) {
        stripped = stripped
            .replaceAllMapped(RegExp(r'\*\*(.*?)\*\*'), (m) => m.group(1) ?? '')
            .replaceAllMapped(RegExp(r'(?<!\*)\*(?!\*)(.*?)(?<!\*)\*(?!\*)'), (m) => m.group(1) ?? '')
            .replaceAllMapped(RegExp(r'<u>(.*?)</u>', caseSensitive: false), (m) => m.group(1) ?? '')
            .replaceAllMapped(RegExp(r'~~(.*?)~~'), (m) => m.group(1) ?? '')
            .replaceAllMapped(RegExp(r'==(.*?)=+'), (m) => m.group(1) ?? '');
      }

      strippedLines.add(stripped);
    }

    return strippedLines.join('\n');
  }

  /// Calculates visible character count, ensuring formatting delimiters
  /// do not falsely inflate the character count.
  static int getVisibleCharacterCount(String content) {
    return getVisibleText(content).length;
  }

  RichContentController({String? text}) : super(text: text) {
    if (text != null && text.isNotEmpty) {
      _undoStack.add(value);
    }
    addListener(_handleTextChanged);
  }

  void _handleTextChanged() {
    if (_isHistoryOperation) return;
    if (_undoStack.isEmpty || _undoStack.last.text != value.text) {
      _undoStack.add(value);
      if (_undoStack.length > _maxHistory) {
        _undoStack.removeAt(0);
      }
      _redoStack.clear();
    }
  }

  bool get canUndo => _undoStack.length > 1;
  bool get canRedo => _redoStack.isNotEmpty;

  void undo() {
    if (!canUndo) return;
    final current = _undoStack.removeLast();
    _redoStack.add(current);
    final previous = _undoStack.last;
    _isHistoryOperation = true;
    value = previous;
    _isHistoryOperation = false;
  }

  void redo() {
    if (!canRedo) return;
    final next = _redoStack.removeLast();
    _undoStack.add(next);
    _isHistoryOperation = true;
    value = next;
    _isHistoryOperation = false;
  }

  String get currentLine {
    final curText = text;
    final sel = selection;
    final pos = sel.isValid ? sel.baseOffset.clamp(0, curText.length) : 0;
    int start = curText.lastIndexOf('\n', pos > 0 ? pos - 1 : 0);
    start = start == -1 ? 0 : start + 1;
    int end = curText.indexOf('\n', pos);
    if (end == -1) end = curText.length;
    return curText.substring(start, end);
  }

  String get selectedText {
    if (!selection.isValid || selection.isCollapsed) return '';
    final start = selection.start.clamp(0, text.length);
    final end = selection.end.clamp(0, text.length);
    return text.substring(start, end);
  }

  bool isHeading(int level) {
    final prefix = level == 1 ? '# ' : level == 2 ? '## ' : '### ';
    return currentLine.startsWith(prefix);
  }

  bool get isQuote => currentLine.startsWith('> ');
  bool get isBulletList => currentLine.startsWith('- ') || currentLine.startsWith('* ') || currentLine.startsWith('• ');
  bool get isNumberedList => RegExp(r'^\d+\.\s').hasMatch(currentLine);
  bool get isChecklist => currentLine.startsWith('- [ ] ') || currentLine.startsWith('- [x] ');

  bool get isBold => _isSurroundedBy('**', '**');
  bool get isItalic => _isSurroundedBy('*', '*');
  bool get isUnderline => _isSurroundedBy('<u>', '</u>');
  bool get isStrikethrough => _isSurroundedBy('~~', '~~');
  bool get isHighlight => _isSurroundedBy('==', '==');

  bool _isSurroundedBy(String open, String close) {
    if (selection.isValid && !selection.isCollapsed) {
      final sel = selectedText;
      if (sel.startsWith(open) && sel.endsWith(close) && sel.length >= open.length + close.length) {
        return true;
      }
    }
    final line = currentLine;
    final curText = text;
    final pos = selection.isValid ? selection.baseOffset.clamp(0, curText.length) : 0;
    int lineStart = curText.lastIndexOf('\n', pos > 0 ? pos - 1 : 0);
    lineStart = lineStart == -1 ? 0 : lineStart + 1;
    final offsetInLine = pos - lineStart;

    final pattern = RegExp('${RegExp.escape(open)}(.+?)${RegExp.escape(close)}');
    for (final match in pattern.allMatches(line)) {
      if (offsetInLine >= match.start && offsetInLine <= match.end) {
        return true;
      }
    }
    return false;
  }

  void toggleHeading(int level) {
    final prefix = level == 1 ? '# ' : level == 2 ? '## ' : '### ';
    toggleLinePrefix(prefix);
  }

  void toggleBold() => toggleWrap('**', '**');
  void toggleItalic() => toggleWrap('*', '*');
  void toggleUnderline() => toggleWrap('<u>', '</u>');
  void toggleStrikethrough() => toggleWrap('~~', '~~');
  void toggleHighlight() => toggleWrap('==', '==');
  void toggleQuote() => toggleLinePrefix('> ');
  void toggleBulletList() => toggleLinePrefix('- ');
  void toggleNumberedList() => toggleLinePrefix('1. ');
  void toggleChecklist() => toggleLinePrefix('- [ ] ');

  /// Applies or toggles a line prefix (bullet, number, checklist, quote, header)
  /// across ALL lines spanning the current selection or cursor line.
  void toggleLinePrefix(String prefix) {
    final curText = text;
    final sel = selection;

    final selStart = sel.isValid ? sel.start.clamp(0, curText.length) : curText.length;
    final selEnd = sel.isValid ? sel.end.clamp(0, curText.length) : curText.length;

    // Find the boundary of the first selected line
    int blockStart = curText.lastIndexOf('\n', selStart > 0 ? selStart - 1 : 0);
    blockStart = blockStart == -1 ? 0 : blockStart + 1;

    // Find the boundary of the last selected line
    int blockEnd = curText.indexOf('\n', selEnd);
    if (blockEnd == -1) blockEnd = curText.length;
    if (selEnd > selStart && selEnd > blockStart && curText[selEnd - 1] == '\n') {
      blockEnd = selEnd - 1;
    }

    final blockText = curText.substring(blockStart, blockEnd);
    final rawLines = blockText.split('\n');

    final isNumbered = prefix == '1. ';
    final isBullet = prefix == '- ' || prefix == '* ' || prefix == '• ';
    final isCheck = prefix == '- [ ] ';

    // Check if ALL non-empty lines already have this prefix
    bool allHavePrefix = true;
    int nonEmptyCount = 0;
    for (final line in rawLines) {
      if (line.trim().isEmpty) continue;
      nonEmptyCount++;
      if (isNumbered) {
        if (!RegExp(r'^\d+\.\s').hasMatch(line)) {
          allHavePrefix = false;
          break;
        }
      } else if (isBullet) {
        if (!line.startsWith('- ') && !line.startsWith('* ') && !line.startsWith('• ')) {
          allHavePrefix = false;
          break;
        }
      } else if (isCheck) {
        if (!line.startsWith('- [ ] ') && !line.startsWith('- [x] ')) {
          allHavePrefix = false;
          break;
        }
      } else {
        if (!line.startsWith(prefix)) {
          allHavePrefix = false;
          break;
        }
      }
    }
    if (nonEmptyCount == 0) allHavePrefix = false;

    final List<String> updatedLines = [];
    int currentNum = 1;

    // If numbered, check if the line right before the block was numbered to continue sequence
    if (isNumbered && !allHavePrefix && blockStart > 0) {
      int prevLineStart = curText.lastIndexOf('\n', blockStart - 2);
      prevLineStart = prevLineStart == -1 ? 0 : prevLineStart + 1;
      final prevLine = curText.substring(prevLineStart, blockStart - 1);
      final m = RegExp(r'^(\d+)\.\s').firstMatch(prevLine);
      if (m != null) {
        currentNum = int.parse(m.group(1)!) + 1;
      }
    }

    for (final line in rawLines) {
      if (allHavePrefix) {
        // Toggle OFF: remove the prefix
        final existing = _extractKnownPrefix(line);
        if (existing != null) {
          updatedLines.add(line.substring(existing.length));
        } else {
          updatedLines.add(line);
        }
      } else {
        // Toggle ON: remove any different existing prefix and prepend target
        final existing = _extractKnownPrefix(line);
        final content = existing != null ? line.substring(existing.length) : line;
        if (isNumbered) {
          updatedLines.add('$currentNum. $content');
          currentNum++;
        } else {
          updatedLines.add('$prefix$content');
        }
      }
    }

    final newBlock = updatedLines.join('\n');
    final newFullText = curText.substring(0, blockStart) + newBlock + curText.substring(blockEnd);

    _recordSnapshot();

    if (sel.isCollapsed) {
      final delta = newBlock.length - blockText.length;
      final newPos = (selStart + delta).clamp(0, newFullText.length);
      value = TextEditingValue(
        text: newFullText,
        selection: TextSelection.collapsed(offset: newPos),
      );
    } else {
      value = TextEditingValue(
        text: newFullText,
        selection: TextSelection(
          baseOffset: blockStart,
          extentOffset: blockStart + newBlock.length,
        ),
      );
    }
  }

  static String? _extractKnownPrefix(String line) {
    if (line.startsWith('- [ ] ')) return '- [ ] ';
    if (line.startsWith('- [x] ')) return '- [x] ';
    if (line.startsWith('### ')) return '### ';
    if (line.startsWith('## ')) return '## ';
    if (line.startsWith('# ')) return '# ';
    if (line.startsWith('> ')) return '> ';
    if (line.startsWith('- ')) return '- ';
    if (line.startsWith('* ')) return '* ';
    if (line.startsWith('• ')) return '• ';
    final numMatch = RegExp(r'^\d+\.\s').firstMatch(line);
    if (numMatch != null) return numMatch.group(0);
    return null;
  }

  void toggleWrap(String open, String close) {
    final curText = text;
    final sel = selection;

    if (!sel.isValid || sel.isCollapsed) {
      final pos = sel.isValid ? sel.baseOffset.clamp(0, curText.length) : curText.length;
      final newFullText = curText.substring(0, pos) + open + close + curText.substring(pos);
      _recordSnapshot();
      value = TextEditingValue(
        text: newFullText,
        selection: TextSelection.collapsed(offset: pos + open.length),
      );
      return;
    }

    final start = sel.start.clamp(0, curText.length);
    final end = sel.end.clamp(0, curText.length);
    final selected = curText.substring(start, end);

    if (selected.startsWith(open) && selected.endsWith(close) && selected.length >= open.length + close.length) {
      // Unwrap selection
      final unwrapped = selected.substring(open.length, selected.length - close.length);
      final newFullText = curText.substring(0, start) + unwrapped + curText.substring(end);
      _recordSnapshot();
      value = TextEditingValue(
        text: newFullText,
        selection: TextSelection(baseOffset: start, extentOffset: start + unwrapped.length),
      );
    } else if (start >= open.length && end + close.length <= curText.length &&
        curText.substring(start - open.length, start) == open &&
        curText.substring(end, end + close.length) == close) {
      // Unwrap from boundaries
      final newFullText = curText.substring(0, start - open.length) + selected + curText.substring(end + close.length);
      _recordSnapshot();
      value = TextEditingValue(
        text: newFullText,
        selection: TextSelection(baseOffset: start - open.length, extentOffset: start - open.length + selected.length),
      );
    } else {
      // Wrap selection
      final wrapped = '$open$selected$close';
      final newFullText = curText.substring(0, start) + wrapped + curText.substring(end);
      _recordSnapshot();
      value = TextEditingValue(
        text: newFullText,
        selection: TextSelection(baseOffset: start, extentOffset: start + wrapped.length),
      );
    }
  }

  void insertLink(String label, String url) {
    final linkMarkdown = '[$label]($url)';
    _insertTextAtSelection(linkMarkdown);
  }

  void insertImage(String alt, String url) {
    final imageMarkdown = '\n![$alt]($url)\n';
    _insertTextAtSelection(imageMarkdown);
  }

  void insertImages(List<String> paths) {
    if (paths.isEmpty) return;
    final buffer = StringBuffer();
    for (final path in paths) {
      final name = path.split(RegExp(r'[/\\]')).last;
      buffer.write('\n![$name]($path)\n');
    }
    _insertTextAtSelection(buffer.toString());
  }

  void _insertTextAtSelection(String insertText) {
    final curText = text;
    final sel = selection;
    final start = sel.isValid ? sel.start.clamp(0, curText.length) : curText.length;
    final end = sel.isValid ? sel.end.clamp(0, curText.length) : curText.length;

    final newFullText = curText.substring(0, start) + insertText + curText.substring(end);
    final newCursor = start + insertText.length;

    _recordSnapshot();
    value = TextEditingValue(
      text: newFullText,
      selection: TextSelection.collapsed(offset: newCursor),
    );
  }

  /// Handles newline insertion on Enter and prefix backspace matching Google Docs behavior.
  static TextEditingValue formatNewline(TextEditingValue oldValue, TextEditingValue newValue) {
    // 1. Backspace on an empty prefix removes the prefix completely
    if (oldValue.text.length > newValue.text.length && oldValue.selection.isCollapsed) {
      final oldPos = oldValue.selection.baseOffset;
      if (oldPos > 0) {
        int lineStart = oldValue.text.lastIndexOf('\n', oldPos - 1);
        lineStart = lineStart == -1 ? 0 : lineStart + 1;
        int lineEnd = oldValue.text.indexOf('\n', oldPos);
        if (lineEnd == -1) lineEnd = oldValue.text.length;
        final oldLine = oldValue.text.substring(lineStart, lineEnd);

        final emptyPrefixes = ['- [ ] ', '- [x] ', '- ', '* ', '• ', '> '];
        for (final p in emptyPrefixes) {
          if (oldLine == p && oldPos == lineStart + p.length) {
            final updatedText = oldValue.text.substring(0, lineStart) + oldValue.text.substring(lineEnd);
            return TextEditingValue(
              text: updatedText,
              selection: TextSelection.collapsed(offset: lineStart),
            );
          }
        }
        if (RegExp(r'^\d+\.\s$').hasMatch(oldLine) && oldPos == lineStart + oldLine.length) {
          final updatedText = oldValue.text.substring(0, lineStart) + oldValue.text.substring(lineEnd);
          return TextEditingValue(
            text: updatedText,
            selection: TextSelection.collapsed(offset: lineStart),
          );
        }
      }
    }

    // 2. Enter / newline insertion: automatically continue or terminate lists
    if (newValue.text.length > oldValue.text.length && newValue.selection.isCollapsed) {
      final newPos = newValue.selection.baseOffset;
      if (newPos > 0 && newValue.text[newPos - 1] == '\n') {
        final newlineIndex = newPos - 1;

        int prevLineStart = newValue.text.lastIndexOf('\n', newlineIndex > 0 ? newlineIndex - 1 : 0);
        prevLineStart = prevLineStart == -1 ? 0 : prevLineStart + 1;
        final prevLine = newValue.text.substring(prevLineStart, newlineIndex);

        // Checklist
        if (prevLine.startsWith('- [ ] ') || prevLine.startsWith('- [x] ')) {
          if (prevLine.trim() == '- [ ]' || prevLine.trim() == '- [x]') {
            // Empty checklist item: exit list
            final before = newValue.text.substring(0, prevLineStart);
            final after = newValue.text.substring(newlineIndex + 1);
            return TextEditingValue(
              text: before + after,
              selection: TextSelection.collapsed(offset: prevLineStart),
            );
          } else {
            const nextPrefix = '- [ ] ';
            final before = newValue.text.substring(0, newlineIndex + 1);
            final after = newValue.text.substring(newlineIndex + 1);
            return TextEditingValue(
              text: before + nextPrefix + after,
              selection: TextSelection.collapsed(offset: newlineIndex + 1 + nextPrefix.length),
            );
          }
        }

        // Bullet list
        if (prevLine.startsWith('- ') || prevLine.startsWith('* ') || prevLine.startsWith('• ')) {
          if (prevLine.trim() == '-' || prevLine.trim() == '*' || prevLine.trim() == '•') {
            // Empty bullet item: exit list
            final before = newValue.text.substring(0, prevLineStart);
            final after = newValue.text.substring(newlineIndex + 1);
            return TextEditingValue(
              text: before + after,
              selection: TextSelection.collapsed(offset: prevLineStart),
            );
          } else {
            const nextPrefix = '- ';
            final before = newValue.text.substring(0, newlineIndex + 1);
            final after = newValue.text.substring(newlineIndex + 1);
            return TextEditingValue(
              text: before + nextPrefix + after,
              selection: TextSelection.collapsed(offset: newlineIndex + 1 + nextPrefix.length),
            );
          }
        }

        // Numbered list
        final numMatch = RegExp(r'^(\d+)\.\s').firstMatch(prevLine);
        if (numMatch != null) {
          final numStr = numMatch.group(1)!;
          if (prevLine.trim() == '$numStr.') {
            // Empty numbered item: exit list
            final before = newValue.text.substring(0, prevLineStart);
            final after = newValue.text.substring(newlineIndex + 1);
            return TextEditingValue(
              text: before + after,
              selection: TextSelection.collapsed(offset: prevLineStart),
            );
          } else {
            final currentNum = int.parse(numStr);
            final nextPrefix = '${currentNum + 1}. ';
            final before = newValue.text.substring(0, newlineIndex + 1);
            final after = newValue.text.substring(newlineIndex + 1);
            return TextEditingValue(
              text: before + nextPrefix + after,
              selection: TextSelection.collapsed(offset: newlineIndex + 1 + nextPrefix.length),
            );
          }
        }

        // Quote
        if (prevLine.startsWith('> ')) {
          if (prevLine.trim() == '>') {
            // Empty quote: exit quote
            final before = newValue.text.substring(0, prevLineStart);
            final after = newValue.text.substring(newlineIndex + 1);
            return TextEditingValue(
              text: before + after,
              selection: TextSelection.collapsed(offset: prevLineStart),
            );
          } else {
            const nextPrefix = '> ';
            final before = newValue.text.substring(0, newlineIndex + 1);
            final after = newValue.text.substring(newlineIndex + 1);
            return TextEditingValue(
              text: before + nextPrefix + after,
              selection: TextSelection.collapsed(offset: newlineIndex + 1 + nextPrefix.length),
            );
          }
        }
      }
    }

    return newValue;
  }

  /// Programmatic helper to trigger Enter/newline handling.
  void handleNewline() {
    final curText = text;
    final sel = selection;
    final pos = sel.isValid ? sel.baseOffset.clamp(0, curText.length) : curText.length;
    final simulatedOld = value;
    final simulatedNew = TextEditingValue(
      text: '${curText.substring(0, pos)}\n${curText.substring(pos)}',
      selection: TextSelection.collapsed(offset: pos + 1),
    );
    _recordSnapshot();
    value = formatNewline(simulatedOld, simulatedNew);
  }

  void _recordSnapshot() {
    if (_undoStack.isEmpty || _undoStack.last.text != value.text) {
      _undoStack.add(value);
      if (_undoStack.length > _maxHistory) {
        _undoStack.removeAt(0);
      }
      _redoStack.clear();
    }
  }

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final baseStyle = style ?? theme.textTheme.bodyLarge ?? const TextStyle();

    final lines = text.split('\n');
    final List<TextSpan> lineSpans = [];

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];
      final isLast = i == lines.length - 1;

      String contentLine = line;
      TextStyle lineStyle = baseStyle;

      if (line.startsWith('# ')) {
        lineStyle = baseStyle.copyWith(
          fontSize: (baseStyle.fontSize ?? 16.0) * 1.5,
          fontWeight: FontWeight.bold,
          height: 1.3,
        );
        lineSpans.add(const TextSpan(text: '# ', style: _hiddenSyntaxStyle));
        contentLine = line.substring(2);
      } else if (line.startsWith('## ')) {
        lineStyle = baseStyle.copyWith(
          fontSize: (baseStyle.fontSize ?? 16.0) * 1.3,
          fontWeight: FontWeight.bold,
          height: 1.3,
        );
        lineSpans.add(const TextSpan(text: '## ', style: _hiddenSyntaxStyle));
        contentLine = line.substring(3);
      } else if (line.startsWith('### ')) {
        lineStyle = baseStyle.copyWith(
          fontSize: (baseStyle.fontSize ?? 16.0) * 1.15,
          fontWeight: FontWeight.w700,
          height: 1.3,
        );
        lineSpans.add(const TextSpan(text: '### ', style: _hiddenSyntaxStyle));
        contentLine = line.substring(4);
      } else if (line.startsWith('> ')) {
        lineStyle = baseStyle.copyWith(
          fontStyle: FontStyle.italic,
          color: baseStyle.color?.withValues(alpha: 0.75) ?? colorScheme.onSurfaceVariant,
        );
        lineSpans.add(TextSpan(
          text: '▎',
          style: lineStyle.copyWith(color: colorScheme.primary, fontWeight: FontWeight.bold),
        ));
        lineSpans.add(TextSpan(text: ' ', style: lineStyle));
        contentLine = line.substring(2);
      } else if (line.startsWith('- [ ] ') || line.startsWith('- [x] ')) {
        final isChecked = line.startsWith('- [x] ');
        lineSpans.add(TextSpan(
          text: isChecked ? '☑' : '☐',
          style: lineStyle.copyWith(
            color: isChecked ? colorScheme.primary : colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.bold,
          ),
        ));
        lineSpans.add(TextSpan(text: ' ', style: lineStyle));
        lineSpans.add(TextSpan(
          text: line.substring(2, 6),
          style: _hiddenSyntaxStyle,
        ));
        contentLine = line.substring(6);
        if (isChecked) {
          lineStyle = lineStyle.copyWith(
            decoration: TextDecoration.lineThrough,
            color: baseStyle.color?.withValues(alpha: 0.6) ?? colorScheme.onSurfaceVariant,
          );
        }
      } else if (line.startsWith('- ') || line.startsWith('* ') || line.startsWith('• ')) {
        lineSpans.add(TextSpan(
          text: '•',
          style: lineStyle.copyWith(
            color: colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ));
        lineSpans.add(TextSpan(text: ' ', style: lineStyle));
        contentLine = line.substring(2);
      } else {
        final numMatch = RegExp(r'^(\d+\.\s)').firstMatch(line);
        if (numMatch != null) {
          final prefixText = numMatch.group(1)!;
          lineSpans.add(TextSpan(
            text: prefixText,
            style: lineStyle.copyWith(
              color: colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ));
          contentLine = line.substring(prefixText.length);
        }
      }

      final inlineSpans = _parseInlineSpans(contentLine, lineStyle, colorScheme);
      lineSpans.addAll(inlineSpans);

      if (!isLast) {
        lineSpans.add(const TextSpan(text: '\n'));
      }
    }

    return TextSpan(style: baseStyle, children: lineSpans);
  }

  static final RegExp _inlinePattern = RegExp(
    r'(\*\*(.+?)\*\*)|'             // 1, 2: Bold
    r'(\*(.+?)\*)|'                 // 3, 4: Italic
    r'(<u>(.+?)</u>)|'              // 5, 6: Underline
    r'(~~(.+?)~~)|'                 // 7, 8: Strikethrough
    r'(==(.+?)==)|'                 // 9, 10: Highlight
    r'(!\[(.*?)\]\((.*?)\))|'       // 11, 12, 13: Image
    r'(\[(.*?)\]\((.*?)\))',        // 14, 15, 16: Link
  );

  List<TextSpan> _parseInlineSpans(String line, TextStyle lineStyle, ColorScheme colorScheme) {
    if (line.isEmpty) return [TextSpan(text: '', style: lineStyle)];

    final List<TextSpan> spans = [];
    int currentIndex = 0;

    for (final match in _inlinePattern.allMatches(line)) {
      if (match.start > currentIndex) {
        spans.add(TextSpan(
          text: line.substring(currentIndex, match.start),
          style: lineStyle,
        ));
      }

      if (match.group(1) != null) {
        // Bold: hide ** delimiters, render styled content
        final content = match.group(2)!;
        spans.add(const TextSpan(text: '**', style: _hiddenSyntaxStyle));
        spans.addAll(_parseInlineSpans(content, lineStyle.copyWith(fontWeight: FontWeight.bold), colorScheme));
        spans.add(const TextSpan(text: '**', style: _hiddenSyntaxStyle));
      } else if (match.group(3) != null) {
        // Italic: hide * delimiters, render styled content
        final content = match.group(4)!;
        spans.add(const TextSpan(text: '*', style: _hiddenSyntaxStyle));
        spans.addAll(_parseInlineSpans(content, lineStyle.copyWith(fontStyle: FontStyle.italic), colorScheme));
        spans.add(const TextSpan(text: '*', style: _hiddenSyntaxStyle));
      } else if (match.group(5) != null) {
        // Underline: hide <u> and </u>, render styled content
        final content = match.group(6)!;
        spans.add(const TextSpan(text: '<u>', style: _hiddenSyntaxStyle));
        spans.addAll(_parseInlineSpans(content, lineStyle.copyWith(decoration: TextDecoration.underline), colorScheme));
        spans.add(const TextSpan(text: '</u>', style: _hiddenSyntaxStyle));
      } else if (match.group(7) != null) {
        // Strikethrough: hide ~~, render styled content
        final content = match.group(8)!;
        spans.add(const TextSpan(text: '~~', style: _hiddenSyntaxStyle));
        spans.addAll(_parseInlineSpans(content, lineStyle.copyWith(decoration: TextDecoration.lineThrough), colorScheme));
        spans.add(const TextSpan(text: '~~', style: _hiddenSyntaxStyle));
      } else if (match.group(9) != null) {
        // Highlight: hide ==, render highlighted content
        final content = match.group(10)!;
        spans.add(const TextSpan(text: '==', style: _hiddenSyntaxStyle));
        spans.addAll(_parseInlineSpans(
          content,
          lineStyle.copyWith(backgroundColor: Colors.amber.withValues(alpha: 0.35)),
          colorScheme,
        ));
        spans.add(const TextSpan(text: '==', style: _hiddenSyntaxStyle));
      } else if (match.group(11) != null) {
        // Image: ![alt](url) -> hide ![ and ](url), render alt text
        final alt = match.group(12) ?? '';
        final url = match.group(13) ?? '';
        spans.add(const TextSpan(text: '![', style: _hiddenSyntaxStyle));
        spans.add(TextSpan(
          text: alt,
          style: lineStyle.copyWith(
            color: colorScheme.tertiary,
            fontStyle: FontStyle.italic,
            fontWeight: FontWeight.w600,
          ),
        ));
        spans.add(TextSpan(text: ']($url)', style: _hiddenSyntaxStyle));
      } else if (match.group(14) != null) {
        // Link: [label](url) -> hide [ and ](url), render label with link style
        final label = match.group(15) ?? '';
        final url = match.group(16) ?? '';
        spans.add(const TextSpan(text: '[', style: _hiddenSyntaxStyle));
        spans.add(TextSpan(
          text: label,
          style: lineStyle.copyWith(
            color: colorScheme.primary,
            decoration: TextDecoration.underline,
          ),
        ));
        spans.add(TextSpan(text: ']($url)', style: _hiddenSyntaxStyle));
      } else {
        spans.add(TextSpan(text: match.group(0)!, style: lineStyle));
      }

      currentIndex = match.end;
    }

    if (currentIndex < line.length) {
      spans.add(TextSpan(
        text: line.substring(currentIndex),
        style: lineStyle,
      ));
    }

    return spans;
  }
}
