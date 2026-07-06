# 📋 Product Requirements Document (PRD)

## Sudoku Pro — Premium Flutter App

---

### 1. EXECUTIVE SUMMARY

| | |
|---|---|
| **Product Name** | Numix |
| **Platform** | iOS & Android via Flutter |
| **Type** | Offline-first, single-player puzzle game |
| **Target Audience** | Casual to advanced Sudoku players, ages 12+ |
| **Core Value** | A beautiful, distraction-free Sudoku experience with smart features and rich visual polish — no ads, no accounts, no internet |
| **Monetization** | TBD (Free with optional IAP, or Paid upfront) |

---

### 2. TECHNICAL STACK

| Layer | Technology |
|---|---|
| **Framework** | Flutter (latest stable) |
| **Language** | Dart |
| **State Management** | `flutter_riverpod` |
| **Local Persistence** | `shared_preferences` (stats, settings, saved games) |
| **Navigation** | `go_router` or Navigator 2.0 |
| **Animations** | Flutter built-in + `flutter_animate` or custom |
| **Haptics** | `haptic_feedback` plugin or `HapticFeedback` from services |
| **Testing** | `flutter_test` + `riverpod_test` |
| **Dependencies** | Zero backend, zero API calls, fully offline |
| **Min SDK** | Android 5.1+ (API 23), iOS 13+ |

---

### 3. DESIGN PHILOSOPHY

| Principle | Description |
|---|---|
| **Clean & Minimal** | No visual clutter. Let the grid breathe. |
| **Rich Micro-interactions** | Every tap, placement, and error has satisfying feedback |
| **Accessible Elegance** | High contrast options, large cell mode, left-handed layout |
| **Peaceful Focus** | Dark mode default, subtle animations, optional ambient sounds |

**Design Language:** Modern Material 3 with custom neumorphic/semi-flat cell styling. Think *"Monument Valley meets Numbers"* — elegant, calm, premium.

---

### 4. CORE FEATURES

#### 4.1 Puzzle Engine (On-Device)

| Feature | Description | Priority |
|---|---|---|
| **Puzzle Generator** | Generate valid, uniquely-solvable Sudoku grids using backtracking + cell removal algorithm | P0 |
| **Difficulty Levels** | Easy (40-45 givens), Medium (35-39), Hard (28-34), Expert (24-27), Master (22-23) | P0 |
| **Daily Challenge** | One new puzzle per day, generated using date as random seed (same puzzle worldwide that day) | P1 |
| **Solution Validator** | Real-time check: row, column, 3×3 box uniqueness | P0 |

#### 4.2 Gameplay

| Feature | Description | Priority |
|---|---|---|
| **Number Input** | Tap cell → tap number from bottom pad. Alternatively: long-press cell for quick number picker popup | P0 |
| **Pencil Marks (Notes)** | Small digits in 3×3 sub-grid within each cell. Toggle Notes mode ON/OFF | P0 |
| **Auto-Fill Notes** | One-tap fills all empty cells with their valid candidates | P1 |
| **Auto-Remove Notes** | When placing a number, auto-clear that digit from notes in same row/col/box (configurable in settings) | P1 |
| **Undo / Redo** | Unlimited. Swipe-left gesture to undo. Dedicated buttons for both. | P0 |
| **Eraser Mode** | Toggle to erase numbers or notes from cells | P0 |
| **Hint System** | Three-tier hint: (1) Highlight next solvable cell, (2) Show which number, (3) Explain why *(see 4.3)* | P0 |
| **Highlighting** | Tap a number on the pad → all identical numbers on board glow. Selected cell's row/col/box subtly illuminate | P0 |
| **Remaining Count** | Number pad shows how many of each digit still need to be placed | P1 |
| **Mistake Mode** | Toggleable: (a) Instant red flash on wrong placement, (b) No indication until puzzle end, (c) Limit to 3 mistakes (classic mode) | P0 |

#### 4.3 Smart Hint System *(Detailed)*

| Hint Level | Behavior | Cost / Limit |
|---|---|---|
| **Level 1 — "Guide Me"** | Highlight a cell that can be logically solved next (no guessing). Doesn't reveal the answer. | Free, unlimited |
| **Level 2 — "Show Number"** | Reveal the correct digit in a cell with brief animation. | 3 per game (or watch ad / IAP) |
| **Level 3 — "Explain Why"** | Bottom sheet appears: *"Only 7 can go here because row already has 1,2,3,4,5,6,9 and column has 8."* | 1 per game (premium feature) |

---

### 5. GAME SCREEN LAYOUT
┌─────────────────────────────────┐
│ ← Back │ Timer: 04:32 │ Header
│ Sudoku │ 💡 Hints: 3 │
├─────────────────────────────────┤
│ │
│ ┌─────────── 9x9 Grid ──────┐ │
│ │ 5 3 · │ · 7 · │ · · · │ │
│ │ 6 · · │ 1 9 5 │ · · · │ │
│ │ · 9 8 │ · · · │ · 6 · │ │
│ ├───────┼───────┼───────┤ │
│ │ 8 · · │ · 6 · │ · · 3 │ │
│ │ 4 · · │ 8 · 3 │ · · 1 │ │
│ │ 7 · · │ · 2 · │ · · 6 │ │
│ ├───────┼───────┼───────┤ │
│ │ · 6 · │ · · · │ 2 8 · │ │
│ │ · · · │ 4 1 9 │ · · 5 │ │
│ │ · · · │ · 8 · │ · 7 9 │ │
│ └─────────────────────────┘ │
│ │
├─────────────────────────────────┤
│ 🖊️ Notes │ ↩️ Undo ↪️ Redo │ Toolbar
│ 🧹 Eraser │ 💡 Hint │
├─────────────────────────────────┤
│ 1 2 3 4 5 │
│ 2x 4x 1x 3x 2x │ Number Pad
│ 6 7 8 9 ⌫ │ + remaining count
└─────────────────────────────────┘

