import 'package:material_ui/material_ui.dart';

import 'l10n/app_localizations.dart';
import 'listening_history_repository.dart';
import 'widgets/app_content_width.dart';

class ListeningHistoryScreen extends StatelessWidget {
  const ListeningHistoryScreen({
    super.key,
    required this.history,
    required this.isLoading,
    required this.isSaving,
    required this.error,
    required this.onPlayRecording,
    required this.onContinueListening,
    required this.onClearHistory,
    required this.onRetry,
  });

  final ListeningHistory history;
  final bool isLoading;
  final bool isSaving;
  final String? error;
  final ValueChanged<int> onPlayRecording;
  final ValueChanged<int> onContinueListening;
  final Future<void> Function() onClearHistory;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final lastPlayed = history.lastPlayed;
    ListeningHistoryEntry? continueEntry;
    for (final entry in history.entries) {
      if (entry.canContinue) {
        continueEntry = entry;
        break;
      }
    }

    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (error != null && history.entries.isEmpty) {
      return _HistoryMessage(
        icon: Icons.error_outline_rounded,
        message: error!,
        actionLabel: l10n.retry,
        onAction: onRetry,
      );
    }

    if (history.entries.isEmpty) {
      return _HistoryMessage(
        icon: Icons.history_rounded,
        message: l10n.noListeningHistory,
        detail: l10n.historyEmptyDetail,
        error: error,
      );
    }

    return SafeArea(
      child: AppContentWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.historyTitle,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: isSaving ? null : () => _confirmClear(context),
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: Text(l10n.clear),
                ),
              ],
            ),
            if (error != null) ...[
              const SizedBox(height: 8),
              Text(error!, style: TextStyle(color: theme.colorScheme.error)),
            ],
            if (lastPlayed != null) ...[
              const SizedBox(height: 20),
              Text(
                l10n.lastPlayed,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.history_rounded),
                  title: Text(l10n.recordingTitle(lastPlayed.recordingNumber)),
                  subtitle: Text(
                    l10n.positionLabel(_formatDuration(lastPlayed.position)),
                  ),
                  trailing: IconButton(
                    tooltip: l10n.playRecording(
                      l10n.recordingTitle(lastPlayed.recordingNumber),
                    ),
                    onPressed: () =>
                        onPlayRecording(lastPlayed.recordingNumber),
                    icon: const Icon(Icons.play_arrow_rounded),
                  ),
                ),
              ),
            ],
            if (continueEntry != null) ...[
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () =>
                    onContinueListening(continueEntry!.recordingNumber),
                icon: const Icon(Icons.play_arrow_rounded),
                label: Text(
                  l10n.continueRecording(
                    l10n.recordingTitle(continueEntry.recordingNumber),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 24),
            Text(
              l10n.recentlyPlayed,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            ...history.entries.map(
              (entry) => Card(
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text('${entry.recordingNumber}'),
                  ),
                  title: Text(l10n.recordingTitle(entry.recordingNumber)),
                  subtitle: Text(
                    entry.duration == null
                        ? l10n.positionLabel(_formatDuration(entry.position))
                        : l10n.positionAndDuration(
                            _formatDuration(entry.position),
                            _formatDuration(entry.duration!),
                          ),
                  ),
                  trailing: IconButton(
                    tooltip: entry.canContinue
                        ? l10n.continueRecording(
                            l10n.recordingTitle(entry.recordingNumber),
                          )
                        : l10n.playRecording(
                            l10n.recordingTitle(entry.recordingNumber),
                          ),
                    onPressed: () => onPlayRecording(entry.recordingNumber),
                    icon: const Icon(Icons.play_circle_fill_rounded, size: 32),
                  ),
                  onTap: () => onPlayRecording(entry.recordingNumber),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmClear(BuildContext context) async {
    final shouldClear = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.clearHistoryTitle),
        content: Text(AppLocalizations.of(context)!.clearHistoryMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppLocalizations.of(context)!.clearHistoryAction),
          ),
        ],
      ),
    );
    if (shouldClear == true) await onClearHistory();
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    final hours = duration.inHours;
    if (hours > 0) {
      final remainingMinutes =
          duration.inMinutes.remainder(60).toString().padLeft(2, '0');
      return '$hours:$remainingMinutes:$seconds';
    }
    return '$minutes:$seconds';
  }
}

class _HistoryMessage extends StatelessWidget {
  const _HistoryMessage({
    required this.icon,
    required this.message,
    this.detail,
    this.error,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String message;
  final String? detail;
  final String? error;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppContentWidth(
      maxWidth: 560,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 48, color: theme.colorScheme.secondary),
              const SizedBox(height: 12),
              Text(
                message,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
              if (detail != null) ...[
                const SizedBox(height: 8),
                Text(
                  detail!,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              if (error != null) ...[
                const SizedBox(height: 12),
                Text(
                  error!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ],
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: 16),
                FilledButton(onPressed: onAction, child: Text(actionLabel!)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
