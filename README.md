# Notes — Production-Grade Material 3 Notes & Task Studio

<p align="center">
  <img src="assets/images/logo.png" alt="Notes Logo" width="120" style="border-radius: 28px;" />
</p>

<p align="center">
  <b>A modern, offline-first note-taking and task powerhouse built with Flutter, Clean Architecture, and Material Design 3 (Material You).</b>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.13+-02569B?logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Architecture-Clean_Architecture-4CAF50?logo=clean" alt="Clean Architecture" />
  <img src="https://img.shields.io/badge/Design-Material_You_(M3)-7C4DFF?logo=materialdesign" alt="Material Design 3" />
  <img src="https://img.shields.io/badge/Tests-76%20Passed-brightgreen" alt="Tests" />
  <img src="https://img.shields.io/badge/Lints-0%20Issues-brightgreen" alt="Analysis" />
  <img src="https://img.shields.io/badge/License-MIT-blue" alt="License" />
</p>

---

## 🌟 Key Features

### ✍️ Rich Markdown & Media Note Editor
- **WYSIWYG Markdown Formatting**: Seamlessly format text with Headers (`H1`, `H2`, `H3`), **Bold**, *Italic*, <u>Underline</u>, ~~Strikethrough~~, ==Highlight==, and `> Blockquotes`.
- **Text Alignment**: Left, Center, Right, and Justify alignment options.
- **Smart List Continuation (Google Docs / Notion style)**:
  - Bulleted (`-`), numbered (`1.`), and interactive checklist (`- [ ]`) lists.
  - Pressing **Enter** automatically generates the next numbered or bulleted item.
  - Pressing **Enter** on an empty list item cleans up the delimiter and exits list mode.
- **In-Editor Interactive Links**:
  - Insert hyperlinks via intuitive dialog with prefilled text selection.
  - **Single-tap to open**: Tapping an inserted link launches the destination URL in your browser via `url_launcher`.
  - **Contextual Link Actions**: Dedicated toolbar options to **Open**, **Copy**, **Edit**, or **Remove** links without messing up formatting.
- **Inline Photo Gallery Attachments**:
  - Insert device photos directly into notes with instant local file preview and inline deletion.
- **Accurate Visible Character Counter**:
  - Live character count in the header that calculates only readable characters, ignoring hidden markdown syntax tags.
- **Undo & Redo Engine**:
  - Full transactional history stack allowing instant rollback and re-application of formatting changes.

---

### 🎨 9:16 Visual Background Themes & Pastel Colors
- **10 Curated Aesthetic Themes**: Transform notes with high-resolution photographic wallpapers tailored for light and dark typography.
- **8 Solid Pastel Tones**: Clean, minimal pastel colors inspired by Google Keep.
- **2-Column Theme Selector**: 9:16 preview cards in a smooth bottom sheet modal with real-time selection feedback.
- **Adaptive Readability Engine**: Note cards and the editor dynamically adapt text colors, shadows, and contrast for optimal legibility over any background image.

---

### 🧩 Intelligent Dynamic Corner Rounding
- **Staggered Notes & 2-Column Folders Grids**:
  - **1st Item**: Rounded Top-Left corner (24dp).
  - **2nd Item**: Rounded Top-Right corner (24dp).
  - **2nd-to-Last Item**: Rounded Bottom-Left corner (24dp).
  - **Last Item**: Rounded Bottom-Right corner (24dp).
  - **Interior Corners**: Softly curved (8dp), creating an organic, unified card deck aesthetic.

---

### ✅ Tasks & Subtasks System
- **Interactive Checklists**: Smooth completion animations with strike-through styling.
- **Nested Subtasks with Live Progress**: Add subtasks to any item with an animated progress bar indicating `X / Y completed`.
- **Quick-Add Sheet & Full-Screen Editor**: Quickly capture to-dos via bottom sheet or open the dedicated full-screen editor.
- **Archive Completed Tasks**: Clean up your view by stashing completed tasks in the **Archived Tasks** screen.

---

### 📁 Folder Organization
- **2-Column Grid Layout**: Custom folders displayed in a responsive 2-column `SliverGrid` matching the 4-corner aesthetic.
- **Live Counters**: Displays note count per folder.
- **Quick Filter Bar**: Instant folder filter chips at the top of the Notes feed.

---

### 🌊 Fluid Motion & Material 3 Physics
- **Universal Bouncing Physics**: iOS-style spring damping (`BouncingScrollPhysics`) across all screens, text fields, and custom scroll views.
- **Top-Anchored Material 3 SnackBar (`AppSnackBar`)**: Floats gracefully at the top of the viewport with action buttons and automatic 3-second dismissal.
- **Zero-Border Polish**: Minimalist, distraction-free cards, sheets, and inputs adhering to pure Material 3 tonality.

---

### 🌓 Material You Dynamic Theming
- **Wallpaper Harmonization**: Integrates `dynamic_color` (`DynamicColorBuilder`) on Android 12+ to adopt system wallpaper palettes.
- **Signature Golden Seed Fallback (`#8A5A00`)**: Complete semantic tonal containers (`surfaceContainerLowest` to `surfaceContainerHighest`).
- **Custom Primary Color Palette**: 8 handpicked theme accent swatches when dynamic color is disabled.
- **Grid vs. List Layout**: Switch between multi-column staggered grid and single-column list views.

