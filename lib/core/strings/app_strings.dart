/// Centralized user-facing strings and message constants.
/// Strictly separates all textual strings from UI code.
abstract final class AppStrings {
  // App Identity
  static const String appName = 'Notes';
  static const String appTagline = 'Notes';

  // Navigation Destinations
  static const String navNotes = 'Notes';
  static const String navTasks = 'Tasks';
  static const String navArchive = 'Archive';
  static const String navSearch = 'Search';
  static const String navSettings = 'Settings';

  // Screen Titles
  static const String titleNotes = 'All Notes';
  static const String titleTasks = 'Tasks';
  static const String titleFolders = 'Folders';
  static const String titleArchive = 'Archived Notes';
  static const String titleArchivedTasks = 'Archived Tasks';
  static const String titleSearch = 'Search Notes';
  static const String titleSettings = 'Settings';
  static const String titleEditNote = 'Edit Note';
  static const String titleNewNote = 'New Note';

  // Placeholders & Inputs
  static const String noteTitleHint = 'Title';
  static const String noteContentHint = 'Type your note here...';
  static const String searchHint = 'Search your notes...';
  static const String searchFoldersHint = 'Search folders...';
  static const String addTagHint = 'Add tag...';
  static const String taskTitleHint = 'What needs to be done?';
  static const String taskDescriptionHint = 'Add details (optional)';
  static const String taskDueDate = 'Due date';
  static const String folderNameHint = 'Folder name';
  static const String folderDefaultName = 'Untitled Folder';
  static const String folderAllNotes = 'All Folders';

  // Actions
  static const String actionSave = 'Save';
  static const String actionCancel = 'Cancel';
  static const String actionDelete = 'Delete';
  static const String actionPin = 'Pin';
  static const String actionUnpin = 'Unpin';
  static const String actionArchive = 'Archive';
  static const String actionUnarchive = 'Unarchive';
  static const String actionRestore = 'Restore';
  static const String actionShare = 'Share';
  static const String actionCopy = 'Copy';
  static const String actionClear = 'Clear';
  static const String actionConfirm = 'Confirm';
  static const String actionDiscard = 'Discard';
  static const String actionUndo = 'Undo';
  static const String actionClose = 'Close';
  static const String actionAddTask = 'Add Task';
  static const String actionEditTask = 'Edit Task';
  static const String actionAddFolder = 'New Folder';
  static const String actionEditFolder = 'Edit Folder';

  // Filter Chips & Categories
  static const String filterAll = 'All';
  static const String filterPinned = 'Pinned';
  static const String filterRecent = 'Recent';
  static const String filterArchived = 'Archived';
  static const String filterFolderPrefix = 'Folder: ';

  // Note Metadata & Badges
  static const String sectionPinned = 'Pinned';
  static const String sectionOthers = 'Others';
  static const String sectionUpcoming = 'Upcoming';
  static const String sectionCompleted = 'Completed';
  static const String editedPrefix = 'Edited ';
  static const String createdPrefix = 'Created ';
  static const String untitled = 'Untitled';
  static const String emptyContent = 'No additional text';

  // Empty States
  static const String emptyNotesTitle = 'Capture your thoughts';
  static const String emptyNotesSubtitle = 'Tap the create button to write your first note.';
  static const String emptyTasksTitle = 'No tasks yet';
  static const String emptyTasksSubtitle = 'Stay organized by adding your first task.';
  static const String emptyFoldersTitle = 'No folders yet';
  static const String emptyFoldersSubtitle = 'Create folders to group and categorize your notes.';
  static const String emptyArchiveTitle = 'Archive is empty';
  static const String emptyArchiveSubtitle = 'Notes you archive will appear safely here.';
  static const String emptyArchivedTasksTitle = 'No archived tasks';
  static const String emptyArchivedTasksSubtitle = 'Tasks you archive will appear safely here.';
  static const String emptySearchTitle = 'No matching notes';
  static const String emptySearchSubtitle = 'Try searching with different keywords or tags.';

