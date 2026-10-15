import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

void main() {
  test('lucide check', () {
    expect(LucideIcons.fileText, isNotNull);
    expect(LucideIcons.pin, isNotNull);
    expect(LucideIcons.archive, isNotNull);
    expect(LucideIcons.search, isNotNull);
    expect(LucideIcons.settings, isNotNull);
    expect(LucideIcons.trash2, isNotNull);
    expect(LucideIcons.palette, isNotNull);
    expect(LucideIcons.layoutGrid, isNotNull);
    expect(LucideIcons.plus, isNotNull);
    expect(LucideIcons.arrowLeft, isNotNull);
  });
}
