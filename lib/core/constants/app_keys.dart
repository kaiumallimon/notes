/// Centralized storage keys and identifiers.
abstract final class AppKeys {
  // Hive Boxes
  static const String notesBoxName = 'app_notes_box_v1';
  static const String tasksBoxName = 'app_tasks_box_v1';
  static const String foldersBoxName = 'app_folders_box_v1';

  // Shared Preferences Keys
  static const String themeModeKey = 'pref_theme_mode';
  static const String dynamicColorKey = 'pref_dynamic_color';
  static const String primaryColorKey = 'pref_custom_primary_color';
  static const String isGridViewKey = 'pref_is_grid_view';
  static const String lastSyncKey = 'pref_last_sync_timestamp';
}
