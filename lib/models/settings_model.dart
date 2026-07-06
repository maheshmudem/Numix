class SettingsState {
  final String theme; // 'dark', 'light', 'system'
  final String mistakeFeedback; // 'instant', 'end_only', 'three_lives'
  final bool autoRemoveNotes;
  final bool highlightRowColBox;
  final bool soundEffects;
  final bool hapticFeedback;
  final bool leftHandedMode;
  final bool largeCellMode;
  final bool showTimer;
  final bool showRemainingCount;

  SettingsState({
    this.theme = 'dark',
    this.mistakeFeedback = 'instant',
    this.autoRemoveNotes = true,
    this.highlightRowColBox = true,
    this.soundEffects = true,
    this.hapticFeedback = true,
    this.leftHandedMode = false,
    this.largeCellMode = false,
    this.showTimer = true,
    this.showRemainingCount = true,
  });

  SettingsState copyWith({
    String? theme,
    String? mistakeFeedback,
    bool? autoRemoveNotes,
    bool? highlightRowColBox,
    bool? soundEffects,
    bool? hapticFeedback,
    bool? leftHandedMode,
    bool? largeCellMode,
    bool? showTimer,
    bool? showRemainingCount,
  }) {
    return SettingsState(
      theme: theme ?? this.theme,
      mistakeFeedback: mistakeFeedback ?? this.mistakeFeedback,
      autoRemoveNotes: autoRemoveNotes ?? this.autoRemoveNotes,
      highlightRowColBox: highlightRowColBox ?? this.highlightRowColBox,
      soundEffects: soundEffects ?? this.soundEffects,
      hapticFeedback: hapticFeedback ?? this.hapticFeedback,
      leftHandedMode: leftHandedMode ?? this.leftHandedMode,
      largeCellMode: largeCellMode ?? this.largeCellMode,
      showTimer: showTimer ?? this.showTimer,
      showRemainingCount: showRemainingCount ?? this.showRemainingCount,
    );
  }

  // Convert to/from JSON for SharedPreferences
  Map<String, dynamic> toJson() {
    return {
      'theme': theme,
      'mistakeFeedback': mistakeFeedback,
      'autoRemoveNotes': autoRemoveNotes,
      'highlightRowColBox': highlightRowColBox,
      'soundEffects': soundEffects,
      'hapticFeedback': hapticFeedback,
      'leftHandedMode': leftHandedMode,
      'largeCellMode': largeCellMode,
      'showTimer': showTimer,
      'showRemainingCount': showRemainingCount,
    };
  }

  factory SettingsState.fromJson(Map<String, dynamic> json) {
    return SettingsState(
      theme: json['theme'] ?? 'dark',
      mistakeFeedback: json['mistakeFeedback'] ?? 'instant',
      autoRemoveNotes: json['autoRemoveNotes'] ?? true,
      highlightRowColBox: json['highlightRowColBox'] ?? true,
      soundEffects: json['soundEffects'] ?? true,
      hapticFeedback: json['hapticFeedback'] ?? true,
      leftHandedMode: json['leftHandedMode'] ?? false,
      largeCellMode: json['largeCellMode'] ?? false,
      showTimer: json['showTimer'] ?? true,
      showRemainingCount: json['showRemainingCount'] ?? true,
    );
  }
}
