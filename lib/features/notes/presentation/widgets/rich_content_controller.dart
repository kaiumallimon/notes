import 'dart:io';
import 'package:flutter/foundation.dart';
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
  ValueChanged<String>? onLinkTap;
  ValueChanged<String>? onImageTap;
  ValueChanged<String>? onDeleteImage;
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

      // Strip inline formatting (multiple passes to handle nested formatting e.g. **_<u>text</u>_**)
      for (int i = 0; i < 4; i++) {
        stripped = stripped
            .replaceAllMapped(RegExp(r'\*\*(.*?)\*\*'), (m) => m.group(1) ?? '')
            .replaceAllMapped(RegExp(r'_(.*?)_'), (m) => m.group(1) ?? '')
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

  bool get isBold => hasInlineStyle('bold');
  bool get isItalic => hasInlineStyle('italic');
  bool get isUnderline => hasInlineStyle('underline');
  bool get isStrikethrough => hasInlineStyle('strikethrough');
  bool get isHighlight => hasInlineStyle('highlight');

  void toggleHeading(int level) {
    final prefix = level == 1 ? '# ' : level == 2 ? '## ' : '### ';
    toggleLinePrefix(prefix);
  }

  void toggleBold() => toggleInlineStyle('bold');
  void toggleItalic() => toggleInlineStyle('italic');
  void toggleUnderline() => toggleInlineStyle('underline');
  void toggleStrikethrough() => toggleInlineStyle('strikethrough');
  void toggleHighlight() => toggleInlineStyle('highlight');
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

  static const List<(String, String)> _knownDelimiters = [
    ('**', '**'),
    ('<u>', '</u>'),
    ('~~', '~~'),
    ('==', '=='),
    ('_', '_'),
    ('*', '*'),
  ];

  (int start, int end) _findTargetSpan() {
    final curText = text;
    final sel = selection;
    if (!sel.isValid) return (0, 0);

    int start = sel.start.clamp(0, curText.length);
    int end = sel.end.clamp(0, curText.length);

    // If selection is collapsed, expand to the current word boundary
    if (start == end) {
      int s = start;
      while (s > 0 && _isWordChar(curText[s - 1])) {
        s--;
      }
      int e = end;
      while (e < curText.length && _isWordChar(curText[e])) {
        e++;
      }
      start = s;
      end = e;
    } else {
      // Trim whitespace from user selection boundaries
      while (start < end && curText[start] == ' ') {
        start++;
      }
      while (end > start && curText[end - 1] == ' ') {
        end--;
      }
    }

    // Expand outwards across matching delimiters
    bool expanded = true;
    while (expanded) {
      expanded = false;
      for (final (openD, closeD) in _knownDelimiters) {
        final oLen = openD.length;
        final cLen = closeD.length;
        if (start >= oLen && end + cLen <= curText.length) {
          final prefix = curText.substring(start - oLen, start);
          final suffix = curText.substring(end, end + cLen);
          if (prefix.toLowerCase() == openD.toLowerCase() && suffix.toLowerCase() == closeD.toLowerCase()) {
            // For single asterisk, ensure it is not part of **
            if (openD == '*') {
              if ((start >= 2 && curText[start - 2] == '*') || (end + 1 < curText.length && curText[end + 1] == '*')) {
                continue;
              }
            }
            start -= oLen;
            end += cLen;
            expanded = true;
            break;
          }
        }
      }
    }

    return (start, end);
  }

  static bool _isWordChar(String char) {
    if (char.isEmpty) return false;
    final code = char.codeUnitAt(0);
    return (code >= 48 && code <= 57) ||
           (code >= 65 && code <= 90) ||
           (code >= 97 && code <= 122) ||
           code > 127;
  }

  static (String cleanText, Set<String> styles) decomposeFormattedSpan(String rawSpan) {
    String clean = rawSpan;
    final Set<String> styles = {};
    bool changed = true;

    while (changed) {
      changed = false;
      // Bold (**)
      if (clean.length >= 4 && clean.startsWith('**') && clean.endsWith('**')) {
        clean = clean.substring(2, clean.length - 2);
        styles.add('bold');
        changed = true;
        continue;
      }
      // Italic (_)
      if (clean.length >= 2 && clean.startsWith('_') && clean.endsWith('_')) {
        clean = clean.substring(1, clean.length - 1);
        styles.add('italic');
        changed = true;
        continue;
      }
      // Italic (*)
      if (clean.length >= 2 &&
          clean.startsWith('*') &&
          clean.endsWith('*') &&
          !clean.startsWith('**') &&
          !clean.endsWith('**')) {
        clean = clean.substring(1, clean.length - 1);
        styles.add('italic');
        changed = true;
        continue;
      }
      // Underline (<u>...</u>)
      if (clean.length >= 7 &&
          clean.toLowerCase().startsWith('<u>') &&
          clean.toLowerCase().endsWith('</u>')) {
        clean = clean.substring(3, clean.length - 4);
        styles.add('underline');
        changed = true;
        continue;
      }
      // Strikethrough (~~...~~)
      if (clean.length >= 4 && clean.startsWith('~~') && clean.endsWith('~~')) {
        clean = clean.substring(2, clean.length - 2);
        styles.add('strikethrough');
        changed = true;
        continue;
      }
      // Highlight (==...==)
      if (clean.length >= 4 && clean.startsWith('==') && clean.endsWith('==')) {
        clean = clean.substring(2, clean.length - 2);
        styles.add('highlight');
        changed = true;
        continue;
      }
    }

    return (clean, styles);
  }

  static String composeFormattedSpan(String cleanText, Set<String> styles) {
    if (styles.isEmpty) return cleanText;
    String res = cleanText;
    if (styles.contains('italic')) {
      res = '_${res}_';
    }
    if (styles.contains('bold')) {
      res = '**$res**';
    }
    if (styles.contains('underline')) {
      res = '<u>$res</u>';
    }
    if (styles.contains('strikethrough')) {
      res = '~~$res~~';
    }
    if (styles.contains('highlight')) {
      res = '==$res==';
    }
    return res;
  }

  bool hasInlineStyle(String styleName) {
    final (start, end) = _findTargetSpan();
    if (start >= end) return false;
    final spanText = text.substring(start, end);
    final (_, styles) = decomposeFormattedSpan(spanText);
    return styles.contains(styleName);
  }

  void toggleInlineStyle(String styleName) {
    final curText = text;
    final (start, end) = _findTargetSpan();

    if (start >= end) {
      final String delim;
      final String closeDelim;
      switch (styleName) {
        case 'bold':
          delim = '**';
          closeDelim = '**';
          break;
        case 'italic':
          delim = '_';
          closeDelim = '_';
          break;
        case 'underline':
          delim = '<u>';
          closeDelim = '</u>';
          break;
        case 'strikethrough':
          delim = '~~';
          closeDelim = '~~';
          break;
        case 'highlight':
          delim = '==';
          closeDelim = '==';
          break;
        default:
          delim = '';
          closeDelim = '';
      }
      final pos = selection.isValid ? selection.baseOffset.clamp(0, curText.length) : curText.length;
      final newFullText = curText.substring(0, pos) + delim + closeDelim + curText.substring(pos);
      _recordSnapshot();
      value = TextEditingValue(
        text: newFullText,
        selection: TextSelection.collapsed(offset: pos + delim.length),
      );
      return;
    }

    final spanText = curText.substring(start, end);
    final (cleanText, styles) = decomposeFormattedSpan(spanText);

    if (styles.contains(styleName)) {
      styles.remove(styleName);
    } else {
      styles.add(styleName);
    }

    final newFormattedSpan = composeFormattedSpan(cleanText, styles);
    final newFullText = curText.substring(0, start) + newFormattedSpan + curText.substring(end);

    _recordSnapshot();
    value = TextEditingValue(
      text: newFullText,
      selection: TextSelection(
        baseOffset: start,
        extentOffset: start + newFormattedSpan.length,
      ),
    );
  }

  void toggleWrap(String open, String close) {
    if (open == '**') {
      toggleBold();
    } else if (open == '*' || open == '_') {
      toggleItalic();
    } else if (open.toLowerCase() == '<u>') {
      toggleUnderline();
    } else if (open == '~~') {
      toggleStrikethrough();
    } else if (open == '==') {
      toggleHighlight();
    }
  }

  static final RegExp _linkRegex = RegExp(r'\[(.*?)\]\((.*?)\)');

  /// Returns the link details if the given offset falls inside a [label](url) link span.
  ({String label, String url, int start, int end})? getLinkAt(int offset) {
    final curText = text;
    if (offset < 0 || offset > curText.length) return null;
    for (final match in _linkRegex.allMatches(curText)) {
      if (match.start > 0 && curText[match.start - 1] == '!') {
        continue; // Skip images
      }
      if (offset >= match.start && offset <= match.end) {
        final label = match.group(1) ?? '';
        final url = match.group(2) ?? '';
        return (label: label, url: url, start: match.start, end: match.end);
      }
    }
    return null;
  }

  /// True if the current cursor or selection overlaps with a link.
  bool get hasLink => selection.isValid ? getLinkAt(selection.baseOffset) != null : false;

  /// Edits an existing link span by replacing its text with new label and URL.
  void editLinkAt(int start, int end, String newLabel, String newUrl) {
    final curText = text;
    if (start < 0 || end > curText.length || start > end) return;
    final newFormatted = '[$newLabel]($newUrl)';
    final newFullText = curText.substring(0, start) + newFormatted + curText.substring(end);
    _recordSnapshot();
    value = TextEditingValue(
      text: newFullText,
      selection: TextSelection.collapsed(offset: start + newFormatted.length),
    );
  }

  /// Removes link formatting from a link span, leaving only the label text.
  void removeLinkAt(int start, int end) {
    final curText = text;
    if (start < 0 || end > curText.length || start > end) return;
    final match = _linkRegex.matchAsPrefix(curText.substring(start, end));
    final label = match?.group(1) ?? curText.substring(start, end);
    final newFullText = curText.substring(0, start) + label + curText.substring(end);
    _recordSnapshot();
    value = TextEditingValue(
      text: newFullText,
      selection: TextSelection.collapsed(offset: start + label.length),
    );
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

  void deleteImage(String url) {
    final curText = text;
    final escaped = RegExp.escape(url);
    final reg = RegExp(r'\n?!\[.*?\]\(' + escaped + r'\)\n?');
    final match = reg.firstMatch(curText);
    if (match != null) {
      _recordSnapshot();
      final newText = curText.substring(0, match.start) + curText.substring(match.end);
      value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: match.start.clamp(0, newText.length)),
      );
    }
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
    final List<InlineSpan> lineSpans = [];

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
    r'(?<bold>\*\*(?<boldContent>.+?)\*\*)|'
    r'(?<italicStar>\*(?<italicStarContent>.+?)\*)|'
    r'(?<italicUnder>_(?<italicUnderContent>.+?)_)|'
    r'(?<underline><u>(?<underlineContent>.+?)</u>)|'
    r'(?<strike>~~(?<strikeContent>.+?)~~)|'
    r'(?<highlight>==(?<highlightContent>.+?)==)|'
    r'(?<image>!\[(?<imageAlt>.*?)\]\((?<imageUrl>.*?)\))|'
    r'(?<link>\[(?<linkLabel>.*?)\]\((?<linkUrl>.*?)\))',
  );

  List<InlineSpan> _parseInlineSpans(String line, TextStyle lineStyle, ColorScheme colorScheme) {
    if (line.isEmpty) return [TextSpan(text: '', style: lineStyle)];

    final List<InlineSpan> spans = [];
    int currentIndex = 0;

    for (final match in _inlinePattern.allMatches(line)) {
      if (match.start > currentIndex) {
        spans.add(TextSpan(
          text: line.substring(currentIndex, match.start),
          style: lineStyle,
        ));
      }

      final bold = match.namedGroup('bold');
      final italicStar = match.namedGroup('italicStar');
      final italicUnder = match.namedGroup('italicUnder');
      final underline = match.namedGroup('underline');
      final strike = match.namedGroup('strike');
      final highlight = match.namedGroup('highlight');
      final image = match.namedGroup('image');
      final link = match.namedGroup('link');

      if (bold != null) {
        // Bold: hide ** delimiters, render styled content
        final content = match.namedGroup('boldContent')!;
        spans.add(const TextSpan(text: '**', style: _hiddenSyntaxStyle));
        spans.addAll(_parseInlineSpans(content, lineStyle.copyWith(fontWeight: FontWeight.bold), colorScheme));
        spans.add(const TextSpan(text: '**', style: _hiddenSyntaxStyle));
      } else if (italicStar != null) {
        // Italic (*): hide * delimiters, render styled content
        final content = match.namedGroup('italicStarContent')!;
        spans.add(const TextSpan(text: '*', style: _hiddenSyntaxStyle));
        spans.addAll(_parseInlineSpans(content, lineStyle.copyWith(fontStyle: FontStyle.italic), colorScheme));
        spans.add(const TextSpan(text: '*', style: _hiddenSyntaxStyle));
      } else if (italicUnder != null) {
        // Italic (_): hide _ delimiters, render styled content
        final content = match.namedGroup('italicUnderContent')!;
        spans.add(const TextSpan(text: '_', style: _hiddenSyntaxStyle));
        spans.addAll(_parseInlineSpans(content, lineStyle.copyWith(fontStyle: FontStyle.italic), colorScheme));
        spans.add(const TextSpan(text: '_', style: _hiddenSyntaxStyle));
      } else if (underline != null) {
        // Underline: hide <u> and </u>, render styled content
        final content = match.namedGroup('underlineContent')!;
        spans.add(const TextSpan(text: '<u>', style: _hiddenSyntaxStyle));
        spans.addAll(_parseInlineSpans(content, lineStyle.copyWith(decoration: TextDecoration.underline), colorScheme));
        spans.add(const TextSpan(text: '</u>', style: _hiddenSyntaxStyle));
      } else if (strike != null) {
        // Strikethrough: hide ~~, render styled content
        final content = match.namedGroup('strikeContent')!;
        spans.add(const TextSpan(text: '~~', style: _hiddenSyntaxStyle));
        spans.addAll(_parseInlineSpans(content, lineStyle.copyWith(decoration: TextDecoration.lineThrough), colorScheme));
        spans.add(const TextSpan(text: '~~', style: _hiddenSyntaxStyle));
      } else if (highlight != null) {
        // Highlight: hide ==, render highlighted content
        final content = match.namedGroup('highlightContent')!;
        spans.add(const TextSpan(text: '==', style: _hiddenSyntaxStyle));
        spans.addAll(_parseInlineSpans(
          content,
          lineStyle.copyWith(backgroundColor: Colors.amber.withValues(alpha: 0.35)),
          colorScheme,
        ));
        spans.add(const TextSpan(text: '==', style: _hiddenSyntaxStyle));
      } else if (image != null) {
        // Image: ![alt](url) -> render embedded image widget and hide remaining syntax characters
        final alt = match.namedGroup('imageAlt') ?? '';
        final url = match.namedGroup('imageUrl') ?? '';
        final fullMatch = match.group(0)!;

        spans.add(WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: _NoteEmbeddedImage(
            alt: alt,
            url: url,
            colorScheme: colorScheme,
            onDelete: onDeleteImage != null ? () => onDeleteImage!(url) : () => deleteImage(url),
            onTap: onImageTap != null ? () => onImageTap!(url) : null,
          ),
        ));

        if (fullMatch.length > 1) {
          spans.add(TextSpan(
            text: fullMatch.substring(1),
            style: _hiddenSyntaxStyle,
          ));
        }
      } else if (link != null) {
        // Link: [label](url) -> hide [ and ](url), render label with link style
        final label = match.namedGroup('linkLabel') ?? '';
        final url = match.namedGroup('linkUrl') ?? '';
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

class _NoteEmbeddedImage extends StatelessWidget {
  final String alt;
  final String url;
  final ColorScheme colorScheme;
  final VoidCallback? onDelete;
  final VoidCallback? onTap;

  const _NoteEmbeddedImage({
    required this.alt,
    required this.url,
    required this.colorScheme,
    this.onDelete,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Widget imageWidget;
    final isNetwork = url.startsWith('http://') || url.startsWith('https://');
    final isAsset = url.startsWith('assets/');

    if (kIsWeb) {
      imageWidget = Image.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (ctx, err, stack) => _buildErrorFallback(context),
      );
    } else if (isNetwork) {
      imageWidget = Image.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (ctx, err, stack) => _buildErrorFallback(context),
        loadingBuilder: (ctx, child, progress) {
          if (progress == null) return child;
          return _buildLoading();
        },
      );
    } else if (isAsset) {
      imageWidget = Image.asset(
        url,
        fit: BoxFit.cover,
        errorBuilder: (ctx, err, stack) => _buildErrorFallback(context),
      );
    } else {
      final rawPath = url.startsWith('file://') ? Uri.parse(url).toFilePath() : url;
      final file = File(rawPath);
      imageWidget = Image.file(
        file,
        fit: BoxFit.cover,
        errorBuilder: (ctx, err, stack) => _buildErrorFallback(context),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth.isFinite && constraints.maxWidth > 0
            ? constraints.maxWidth
            : 320.0;

        return Container(
          width: availableWidth,
          margin: const EdgeInsets.symmetric(vertical: 8.0),
          constraints: const BoxConstraints(
            maxHeight: 340,
            minHeight: 80,
          ),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(16.0),
            border: Border.all(
              color: colorScheme.outlineVariant.withValues(alpha: 0.4),
              width: 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            alignment: Alignment.center,
            children: [
              GestureDetector(
                onTap: onTap,
                child: SizedBox(
                  width: double.infinity,
                  child: imageWidget,
                ),
              ),
              if (onDelete != null)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Material(
                    color: Colors.black54,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: onDelete,
                      child: const Padding(
                        padding: EdgeInsets.all(6),
                        child: Icon(
                          Icons.close_rounded,
                          size: 16,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLoading() {
    return Container(
      height: 140,
      color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
      child: const Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );
  }

  Widget _buildErrorFallback(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.image_outlined, color: colorScheme.primary, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  alt.isNotEmpty ? alt : 'Image',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurface,
                    fontSize: 14,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  url,
                  style: TextStyle(
                    fontSize: 12,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
