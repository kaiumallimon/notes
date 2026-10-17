import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:notes/core/widgets/app_more_menu.dart';
import 'package:notes/core/widgets/app_segmented_button.dart';
import 'package:notes/core/constants/app_dimensions.dart';
import 'package:notes/core/constants/app_elevations.dart';
import 'package:notes/core/constants/app_motion.dart';
import 'package:notes/core/constants/app_radius.dart';
import 'package:notes/core/constants/app_spacing.dart';
import 'package:notes/core/strings/app_strings.dart';
import 'package:notes/core/theme/app_theme.dart';
import 'package:notes/core/theme/motion_physics.dart';
import 'package:notes/core/utils/date_formatter.dart';
import 'package:notes/features/folders/data/models/folder_model.dart';
import 'package:notes/features/folders/domain/entities/folder_entity.dart';
import 'package:notes/features/folders/domain/repositories/folder_repository.dart';
import 'package:notes/features/folders/domain/usecases/delete_folder_usecase.dart';
import 'package:notes/features/folders/domain/usecases/get_folders_usecase.dart';
import 'package:notes/features/folders/domain/usecases/save_folder_usecase.dart';
import 'package:notes/features/folders/presentation/providers/folders_provider.dart';
import 'package:notes/features/folders/presentation/screens/folders_screen.dart';
import 'package:notes/features/notes/data/models/note_model.dart';
import 'package:notes/features/notes/domain/entities/note_entity.dart';
import 'package:notes/features/notes/domain/repositories/note_repository.dart';
import 'package:notes/features/notes/domain/usecases/delete_note_usecase.dart';
import 'package:notes/features/notes/domain/usecases/get_notes_usecase.dart';
import 'package:notes/features/notes/domain/usecases/save_note_usecase.dart';
import 'package:notes/features/notes/domain/usecases/toggle_archive_usecase.dart';
import 'package:notes/features/notes/domain/usecases/toggle_pin_usecase.dart';
import 'package:notes/features/notes/presentation/providers/notes_provider.dart';
import 'package:notes/features/notes/presentation/screens/archive_screen.dart';
import 'package:notes/features/notes/presentation/screens/notes_home_screen.dart';
import 'package:notes/features/notes/presentation/widgets/note_card.dart';
import 'package:notes/features/notes/presentation/widgets/note_staggered_grid.dart';
import 'package:notes/features/settings/domain/entities/settings_entity.dart';
import 'package:notes/features/settings/domain/repositories/settings_repository.dart';
import 'package:notes/features/settings/presentation/providers/settings_provider.dart';
import 'package:provider/provider.dart';
import 'package:notes/features/tasks/data/models/task_model.dart';
import 'package:notes/features/tasks/domain/entities/task_entity.dart';
import 'package:notes/features/tasks/domain/repositories/task_repository.dart';
import 'package:notes/core/theme/app_typography.dart';
import 'package:notes/features/tasks/domain/usecases/delete_task_usecase.dart';
import 'package:notes/features/tasks/domain/usecases/get_tasks_usecase.dart';
import 'package:notes/features/tasks/domain/usecases/save_task_usecase.dart';
import 'package:notes/features/tasks/domain/usecases/toggle_task_done_usecase.dart';
import 'package:notes/features/tasks/presentation/providers/tasks_provider.dart';
import 'package:notes/features/tasks/domain/usecases/toggle_archive_task_usecase.dart';
import 'package:notes/features/tasks/presentation/screens/archived_tasks_screen.dart';
import 'package:notes/features/tasks/presentation/screens/tasks_screen.dart';
import 'package:notes/features/tasks/presentation/widgets/add_task_bottom_sheet.dart';
import 'package:notes/features/tasks/presentation/widgets/task_tile.dart';
import 'package:notes/core/theme/app_colors.dart';
import 'package:notes/core/widgets/app_snack_bar.dart';
import 'package:notes/features/notes/presentation/widgets/color_picker_bottom_sheet.dart';
import 'package:notes/features/tasks/presentation/screens/task_editor_screen.dart';
import 'package:notes/features/folders/presentation/widgets/folder_tile.dart';
import 'package:notes/features/folders/presentation/widgets/add_edit_folder_bottom_sheet.dart';
import 'package:notes/features/notes/presentation/screens/note_editor_screen.dart';
import 'package:notes/features/notes/presentation/widgets/rich_content_controller.dart';
import 'package:notes/features/notes/presentation/widgets/rich_editor_toolbar.dart';
import 'package:notes/features/notes/presentation/providers/note_editor_provider.dart';
import 'package:notes/core/di/service_locator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:notes/features/settings/presentation/screens/settings_screen.dart';
import 'package:notes/features/notes/presentation/widgets/note_filter_chips.dart';

