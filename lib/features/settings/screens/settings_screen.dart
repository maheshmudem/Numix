import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:numix/features/settings/providers/settings_notifier.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Theme
          SectionTitle('Display'),
          const SizedBox(height: 12),
          SwitchListTile(
            title: const Text('Dark Mode'),
            value: settings.theme == 'dark',
            onChanged: (value) {
              ref.read(settingsProvider.notifier).updateTheme(
                value ? 'dark' : 'light',
              );
            },
          ),
          SwitchListTile(
            title: const Text('Large Cell Mode'),
            value: settings.largeCellMode,
            onChanged: (_) {
              ref.read(settingsProvider.notifier).toggleLargeCellMode();
            },
          ),
          SwitchListTile(
            title: const Text('Left-Handed Mode'),
            value: settings.leftHandedMode,
            onChanged: (_) {
              ref.read(settingsProvider.notifier).toggleLeftHandedMode();
            },
          ),
          const SizedBox(height: 24),

          // Gameplay
          SectionTitle('Gameplay'),
          const SizedBox(height: 12),
          SwitchListTile(
            title: const Text('Auto-Remove Notes'),
            value: settings.autoRemoveNotes,
            onChanged: (_) {
              ref.read(settingsProvider.notifier).toggleAutoRemoveNotes();
            },
          ),
          SwitchListTile(
            title: const Text('Highlight Row/Col/Box'),
            value: settings.highlightRowColBox,
            onChanged: (_) {
              ref.read(settingsProvider.notifier).toggleHighlightRowColBox();
            },
          ),
          const SizedBox(height: 24),

          // Feedback
          SectionTitle('Feedback'),
          const SizedBox(height: 12),
          SwitchListTile(
            title: const Text('Sound Effects'),
            value: settings.soundEffects,
            onChanged: (_) {
              ref.read(settingsProvider.notifier).toggleSoundEffects();
            },
          ),
          SwitchListTile(
            title: const Text('Haptic Feedback'),
            value: settings.hapticFeedback,
            onChanged: (_) {
              ref.read(settingsProvider.notifier).toggleHapticFeedback();
            },
          ),
          const SizedBox(height: 24),

          // Display Options
          SectionTitle('Display Options'),
          const SizedBox(height: 12),
          SwitchListTile(
            title: const Text('Show Timer'),
            value: settings.showTimer,
            onChanged: (_) {
              ref.read(settingsProvider.notifier).toggleShowTimer();
            },
          ),
          SwitchListTile(
            title: const Text('Show Remaining Count'),
            value: settings.showRemainingCount,
            onChanged: (_) {
              ref.read(settingsProvider.notifier).toggleShowRemainingCount();
            },
          ),
        ],
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;

  const SectionTitle(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.bold,
      ),
    );
  }
}
