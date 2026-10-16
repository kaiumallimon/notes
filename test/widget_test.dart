import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notes/core/widgets/app_segmented_button.dart';
import 'package:notes/core/constants/app_dimensions.dart';
import 'package:notes/core/constants/app_elevations.dart';
import 'package:notes/core/constants/app_motion.dart';
import 'package:notes/core/constants/app_radius.dart';
import 'package:notes/core/constants/app_spacing.dart';
import 'package:notes/core/strings/app_strings.dart';
import 'package:notes/core/theme/motion_physics.dart';
import 'package:notes/features/notes/data/models/note_model.dart';
import 'package:notes/features/notes/domain/entities/note_entity.dart';

void main() {
  group('Material 3 Design Tokens Validation', () {
    test('Spacing scale adheres to 4dp/8dp rhythm', () {
      expect(AppSpacing.space1, 4.0);
      expect(AppSpacing.space2, 8.0);
      expect(AppSpacing.space3, 12.0);
      expect(AppSpacing.space4, 16.0);
      expect(AppSpacing.space5, 20.0);
      expect(AppSpacing.space6, 24.0);
      expect(AppSpacing.space8, 32.0);
      expect(AppSpacing.space10, 40.0);
      expect(AppSpacing.space12, 48.0);
    });

    test('Component dimensions follow M3 guidelines', () {
      expect(AppDimensions.iconStandard, 24.0);
      expect(AppDimensions.minTouchTarget, 48.0);
      expect(AppDimensions.fabStandard, 56.0);
      expect(AppDimensions.navigationBarHeight, 80.0);
      expect(AppDimensions.standardChipHeight, 32.0);
    });

    test('Shape tokens follow M3 radii specifications', () {
      expect(AppRadius.extraSmall, 4.0);
      expect(AppRadius.small, 8.0);
      expect(AppRadius.medium, 12.0);
      expect(AppRadius.large, 16.0);
      expect(AppRadius.card, 20.0);
      expect(AppRadius.extraLarge, 28.0);
      expect(AppRadius.full, 999.0);
    });

    test('Elevation levels conform to M3 specification', () {
      expect(AppElevations.level0, 0.0);
      expect(AppElevations.level1, 1.0);
      expect(AppElevations.level2, 3.0);
      expect(AppElevations.level3, 6.0);
      expect(AppElevations.level4, 8.0);
      expect(AppElevations.level5, 12.0);
    });

    test('Motion durations conform to M3 timings', () {
      expect(AppMotion.smallFeedback.inMilliseconds, lessThanOrEqualTo(150));
      expect(AppMotion.shortTransition.inMilliseconds, inInclusiveRange(150, 200));
      expect(AppMotion.standardTransition.inMilliseconds, inInclusiveRange(250, 300));
      expect(AppMotion.largerTransition.inMilliseconds, inInclusiveRange(300, 400));
    });
  });

  group('Clean Architecture Entity & Model Serialization', () {
    test('NoteEntity correctly reports emptiness', () {
      final emptyNote = NoteEntity(
        id: '1',
        title: '   ',
        content: '',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      expect(emptyNote.isEmpty, isTrue);

      final validNote = emptyNote.copyWith(title: 'Material 3 Architecture');
      expect(validNote.isEmpty, isFalse);
    });

    test('NoteModel serialization without code generator is lossless', () {
      final now = DateTime.now();
      final entity = NoteEntity(
        id: 'note-101',
        title: 'Clean Architecture Notes',
        content: 'Production grade Flutter with M3 design tokens',
        createdAt: now,
        updatedAt: now,
        isPinned: true,
        isArchived: false,
        colorIndex: 2,
        tags: const ['flutter', 'material3'],
      );

      final model = NoteModel.fromEntity(entity);
      expect(model.id, entity.id);
      expect(model.title, entity.title);
      expect(model.content, entity.content);
      expect(model.isPinned, isTrue);
      expect(model.colorIndex, 2);
      expect(model.tags, contains('material3'));

      final reconstructedEntity = model.toEntity();
      expect(reconstructedEntity.id, entity.id);
      expect(reconstructedEntity.title, entity.title);
      expect(reconstructedEntity.tags, entity.tags);
    });
  });

  group('Strings Centralization Validation', () {
    test('Strings Centralization contains navigation labels', () {
      expect(AppStrings.navNotes, 'Notes');
      expect(AppStrings.navArchive, 'Archive');
      expect(AppStrings.navSettings, 'Settings');
    });
  });

  group('AppSegmentedButton Widget Tests', () {
    testWidgets('renders all segments and triggers selection', (tester) async {
      int selectedVal = 1;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                return AppSegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 1, label: Text('One')),
                    ButtonSegment(value: 2, label: Text('Two')),
                    ButtonSegment(value: 3, label: Text('Three')),
                  ],
                  selected: {selectedVal},
                  onSelectionChanged: (newSet) {
                    setState(() {
                      selectedVal = newSet.first;
                    });
                  },
                );
              },
            ),
          ),
        ),
      );

      expect(find.text('One'), findsOneWidget);
      expect(find.text('Two'), findsOneWidget);
      expect(find.text('Three'), findsOneWidget);

      await tester.tap(find.text('Two'));
      await tester.pumpAndSettle();

      expect(selectedVal, 2);
    });

    testWidgets('animates sliding indicator smoothly when selection changes', (tester) async {
      int selectedVal = 1;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                return AppSegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 1, label: Text('First')),
                    ButtonSegment(value: 2, label: Text('Second')),
                    ButtonSegment(value: 3, label: Text('Third')),
                  ],
                  selected: {selectedVal},
                  onSelectionChanged: (newSet) {
                    setState(() {
                      selectedVal = newSet.first;
                    });
                  },
                );
              },
            ),
          ),
        ),
      );

      // Initially indicator is at First (left = 0.0)
      AnimatedPositioned positioned = tester.widget(find.byType(AnimatedPositioned));
      expect(positioned.left, equals(0.0));

      // Tap Third segment
      await tester.tap(find.text('Third'));
      await tester.pump(); // Start animation

      // Pump halfway through the animation (150ms)
      await tester.pump(const Duration(milliseconds: 150));
      expect(selectedVal, 3);

      // Settle animation
      await tester.pumpAndSettle();
      positioned = tester.widget(find.byType(AnimatedPositioned));
      expect(positioned.left, greaterThan(0.0));
    });
  });

  group('SmoothMaterialScrollPhysics Tests', () {
    testWidgets('adapts to Android clamping without auto-oscillation', (tester) async {
      final controller = ScrollController();
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: TargetPlatform.android, useMaterial3: true),
          home: Scaffold(
            body: CustomScrollView(
              controller: controller,
              physics: const SmoothMaterialScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Container(height: 1000, color: Colors.blue),
                ),
              ],
            ),
          ),
        ),
      );

      expect(controller.offset, 0.0);

      // Fling down
      await tester.fling(find.byType(CustomScrollView), const Offset(0, 500), 1000);
      await tester.pump();

      // On Android with M3, offset clamps at 0.0 without infinite bounce
      expect(controller.offset, 0.0);

      for (int i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        expect(controller.offset, 0.0);
      }
    });

    testWidgets('adapts to iOS bouncing with critically-damped settling', (tester) async {
      final controller = ScrollController();
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: TargetPlatform.iOS, useMaterial3: true),
          home: Scaffold(
            body: CustomScrollView(
              controller: controller,
              physics: const SmoothMaterialScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Container(height: 1000, color: Colors.blue),
                ),
              ],
            ),
          ),
        ),
      );

      expect(controller.offset, 0.0);

      await tester.drag(find.byType(CustomScrollView), const Offset(0, 80));
      await tester.pump();
      expect(controller.offset, lessThan(0.0));

      await tester.pumpAndSettle();
      expect(controller.offset, 0.0);
    });
  });
}