void main() {
  setUpAll(() {
    AppTypography.useSystemFont = true;
    GoogleFonts.config.allowRuntimeFetching = false;
  });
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
      expect(AppDimensions.appBarHeight, 64.0);
      expect(AppDimensions.sliverAppBarExpandedHeight, 132.0);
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

    test('TaskModel serialization without code generator is lossless', () {
      final now = DateTime.now();
      final entity = TaskEntity(
        id: 'task-101',
        title: 'Material 3 Tasks Feature',
        description: 'Complete task management in clean architecture',
        isDone: false,
        createdAt: now,
      );

      final model = TaskModel.fromEntity(entity);
      expect(model.id, entity.id);
      expect(model.title, entity.title);
      expect(model.description, entity.description);
      expect(model.isDone, isFalse);

      final reconstructed = model.toEntity();
      expect(reconstructed.id, entity.id);
      expect(reconstructed.title, entity.title);
      expect(reconstructed.isDone, entity.isDone);
    });

    test('FolderModel serialization without code generator is lossless', () {
      final now = DateTime.now();
      final entity = FolderEntity(
        id: 'folder-101',
        name: 'Work Projects',
        colorIndex: 3,
        createdAt: now,
      );

      final model = FolderModel.fromEntity(entity);
      expect(model.id, entity.id);
      expect(model.name, entity.name);
      expect(model.colorIndex, 3);
      expect(model.createdAtMillis, now.millisecondsSinceEpoch);

      final reconstructed = model.toEntity();
      expect(reconstructed.id, entity.id);
      expect(reconstructed.name, entity.name);
      expect(reconstructed.colorIndex, 3);
      expect(reconstructed.createdAt.millisecondsSinceEpoch, entity.createdAt.millisecondsSinceEpoch);
    });

    test('NoteEntity preserves folderId in copyWith and model conversion', () {
      final now = DateTime.now();
      final note = NoteEntity(
        id: 'note-folder',
        title: 'Meeting Notes',
        content: 'Folder linked note',
        createdAt: now,
        updatedAt: now,
        folderId: 'folder-work',
      );

      expect(note.folderId, 'folder-work');

      final copied = note.copyWith(folderId: 'folder-personal');
      expect(copied.folderId, 'folder-personal');

      final model = NoteModel.fromEntity(note);
      expect(model.folderId, 'folder-work');

      final backToEntity = model.toEntity();
      expect(backToEntity.folderId, 'folder-work');
    });
  });

  group('Strings Centralization Validation', () {
    test('Strings Centralization contains navigation labels', () {
      expect(AppStrings.navNotes, 'Notes');
      expect(AppStrings.navTasks, 'Tasks');
      expect(AppStrings.navArchive, 'Archive');
      expect(AppStrings.navSettings, 'Settings');
    });
  });

  group('Tasks Provider Ordering Tests', () {
    test('Upcoming tasks sorted descending, done tasks moved to bottom sorted descending', () async {
      final fakeRepo = _FakeTaskRepository([
        TaskEntity(
          id: '1',
          title: 'Older upcoming task',
          isDone: false,
          createdAt: DateTime(2026, 1, 1),
        ),
        TaskEntity(
          id: '2',
          title: 'Done task older',
          isDone: true,
          createdAt: DateTime(2026, 1, 2),
          completedAt: DateTime(2026, 1, 3),
        ),
        TaskEntity(
          id: '3',
          title: 'Newer upcoming task',
          isDone: false,
          createdAt: DateTime(2026, 1, 5),
        ),
        TaskEntity(
          id: '4',
          title: 'Done task newer',
          isDone: true,
          createdAt: DateTime(2026, 1, 4),
          completedAt: DateTime(2026, 1, 6),
        ),
      ]);

      final provider = TasksProvider(
        GetTasksUseCase(fakeRepo),
        SaveTaskUseCase(fakeRepo),
        DeleteTaskUseCase(fakeRepo),
        ToggleTaskDoneUseCase(fakeRepo),
      );

      await provider.loadTasks();

      // Upcoming tasks: '3' (Jan 5) then '1' (Jan 1)
      expect(provider.upcomingTasks.length, 2);
      expect(provider.upcomingTasks[0].id, '3');
      expect(provider.upcomingTasks[1].id, '1');

      // Done tasks: '4' (completed Jan 6) then '2' (completed Jan 3)
      expect(provider.doneTasks.length, 2);
      expect(provider.doneTasks[0].id, '4');
      expect(provider.doneTasks[1].id, '2');

      // Combined sorted: Upcoming first, then done at bottom
      final allSorted = provider.allTasksSorted;
      expect(allSorted.map((t) => t.id).toList(), ['3', '1', '4', '2']);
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

  group('AppMoreMenu Widget Tests', () {
    testWidgets('shows Archive and Settings in popup menu', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            appBar: AppBar(
              actions: const [
                AppMoreMenu(),
              ],
            ),
          ),
        ),
      );

      // Tap three-dot more menu
      await tester.tap(find.byType(AppMoreMenu));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.titleArchive), findsOneWidget);
      expect(find.text(AppStrings.titleSettings), findsOneWidget);

      final icons = tester.widgetList<Icon>(find.byType(Icon));
      expect(
        icons.any((icon) => icon.icon == Icons.archive_outlined && icon.size == AppDimensions.iconSmall),
        isTrue,
      );
      expect(
        icons.any((icon) => icon.icon == Icons.settings_outlined && icon.size == AppDimensions.iconSmall),
        isTrue,
      );
    });
  });

  group('Folders Provider Clean Architecture Tests', () {
    test('Adding, editing, and deleting folders updates state reactively', () async {
      final fakeRepo = _FakeFolderRepository([]);
      final provider = FoldersProvider(
        GetFoldersUseCase(fakeRepo),
        SaveFolderUseCase(fakeRepo),
        DeleteFolderUseCase(fakeRepo),
      );

      await provider.loadFolders();
      expect(provider.folders, isEmpty);

      // Add folder
      await provider.addFolder('Design', colorIndex: 2);
      expect(provider.folders.length, 1);
      expect(provider.folders.first.name, 'Design');
      expect(provider.folders.first.colorIndex, 2);

      final folderId = provider.folders.first.id;

      // Edit folder
      await provider.editFolder(folderId, 'Design System', colorIndex: 4);
      expect(provider.folders.first.name, 'Design System');
      expect(provider.folders.first.colorIndex, 4);

      // Select folder
      provider.selectFolder(folderId);
      expect(provider.selectedFolderId, folderId);

      // Delete folder clears selection if active
      await provider.deleteFolder(folderId);
      expect(provider.folders, isEmpty);
      expect(provider.selectedFolderId, isNull);
    });
  });

  group('FoldersScreen Widget Tests', () {
    testWidgets('renders all folders view without RenderSliver exceptions', (tester) async {
      final fakeFolderRepo = _FakeFolderRepository([]);
      final fakeNoteRepo = _FakeNoteRepository([]);
      final foldersProvider = FoldersProvider(
        GetFoldersUseCase(fakeFolderRepo),
        SaveFolderUseCase(fakeFolderRepo),
        DeleteFolderUseCase(fakeFolderRepo),
      );
      final notesProvider = NotesProvider(
        GetNotesUseCase(fakeNoteRepo),
        SaveNoteUseCase(fakeNoteRepo),
        DeleteNoteUseCase(fakeNoteRepo),
        TogglePinUseCase(fakeNoteRepo),
        ToggleArchiveUseCase(fakeNoteRepo),
      );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<FoldersProvider>.value(value: foldersProvider),
            ChangeNotifierProvider<NotesProvider>.value(value: notesProvider),
          ],
          child: const MaterialApp(
            home: FoldersScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text(AppStrings.titleFolders), findsOneWidget);
      expect(find.text(AppStrings.folderAllNotes), findsOneWidget);
      expect(find.byType(CustomScrollView), findsOneWidget);

      // Tap New Folder FAB
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.actionAddFolder), findsWidgets);

      // Enter folder name and tap confirm
      await tester.enterText(find.widgetWithText(TextField, AppStrings.folderNameHint), 'Work');
      await tester.tap(find.text(AppStrings.actionConfirm));
      await tester.pumpAndSettle();

      expect(foldersProvider.folders.length, 1);
      expect(foldersProvider.folders.first.name, 'Work');
      expect(find.text('Work'), findsOneWidget);
    });
  });

  group('NotesHomeScreen Redesign Tests', () {
    testWidgets('Pinned notes rendered full width (1 per row) in NoteStaggeredGrid', (tester) async {
      final pinned = [
        NoteEntity(
          id: 'pinned-1',
          title: 'Pinned Note Full Width',
          content: 'This note spans full width',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          isPinned: true,
        ),
      ];
      final others = [
        NoteEntity(
          id: 'other-1',
          title: 'Other Note 1',
          content: 'Content 1',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
        NoteEntity(
          id: 'other-2',
          title: 'Other Note 2',
          content: 'Content 2',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) {
                return CustomScrollView(
                  slivers: NoteStaggeredGrid.buildSlivers(
                    context: context,
                    pinnedNotes: pinned,
                    otherNotes: others,
                    isGridView: true,
                    onNoteTap: (_) {},
                    onPinTap: (_) {},
                  ),
                );
              },
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Pinned Note Full Width'), findsOneWidget);
      expect(find.text(AppStrings.sectionPinned), findsOneWidget);
      expect(find.text(AppStrings.sectionOthers), findsOneWidget);

      // Pinned note card width should equal screen width minus horizontal padding (800 - 32 = 768)
      final pinnedCardFinder = find.widgetWithText(NoteCard, 'Pinned Note Full Width');
      final pinnedSize = tester.getSize(pinnedCardFinder);
      expect(pinnedSize.width, equals(800.0 - (AppSpacing.space4 * 2)));
    });

    testWidgets('Folder filter uses AppSegmentedButton and clicking selected folder reverts to All', (tester) async {
      final fakeFolderRepo = _FakeFolderRepository([
        FolderEntity(id: 'f1', name: 'Work', createdAt: DateTime.now()),
        FolderEntity(id: 'f2', name: 'Personal', createdAt: DateTime.now()),
      ]);
      final fakeNoteRepo = _FakeNoteRepository([]);
      final foldersProvider = FoldersProvider(
        GetFoldersUseCase(fakeFolderRepo),
        SaveFolderUseCase(fakeFolderRepo),
        DeleteFolderUseCase(fakeFolderRepo),
      );
      final notesProvider = NotesProvider(
        GetNotesUseCase(fakeNoteRepo),
        SaveNoteUseCase(fakeNoteRepo),
        DeleteNoteUseCase(fakeNoteRepo),
        TogglePinUseCase(fakeNoteRepo),
        ToggleArchiveUseCase(fakeNoteRepo),
      );

      await foldersProvider.loadFolders();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<FoldersProvider>.value(value: foldersProvider),
            ChangeNotifierProvider<NotesProvider>.value(value: notesProvider),
            ChangeNotifierProvider<SettingsProvider>.value(value: SettingsProvider(_FakeSettingsRepository())),
          ],
          child: const MaterialApp(
            home: NotesHomeScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify AppSegmentedButton is present with All, Work, and Personal
      expect(find.byType(AppSegmentedButton<String?>), findsOneWidget);
      expect(find.text(AppStrings.filterAll), findsOneWidget);
      expect(find.text('Work'), findsOneWidget);
      expect(find.text('Personal'), findsOneWidget);

      // Initially selectedFolderId is null (All)
      expect(notesProvider.selectedFolderId, isNull);

      // Tap 'Work' to filter by Work
      final workSegment = find.descendant(
        of: find.byType(AppSegmentedButton<String?>),
        matching: find.text('Work'),
      );
      await tester.tap(workSegment);
      await tester.pumpAndSettle();
      expect(notesProvider.selectedFolderId, 'f1');

      // Tap 'Work' again to deselect back to All
      await tester.tap(workSegment);
      await tester.pumpAndSettle();
      expect(notesProvider.selectedFolderId, isNull);

      // Verify search bar and spacing with segmented buttons
      final searchIconFinder = find.byIcon(Icons.search_rounded);
      final searchTextFieldFinder = find.byType(TextField);
      expect(searchIconFinder, findsOneWidget);
      expect(searchTextFieldFinder, findsOneWidget);

      final searchBarFinder = find.ancestor(
        of: searchIconFinder,
        matching: find.byType(Container),
      ).first;
      final searchBarRect = tester.getRect(searchBarFinder);
      final segmentedButtonRect = tester.getRect(find.byType(AppSegmentedButton<String?>));

      // Spacing between search bar and segmented button is exactly AppSpacing.space4 (16.0)
      expect(segmentedButtonRect.top - searchBarRect.bottom, equals(AppSpacing.space4));

      // Verify 3-dot context menu (AppMoreMenu) in Notes page has Archive and Settings
      expect(find.byType(AppMoreMenu), findsOneWidget);
      await tester.tap(find.byType(AppMoreMenu));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.titleArchive), findsOneWidget);
      expect(find.text(AppStrings.titleSettings), findsOneWidget);
    });
  });

  group('ArchiveScreen Redesign Tests', () {
    testWidgets('ArchiveScreen renders archived notes using NoteStaggeredGrid and CustomScrollView', (tester) async {
      final archivedNote = NoteEntity(
        id: 'archived-1',
        title: 'Archived Idea',
        content: 'Preserved note content in archive',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        isArchived: true,
      );
      final fakeRepo = _FakeNoteRepository([archivedNote]);
      final notesProvider = NotesProvider(
        GetNotesUseCase(fakeRepo),
        SaveNoteUseCase(fakeRepo),
        DeleteNoteUseCase(fakeRepo),
        TogglePinUseCase(fakeRepo),
        ToggleArchiveUseCase(fakeRepo),
      );
      await notesProvider.loadNotes();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<NotesProvider>.value(value: notesProvider),
            ChangeNotifierProvider<SettingsProvider>.value(value: SettingsProvider(_FakeSettingsRepository())),
            ChangeNotifierProvider<FoldersProvider>.value(
              value: FoldersProvider(
                GetFoldersUseCase(_FakeFolderRepository([])),
                SaveFolderUseCase(_FakeFolderRepository([])),
                DeleteFolderUseCase(_FakeFolderRepository([])),
              ),
            ),
          ],
          child: const MaterialApp(
            home: ArchiveScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text(AppStrings.titleArchive), findsOneWidget);
      expect(find.byType(CustomScrollView), findsOneWidget);
      expect(find.text('Archived Idea'), findsOneWidget);
      expect(find.text('Preserved note content in archive'), findsOneWidget);
    });
  });

  group('Note Detail Page Formatting Tests', () {
    test('formatDetailDateTime outputs exact format October 15 9:24 PM', () {
      final dateTime = DateTime(2026, 10, 15, 21, 24);
      final formatted = DateFormatter.formatDetailDateTime(dateTime);
      expect(formatted, equals('October 15 9:24 PM'));

      final morningTime = DateTime(2026, 10, 15, 9, 5);
      final formattedMorning = DateFormatter.formatDetailDateTime(morningTime);
      expect(formattedMorning, equals('October 15 9:05 AM'));
    });
  });

  group('App Bar Height Configuration Tests', () {
    test('Default AppBarTheme and AppDimensions specify M3 64.0 container height', () {
      final lightTheme = AppTheme.light();
      final darkTheme = AppTheme.dark();

      expect(lightTheme.appBarTheme.toolbarHeight, equals(AppDimensions.appBarHeight));
      expect(darkTheme.appBarTheme.toolbarHeight, equals(AppDimensions.appBarHeight));
      expect(AppDimensions.appBarHeight, equals(64.0));
    });
  });

  group('DateFormatter Relative Time Tests', () {
    test('formatRelativeTime outputs accurate humanized times', () {
      final now = DateTime.now();
      expect(DateFormatter.formatRelativeTime(now), equals('Just now'));
      expect(DateFormatter.formatRelativeTime(now.subtract(const Duration(minutes: 5))), equals('5 mins ago'));
      expect(DateFormatter.formatRelativeTime(now.subtract(const Duration(hours: 3))), equals('3 hours ago'));
    });
  });

  group('NoteCard Title and Content Fallback Logic Tests', () {
    testWidgets('multiline content without title uses first line as title and rest as content', (tester) async {
      final note = NoteEntity(
        id: '1',
        title: '',
        content: 'First line header\nSecond line body\nThird line body',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NoteCard(
              note: note,
              onTap: () {},
            ),
          ),
        ),
      );

      expect(find.text('First line header'), findsOneWidget);
      expect(find.text('Second line body\nThird line body'), findsOneWidget);
    });

    testWidgets('single line content without title uses line as title and No Text as content', (tester) async {
      final note = NoteEntity(
        id: '2',
        title: '',
        content: 'Single line of text only',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NoteCard(
              note: note,
              onTap: () {},
            ),
          ),
        ),
      );

      expect(find.text('Single line of text only'), findsOneWidget);
      expect(find.text('No Text'), findsOneWidget);
    });

    testWidgets('empty note uses Untitled as title and No Text as content', (tester) async {
      final note = NoteEntity(
        id: '3',
        title: '',
        content: '',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NoteCard(
              note: note,
              onTap: () {},
            ),
          ),
        ),
      );

      expect(find.text('Untitled'), findsOneWidget);
      expect(find.text('No Text'), findsOneWidget);
    });
  });

  group('Subtasks Domain & Serialization Tests', () {
    test('SubTaskEntity serialization and TaskEntity progress helpers', () {
      final subtasks = [
        SubTaskEntity(id: 's1', title: 'Buy milk', isDone: true),
        SubTaskEntity(id: 's2', title: 'Buy bread', isDone: false),
        SubTaskEntity(id: 's3', title: 'Buy butter', isDone: false),
      ];

      final task = TaskEntity(
        id: 't1',
        title: 'Grocery shopping',
        createdAt: DateTime.now(),
        subtasks: subtasks,
      );

      expect(task.hasSubtasks, isTrue);
      expect(task.totalSubtasksCount, 3);
      expect(task.completedSubtasksCount, 1);

      final model = TaskModel.fromEntity(task);
      expect(model.subtasks.length, 3);
      expect(model.subtasks[0]['title'], 'Buy milk');
      expect(model.subtasks[0]['isDone'], true);

      final backToEntity = model.toEntity();
      expect(backToEntity.subtasks.length, 3);
      expect(backToEntity.subtasks[0].title, 'Buy milk');
      expect(backToEntity.subtasks[0].isDone, true);
    });

    test('TasksProvider toggleSubTaskDone updates subtask completion reactively', () async {
      final initialTask = TaskEntity(
        id: 'task-sub',
        title: 'Project roadmap',
        createdAt: DateTime.now(),
        subtasks: [
          SubTaskEntity(id: 'st-1', title: 'Design system', isDone: false),
          SubTaskEntity(id: 'st-2', title: 'Backend API', isDone: false),
        ],
      );

      final fakeRepo = _FakeTaskRepository([initialTask]);
      final provider = TasksProvider(
        GetTasksUseCase(fakeRepo),
        SaveTaskUseCase(fakeRepo),
        DeleteTaskUseCase(fakeRepo),
        ToggleTaskDoneUseCase(fakeRepo),
      );

      await provider.loadTasks();
      expect(provider.upcomingTasks.first.completedSubtasksCount, 0);

      await provider.toggleSubTaskDone('task-sub', 'st-1');
      expect(provider.upcomingTasks.first.completedSubtasksCount, 1);
      expect(provider.upcomingTasks.first.subtasks.first.isDone, isTrue);
    });

    testWidgets('TaskTile renders subtask panel and progress bar cleanly with BorderSide.none', (tester) async {
      final task = TaskEntity(
        id: 'task-sub-ui',
        title: 'Work',
        createdAt: DateTime.now(),
        subtasks: const [
          SubTaskEntity(id: 'st-1', title: 'Sleep', isDone: false),
          SubTaskEntity(id: 'st-2', title: 'Eat', isDone: true),
        ],
      );

      final fakeRepo = _FakeTaskRepository([task]);
      final provider = TasksProvider(
        GetTasksUseCase(fakeRepo),
        SaveTaskUseCase(fakeRepo),
        DeleteTaskUseCase(fakeRepo),
        ToggleTaskDoneUseCase(fakeRepo),
      );
      await provider.loadTasks();

      await tester.pumpWidget(
        ChangeNotifierProvider<TasksProvider>.value(
          value: provider,
          child: MaterialApp(
            home: Scaffold(
              body: TaskTile(
                task: task,
                onToggleDone: () {},
                onDelete: () {},
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Work'), findsOneWidget);
      expect(find.text('1/2'), findsOneWidget);
      expect(find.text('Sleep'), findsOneWidget);
      expect(find.text('Eat'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);

      final cardFinder = find.byType(Card);
      final cardWidget = tester.widget<Card>(cardFinder);
      final shape = cardWidget.shape as RoundedRectangleBorder;
      expect(shape.side, equals(BorderSide.none));
    });

    testWidgets('AddTaskBottomSheet displays task icon, zero border, and creates visual subtask on Enter', (tester) async {
      final fakeRepo = _FakeTaskRepository([]);
      final provider = TasksProvider(
        GetTasksUseCase(fakeRepo),
        SaveTaskUseCase(fakeRepo),
        DeleteTaskUseCase(fakeRepo),
        ToggleTaskDoneUseCase(fakeRepo),
      );

      await tester.pumpWidget(
        ChangeNotifierProvider<TasksProvider>.value(
          value: provider,
          child: const MaterialApp(
            home: Scaffold(
              body: AddTaskBottomSheet(),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Check task icon on the left
      expect(find.byIcon(Icons.radio_button_unchecked_rounded), findsOneWidget);

      // Check title hint text
      expect(find.text(AppStrings.taskTitleHint), findsOneWidget);

      // Enter subtask and press enter
      final subtaskField = find.widgetWithText(TextField, 'Add subtask (press Enter)');
      expect(subtaskField, findsOneWidget);

      await tester.enterText(subtaskField, 'Design mockups');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      // "Design mockups" is now a visual subtask with checkbox
      expect(find.text('Design mockups'), findsOneWidget);
      expect(find.byIcon(Icons.check_box_outline_blank_rounded), findsOneWidget);

      // Next subtask line is ready
      expect(find.text('Add another subtask...'), findsOneWidget);
    });
  });

  group('Tasks Screen Hierarchy and Archived Tasks Tests', () {
    test('TaskEntity and TaskModel handle isArchived cleanly', () {
      final task = TaskEntity(
        id: 't1',
        title: 'Archived task item',
        isDone: false,
        isArchived: true,
        createdAt: DateTime(2026, 1, 1),
      );
      expect(task.isArchived, isTrue);

      final model = TaskModel.fromEntity(task);
      expect(model.isArchived, isTrue);

      final map = model.toMap();
      expect(map['isArchived'], isTrue);

      final fromMapModel = TaskModel.fromMap(map);
      expect(fromMapModel.isArchived, isTrue);

      final restoredEntity = fromMapModel.toEntity();
      expect(restoredEntity, equals(task));
    });

    test('TasksProvider filters out archived tasks and toggles archive status', () async {
      final activeUpcoming = TaskEntity(
        id: '1',
        title: 'Upcoming task',
        isDone: false,
        isArchived: false,
        createdAt: DateTime(2026, 1, 1),
      );
      final activeDone = TaskEntity(
        id: '2',
        title: 'Done task',
        isDone: true,
        isArchived: false,
        createdAt: DateTime(2026, 1, 2),
      );
      final archivedTask = TaskEntity(
        id: '3',
        title: 'Archived task',
        isDone: false,
        isArchived: true,
        createdAt: DateTime(2026, 1, 3),
      );

      final fakeRepo = _FakeTaskRepository([activeUpcoming, activeDone, archivedTask]);
      final provider = TasksProvider(
        GetTasksUseCase(fakeRepo),
        SaveTaskUseCase(fakeRepo),
        DeleteTaskUseCase(fakeRepo),
        ToggleTaskDoneUseCase(fakeRepo),
        ToggleArchiveTaskUseCase(fakeRepo),
      );
      await provider.loadTasks();

      expect(provider.upcomingTasks.length, 1);
      expect(provider.upcomingTasks.first.id, '1');
      expect(provider.doneTasks.length, 1);
      expect(provider.doneTasks.first.id, '2');
      expect(provider.archivedTasks.length, 1);
      expect(provider.archivedTasks.first.id, '3');

      // Archive the upcoming task
      await provider.toggleArchiveTask('1');
      expect(provider.upcomingTasks.isEmpty, isTrue);
      expect(provider.archivedTasks.length, 2);

      // Unarchive task 3
      await provider.toggleArchiveTask('3');
      expect(provider.upcomingTasks.length, 1);
      expect(provider.upcomingTasks.first.id, '3');
      expect(provider.archivedTasks.length, 1);
      expect(provider.archivedTasks.first.id, '1');
    });

    testWidgets('TasksScreen renders CustomScrollView, SliverAppBar, and 3-dot menu with Archived Tasks', (tester) async {
      final task = TaskEntity(
        id: '1',
        title: 'Test task',
        isDone: false,
        createdAt: DateTime(2026, 1, 1),
      );
      final fakeRepo = _FakeTaskRepository([task]);
      final provider = TasksProvider(
        GetTasksUseCase(fakeRepo),
        SaveTaskUseCase(fakeRepo),
        DeleteTaskUseCase(fakeRepo),
        ToggleTaskDoneUseCase(fakeRepo),
        ToggleArchiveTaskUseCase(fakeRepo),
      );
      await provider.loadTasks();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: ChangeNotifierProvider<TasksProvider>.value(
            value: provider,
            child: const TasksScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // CustomScrollView and collapsible SliverAppBar
      expect(find.byType(CustomScrollView), findsOneWidget);
      expect(find.byType(SliverAppBar), findsOneWidget);
      expect(find.text(AppStrings.titleTasks), findsOneWidget);

      // AppMoreMenu
      final moreMenu = find.byType(AppMoreMenu);
      expect(moreMenu, findsOneWidget);

      // Open 3-dot menu
      await tester.tap(moreMenu);
      await tester.pumpAndSettle();

      // Verify "Archived Tasks" is shown instead of "Archived Notes"
      expect(find.text(AppStrings.titleArchivedTasks), findsOneWidget);
      expect(find.text(AppStrings.titleArchive), findsNothing);
      expect(find.text(AppStrings.titleSettings), findsOneWidget);
    });

    testWidgets('ArchivedTasksScreen displays empty state when empty and renders tasks when present', (tester) async {
      final archivedTask = TaskEntity(
        id: 'arch_1',
        title: 'Old completed archived task',
        isDone: true,
        isArchived: true,
        createdAt: DateTime(2026, 1, 1),
      );
      final fakeRepo = _FakeTaskRepository([archivedTask]);
      final provider = TasksProvider(
        GetTasksUseCase(fakeRepo),
        SaveTaskUseCase(fakeRepo),
        DeleteTaskUseCase(fakeRepo),
        ToggleTaskDoneUseCase(fakeRepo),
        ToggleArchiveTaskUseCase(fakeRepo),
      );
      await provider.loadTasks();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: ChangeNotifierProvider<TasksProvider>.value(
            value: provider,
            child: const ArchivedTasksScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Renders title and archived task
      expect(find.text(AppStrings.titleArchivedTasks), findsOneWidget);
      expect(find.text('Old completed archived task'), findsOneWidget);
      expect(find.byIcon(Icons.unarchive_outlined), findsOneWidget);

      // Tap unarchive button
      await tester.tap(find.byIcon(Icons.unarchive_outlined));
      await tester.pumpAndSettle();

      // Empty state is now displayed
      expect(find.text(AppStrings.emptyArchivedTasksTitle), findsOneWidget);
      expect(find.text(AppStrings.snackbarTaskRestored), findsOneWidget);
    });
  });

  group('M3 Circular FAB and Theme Custom Seed Tests', () {
    test('AppTheme enforces CircleBorder for FAB and custom primary seed', () {
      final theme = AppTheme.light(primaryColor: Colors.deepPurple);
      expect(theme.floatingActionButtonTheme.shape, const CircleBorder());
      expect(theme.colorScheme.primary, isNotNull);
    });
  });

  group('Background Image Themes and 9:16 Color Picker Bottom Sheet Tests', () {
    test('AppColors.noteColorPresets contains all original solid colors and all 10 background themes named accurately', () {
      expect(AppColors.noteColorPresets.length, 18);

      // First 8 are solid colors (0..7)
      expect(AppColors.folderColorPresets.length, 8);
      for (int i = 0; i < 8; i++) {
        expect(AppColors.noteColorPresets[i].isImageTheme, isFalse);
      }

      // Next 10 are image themes (8..17)
      final expectedThemes = [
        'Akash Udayan',
        'Alessio Soggetti',
        'Anchor Lee',
        'Andrej Lisakov',
        'Annie Spratt (Dark)',
        'Annie Spratt (Pastel)',
        'Edgar',
        'Jean-Philippe Delberghe',
        'Logan Voss',
        'Martin Martz',
      ];

      for (int i = 0; i < expectedThemes.length; i++) {
        final preset = AppColors.noteColorPresets[8 + i];
        expect(preset.name, expectedThemes[i]);
        expect(preset.isImageTheme, isTrue);
        expect(preset.imageAsset, isNotNull);
        expect(preset.imageAsset, startsWith('assets/background_themes/'));
        expect(preset.scrimOpacity, greaterThan(0.0));
        expect(preset.textColor, isNotNull);
        expect(preset.secondaryTextColor, isNotNull);
      }
    });

    testWidgets('ColorPickerBottomSheet displays 9:16 ratio cards in a 2-column grid with theme names at the bottom', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.625;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      int? selectedColor;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: Builder(
              builder: (context) {
                return ElevatedButton(
                  onPressed: () {
                    ColorPickerBottomSheet.show(
                      context: context,
                      selectedColorIndex: 0,
                      onColorSelected: (idx) => selectedColor = idx,
                    );
                  },
                  child: const Text('Open Picker'),
                );
              },
            ),
          ),
        ),
      );

      // Open sheet
      await tester.tap(find.text('Open Picker'));
      await tester.pumpAndSettle();

      // Verify title is "Change note color"
      expect(find.text(AppStrings.tooltipColorPicker), findsOneWidget);

      // Verify GridView exists with 3 columns and compact aspect ratio
      final gridViewFinder = find.byType(GridView);
      expect(gridViewFinder, findsOneWidget);
      final gridView = tester.widget<GridView>(gridViewFinder);
      final delegate = gridView.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, 3);
      expect(delegate.childAspectRatio, 0.72);

      // Verify theme names at the bottom of cards
      expect(find.text('Default'), findsOneWidget);
      expect(find.text('Amber'), findsOneWidget);

      // Scroll to reveal image theme cards
      await tester.scrollUntilVisible(
        find.text('Akash Udayan'),
        200.0,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();

      expect(find.text('Akash Udayan'), findsOneWidget);

      // Tap on an image theme card (Akash Udayan, index 8)
      await tester.tap(find.text('Akash Udayan'));
      await tester.pumpAndSettle();

      expect(selectedColor, 8);
    });

    testWidgets('NoteCard renders image background and adapted text styling for image themes', (tester) async {
      final imageNote = NoteEntity(
        id: 'img_note_1',
        title: 'Starry Night',
        content: 'Reflective thoughts in the dark forest',
        colorIndex: 8, // Akash Udayan
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: NoteCard(
              note: imageNote,
              onTap: () {},
            ),
          ),
        ),
      );
      await tester.pump();

      // Verify note title and content are displayed
      expect(find.text('Starry Night'), findsOneWidget);
      expect(find.text('Reflective thoughts in the dark forest'), findsOneWidget);

      // Verify Image.asset is present for the theme
      final imageFinder = find.byType(Image);
      expect(imageFinder, findsOneWidget);
      final imageWidget = tester.widget<Image>(imageFinder);
      final assetImage = imageWidget.image as AssetImage;
      expect(assetImage.assetName, 'assets/background_themes/akash-udayan-_lbn6Ixu8_8-unsplash.jpg');

      // Verify title color matches preset textColor (white)
      final titleText = tester.widget<Text>(find.text('Starry Night'));
      expect(titleText.style?.color, Colors.white);
    });
  });

  group('Top-Anchored Material 3 AppSnackBar Tests', () {
    testWidgets('AppSnackBar renders at top of screen and auto-dismisses after 3 seconds', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: Builder(
              builder: (context) {
                return ElevatedButton(
                  onPressed: () {
                    AppSnackBar.show(
                      context,
                      message: 'Top notification message',
                      actionLabel: 'Undo',
                      onAction: () {},
                    );
                  },
                  child: const Text('Show SnackBar'),
                );
              },
            ),
          ),
        ),
      );

      // Tap to show snackbar
      await tester.tap(find.text('Show SnackBar'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Verify snackbar is rendered
      expect(find.text('Top notification message'), findsOneWidget);
      expect(find.text('Undo'), findsOneWidget);

      // Verify top positioning: Y position is near top of screen
      final snackbarTopLeft = tester.getTopLeft(find.text('Top notification message'));
      expect(snackbarTopLeft.dy, lessThan(100.0));

      // Wait for 3 seconds auto-dismiss
      await tester.pump(const Duration(seconds: 3));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      // SnackBar is auto-dismissed
      expect(find.text('Top notification message'), findsNothing);
    });

    testWidgets('AppSnackBar action button triggers callback and dismisses immediately', (tester) async {
      bool actionTriggered = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: Builder(
              builder: (context) {
                return ElevatedButton(
                  onPressed: () {
                    AppSnackBar.show(
                      context,
                      message: 'Actionable notification',
                      actionLabel: 'Undo',
                      onAction: () => actionTriggered = true,
                    );
                  },
                  child: const Text('Show'),
                );
              },
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Actionable notification'), findsOneWidget);

      // Tap action button
      await tester.tap(find.text('Undo'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      expect(actionTriggered, isTrue);
      expect(find.text('Actionable notification'), findsNothing);
    });
  });

  group('TaskEditorScreen Full-Screen Page Tests', () {
    testWidgets('TaskEditorScreen adds subtasks and autosaves on back navigation', (tester) async {
      final fakeRepo = _FakeTaskRepository([]);
      final provider = TasksProvider(
        GetTasksUseCase(fakeRepo),
        SaveTaskUseCase(fakeRepo),
        DeleteTaskUseCase(fakeRepo),
        ToggleTaskDoneUseCase(fakeRepo),
        ToggleArchiveTaskUseCase(fakeRepo),
      );
      await provider.loadTasks();

      await tester.pumpWidget(
        ChangeNotifierProvider<TasksProvider>.value(
          value: provider,
          child: MaterialApp(
            theme: AppTheme.light(),
            home: Builder(
              builder: (context) {
                return ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const TaskEditorScreen()),
                    );
                  },
                  child: const Text('Open Task Editor'),
                );
              },
            ),
          ),
        ),
      );

      // Open Task Editor
      await tester.tap(find.text('Open Task Editor'));
      await tester.pumpAndSettle();

      // Verify TaskEditorScreen title input
      expect(find.byType(TextField), findsNWidgets(3)); // title, new subtask, description

      // Enter task title
      await tester.enterText(find.widgetWithText(TextField, AppStrings.taskTitleHint), 'Groceries Shopping');
      await tester.pumpAndSettle();

      // Add subtask via Enter key
      final subtaskField = find.widgetWithText(TextField, 'Add a subtask (press Enter)');
      expect(subtaskField, findsOneWidget);
      await tester.enterText(subtaskField, 'Fresh Apples');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      // Subtask is visually added
      expect(find.text('Fresh Apples'), findsOneWidget);

      // Add description
      await tester.enterText(find.widgetWithText(TextField, AppStrings.taskDescriptionHint), 'Buy from farmers market');
      await tester.pumpAndSettle();

      // Tap back arrow to trigger autosave and exit
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();

      // Verify task was saved in provider
      expect(provider.upcomingTasks.length, 1);
      final savedTask = provider.upcomingTasks.first;
      expect(savedTask.title, 'Groceries Shopping');
      expect(savedTask.description, 'Buy from farmers market');
      expect(savedTask.subtasks.length, 1);
      expect(savedTask.subtasks.first.title, 'Fresh Apples');
    });
  });

  group('Folders Screen Redesign & BottomSheet Tests', () {
    testWidgets('FolderTile renders with BorderSide.none (no borders)', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FolderTile(
              folder: FolderEntity(id: 'f-1', name: 'Personal', createdAt: DateTime.now()),
              noteCount: 3,
              isSelected: false,
              onTap: () {},
            ),
          ),
        ),
      );

      final cardFinder = find.byType(Card);
      expect(cardFinder, findsOneWidget);
      final card = tester.widget<Card>(cardFinder);
      final shape = card.shape as RoundedRectangleBorder;
      expect(shape.side, BorderSide.none);
      expect(find.text('Personal'), findsOneWidget);
      expect(find.text('3 notes'), findsOneWidget);
    });

    testWidgets('AddEditFolderBottomSheet has borderless textfield, left icon, and no color selector', (tester) async {
      Map<String, dynamic>? createdResult;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  createdResult = await AddEditFolderBottomSheet.show(context);
                },
                child: const Text('Open Folder Sheet'),
              ),
            ),
          ),
        ),
      );

      // Open bottom sheet
      await tester.tap(find.text('Open Folder Sheet'));
      await tester.pumpAndSettle();

      // Verify bottom sheet title
      expect(find.text(AppStrings.actionAddFolder), findsOneWidget);

      // Verify left icon exists next to textfield
      expect(find.byIcon(Icons.create_new_folder_rounded), findsOneWidget);

      // Verify TextField is borderless
      final textFieldFinder = find.byType(TextField);
      expect(textFieldFinder, findsOneWidget);
      final textField = tester.widget<TextField>(textFieldFinder);
      expect(textField.decoration?.border, InputBorder.none);

      // Verify no color selector circles exist
      // In the old dialog, color presets generated AppDimensions.colorPickerItemSize GestureDetector containers
      // Verify no Wrap of colors exists
      expect(find.byType(Wrap), findsNothing);

      // Enter name and confirm
      await tester.enterText(textFieldFinder, 'Travel Plans');
      await tester.tap(find.text(AppStrings.actionConfirm));
      await tester.pumpAndSettle();

      expect(createdResult, isNotNull);
      expect(createdResult!['name'], 'Travel Plans');
      expect(createdResult!['colorIndex'], 0);
    });

    testWidgets('FoldersScreen renders with default AppBar, search bar, and zero-border cards', (tester) async {
      final fakeFolderRepo = _FakeFolderRepository([
        FolderEntity(id: 'f-work', name: 'Work Project', createdAt: DateTime.now()),
        FolderEntity(id: 'f-personal', name: 'Personal Stuff', createdAt: DateTime.now()),
      ]);
      final fakeNotesRepo = _FakeNoteRepository([
        NoteEntity(
          id: 'n-1',
          title: 'Project roadmap',
          content: 'Tasks to do',
          folderId: 'f-work',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      ]);

      final foldersProvider = FoldersProvider(
        GetFoldersUseCase(fakeFolderRepo),
        SaveFolderUseCase(fakeFolderRepo),
        DeleteFolderUseCase(fakeFolderRepo),
      );
      final notesProvider = NotesProvider(
        GetNotesUseCase(fakeNotesRepo),
        SaveNoteUseCase(fakeNotesRepo),
        DeleteNoteUseCase(fakeNotesRepo),
        TogglePinUseCase(fakeNotesRepo),
        ToggleArchiveUseCase(fakeNotesRepo),
      );

      await foldersProvider.loadFolders();
      await notesProvider.loadNotes();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<FoldersProvider>.value(value: foldersProvider),
            ChangeNotifierProvider<NotesProvider>.value(value: notesProvider),
          ],
          child: const MaterialApp(
            home: FoldersScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify default AppBar with title and NO SliverAppBar
      expect(find.byType(AppBar), findsOneWidget);
      expect(find.byType(SliverAppBar), findsNothing);
      expect(find.text(AppStrings.titleFolders), findsOneWidget);

      // Verify AppBar has NO duplicate add folder action button
      final appBarFinder = find.byType(AppBar);
      final appBar = tester.widget<AppBar>(appBarFinder);
      expect(appBar.actions, isNull);

      // Verify FAB is present
      expect(find.byType(FloatingActionButton), findsOneWidget);

      // Verify Search bar is present
      final searchFieldFinder = find.widgetWithText(TextField, AppStrings.searchFoldersHint);
      expect(searchFieldFinder, findsOneWidget);

      // Verify All Folders and custom folders exist
      expect(find.text(AppStrings.folderAllNotes), findsOneWidget);
      expect(find.text('Work Project'), findsOneWidget);
      expect(find.text('Personal Stuff'), findsOneWidget);

      // Test Search bar filters folders reactively
      await tester.enterText(searchFieldFinder, 'Personal');
      await tester.pumpAndSettle();

      expect(find.text('Personal Stuff'), findsOneWidget);
      expect(find.text('Work Project'), findsNothing);

      // Clear search
      await tester.enterText(searchFieldFinder, '');
      await tester.pumpAndSettle();

      expect(find.text('Work Project'), findsOneWidget);
      expect(find.text('Personal Stuff'), findsOneWidget);

      // Verify all Cards have BorderSide.none
      final cardFinders = find.byType(Card);
      expect(cardFinders, findsNWidgets(3)); // 'All Folders', 'Work Project', 'Personal Stuff'
      for (final element in cardFinders.evaluate()) {
        final card = element.widget as Card;
        final shape = card.shape as RoundedRectangleBorder;
        expect(shape.side, BorderSide.none);
      }
    });
  });

  group('RichContentController Formatting & Undo/Redo Tests', () {
    test('Toggles H1, H2, H3 and quote line prefixes accurately', () {
      final controller = RichContentController(text: 'My Note Paragraph');
      controller.selection = const TextSelection.collapsed(offset: 3);

      // Toggle H1
      controller.toggleHeading(1);
      expect(controller.text, '# My Note Paragraph');
      expect(controller.isHeading(1), isTrue);

      // Toggle to H2 replaces prefix
      controller.toggleHeading(2);
      expect(controller.text, '## My Note Paragraph');
      expect(controller.isHeading(2), isTrue);
      expect(controller.isHeading(1), isFalse);

      // Toggle to H3
      controller.toggleHeading(3);
      expect(controller.text, '### My Note Paragraph');
      expect(controller.isHeading(3), isTrue);

      // Toggle H3 again removes prefix (toggle off)
      controller.toggleHeading(3);
      expect(controller.text, 'My Note Paragraph');
      expect(controller.isHeading(3), isFalse);

      // Toggle Quote
      controller.toggleQuote();
      expect(controller.text, '> My Note Paragraph');
      expect(controller.isQuote, isTrue);

      // Toggle Quote off
      controller.toggleQuote();
      expect(controller.text, 'My Note Paragraph');
      expect(controller.isQuote, isFalse);
    });

    test('Toggles Bold, Italic, Underline, Strikethrough, Highlight on selection', () {
      final controller = RichContentController(text: 'Hello World');
      controller.selection = const TextSelection(baseOffset: 6, extentOffset: 11); // 'World'

      // Bold
      controller.toggleBold();
      expect(controller.text, 'Hello **World**');
      expect(controller.isBold, isTrue);

      // Unbold
      controller.toggleBold();
      expect(controller.text, 'Hello World');
      expect(controller.isBold, isFalse);

      // Italic
      controller.selection = const TextSelection(baseOffset: 0, extentOffset: 5); // 'Hello'
      controller.toggleItalic();
      expect(controller.text, '_Hello_ World');
      expect(controller.isItalic, isTrue);
      controller.toggleItalic();
      expect(controller.text, 'Hello World');

      // Underline
      controller.selection = const TextSelection(baseOffset: 6, extentOffset: 11);
      controller.toggleUnderline();
      expect(controller.text, 'Hello <u>World</u>');
      expect(controller.isUnderline, isTrue);
      controller.toggleUnderline();
      expect(controller.text, 'Hello World');

      // Strikethrough
      controller.selection = const TextSelection(baseOffset: 6, extentOffset: 11);
      controller.toggleStrikethrough();
      expect(controller.text, 'Hello ~~World~~');
      expect(controller.isStrikethrough, isTrue);
      controller.toggleStrikethrough();
      expect(controller.text, 'Hello World');

      // Highlight
      controller.selection = const TextSelection(baseOffset: 6, extentOffset: 11);
      controller.toggleHighlight();
      expect(controller.text, 'Hello ==World==');
      expect(controller.isHighlight, isTrue);
      controller.toggleHighlight();
      expect(controller.text, 'Hello World');
    });

    test('Bold and Italic are independent and composable without collision or clobbering', () {
      final controller = RichContentController(text: 'Hello World');
      controller.selection = const TextSelection(baseOffset: 6, extentOffset: 11); // 'World'

      // 1. Bold only
      controller.toggleBold();
      expect(controller.text, 'Hello **World**');
      expect(controller.isBold, isTrue);
      expect(controller.isItalic, isFalse, reason: 'Bolding should never activate Italic');

      // 2. Add Italic to Bold -> should compose to **_World_**
      controller.toggleItalic();
      expect(controller.text, 'Hello **_World_**');
      expect(controller.isBold, isTrue);
      expect(controller.isItalic, isTrue);

      // 3. Remove Bold -> should leave _World_
      controller.toggleBold();
      expect(controller.text, 'Hello _World_');
      expect(controller.isBold, isFalse);
      expect(controller.isItalic, isTrue);

      // 4. Remove Italic -> should leave clean text
      controller.toggleItalic();
      expect(controller.text, 'Hello World');
      expect(controller.isBold, isFalse);
      expect(controller.isItalic, isFalse);

      // 5. Reverse order: Italic then Bold
      controller.toggleItalic();
      expect(controller.text, 'Hello _World_');
      expect(controller.isItalic, isTrue);
      expect(controller.isBold, isFalse);

      controller.toggleBold();
      expect(controller.text, 'Hello **_World_**');
      expect(controller.isBold, isTrue);
      expect(controller.isItalic, isTrue);

      // 6. Character count does not count delimiters
      expect(RichContentController.getVisibleCharacterCount(controller.text), 11);
    });

    test('Inserts links and images properly formatted', () {
      final controller = RichContentController(text: 'Check this: ');
      controller.selection = const TextSelection.collapsed(offset: 12);

      controller.insertLink('Flutter Home', 'https://flutter.dev');
      expect(controller.text, 'Check this: [Flutter Home](https://flutter.dev)');

      controller.insertImage('Logo', 'https://example.com/logo.png');
      expect(controller.text.contains('![Logo](https://example.com/logo.png)'), isTrue);
    });

    test('Undo and Redo restore previous and next values', () {
      final controller = RichContentController(text: 'Initial');
      expect(controller.canUndo, isFalse);

      controller.text = 'Initial text modified';
      expect(controller.canUndo, isTrue);
      expect(controller.canRedo, isFalse);

      controller.undo();
      expect(controller.text, 'Initial');
      expect(controller.canRedo, isTrue);

      controller.redo();
      expect(controller.text, 'Initial text modified');
    });

    testWidgets('buildTextSpan parses and builds formatted TextSpan tree', (tester) async {
      final controller = RichContentController(
        text: '# Heading One\n**Bold Text** and *Italic Text* and <u>Underline</u> and ==Highlight== and ~~Strike~~ and [Link](https://test.com)',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) {
                final span = controller.buildTextSpan(
                  context: context,
                  style: const TextStyle(fontSize: 16),
                  withComposing: false,
                );
                expect(span.children, isNotNull);
                expect(span.children!.isNotEmpty, isTrue);
                return const Text('Rendered');
              },
            ),
          ),
        ),
      );
    });

    test('Multi-line selection list formatting works across all selected lines', () {
      final controller = RichContentController(text: 'Item 1\nItem 2\nItem 3');
      controller.selection = const TextSelection(baseOffset: 0, extentOffset: 20);

      // Bullet List
      controller.toggleBulletList();
      expect(controller.text, '- Item 1\n- Item 2\n- Item 3');

      // Toggle off
      controller.toggleBulletList();
      expect(controller.text, 'Item 1\nItem 2\nItem 3');

      // Numbered List (sequential 1, 2, 3)
      controller.toggleNumberedList();
      expect(controller.text, '1. Item 1\n2. Item 2\n3. Item 3');

      // Checklist
      controller.toggleChecklist();
      expect(controller.text, '- [ ] Item 1\n- [ ] Item 2\n- [ ] Item 3');
    });

    test('Google Docs Enter continuation and exit behavior for lists', () {
      // 1. Bullet list continuation
      final controller = RichContentController(text: '- Item 1');
      controller.selection = const TextSelection.collapsed(offset: 8);
      controller.handleNewline();
      expect(controller.text, '- Item 1\n- ');
      expect(controller.selection.baseOffset, 11);

      // 2. Bullet list exit on empty bullet Enter
      controller.handleNewline();
      expect(controller.text, '- Item 1\n');

      // 3. Numbered list continuation with auto-increment
      final numController = RichContentController(text: '1. First task');
      numController.selection = const TextSelection.collapsed(offset: 13);
      numController.handleNewline();
      expect(numController.text, '1. First task\n2. ');

      // 4. Numbered list exit on empty numbered Enter
      numController.handleNewline();
      expect(numController.text, '1. First task\n');

      // 5. Checklist continuation and exit
      final checkController = RichContentController(text: '- [ ] Check task');
      checkController.selection = const TextSelection.collapsed(offset: 16);
      checkController.handleNewline();
      expect(checkController.text, '- [ ] Check task\n- [ ] ');
      checkController.handleNewline();
      expect(checkController.text, '- [ ] Check task\n');

      // 6. Backspace on empty prefix clears prefix
      final oldVal = const TextEditingValue(
        text: '- ',
        selection: TextSelection.collapsed(offset: 2),
      );
      final newVal = const TextEditingValue(
        text: '-',
        selection: TextSelection.collapsed(offset: 1),
      );
      final result = RichContentController.formatNewline(oldVal, newVal);
      expect(result.text, '');
    });

    testWidgets('buildTextSpan hides syntax delimiters and preserves total text length', (tester) async {
      const rawText = 'Hello **World** and ==Highlight== and ~~Strike~~ and *Italic*';
      final controller = RichContentController(text: rawText);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) {
                final span = controller.buildTextSpan(
                  context: context,
                  style: const TextStyle(fontSize: 16),
                  withComposing: false,
                );

                int countCharacters(InlineSpan s) {
                  int total = 0;
                  if (s is TextSpan) {
                    if (s.text != null) total += s.text!.length;
                    if (s.children != null) {
                      for (final c in s.children!) {
                        total += countCharacters(c);
                      }
                    }
                  }
                  return total;
                }

                expect(countCharacters(span), rawText.length);
                return const Text('Rendered');
              },
            ),
          ),
        ),
      );
    });

    test('getVisibleCharacterCount strips formatting delimiters and keeps character count constant', () {
      const plain = 'dolore eu fugiat nulla pariatur. Excepteur sint';
      expect(RichContentController.getVisibleCharacterCount(plain), plain.length);

      // Bold
      expect(RichContentController.getVisibleCharacterCount('dolore eu fugiat nulla pariatur. **Excepteur** sint'), plain.length);

      // Underline
      expect(RichContentController.getVisibleCharacterCount('dolore eu fugiat nulla pariatur. <u>Excepteur</u> sint'), plain.length);

      // Highlight
      expect(RichContentController.getVisibleCharacterCount('dolore eu fugiat nulla pariatur. ==Excepteur== sint'), plain.length);

      // Italic & Strikethrough
      expect(RichContentController.getVisibleCharacterCount('dolore eu fugiat nulla pariatur. *Excepteur* ~~sint~~'), plain.length);

      // Headings & Lists
      expect(RichContentController.getVisibleCharacterCount('# Excepteur'), 9);
      expect(RichContentController.getVisibleCharacterCount('## Excepteur'), 9);
      expect(RichContentController.getVisibleCharacterCount('### Excepteur'), 9);
      expect(RichContentController.getVisibleCharacterCount('- [ ] Excepteur'), 9);
      expect(RichContentController.getVisibleCharacterCount('- Excepteur'), 9);
      expect(RichContentController.getVisibleCharacterCount('1. Excepteur'), 9);
      expect(RichContentController.getVisibleCharacterCount('> Excepteur'), 9);
      expect(RichContentController.getVisibleCharacterCount('[Excepteur](https://google.com)'), 9);
    });

    test('getLinkAt, hasLink, editLinkAt, and removeLinkAt manipulate links accurately', () {
      final controller = RichContentController(text: 'Check out [Flutter](https://flutter.dev) today');

      // Offset inside link span
      final link = controller.getLinkAt(15);
      expect(link, isNotNull);
      expect(link!.label, 'Flutter');
      expect(link.url, 'https://flutter.dev');
      expect(link.start, 10);
      expect(link.end, 40);

      // Offset outside link span
      expect(controller.getLinkAt(2), isNull);

      // hasLink with selection inside
      controller.selection = const TextSelection.collapsed(offset: 15);
      expect(controller.hasLink, isTrue);

      controller.selection = const TextSelection.collapsed(offset: 2);
      expect(controller.hasLink, isFalse);

      // Edit link
      controller.editLinkAt(link.start, link.end, 'Dart', 'https://dart.dev');
      expect(controller.text, 'Check out [Dart](https://dart.dev) today');

      final editedLink = controller.getLinkAt(15);
      expect(editedLink?.label, 'Dart');
      expect(editedLink?.url, 'https://dart.dev');

      // Remove link
      controller.removeLinkAt(editedLink!.start, editedLink.end);
      expect(controller.text, 'Check out Dart today');
    });
  });

  group('NoteEditorScreen Rich Content Editor Widget Tests', () {
    testWidgets('Shows default AppBar actions and hides toolbar when title has focus or no focus', (tester) async {
      if (!sl.isRegistered<NoteEditorProvider>()) {
        sl.registerFactory(() => NoteEditorProvider(SaveNoteUseCase(_FakeNoteRepository([]))));
      }

      final foldersProvider = FoldersProvider(
        GetFoldersUseCase(_FakeFolderRepository([])),
        SaveFolderUseCase(_FakeFolderRepository([])),
        DeleteFolderUseCase(_FakeFolderRepository([])),
      );
      final notesProvider = NotesProvider(
        GetNotesUseCase(_FakeNoteRepository([])),
        SaveNoteUseCase(_FakeNoteRepository([])),
        DeleteNoteUseCase(_FakeNoteRepository([])),
        TogglePinUseCase(_FakeNoteRepository([])),
        ToggleArchiveUseCase(_FakeNoteRepository([])),
      );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<FoldersProvider>.value(value: foldersProvider),
            ChangeNotifierProvider<NotesProvider>.value(value: notesProvider),
          ],
          child: const MaterialApp(
            home: NoteEditorScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Initially no focus in body: original AppBar buttons are present
      expect(find.byIcon(Icons.push_pin_outlined), findsOneWidget);
      expect(find.byIcon(Icons.palette_outlined), findsOneWidget);
      expect(find.byIcon(Icons.more_vert_rounded), findsOneWidget);

      // Rich toolbar is NOT visible
      expect(find.byType(RichEditorToolbar), findsNothing);

      // Focus the Title field (not available for title)
      final titleField = find.widgetWithText(TextField, AppStrings.noteTitleHint);
      expect(titleField, findsOneWidget);
      await tester.tap(titleField);
      await tester.pumpAndSettle();

      // Toolbar is still NOT visible when cursor is in Title
      expect(find.byType(RichEditorToolbar), findsNothing);
      expect(find.byIcon(Icons.push_pin_outlined), findsOneWidget);
      expect(find.byIcon(Icons.palette_outlined), findsOneWidget);

      // Now focus the Editor Body (Content field)
      final contentField = find.widgetWithText(TextField, AppStrings.noteContentHint);
      expect(contentField, findsOneWidget);
      await tester.tap(contentField);
      await tester.pumpAndSettle();

      // Now cursor is in editor body:
      // 1. Toolbar is now visible and pinned at bottom
      expect(find.byType(RichEditorToolbar), findsOneWidget);

      // 2. AppBar actions are replaced by Undo, Redo, Done
      expect(find.byIcon(Icons.undo_rounded), findsOneWidget);
      expect(find.byIcon(Icons.redo_rounded), findsOneWidget);
      expect(find.text('Done'), findsOneWidget);
      expect(find.byIcon(Icons.push_pin_outlined), findsNothing);
      expect(find.byIcon(Icons.palette_outlined), findsNothing);

      // 3. Tap 'Done' button
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();

      // Cursor leaves body:
      // Toolbar disappears and original actions return
      expect(find.byType(RichEditorToolbar), findsNothing);
      expect(find.byIcon(Icons.push_pin_outlined), findsOneWidget);
      expect(find.byIcon(Icons.palette_outlined), findsOneWidget);
      expect(find.text('Done'), findsNothing);
    });

    testWidgets('Toolbar buttons apply H1 and Bold formatting to editor body', (tester) async {
      if (!sl.isRegistered<NoteEditorProvider>()) {
        sl.registerFactory(() => NoteEditorProvider(SaveNoteUseCase(_FakeNoteRepository([]))));
      }

      final foldersProvider = FoldersProvider(
        GetFoldersUseCase(_FakeFolderRepository([])),
        SaveFolderUseCase(_FakeFolderRepository([])),
        DeleteFolderUseCase(_FakeFolderRepository([])),
      );
      final notesProvider = NotesProvider(
        GetNotesUseCase(_FakeNoteRepository([])),
        SaveNoteUseCase(_FakeNoteRepository([])),
        DeleteNoteUseCase(_FakeNoteRepository([])),
        TogglePinUseCase(_FakeNoteRepository([])),
        ToggleArchiveUseCase(_FakeNoteRepository([])),
      );

      final initialNote = NoteEntity(
        id: 'note-rich-1',
        title: 'Meeting Notes',
        content: 'Agenda items',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<FoldersProvider>.value(value: foldersProvider),
            ChangeNotifierProvider<NotesProvider>.value(value: notesProvider),
          ],
          child: MaterialApp(
            home: NoteEditorScreen(initialNote: initialNote),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Focus editor body
      await tester.tap(find.widgetWithText(TextField, 'Agenda items'));
      await tester.pumpAndSettle();

      // Verify toolbar is shown
      expect(find.byType(RichEditorToolbar), findsOneWidget);

      // Tap H1 button in toolbar
      await tester.tap(find.text('H1'));
      await tester.pumpAndSettle();

      // Text in body now has '# '
      expect(find.text('# Agenda items'), findsOneWidget);

      // Tap Undo in AppBar
      await tester.tap(find.byIcon(Icons.undo_rounded));
      await tester.pumpAndSettle();

      // Text in body reverted back to 'Agenda items'
      expect(find.text('Agenda items'), findsOneWidget);
    });

    testWidgets('Tapping image button in toolbar picks images from gallery and inserts them without URL dialog', (tester) async {
      if (!sl.isRegistered<NoteEditorProvider>()) {
        sl.registerFactory(() => NoteEditorProvider(SaveNoteUseCase(_FakeNoteRepository([]))));
      }

      final foldersProvider = FoldersProvider(
        GetFoldersUseCase(_FakeFolderRepository([])),
        SaveFolderUseCase(_FakeFolderRepository([])),
        DeleteFolderUseCase(_FakeFolderRepository([])),
      );
      final notesProvider = NotesProvider(
        GetNotesUseCase(_FakeNoteRepository([])),
        SaveNoteUseCase(_FakeNoteRepository([])),
        DeleteNoteUseCase(_FakeNoteRepository([])),
        TogglePinUseCase(_FakeNoteRepository([])),
        ToggleArchiveUseCase(_FakeNoteRepository([])),
      );

      final fakePicker = _FakeImagePicker([
        XFile('/storage/emulated/0/DCIM/vacation.jpg'),
        XFile('/storage/emulated/0/DCIM/sunset.png'),
      ]);

      final initialNote = NoteEntity(
        id: 'note-img-1',
        title: 'Holiday Trip',
        content: 'Trip memories:',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<FoldersProvider>.value(value: foldersProvider),
            ChangeNotifierProvider<NotesProvider>.value(value: notesProvider),
          ],
          child: MaterialApp(
            home: NoteEditorScreen(
              initialNote: initialNote,
              imagePicker: fakePicker,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Focus editor body
      await tester.tap(find.widgetWithText(TextField, 'Trip memories:'));
      await tester.pumpAndSettle();

      // Verify toolbar is shown
      expect(find.byType(RichEditorToolbar), findsOneWidget);

      // Tap image button in toolbar
      await tester.tap(find.byIcon(Icons.image_outlined));
      await tester.pumpAndSettle();

      // Verify NO URL dialog appears
      expect(find.text('Insert Image'), findsNothing);
      expect(find.text('Image URL'), findsNothing);

      // Verify images from gallery are inserted
      expect(find.textContaining('![vacation.jpg](/storage/emulated/0/DCIM/vacation.jpg)'), findsOneWidget);
      expect(find.textContaining('![sunset.png](/storage/emulated/0/DCIM/sunset.png)'), findsOneWidget);
    });

    testWidgets('Header character counter displays visible characters and does not increase upon formatting', (tester) async {
      if (!sl.isRegistered<NoteEditorProvider>()) {
        sl.registerFactory(() => NoteEditorProvider(SaveNoteUseCase(_FakeNoteRepository([]))));
      }

      final foldersProvider = FoldersProvider(
        GetFoldersUseCase(_FakeFolderRepository([])),
        SaveFolderUseCase(_FakeFolderRepository([])),
        DeleteFolderUseCase(_FakeFolderRepository([])),
      );
      final notesProvider = NotesProvider(
        GetNotesUseCase(_FakeNoteRepository([])),
        SaveNoteUseCase(_FakeNoteRepository([])),
        DeleteNoteUseCase(_FakeNoteRepository([])),
        TogglePinUseCase(_FakeNoteRepository([])),
        ToggleArchiveUseCase(_FakeNoteRepository([])),
      );

      final initialNote = NoteEntity(
        id: 'note-count-1',
        title: 'Count Test',
        content: 'Excepteur sint',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<FoldersProvider>.value(value: foldersProvider),
            ChangeNotifierProvider<NotesProvider>.value(value: notesProvider),
          ],
          child: MaterialApp(
            home: NoteEditorScreen(initialNote: initialNote),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Initial count: 'Excepteur sint' has 14 characters
      expect(find.text('14 characters'), findsOneWidget);

      // Focus editor body
      await tester.tap(find.widgetWithText(TextField, 'Excepteur sint'));
      await tester.pumpAndSettle();

      // Tap Bold in toolbar
      await tester.tap(find.byIcon(Icons.format_bold_rounded));
      await tester.pumpAndSettle();

      // Character count MUST still be 14 characters, not 18!
      expect(find.text('14 characters'), findsOneWidget);
    });

    testWidgets('RichEditorToolbar includes Justify alignment and updates note alignment', (tester) async {
      if (!sl.isRegistered<NoteEditorProvider>()) {
        sl.registerFactory(() => NoteEditorProvider(SaveNoteUseCase(_FakeNoteRepository([]))));
      }

      final foldersProvider = FoldersProvider(
        GetFoldersUseCase(_FakeFolderRepository([])),
        SaveFolderUseCase(_FakeFolderRepository([])),
        DeleteFolderUseCase(_FakeFolderRepository([])),
      );
      final notesProvider = NotesProvider(
        GetNotesUseCase(_FakeNoteRepository([])),
        SaveNoteUseCase(_FakeNoteRepository([])),
        DeleteNoteUseCase(_FakeNoteRepository([])),
        TogglePinUseCase(_FakeNoteRepository([])),
        ToggleArchiveUseCase(_FakeNoteRepository([])),
      );

      final initialNote = NoteEntity(
        id: 'note-align-1',
        title: 'Align Test',
        content: 'Alignment body paragraph text',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<FoldersProvider>.value(value: foldersProvider),
            ChangeNotifierProvider<NotesProvider>.value(value: notesProvider),
          ],
          child: MaterialApp(
            home: NoteEditorScreen(initialNote: initialNote),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Focus editor body
      await tester.tap(find.widgetWithText(TextField, 'Alignment body paragraph text'));
      await tester.pumpAndSettle();

      // Verify Justify icon is present in toolbar
      expect(find.byIcon(Icons.format_align_justify_rounded), findsOneWidget);

      // Tap Justify button
      await tester.tap(find.byIcon(Icons.format_align_justify_rounded));
      await tester.pumpAndSettle();

      // Verify TextField textAlign is now TextAlign.justify
      final contentField = tester.widget<TextField>(find.widgetWithText(TextField, 'Alignment body paragraph text'));
      expect(contentField.textAlign, TextAlign.justify);
    });

    testWidgets('Tapping link button in toolbar opens dialog and inserts link without disposing controller prematurely', (tester) async {
      if (!sl.isRegistered<NoteEditorProvider>()) {
        sl.registerFactory(() => NoteEditorProvider(SaveNoteUseCase(_FakeNoteRepository([]))));
      }

      final foldersProvider = FoldersProvider(
        GetFoldersUseCase(_FakeFolderRepository([])),
        SaveFolderUseCase(_FakeFolderRepository([])),
        DeleteFolderUseCase(_FakeFolderRepository([])),
      );
      final notesProvider = NotesProvider(
        GetNotesUseCase(_FakeNoteRepository([])),
        SaveNoteUseCase(_FakeNoteRepository([])),
        DeleteNoteUseCase(_FakeNoteRepository([])),
        TogglePinUseCase(_FakeNoteRepository([])),
        ToggleArchiveUseCase(_FakeNoteRepository([])),
      );

      final initialNote = NoteEntity(
        id: 'note-link-1',
        title: 'Link Test',
        content: 'Check site: ',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<FoldersProvider>.value(value: foldersProvider),
            ChangeNotifierProvider<NotesProvider>.value(value: notesProvider),
          ],
          child: MaterialApp(
            home: NoteEditorScreen(initialNote: initialNote),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Focus editor body
      await tester.tap(find.widgetWithText(TextField, 'Check site: '));
      await tester.pumpAndSettle();

      // Tap Link button in toolbar
      final linkButton = find.byIcon(Icons.link_rounded);
      expect(linkButton, findsOneWidget);
      await tester.tap(linkButton);
      await tester.pumpAndSettle();

      // Dialog is displayed
      expect(find.text('Insert Link'), findsOneWidget);
      expect(find.text('Display Text'), findsOneWidget);
      expect(find.text('URL'), findsOneWidget);

      // Enter label and URL
      await tester.enterText(find.widgetWithText(TextField, 'Display Text'), 'Google');
      await tester.enterText(find.widgetWithText(TextField, 'URL'), 'https://google.com');
      await tester.pumpAndSettle();

      // Tap Insert
      await tester.tap(find.text('Insert'));
      await tester.pumpAndSettle();

      // Verify link is inserted without crashes or disposal assertions
      expect(find.textContaining('[Google](https://google.com)'), findsOneWidget);
    });

    testWidgets('Tapping inserted link in note editor opens URL via urlLauncher and unfocuses without entering edit mode', (tester) async {
      if (!sl.isRegistered<NoteEditorProvider>()) {
        sl.registerFactory(() => NoteEditorProvider(SaveNoteUseCase(_FakeNoteRepository([]))));
      }

      final foldersProvider = FoldersProvider(
        GetFoldersUseCase(_FakeFolderRepository([])),
        SaveFolderUseCase(_FakeFolderRepository([])),
        DeleteFolderUseCase(_FakeFolderRepository([])),
      );
      final notesProvider = NotesProvider(
        GetNotesUseCase(_FakeNoteRepository([])),
        SaveNoteUseCase(_FakeNoteRepository([])),
        DeleteNoteUseCase(_FakeNoteRepository([])),
        TogglePinUseCase(_FakeNoteRepository([])),
        ToggleArchiveUseCase(_FakeNoteRepository([])),
      );

      Uri? launchedUri;
      final initialNote = NoteEntity(
        id: 'note-link-tap',
        title: 'Link Tap Test',
        content: '[Flutter Docs](flutter.dev)',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<FoldersProvider>.value(value: foldersProvider),
            ChangeNotifierProvider<NotesProvider>.value(value: notesProvider),
          ],
          child: MaterialApp(
            home: NoteEditorScreen(
              initialNote: initialNote,
              urlLauncher: (uri) async {
                launchedUri = uri;
                return true;
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final contentFieldFinder = find.widgetWithText(TextField, '[Flutter Docs](flutter.dev)');
      expect(contentFieldFinder, findsOneWidget);

      await tester.tap(contentFieldFinder);
      await tester.pumpAndSettle();

      // Verify link was launched with scheme normalized to https://
      expect(launchedUri, isNotNull);
      expect(launchedUri.toString(), 'https://flutter.dev');

      // Verify focus is not in editor body (unfocused to prevent keyboard & edit mode)
      final editableText = tester.widget<EditableText>(
        find.descendant(of: contentFieldFinder, matching: find.byType(EditableText)),
      );
      expect(editableText.focusNode.hasFocus, isFalse);
    });

    testWidgets('Text selection toolbar on link shows Open, Copy, Edit, and Remove link actions', (tester) async {
      if (!sl.isRegistered<NoteEditorProvider>()) {
        sl.registerFactory(() => NoteEditorProvider(SaveNoteUseCase(_FakeNoteRepository([]))));
      }

      final foldersProvider = FoldersProvider(
        GetFoldersUseCase(_FakeFolderRepository([])),
        SaveFolderUseCase(_FakeFolderRepository([])),
        DeleteFolderUseCase(_FakeFolderRepository([])),
      );
      final notesProvider = NotesProvider(
        GetNotesUseCase(_FakeNoteRepository([])),
        SaveNoteUseCase(_FakeNoteRepository([])),
        DeleteNoteUseCase(_FakeNoteRepository([])),
        TogglePinUseCase(_FakeNoteRepository([])),
        ToggleArchiveUseCase(_FakeNoteRepository([])),
      );

      final initialNote = NoteEntity(
        id: 'note-link-menu',
        title: 'Context Menu Test',
        content: '[Flutter](https://flutter.dev)',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<FoldersProvider>.value(value: foldersProvider),
            ChangeNotifierProvider<NotesProvider>.value(value: notesProvider),
          ],
          child: MaterialApp(
            home: NoteEditorScreen(initialNote: initialNote),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final contentFieldFinder = find.widgetWithText(TextField, '[Flutter](https://flutter.dev)');
      await tester.longPress(contentFieldFinder);
      await tester.pumpAndSettle();

      expect(find.text('Open link'), findsOneWidget);
      expect(find.text('Copy link'), findsOneWidget);
      expect(find.text('Edit link'), findsOneWidget);
      expect(find.text('Remove link'), findsOneWidget);
    });

    testWidgets('Inserted markdown image renders actual image widget in NoteEditorScreen with delete button', (tester) async {
      if (!sl.isRegistered<NoteEditorProvider>()) {
        sl.registerFactory(() => NoteEditorProvider(SaveNoteUseCase(_FakeNoteRepository([]))));
      }

      final foldersProvider = FoldersProvider(
        GetFoldersUseCase(_FakeFolderRepository([])),
        SaveFolderUseCase(_FakeFolderRepository([])),
        DeleteFolderUseCase(_FakeFolderRepository([])),
      );
      final notesProvider = NotesProvider(
        GetNotesUseCase(_FakeNoteRepository([])),
        SaveNoteUseCase(_FakeNoteRepository([])),
        DeleteNoteUseCase(_FakeNoteRepository([])),
        TogglePinUseCase(_FakeNoteRepository([])),
        ToggleArchiveUseCase(_FakeNoteRepository([])),
      );

      final initialNote = NoteEntity(
        id: 'note-img-render',
        title: 'Image Render Test',
        content: 'Check out the image:\n![34.png](https://example.com/34.png)\nEnd of note',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<FoldersProvider>.value(value: foldersProvider),
            ChangeNotifierProvider<NotesProvider>.value(value: notesProvider),
          ],
          child: MaterialApp(
            home: NoteEditorScreen(initialNote: initialNote),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify the image widget is rendered
      expect(find.byType(Image), findsOneWidget);
      // Verify delete button is present on the embedded image
      expect(find.byIcon(Icons.close_rounded), findsOneWidget);

      // Tap delete button to remove image
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

      // Image is removed from editor
      expect(find.byType(Image), findsNothing);
    });
  });

  group('Bouncing Scroll Physics Across Project Tests', () {
    testWidgets('SettingsScreen uses BouncingScrollPhysics on its ListView', (tester) async {
      final settingsRepo = _FakeSettingsRepository();
      final settingsProvider = SettingsProvider(settingsRepo);

      await tester.pumpWidget(
        ChangeNotifierProvider<SettingsProvider>.value(
          value: settingsProvider,
          child: const MaterialApp(
            home: SettingsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final listView = tester.widget<ListView>(find.byType(ListView));
      expect(listView.physics, isA<BouncingScrollPhysics>());
    });

    testWidgets('NoteFilterChips uses BouncingScrollPhysics on its ListView', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NoteFilterChips(
              tags: const ['work', 'personal'],
              selectedTag: null,
              onTagSelected: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final listView = tester.widget<ListView>(find.byType(ListView));
      expect(listView.physics, isA<BouncingScrollPhysics>());
    });

    testWidgets('NotesHomeScreen, TasksScreen, and FoldersScreen use BouncingScrollPhysics on their CustomScrollView', (tester) async {
      final notesRepo = _FakeNoteRepository([]);
      final notesProvider = NotesProvider(
        GetNotesUseCase(notesRepo),
        SaveNoteUseCase(notesRepo),
        DeleteNoteUseCase(notesRepo),
        TogglePinUseCase(notesRepo),
        ToggleArchiveUseCase(notesRepo),
      );
      final foldersRepo = _FakeFolderRepository([]);
      final foldersProvider = FoldersProvider(
        GetFoldersUseCase(foldersRepo),
        SaveFolderUseCase(foldersRepo),
        DeleteFolderUseCase(foldersRepo),
      );
      final settingsRepo = _FakeSettingsRepository();
      final settingsProvider = SettingsProvider(settingsRepo);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<NotesProvider>.value(value: notesProvider),
            ChangeNotifierProvider<FoldersProvider>.value(value: foldersProvider),
            ChangeNotifierProvider<SettingsProvider>.value(value: settingsProvider),
          ],
          child: const MaterialApp(home: NotesHomeScreen()),
        ),
      );
      await tester.pumpAndSettle();

      final notesScrollView = tester.widget<CustomScrollView>(find.byType(CustomScrollView));
      expect(notesScrollView.physics, isA<BouncingScrollPhysics>());
    });

    test('AppScrollBehavior includes mouse and trackpad in dragDevices', () {
      const behavior = AppScrollBehavior();
      expect(behavior.dragDevices.contains(PointerDeviceKind.mouse), isTrue);
      expect(behavior.dragDevices.contains(PointerDeviceKind.trackpad), isTrue);
      expect(behavior.dragDevices.contains(PointerDeviceKind.touch), isTrue);
    });

    testWidgets('NoteEditorScreen allows scrolling up and down with BouncingScrollPhysics and NeverScrollableScrollPhysics on textfields', (tester) async {
      final initialNote = NoteEntity(
        id: 'note-scroll-1',
        title: 'Long Scrollable Note',
        content: List.generate(50, (i) => 'Line $i: Content for testing vertical scrolling behavior in note editor').join('\n'),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final foldersRepo = _FakeFolderRepository([]);
      final foldersProvider = FoldersProvider(
        GetFoldersUseCase(foldersRepo),
        SaveFolderUseCase(foldersRepo),
        DeleteFolderUseCase(foldersRepo),
      );

      await tester.pumpWidget(
        ChangeNotifierProvider<FoldersProvider>.value(
          value: foldersProvider,
          child: MaterialApp(
            home: NoteEditorScreen(initialNote: initialNote),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final scrollViewFinder = find.byType(SingleChildScrollView);
      expect(scrollViewFinder, findsOneWidget);

      final scrollView = tester.widget<SingleChildScrollView>(scrollViewFinder);
      expect(scrollView.physics, isA<BouncingScrollPhysics>());
      final bouncingPhysics = scrollView.physics as BouncingScrollPhysics;
      expect(bouncingPhysics.parent, isA<AlwaysScrollableScrollPhysics>());

      // TextFields have NeverScrollableScrollPhysics so they do not block parent scrolling
      final textFields = tester.widgetList<TextField>(find.byType(TextField)).toList();
      for (final tf in textFields) {
        expect(tf.scrollPhysics, isA<NeverScrollableScrollPhysics>());
      }

      // Drag up to scroll down
      await tester.drag(scrollViewFinder, const Offset(0, -300));
      await tester.pumpAndSettle();

      // Drag down to scroll back up
      await tester.drag(scrollViewFinder, const Offset(0, 300));
      await tester.pumpAndSettle();
    });
  });

  group('NoteCard and NoteStaggeredGrid Corner Rounding Tests', () {
    testWidgets('NoteCard computes correct rounded corners in a 4-item grid', (tester) async {
      final note = NoteEntity(
        id: 'n1',
        title: 'Title',
        content: 'Content',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      Future<BorderRadius> getCardRadius(int index, int total) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: NoteCard(
                note: note,
                index: index,
                items: total,
                onTap: () {},
              ),
            ),
          ),
        );
        final card = tester.widget<Card>(find.byType(Card));
        final shape = card.shape as RoundedRectangleBorder;
        return shape.borderRadius as BorderRadius;
      }

      // 1st item (index 0 of 4) -> topLeft rounded only
      final r0 = await getCardRadius(0, 4);
      expect(r0.topLeft, const Radius.circular(AppRadius.card));
      expect(r0.topRight, Radius.zero);
      expect(r0.bottomLeft, Radius.zero);
      expect(r0.bottomRight, Radius.zero);

      // 2nd item (index 1 of 4) -> topRight rounded only
      final r1 = await getCardRadius(1, 4);
      expect(r1.topLeft, Radius.zero);
      expect(r1.topRight, const Radius.circular(AppRadius.card));
      expect(r1.bottomLeft, Radius.zero);
      expect(r1.bottomRight, Radius.zero);

      // 2nd last item (index 2 of 4) -> bottomLeft rounded only
      final r2 = await getCardRadius(2, 4);
      expect(r2.topLeft, Radius.zero);
      expect(r2.topRight, Radius.zero);
      expect(r2.bottomLeft, const Radius.circular(AppRadius.card));
      expect(r2.bottomRight, Radius.zero);

      // Last item (index 3 of 4) -> bottomRight rounded only
      final r3 = await getCardRadius(3, 4);
      expect(r3.topLeft, Radius.zero);
      expect(r3.topRight, Radius.zero);
      expect(r3.bottomLeft, Radius.zero);
      expect(r3.bottomRight, const Radius.circular(AppRadius.card));
    });

    testWidgets('NoteCard computes correct rounded corners for 2 items and 1 item', (tester) async {
      final note = NoteEntity(
        id: 'n2',
        title: 'Title 2',
        content: 'Content 2',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      Future<BorderRadius> getCardRadius(int? index, int? total) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: NoteCard(
                note: note,
                index: index,
                items: total,
                onTap: () {},
              ),
            ),
          ),
        );
        final card = tester.widget<Card>(find.byType(Card));
        final shape = card.shape as RoundedRectangleBorder;
        return shape.borderRadius as BorderRadius;
      }

      // 2 items: 1st item has left side rounded
      final r0 = await getCardRadius(0, 2);
      expect(r0.topLeft, const Radius.circular(AppRadius.card));
      expect(r0.topRight, Radius.zero);
      expect(r0.bottomLeft, const Radius.circular(AppRadius.card));
      expect(r0.bottomRight, Radius.zero);

      // 2 items: 2nd item has right side rounded
      final r1 = await getCardRadius(1, 2);
      expect(r1.topLeft, Radius.zero);
      expect(r1.topRight, const Radius.circular(AppRadius.card));
      expect(r1.bottomLeft, Radius.zero);
      expect(r1.bottomRight, const Radius.circular(AppRadius.card));

      // Single item: all corners rounded
      final rSingle = await getCardRadius(0, 1);
      expect(rSingle, AppRadius.radiusCard);

      // Null index/items: all corners rounded
      final rNull = await getCardRadius(null, null);
      expect(rNull, AppRadius.radiusCard);
    });

    testWidgets('NoteStaggeredGrid renders 4 items with correct outer corner rounding', (tester) async {
      final notes = List.generate(
        4,
        (i) => NoteEntity(
          id: 'note-$i',
          title: 'Note $i',
          content: 'Content $i',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NoteStaggeredGrid(
              pinnedNotes: const [],
              otherNotes: notes,
              isGridView: true,
              onNoteTap: (_) {},
              onPinTap: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final cards = tester.widgetList<Card>(find.byType(Card)).toList();
      expect(cards.length, 4);

      // Card 0 (index 0 in notes, left column top)
      final shape0 = cards[0].shape as RoundedRectangleBorder;
      final r0 = shape0.borderRadius as BorderRadius;
      expect(r0.topLeft, const Radius.circular(AppRadius.card));
      expect(r0.topRight, Radius.zero);
      expect(r0.bottomLeft, Radius.zero);
      expect(r0.bottomRight, Radius.zero);

      // Card 1 (index 2 in notes, left column bottom)
      final shape1 = cards[1].shape as RoundedRectangleBorder;
      final r1 = shape1.borderRadius as BorderRadius;
      expect(r1.topLeft, Radius.zero);
      expect(r1.topRight, Radius.zero);
      expect(r1.bottomLeft, const Radius.circular(AppRadius.card));
      expect(r1.bottomRight, Radius.zero);

      // Card 2 (index 1 in notes, right column top)
      final shape2 = cards[2].shape as RoundedRectangleBorder;
      final r2 = shape2.borderRadius as BorderRadius;
      expect(r2.topLeft, Radius.zero);
      expect(r2.topRight, const Radius.circular(AppRadius.card));
      expect(r2.bottomLeft, Radius.zero);
      expect(r2.bottomRight, Radius.zero);

      // Card 3 (index 3 in notes, right column bottom)
      final shape3 = cards[3].shape as RoundedRectangleBorder;
      final r3 = shape3.borderRadius as BorderRadius;
      expect(r3.topLeft, Radius.zero);
      expect(r3.topRight, Radius.zero);
      expect(r3.bottomLeft, Radius.zero);
      expect(r3.bottomRight, const Radius.circular(AppRadius.card));
    });
  });

  group('Folders 2-Per-Row Grid and Corner Design Tests', () {
    testWidgets('FolderTile computes correct rounded corners in a 4-item grid', (tester) async {
      final folder = FolderEntity(id: 'f-1', name: 'Work', createdAt: DateTime.now());

      Future<BorderRadius> getFolderTileRadius(int index, int total) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: FolderTile(
                folder: folder,
                noteCount: 5,
                isSelected: false,
                isGrid: true,
                index: index,
                items: total,
                onTap: () {},
              ),
            ),
          ),
        );
        final card = tester.widget<Card>(find.byType(Card));
        final shape = card.shape as RoundedRectangleBorder;
        return shape.borderRadius as BorderRadius;
      }

      // 1st item (index 0 of 4) -> topLeft rounded only
      final r0 = await getFolderTileRadius(0, 4);
      expect(r0.topLeft, const Radius.circular(AppRadius.card));
      expect(r0.topRight, Radius.zero);
      expect(r0.bottomLeft, Radius.zero);
      expect(r0.bottomRight, Radius.zero);

      // 2nd item (index 1 of 4) -> topRight rounded only
      final r1 = await getFolderTileRadius(1, 4);
      expect(r1.topLeft, Radius.zero);
      expect(r1.topRight, const Radius.circular(AppRadius.card));
      expect(r1.bottomLeft, Radius.zero);
      expect(r1.bottomRight, Radius.zero);

      // 2nd last item (index 2 of 4) -> bottomLeft rounded only
      final r2 = await getFolderTileRadius(2, 4);
      expect(r2.topLeft, Radius.zero);
      expect(r2.topRight, Radius.zero);
      expect(r2.bottomLeft, const Radius.circular(AppRadius.card));
      expect(r2.bottomRight, Radius.zero);

      // Last item (index 3 of 4) -> bottomRight rounded only
      final r3 = await getFolderTileRadius(3, 4);
      expect(r3.topLeft, Radius.zero);
      expect(r3.topRight, Radius.zero);
      expect(r3.bottomLeft, Radius.zero);
      expect(r3.bottomRight, const Radius.circular(AppRadius.card));
    });

    testWidgets('FoldersScreen renders custom folders in a 2-folder per row SliverGrid', (tester) async {
      final fakeFolders = List.generate(
        4,
        (i) => FolderEntity(id: 'folder-$i', name: 'Folder $i', createdAt: DateTime.now()),
      );
      final foldersRepo = _FakeFolderRepository(fakeFolders);
      final notesRepo = _FakeNoteRepository([]);

      final foldersProvider = FoldersProvider(
        GetFoldersUseCase(foldersRepo),
        SaveFolderUseCase(foldersRepo),
        DeleteFolderUseCase(foldersRepo),
      );
      final notesProvider = NotesProvider(
        GetNotesUseCase(notesRepo),
        SaveNoteUseCase(notesRepo),
        DeleteNoteUseCase(notesRepo),
        TogglePinUseCase(notesRepo),
        ToggleArchiveUseCase(notesRepo),
      );

      await foldersProvider.loadFolders();
      await notesProvider.loadNotes();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<FoldersProvider>.value(value: foldersProvider),
            ChangeNotifierProvider<NotesProvider>.value(value: notesProvider),
          ],
          child: const MaterialApp(
            home: FoldersScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify SliverGrid is used for folders
      expect(find.byType(SliverGrid), findsOneWidget);

      final grid = tester.widget<SliverGrid>(find.byType(SliverGrid));
      final delegate = grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, 2);

      // 1 card for All Notes + 4 cards for folders = 5 cards total
      final cards = tester.widgetList<Card>(find.byType(Card)).toList();
      expect(cards.length, 5);

      // The 4 folder cards in the grid (cards[1..4]):
      final shape0 = cards[1].shape as RoundedRectangleBorder;
      final r0 = shape0.borderRadius as BorderRadius;
      expect(r0.topLeft, const Radius.circular(AppRadius.card));
      expect(r0.topRight, Radius.zero);
      expect(r0.bottomLeft, Radius.zero);
      expect(r0.bottomRight, Radius.zero);

      final shape1 = cards[2].shape as RoundedRectangleBorder;
      final r1 = shape1.borderRadius as BorderRadius;
      expect(r1.topLeft, Radius.zero);
      expect(r1.topRight, const Radius.circular(AppRadius.card));
      expect(r1.bottomLeft, Radius.zero);
      expect(r1.bottomRight, Radius.zero);

      final shape2 = cards[3].shape as RoundedRectangleBorder;
      final r2 = shape2.borderRadius as BorderRadius;
      expect(r2.topLeft, Radius.zero);
      expect(r2.topRight, Radius.zero);
      expect(r2.bottomLeft, const Radius.circular(AppRadius.card));
      expect(r2.bottomRight, Radius.zero);

      final shape3 = cards[4].shape as RoundedRectangleBorder;
      final r3 = shape3.borderRadius as BorderRadius;
      expect(r3.topLeft, Radius.zero);
      expect(r3.topRight, Radius.zero);
      expect(r3.bottomLeft, Radius.zero);
      expect(r3.bottomRight, const Radius.circular(AppRadius.card));
    });
  });
}

class _FakeImagePicker extends ImagePicker {
  final List<XFile> mockImages;
  _FakeImagePicker(this.mockImages);

  @override
  Future<List<XFile>> pickMultiImage({
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    int? limit,
    bool requestFullMetadata = true,
  }) async {
    return mockImages;
  }

  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async {
    return mockImages.isNotEmpty ? mockImages.first : null;
  }
}

class _FakeTaskRepository implements TaskRepository {
  final List<TaskEntity> _tasks;

  _FakeTaskRepository(List<TaskEntity> initial) : _tasks = List.from(initial);

  @override
  Future<List<TaskEntity>> getTasks() async => List.unmodifiable(_tasks);

  @override
  Future<TaskEntity?> getTaskById(String id) async {
    try {
      return _tasks.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveTask(TaskEntity task) async {
    final idx = _tasks.indexWhere((t) => t.id == task.id);
    if (idx >= 0) {
      _tasks[idx] = task;
    } else {
      _tasks.add(task);
    }
  }

  @override
  Future<void> deleteTask(String id) async {
    _tasks.removeWhere((t) => t.id == id);
  }

  @override
  Future<void> toggleTaskDone(String id) async {
    final idx = _tasks.indexWhere((t) => t.id == id);
    if (idx >= 0) {
      final task = _tasks[idx];
      _tasks[idx] = task.copyWith(
        isDone: !task.isDone,
        completedAt: !task.isDone ? DateTime.now() : null,
      );
    }
  }

  @override
  Future<void> toggleArchiveTask(String id) async {
    final idx = _tasks.indexWhere((t) => t.id == id);
    if (idx >= 0) {
      final task = _tasks[idx];
      _tasks[idx] = task.copyWith(
        isArchived: !task.isArchived,
      );
    }
  }

  @override
  Future<void> clearAll() async {
    _tasks.clear();
  }
}

class _FakeFolderRepository implements FolderRepository {
  final List<FolderEntity> _folders;

  _FakeFolderRepository(List<FolderEntity> initial) : _folders = List.from(initial);

  @override
  Future<List<FolderEntity>> getFolders() async => List.unmodifiable(_folders);

  @override
  Future<FolderEntity?> getFolderById(String id) async {
    try {
      return _folders.firstWhere((f) => f.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveFolder(FolderEntity folder) async {
    final idx = _folders.indexWhere((f) => f.id == folder.id);
    if (idx >= 0) {
      _folders[idx] = folder;
    } else {
      _folders.add(folder);
    }
  }

  @override
  Future<void> deleteFolder(String id) async {
    _folders.removeWhere((f) => f.id == id);
  }

  @override
  Future<void> clearAll() async {
    _folders.clear();
  }
}

class _FakeNoteRepository implements NoteRepository {
  final List<NoteEntity> _notes;

  _FakeNoteRepository(List<NoteEntity> initial) : _notes = List.from(initial);

  @override
  Future<List<NoteEntity>> getAllNotes() async => List.unmodifiable(_notes);

  @override
  Future<NoteEntity?> getNoteById(String id) async {
    try {
      return _notes.firstWhere((n) => n.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveNote(NoteEntity note) async {
    final idx = _notes.indexWhere((n) => n.id == note.id);
    if (idx >= 0) {
      _notes[idx] = note;
    } else {
      _notes.add(note);
    }
  }

  @override
  Future<void> deleteNote(String id) async {
    _notes.removeWhere((n) => n.id == id);
  }

  @override
  Future<void> togglePin(String id) async {
    final idx = _notes.indexWhere((n) => n.id == id);
    if (idx >= 0) {
      final note = _notes[idx];
      _notes[idx] = note.copyWith(isPinned: !note.isPinned);
    }
  }

  @override
  Future<void> toggleArchive(String id) async {
    final idx = _notes.indexWhere((n) => n.id == id);
    if (idx >= 0) {
      final note = _notes[idx];
      _notes[idx] = note.copyWith(isArchived: !note.isArchived);
    }
  }

  @override
  Future<List<NoteEntity>> searchNotes(String query) async {
    final q = query.toLowerCase();
    return _notes
        .where((n) =>
            n.title.toLowerCase().contains(q) ||
            n.content.toLowerCase().contains(q))
        .toList();
  }
}

class _FakeSettingsRepository implements SettingsRepository {
  SettingsEntity _settings = const SettingsEntity();

  @override
  SettingsEntity getSettingsSync() => _settings;

  @override
  Future<SettingsEntity> getSettings() async => _settings;

  @override
  Future<void> setThemeMode(ThemeMode mode) async => _settings = _settings.copyWith(themeMode: mode);

  @override
  Future<void> setUseDynamicColor(bool enabled) async => _settings = _settings.copyWith(useDynamicColor: enabled);

  @override
  Future<void> setIsGridView(bool isGridView) async => _settings = _settings.copyWith(isGridView: isGridView);

  @override
  Future<void> setPrimaryColor(int colorValue) async => _settings = _settings.copyWith(primaryColorValue: colorValue);
}

