import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/dynamic_color_service.dart';
import '../../features/folders/data/datasources/folder_local_datasource.dart';
import '../../features/folders/data/models/folder_model.dart';
import '../../features/folders/data/repositories/folder_repository_impl.dart';
import '../../features/folders/domain/repositories/folder_repository.dart';
import '../../features/folders/domain/usecases/delete_folder_usecase.dart';
import '../../features/folders/domain/usecases/get_folders_usecase.dart';
import '../../features/folders/domain/usecases/save_folder_usecase.dart';
import '../../features/folders/presentation/providers/folders_provider.dart';
import '../../features/notes/data/datasources/note_local_datasource.dart';
import '../../features/notes/data/models/note_model.dart';
import '../../features/notes/data/repositories/note_repository_impl.dart';
import '../../features/notes/domain/repositories/note_repository.dart';
import '../../features/notes/domain/usecases/delete_note_usecase.dart';
import '../../features/notes/domain/usecases/get_note_by_id_usecase.dart';
import '../../features/notes/domain/usecases/get_notes_usecase.dart';
import '../../features/notes/domain/usecases/save_note_usecase.dart';
import '../../features/notes/domain/usecases/search_notes_usecase.dart';
import '../../features/notes/domain/usecases/toggle_archive_usecase.dart';
import '../../features/notes/domain/usecases/toggle_pin_usecase.dart';
import '../../features/notes/presentation/providers/note_editor_provider.dart';
import '../../features/notes/presentation/providers/notes_provider.dart';
import '../../features/notes/presentation/providers/search_provider.dart';
import '../../features/settings/data/datasources/settings_local_datasource.dart';
import '../../features/settings/data/repositories/settings_repository_impl.dart';
import '../../features/settings/domain/repositories/settings_repository.dart';
import '../../features/settings/presentation/providers/settings_provider.dart';
import '../../features/tasks/data/datasources/task_local_datasource.dart';
import '../../features/tasks/data/models/task_model.dart';
import '../../features/tasks/data/repositories/task_repository_impl.dart';
import '../../features/tasks/domain/repositories/task_repository.dart';
import '../../features/tasks/domain/usecases/delete_task_usecase.dart';
import '../../features/tasks/domain/usecases/get_tasks_usecase.dart';
import '../../features/tasks/domain/usecases/save_task_usecase.dart';
import '../../features/tasks/domain/usecases/toggle_archive_task_usecase.dart';
import '../../features/tasks/domain/usecases/toggle_task_done_usecase.dart';
import '../../features/tasks/presentation/providers/tasks_provider.dart';

final GetIt sl = GetIt.instance;

abstract final class ServiceLocator {
  static Future<void> init() async {
    // 1. External & Platform Services
    await Hive.initFlutter();
    final Box<NoteModel> notesBox = await NoteLocalDataSourceImpl.openBox();
    sl.registerSingleton<Box<NoteModel>>(notesBox);

    final Box<TaskModel> tasksBox = await TaskLocalDataSourceImpl.openBox();
    sl.registerSingleton<Box<TaskModel>>(tasksBox);

    final Box<FolderModel> foldersBox = await FolderLocalDataSourceImpl.openBox();
    sl.registerSingleton<Box<FolderModel>>(foldersBox);

    final SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    sl.registerSingleton<SharedPreferences>(sharedPreferences);

    // 2. Data Sources
    sl.registerLazySingleton<NoteLocalDataSource>(
      () => NoteLocalDataSourceImpl(sl<Box<NoteModel>>()),
    );
    sl.registerLazySingleton<TaskLocalDataSource>(
      () => TaskLocalDataSourceImpl(sl<Box<TaskModel>>()),
    );
    sl.registerLazySingleton<FolderLocalDataSource>(
      () => FolderLocalDataSourceImpl(sl<Box<FolderModel>>()),
    );
    sl.registerLazySingleton<SettingsLocalDataSource>(
      () => SettingsLocalDataSourceImpl(sl<SharedPreferences>()),
    );

    // 3. Repositories
    sl.registerLazySingleton<NoteRepository>(
      () => NoteRepositoryImpl(sl<NoteLocalDataSource>()),
    );
    sl.registerLazySingleton<TaskRepository>(
      () => TaskRepositoryImpl(sl<TaskLocalDataSource>()),
    );
    sl.registerLazySingleton<FolderRepository>(
      () => FolderRepositoryImpl(sl<FolderLocalDataSource>()),
    );
    sl.registerLazySingleton<SettingsRepository>(
      () => SettingsRepositoryImpl(sl<SettingsLocalDataSource>()),
    );

    // 4. Use Cases - Notes
    sl.registerLazySingleton(() => GetNotesUseCase(sl<NoteRepository>()));
    sl.registerLazySingleton(() => GetNoteByIdUseCase(sl<NoteRepository>()));
    sl.registerLazySingleton(() => SaveNoteUseCase(sl<NoteRepository>()));
    sl.registerLazySingleton(() => DeleteNoteUseCase(sl<NoteRepository>()));
    sl.registerLazySingleton(() => TogglePinUseCase(sl<NoteRepository>()));
    sl.registerLazySingleton(() => ToggleArchiveUseCase(sl<NoteRepository>()));
    sl.registerLazySingleton(() => SearchNotesUseCase(sl<NoteRepository>()));

    // 4. Use Cases - Tasks
    sl.registerLazySingleton(() => GetTasksUseCase(sl<TaskRepository>()));
    sl.registerLazySingleton(() => SaveTaskUseCase(sl<TaskRepository>()));
    sl.registerLazySingleton(() => DeleteTaskUseCase(sl<TaskRepository>()));
    sl.registerLazySingleton(() => ToggleTaskDoneUseCase(sl<TaskRepository>()));
    sl.registerLazySingleton(() => ToggleArchiveTaskUseCase(sl<TaskRepository>()));

    // 4. Use Cases - Folders
    sl.registerLazySingleton(() => GetFoldersUseCase(sl<FolderRepository>()));
    sl.registerLazySingleton(() => SaveFolderUseCase(sl<FolderRepository>()));
    sl.registerLazySingleton(() => DeleteFolderUseCase(sl<FolderRepository>()));

    // 5. Providers / State Notifiers
    sl.registerFactory(
      () => NotesProvider(
        sl<GetNotesUseCase>(),
        sl<SaveNoteUseCase>(),
        sl<DeleteNoteUseCase>(),
        sl<TogglePinUseCase>(),
        sl<ToggleArchiveUseCase>(),
      ),
    );

    sl.registerFactory(
      () => TasksProvider(
        sl<GetTasksUseCase>(),
        sl<SaveTaskUseCase>(),
        sl<DeleteTaskUseCase>(),
        sl<ToggleTaskDoneUseCase>(),
        sl<ToggleArchiveTaskUseCase>(),
      ),
    );

    final foldersProvider = FoldersProvider(
      sl<GetFoldersUseCase>(),
      sl<SaveFolderUseCase>(),
      sl<DeleteFolderUseCase>(),
    );
    sl.registerSingleton<FoldersProvider>(foldersProvider);

    sl.registerFactory(
      () => NoteEditorProvider(
        sl<SaveNoteUseCase>(),
      ),
    );

    sl.registerFactory(
      () => SearchNotesProvider(
        sl<SearchNotesUseCase>(),
      ),
    );

    final settingsProvider = SettingsProvider(sl<SettingsRepository>());
    sl.registerSingleton<SettingsProvider>(settingsProvider);

    final dynamicColorService = DynamicColorService();
    await dynamicColorService.init();
    sl.registerSingleton<DynamicColorService>(dynamicColorService);
  }
}
