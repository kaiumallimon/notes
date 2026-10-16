import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/dynamic_color_service.dart';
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

final GetIt sl = GetIt.instance;

abstract final class ServiceLocator {
  static Future<void> init() async {
    // 1. External & Platform Services
    await Hive.initFlutter();
    final Box<NoteModel> notesBox = await NoteLocalDataSourceImpl.openBox();
    sl.registerSingleton<Box<NoteModel>>(notesBox);

    final SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    sl.registerSingleton<SharedPreferences>(sharedPreferences);

    // 2. Data Sources
    sl.registerLazySingleton<NoteLocalDataSource>(
      () => NoteLocalDataSourceImpl(sl<Box<NoteModel>>()),
    );
    sl.registerLazySingleton<SettingsLocalDataSource>(
      () => SettingsLocalDataSourceImpl(sl<SharedPreferences>()),
    );

    // 3. Repositories
    sl.registerLazySingleton<NoteRepository>(
      () => NoteRepositoryImpl(sl<NoteLocalDataSource>()),
    );
    sl.registerLazySingleton<SettingsRepository>(
      () => SettingsRepositoryImpl(sl<SettingsLocalDataSource>()),
    );

    // 4. Use Cases
    sl.registerLazySingleton(() => GetNotesUseCase(sl<NoteRepository>()));
    sl.registerLazySingleton(() => GetNoteByIdUseCase(sl<NoteRepository>()));
    sl.registerLazySingleton(() => SaveNoteUseCase(sl<NoteRepository>()));
    sl.registerLazySingleton(() => DeleteNoteUseCase(sl<NoteRepository>()));
    sl.registerLazySingleton(() => TogglePinUseCase(sl<NoteRepository>()));
    sl.registerLazySingleton(() => ToggleArchiveUseCase(sl<NoteRepository>()));
    sl.registerLazySingleton(() => SearchNotesUseCase(sl<NoteRepository>()));

    // 5. Providers / State Notifiers (Factory for fresh instances, or Singleton for app-wide sync)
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
