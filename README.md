# M3 Notes — Production Grade Flutter Application

A production-grade, offline-first notes application built with **Clean Architecture**, **Material Design 3 (Material You)**, dynamic wallpaper-based theming, Google Inter typography, Lucide icons, and smooth physics-driven motion.

---

## 🏛️ Architecture Overview

The codebase strictly follows **Clean Architecture** principles structured by feature, ensuring separation of concerns, testability, and independence from external frameworks:

```
lib/
├── core/                                # Cross-cutting application foundations
│   ├── constants/                       # Centralized design tokens (NO hardcoded dimensions)
│   │   ├── app_breakpoints.dart         # M3 window size classes (<600, 600-840, >840 dp)
│   │   ├── app_dimensions.dart          # Icons (24dp), touch targets (48dp), FABs, toolbars
│   │   ├── app_elevations.dart          # Tonal elevation levels (0 to 5)
│   │   ├── app_keys.dart                # Hive and SharedPreferences storage keys
│   │   ├── app_motion.dart              # M3 durations (120-400ms) & standard easing curves
│   │   ├── app_radius.dart              # Shape tokens (4dp, 8dp, 12dp, 16dp, 20dp, 28dp)
│   │   └── app_spacing.dart             # 4dp / 8dp rhythm scale (space-1 to space-12)
│   ├── di/
│   │   └── service_locator.dart         # GetIt dependency injection registry
│   ├── error/
│   │   ├── exceptions.dart              # Datasource-level exceptions
│   │   └── failures.dart                # Domain-level failure models
│   ├── router/
│   │   ├── app_router.dart              # GoRouter with M3 SharedAxis & FadeThrough transitions
│   │   └── app_routes.dart              # Type-safe route paths and names
│   ├── strings/
│   │   └── app_strings.dart             # 100% of user-facing strings (NO hardcoded UI strings)
│   ├── theme/
│   │   ├── app_colors.dart              # Golden Seed palette & tonal container note tints
│   │   ├── app_theme.dart               # Dynamic wallpaper + custom fallback M3 ThemeData
│   │   ├── app_typography.dart          # M3 Type scale with Google Fonts Inter
│   │   └── motion_physics.dart          # Spring simulations & smooth scroll physics
│   └── utils/
│       ├── date_formatter.dart          # Human-readable note timestamp formatting
│       └── id_generator.dart            # UUID v4 generator for offline note IDs
│
├── features/
│   ├── notes/                           # Core notes feature
│   │   ├── domain/                      # Enterprise business rules
│   │   │   ├── entities/                # Pure Dart models (NoteEntity)
│   │   │   ├── repositories/            # NoteRepository interface
│   │   │   └── usecases/                # Granular use cases (Get, Save, Delete, Pin, Archive, Search)
│   │   ├── data/                        # Data access & persistence
│   │   │   ├── datasources/             # Hive-based local store
│   │   │   ├── models/                  # NoteModel with manual TypeAdapter (NO build_runner)
│   │   │   └── repositories/            # NoteRepositoryImpl
│   │   └── presentation/                # UI Layer
│   │       ├── providers/               # NotesProvider, NoteEditorProvider, SearchNotesProvider
│   │       ├── screens/                 # NotesHomeScreen, NoteEditorScreen, SearchScreen, ArchiveScreen
│   │       └── widgets/                 # NoteCard, NoteStaggeredGrid, NoteFilterChips, ColorPicker, Dialogs
│   │
│   └── settings/                        # User preferences feature
│       ├── domain/                      # SettingsEntity & SettingsRepository
│       ├── data/                        # SettingsLocalDataSource (SharedPreferences)
│       └── presentation/                # SettingsProvider & SettingsScreen
│
└── main.dart                            # MultiProvider, DynamicColorBuilder & App Bootstrap
```

---

## 🎨 Material Design 3 Guidelines Implementation

### 1. Color System & Dynamic Wallpaper
- Integrates `dynamic_color` via `DynamicColorBuilder`, dynamically harmonizing with the user's OS wallpaper on Android 12+.
- Features the **Golden Seed Palette** (`#8A5A00`) as the signature fallback for light and dark modes with complete semantic tonal roles:
  - `surface`, `surfaceContainerLowest`, `surfaceContainerLow`, `surfaceContainer`, `surfaceContainerHigh`, `surfaceContainerHighest`, `outline`, `outlineVariant`.
- 8 curated pastel tonal container tints for personal note color tagging.

### 2. Typography
- Powered by **Google Fonts Inter** with the full 15-tier Material 3 type scale:
  - Display (Large 57, Medium 45, Small 36)
  - Headline (Large 32, Medium 28, Small 24)
  - Title (Large 22, Medium 16, Small 14)
  - Body (Large 16, Medium 14, Small 12) with 1.5 line height for readability
  - Label (Large 14, Medium 12, Small 11)

### 3. Iconography
- Consistent, modern **Lucide Icons** (`lucide_icons_flutter`) replacing generic glyphs across app bars, chips, menus, navigation destinations, and empty states.

### 4. Spacing & Shapes (Zero Hardcoding)
- All layouts reference `AppSpacing` tokens adhering to a strict **4dp / 8dp rhythm** (`space1` to `space12`).
- Shape tokens in `AppRadius`:
  - 4dp (Extra Small)
  - 8dp (Small)
  - 12dp (Medium)
  - 16dp (Large)
  - 20dp (Note Cards)
  - 28dp (Dialogs & Bottom Sheets)
  - 999dp (Pills & Chips)

### 5. Motion, Physics & Transitions
- Built-in `animations` package integrations:
  - **SharedAxisTransitionType.scaled**: Note card to editor transition.
  - **SharedAxisTransitionType.vertical**: Search modal transition.
  - **FadeThroughTransition**: Top-level home tab transitions.
- `SmoothMaterialScrollPhysics` with spring damping for fluid scrolling.

### 6. Hive without `build_runner`
- Uses a **handcrafted binary TypeAdapter** (`NoteModelAdapter extends TypeAdapter<NoteModel>`).
- Fast, zero compilation overhead, no need to run code generators (`flutter pub run build_runner build`).

---

## 🚀 Running the Project

```bash
# Get dependencies
flutter pub get

# Run static analysis (0 warnings / 0 errors)
flutter analyze

# Run unit & token test suite
flutter test

# Run app
flutter run
```
