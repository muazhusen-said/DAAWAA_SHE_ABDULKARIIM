import 'package:material_ui/material_ui.dart';

import 'l10n/app_localizations.dart';
import 'widgets/app_content_width.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({
    super.key,
    required this.recordingNumbers,
    required this.isLoading,
    required this.isSaving,
    required this.error,
    required this.onToggleFavorite,
    required this.onPlayRecording,
    required this.onRetry,
  });

  final Set<int> recordingNumbers;
  final bool isLoading;
  final bool isSaving;
  final String? error;
  final Future<void> Function(int) onToggleFavorite;
  final ValueChanged<int> onPlayRecording;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final sortedNumbers = recordingNumbers.toList()..sort();

    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (error != null && recordingNumbers.isEmpty) {
      return AppContentWidth(
        maxWidth: 520,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline_rounded, size: 40),
                const SizedBox(height: 12),
                Text(error!, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: onRetry,
                  child: Text(l10n.retry),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (sortedNumbers.isEmpty) {
      return AppContentWidth(
        maxWidth: 520,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.favorite_border_rounded,
                  size: 48,
                  color: theme.colorScheme.secondary,
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.noFavoritesYet,
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.saveRecordingsToFavorites,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                if (error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    error!,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }

    return SafeArea(
      child: AppContentWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
          children: [
            Text(
              l10n.favorites,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.savedRecordings(sortedNumbers.length),
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (error != null) ...[
              const SizedBox(height: 12),
              Text(
                error!,
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ],
            const SizedBox(height: 16),
            ...sortedNumbers.map(
              (number) => Card(
                child: ListTile(
                  leading: CircleAvatar(child: Text('$number')),
                  title: Text(l10n.recordingTitle(number)),
                  subtitle: Text(l10n.offlineRecording),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: l10n.removeRecordingFromFavorites(
                          l10n.recordingTitle(number),
                        ),
                        onPressed:
                            isSaving ? null : () => onToggleFavorite(number),
                        icon: const Icon(Icons.favorite_rounded),
                      ),
                      IconButton(
                        tooltip:
                            l10n.playRecording(l10n.recordingTitle(number)),
                        onPressed: () => onPlayRecording(number),
                        icon: const Icon(
                          Icons.play_circle_fill_rounded,
                          size: 32,
                        ),
                      ),
                    ],
                  ),
                  onTap: () => onPlayRecording(number),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
