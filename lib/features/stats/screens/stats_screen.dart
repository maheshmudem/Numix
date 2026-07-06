import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:numix/features/stats/providers/stats_notifier.dart';

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsState = ref.watch(statsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistics'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Overview Cards
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              children: [
                _buildStatCard(
                  context,
                  'Games Started',
                  statsState.gamesStarted.toString(),
                ),
                _buildStatCard(
                  context,
                  'Games Won',
                  statsState.gamesWon.toString(),
                ),
                _buildStatCard(
                  context,
                  'Win Rate',
                  '${statsState.winRate.toStringAsFixed(1)}%',
                ),
                _buildStatCard(
                  context,
                  'Current Streak',
                  statsState.currentStreak.toString(),
                ),
                _buildStatCard(
                  context,
                  'Longest Streak',
                  statsState.longestStreak.toString(),
                ),
                _buildStatCard(
                  context,
                  'Perfect Games',
                  statsState.noMistakeGames.toString(),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              'Total Hints Used',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              statsState.totalHintsUsed.toString(),
              style: Theme.of(context).textTheme.displaySmall,
            ),
            const SizedBox(height: 24),
            Text(
              'Daily Challenges',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              statsState.dailyChallengesCompleted.toString(),
              style: Theme.of(context).textTheme.displaySmall,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String title,
    String value,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ],
        ),
      ),
    );
  }
}