text

---

### 6. SCREENS & NAVIGATION

| Screen | Purpose |
|---|---|
| **Home** | Continue Last Game card, New Game button, Daily Challenge card, Stats summary |
| **Game** | Main puzzle screen (layout above) |
| **Pause** | Overlay with Resume, Restart, Save & Quit, Settings shortcut |
| **Completion** | Celebration animation, time, stats, Share button, New Game CTA |
| **Stats** | Detailed statistics dashboard |
| **Settings** | All configurable options |
| **How to Play** | Tutorial / rules screen (first-launch trigger) |

---

### 7. STATISTICS (Local Only)

| Stat | Storage |
|---|---|
| Games Started / Completed / Won | SharedPreferences |
| Win Rate % | Calculated |
| Best Time per Difficulty | SharedPreferences |
| Average Time per Difficulty | SharedPreferences |
| Current Streak (consecutive days) | SharedPreferences |
| Longest Streak | SharedPreferences |
| No-Mistake Games | SharedPreferences |
| Hints Used (total) | SharedPreferences |
| Daily Challenges Completed | SharedPreferences |

---

### 8. SETTINGS SCREEN

| Setting | Options | Default |
|---|---|---|
| **Theme** | Dark / Light / System | Dark |
| **Mistake Feedback** | Instant / End Only / 3 Lives | Instant |
| **Auto-Remove Notes** | ON / OFF | ON |
| **Highlight Row/Col/Box** | ON / OFF | ON |
| **Sound Effects** | ON / OFF | ON |
| **Haptic Feedback** | ON / OFF | ON |
| **Left-Handed Mode** | ON / OFF | OFF |
| **Large Cell Mode** | ON / OFF | OFF |
| **Show Timer** | ON / OFF | ON |
| **Show Remaining Count** | ON / OFF | ON |

---

### 9. RIVERPOD STATE ARCHITECTURE
lib/
├── main.dart
├── app.dart
│
├── core/
│ ├── theme/
│ │ ├── app_theme.dart
│ │ └── app_colors.dart
│ ├── constants/
│ └── utils/
│ ├── puzzle_generator.dart
│ ├── puzzle_solver.dart
│ └── difficulty.dart
│
├── features/
│ ├── game/
│ │ ├── providers/
│ │ │ ├── sudoku_notifier.dart // Main game state
│ │ │ ├── timer_provider.dart
│ │ │ └── hint_provider.dart
│ │ ├── screens/
│ │ │ ├── game_screen.dart
│ │ │ └── completion_screen.dart
│ │ └── widgets/
│ │ ├── sudoku_grid.dart
│ │ ├── sudoku_cell.dart
│ │ ├── number_pad.dart
│ │ ├── game_toolbar.dart
│ │ └── hint_bottom_sheet.dart
│ │
│ ├── home/
│ │ ├── providers/
│ │ │ └── saved_games_provider.dart
│ │ └── screens/
│ │ └── home_screen.dart
│ │
│ ├── stats/
│ │ ├── providers/
│ │ │ └── stats_notifier.dart
│ │ └── screens/
│ │ └── stats_screen.dart
│ │
│ └── settings/
│ ├── providers/
│ │ └── settings_notifier.dart
│ └── screens/
│ └── settings_screen.dart
│
├── shared/
│ ├── providers/
│ │ └── shared_preferences_provider.dart
│ └── widgets/
│ ├── app_scaffold.dart
│ └── celebration_widget.dart
│
└── models/
├── sudoku_state.dart // Immutable game state
├── cell_model.dart
├── difficulty.dart
├── stats_model.dart
└── settings_model.dart

text

---

### 10. KEY RIVERPOD PROVIDERS

```dart
// --- Game State ---
final sudokuProvider = StateNotifierProvider<SudokuNotifier, SudokuState>((ref) {
  return SudokuNotifier(
    generator: ref.read(puzzleGeneratorProvider),
    localStorage: ref.read(localStorageProvider),
  );
});

// --- Timer ---
final timerProvider = Provider.autoDispose<Timer>((ref) {
  final timer = Timer.periodic(1.second, (_) {
    ref.read(sudokuProvider.notifier).incrementTimer();
  });
  ref.onDispose(() => timer.cancel());
  return timer;
});

// --- Settings ---
final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  return SettingsNotifier(ref.read(localStorageProvider));
});

// --- Stats ---
final statsProvider = StateNotifierProvider<StatsNotifier, StatsState>((ref) {
  return StatsNotifier(ref.read(localStorageProvider));
});

// --- Hint Logic ---
final hintProvider = Provider<HintService>((ref) {
  return HintService(ref.read(sudokuProvider));
});
11. MVP vs V1 vs V2 SCOPE
Phase	Includes
MVP (First Release)	Puzzle gen, 3 difficulties, basic input, notes, undo, instant mistake feedback, timer, dark theme, stats, settings
V1	Daily challenge, auto-fill notes, auto-remove notes, smart hints (L1+L2), celebration animation, remaining count, haptics
V2	Hint L3 (explain why), multiple simultaneous games, left-handed mode, large cell mode, sound effects, share completion card, tablet optimization