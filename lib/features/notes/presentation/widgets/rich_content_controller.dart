import 'package:flutter/material.dart';

/// Custom rich text editing controller that dynamically styles markdown-like syntax
/// (H1, H2, H3, bold, italic, underline, strikethrough, highlight, quote, link, image)
/// and provides robust undo/redo history management.
class RichContentController extends TextEditingController {
  final List<TextEditingValue> _undoStack = [];
  final List<TextEditingValue> _redoStack = [];
  static const int _maxHistory = 60;
  bool _isHistoryOperation = false;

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
  bool get isBulletList => currentLine.startsWith('- ') || currentLine.startsWith('* ');
  bool get isNumberedList => RegExp(r'^\d+\. ').hasMatch(currentLine);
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

  void toggleLinePrefix(String prefix) {
    final curText = text;
    final sel = selection;
    final pos = sel.isValid ? sel.baseOffset.clamp(0, curText.length) : curText.length;

    int lineStart = curText.lastIndexOf('\n', pos > 0 ? pos - 1 : 0);
    lineStart = lineStart == -1 ? 0 : lineStart + 1;

    int lineEnd = curText.indexOf('\n', pos);
    if (lineEnd == -1) lineEnd = curText.length;

    final currentLineText = curText.substring(lineStart, lineEnd);
    String newLine;
    int cursorDelta = 0;

    final knownPrefixes = ['### ', '## ', '# ', '> ', '- [ ] ', '- [x] ', '- ', '1. '];
    String? existing;
    for (final p in knownPrefixes) {
      if (currentLineText.startsWith(p)) {
        existing = p;
        break;
      }
    }

    if (existing == prefix) {
      // Toggle off
      newLine = currentLineText.substring(prefix.length);
      cursorDelta = -prefix.length;
    } else if (existing != null && (prefix.startsWith('#') || prefix.startsWith('>')) && (existing.startsWith('#') || existing.startsWith('>'))) {
      // Switch header/quote level
      newLine = prefix + currentLineText.substring(existing.length);
      cursorDelta = prefix.length - existing.length;
    } else {
      // Prepend prefix
      newLine = prefix + currentLineText;
      cursorDelta = prefix.length;
    }

    final newFullText = curText.substring(0, lineStart) + newLine + curText.substring(lineEnd);
    final newCursor = (pos + cursorDelta).clamp(0, newFullText.length);

    _recordSnapshot();
    value = TextEditingValue(
      text: newFullText,
      selection: TextSelection.collapsed(offset: newCursor),
    );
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

      TextStyle lineStyle = baseStyle;

      if (line.startsWith('# ')) {
        lineStyle = baseStyle.copyWith(
          fontSize: (baseStyle.fontSize ?? 16.0) * 1.5,
          fontWeight: FontWeight.bold,
          height: 1.3,
        );
      } else if (line.startsWith('## ')) {
        lineStyle = baseStyle.copyWith(
          fontSize: (baseStyle.fontSize ?? 16.0) * 1.3,
          fontWeight: FontWeight.bold,
          height: 1.3,
        );
      } else if (line.startsWith('### ')) {
        lineStyle = baseStyle.copyWith(
          fontSize: (baseStyle.fontSize ?? 16.0) * 1.15,
          fontWeight: FontWeight.w700,
          height: 1.3,
        );
      } else if (line.startsWith('> ')) {
        lineStyle = baseStyle.copyWith(
          fontStyle: FontStyle.italic,
          color: baseStyle.color?.withValues(alpha: 0.75) ?? colorScheme.onSurfaceVariant,
        );
      }

      final inlineSpans = _parseInlineSpans(line, lineStyle, colorScheme);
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

      final matchedText = match.group(0)!;

      if (match.group(1) != null) {
        // Bold
        spans.add(TextSpan(
          text: matchedText,
          style: lineStyle.copyWith(fontWeight: FontWeight.bold),
        ));
      } else if (match.group(3) != null) {
        // Italic
        spans.add(TextSpan(
          text: matchedText,
          style: lineStyle.copyWith(fontStyle: FontStyle.italic),
        ));
      } else if (match.group(5) != null) {
        // Underline
        spans.add(TextSpan(
          text: matchedText,
          style: lineStyle.copyWith(decoration: TextDecoration.underline),
        ));
      } else if (match.group(7) != null) {
        // Strikethrough
        spans.add(TextSpan(
          text: matchedText,
          style: lineStyle.copyWith(decoration: TextDecoration.lineThrough),
        ));
      } else if (match.group(9) != null) {
        // Highlight
        spans.add(TextSpan(
          text: matchedText,
          style: lineStyle.copyWith(
            backgroundColor: Colors.amber.withValues(alpha: 0.35),
          ),
        ));
      } else if (match.group(11) != null) {
        // Image
        spans.add(TextSpan(
          text: matchedText,
          style: lineStyle.copyWith(
            color: colorScheme.tertiary,
            fontStyle: FontStyle.italic,
          ),
        ));
      } else if (match.group(14) != null) {
        // Link
        spans.add(TextSpan(
          text: matchedText,
          style: lineStyle.copyWith(
            color: colorScheme.primary,
            decoration: TextDecoration.underline,
          ),
        ));
      } else {
        spans.add(TextSpan(text: matchedText, style: lineStyle));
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