---

## 🏛️ Clean Architecture & Codebase Structure

The project is structured following strict **Clean Architecture** principles, enforcing separation of concerns, testability, and framework independence:

```
lib/
├── core/                                # Universal infrastructure & design tokens
│   ├── constants/                       # Centralized tokens (AppSpacing, AppRadius, AppDimensions, AppMotion)
│   ├── di/                              # Dependency Injection via GetIt (service_locator.dart)
│   ├── error/                           # Domain Failures & DataSource Exceptions
│   ├── router/                          # Declarative GoRouter routing & route transitions
│   ├── strings/                         # Zero hardcoded strings (AppStrings)
│   ├── theme/                           # AppTheme, AppColors, AppTypography, AppDimensions
│   ├── utils/                           # DateFormatter, AppHaptics, IdGenerator
│   └── widgets/                         # AppSnackBar, AppMoreMenu, AppSegmentedButton
│
├── features/
│   ├── notes/                           # Notes Feature
│   │   ├── domain/                      # NoteEntity, NoteRepository, Use Cases
│   │   ├── data/                        # NoteModel, Hive LocalDataSource, NoteRepositoryImpl
│   │   └── presentation/                # NotesProvider, NoteEditorProvider, NotesHomeScreen, NoteEditorScreen
│   │
│   ├── tasks/                           # Tasks Feature
│   │   ├── domain/                      # TaskEntity, SubTaskEntity, TaskRepository, Use Cases
│   │   ├── data/                        # TaskModel, TaskLocalDataSource, TaskRepositoryImpl
│   │   └── presentation/                # TasksProvider, TasksScreen, TaskEditorScreen, ArchivedTasksScreen
│   │
│   ├── folders/                         # Folders Feature
│   │   ├── domain/                      # FolderEntity, FolderRepository, Use Cases
│   │   ├── data/                        # FolderModel, FolderLocalDataSource, FolderRepositoryImpl
│   │   └── presentation/                # FoldersProvider, FoldersScreen, FolderTile
│   │
│   ├── settings/                        # Settings & Preferences
│   │   ├── domain/                      # SettingsEntity, SettingsRepository
│   │   ├── data/                        # SettingsLocalDataSource (SharedPreferences)
│   │   └── presentation/                # SettingsProvider, SettingsScreen
│   │
│   └── shell/                           # Main Navigation Shell
│       └── presentation/                # ShellScreen with Material 3 NavigationBar
│
└── main.dart                            # Application bootstrap, Hive initialization & MultiProvider
```

---

## ⚡ Zero `build_runner` Hive Storage

To guarantee instant compilation and eliminate code generation overhead:
- **Handwritten Binary TypeAdapters**: Custom `TypeAdapter<T>` implementations for `NoteModel`, `TaskModel`, and `FolderModel`.
- **Zero build_runner dependency**: No waiting for code generators when cloning or modifying models.
- **Fast, synchronous local reads & atomic writes**.

---

## 🧪 Comprehensive Test Suite (76/76 Passing)

The codebase is backed by extensive automated tests covering domain logic, formatting engines, data sources, and UI widgets:

```bash
$ flutter test
00:05 +76: All tests passed!
```

| Test Group | Coverage Areas |
| :--- | :--- |
| **RichContentController Tests** | Markdown tags, list continuation, visible character counts, link manipulation, undo/redo. |
| **Domain & Use Cases** | CRUD operations, pinning, archiving, task progress math, folder organization. |
| **Widget & Interaction Tests** | Editor toolbar, link clicking, image gallery picker, color sheet, dialogs, more menu. |
| **Grid Corner Rounding Tests** | 1-item, 2-item, and 4-item grid corner calculations for notes and folders. |
| **Bouncing Scroll Physics Tests** | Universal bounce verification across home, tasks, folders, settings, and editor screens. |

---

## 🚀 Getting Started

### Prerequisites
- **Flutter SDK**: `^3.13.5` or higher
- **Dart SDK**: `^3.1.0`
- **Android Studio / VS Code** with Flutter extensions

### Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/your-username/notes.git
   cd notes
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Verify code health:**
   ```bash
   flutter analyze
   flutter test
   ```

4. **Run the app:**
   ```bash
   flutter run
   ```

---

## 📱 Tech Stack & Libraries

- **Framework**: [Flutter](https://flutter.dev)
- **State Management**: [Provider](https://pub.dev/packages/provider)
- **Dependency Injection**: [GetIt](https://pub.dev/packages/get_it)
- **Navigation**: [GoRouter](https://pub.dev/packages/go_router)
- **Local Storage**: [Hive](https://pub.dev/packages/hive) & [Hive Flutter](https://pub.dev/packages/hive_flutter)
- **Typography**: [Google Fonts (Inter)](https://pub.dev/packages/google_fonts)
- **Iconography**: [Lucide Icons Flutter](https://pub.dev/packages/lucide_icons_flutter)
- **Dynamic Theming**: [dynamic_color](https://pub.dev/packages/dynamic_color)
- **Media & URLs**: [image_picker](https://pub.dev/packages/image_picker), [url_launcher](https://pub.dev/packages/url_launcher)

---

## 📄 License

This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.