  // Settings Screen
  static const String settingsSectionAppearance = 'Appearance';
  static const String settingsThemeMode = 'Theme Mode';
  static const String settingsThemeSystem = 'System';
  static const String settingsThemeLight = 'Light';
  static const String settingsThemeDark = 'Dark';
  static const String settingsDynamicColor = 'Dynamic Wallpaper Colors';
  static const String settingsDynamicColorSubtitle =
      'Extract colors dynamically from your system wallpaper (Android 12+)';
  static const String settingsSectionLayout = 'Display & Layout';
  static const String settingsLayoutMode = 'Card Layout Style';
  static const String settingsLayoutGrid = 'Adaptive Grid';
  static const String settingsLayoutList = 'Linear List';
  static const String settingsSectionStorage = 'Storage & Privacy';
  static const String settingsStorageLocal = '100% Local Storage';
  static const String settingsStorageLocalSubtitle =
      'Data is stored offline on this device via encrypted Hive store.';
  static const String settingsSectionAbout = 'About';
  static const String settingsVersionLabel = 'Version';
  static const String settingsVersionValue = '1.0.0 (Production Build)';
  static const String settingsDesignSystem = 'Design System';
  static const String settingsDesignSystemValue = 'Material You (Material 3)';

  // Dialogs
  static const String dialogDeleteTitle = 'Delete this note?';
  static const String dialogDeleteMessage =
      'This note will be permanently removed. This action cannot be undone.';
  static const String dialogDeleteTaskTitle = 'Delete this task?';
  static const String dialogDeleteTaskMessage =
      'This task will be permanently removed. This action cannot be undone.';
  static const String dialogDeleteFolderTitle = 'Delete this folder?';
  static const String dialogDeleteFolderMessage =
      'Notes inside this folder will not be deleted, but will become unassigned.';
  static const String dialogDiscardTitle = 'Discard changes?';
  static const String dialogDiscardMessage =
      'You have unsaved changes in this note. Are you sure you want to discard them?';

  // Snackbars & Feedback
  static const String snackbarNoteDeleted = 'Note deleted';
  static const String snackbarNoteSaved = 'Note saved successfully';
  static const String snackbarNoteArchived = 'Note moved to archive';
  static const String snackbarNoteRestored = 'Note restored from archive';
  static const String snackbarNotePinned = 'Note pinned to top';
  static const String snackbarNoteUnpinned = 'Note unpinned';
  static const String snackbarTaskDeleted = 'Task deleted';
  static const String snackbarTaskArchived = 'Task moved to archive';
  static const String snackbarTaskRestored = 'Task restored from archive';
  static const String snackbarTaskCompleted = 'Task marked as completed';
  static const String snackbarFolderCreated = 'Folder created';
  static const String snackbarFolderUpdated = 'Folder updated';
  static const String snackbarFolderDeleted = 'Folder deleted';

  // Errors & Failures
  static const String errorGeneric = 'An unexpected error occurred. Please try again.';
  static const String errorDatabase = 'Failed to access local database.';
  static const String errorNoteNotFound = 'The requested note could not be found.';
  static const String errorEmptyNote = 'Cannot save a completely empty note.';
  static const String errorEmptyTask = 'Task title cannot be empty.';
  static const String errorEmptyFolderName = 'Folder name cannot be empty.';

  // Tooltips
  static const String tooltipNewNote = 'Create new note';
  static const String tooltipNewTask = 'Add new task';
  static const String tooltipFolders = 'Folders';
  static const String tooltipMore = 'More options';
  static const String tooltipSearch = 'Search notes';
  static const String tooltipToggleLayout = 'Switch layout mode';
  static const String tooltipPin = 'Pin note';
  static const String tooltipArchive = 'Archive';
  static const String tooltipSettings = 'Settings';
  static const String tooltipDelete = 'Delete';
  static const String tooltipColorPicker = 'Change note color';
  static const String tooltipBack = 'Go back';
}
