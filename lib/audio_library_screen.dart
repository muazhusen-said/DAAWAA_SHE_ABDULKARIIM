import 'dart:async';

import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:material_ui/material_ui.dart';

import 'l10n/app_localizations.dart';
import 'widgets/app_content_width.dart';

enum _LibraryBrowseLevel { groups, recordings }

class AudioLibraryScreen extends StatefulWidget {
  const AudioLibraryScreen({
    super.key,
    this.artworkUri,
    required this.favoriteRecordings,
    required this.favoritesLoading,
    required this.favoritesSaving,
    required this.favoritesError,
    required this.requestedTrackNumber,
    required this.savedPositions,
    required this.onToggleFavorite,
    required this.onPlaybackRequestHandled,
    required this.onRecordingPlayed,
    required this.onPlaybackProgress,
  });

  static const recordingCount = 27;

  final Uri? artworkUri;
  final Set<int> favoriteRecordings;
  final bool favoritesLoading;
  final bool favoritesSaving;
  final String? favoritesError;
  final int? requestedTrackNumber;
  final Map<int, Duration> savedPositions;
  final Future<void> Function(int) onToggleFavorite;
  final VoidCallback onPlaybackRequestHandled;
  final Future<void> Function(int) onRecordingPlayed;
  final Future<void> Function(int, Duration, Duration?) onPlaybackProgress;

  @override
  AudioLibraryScreenState createState() => AudioLibraryScreenState();
}

class AudioLibraryScreenState extends State<AudioLibraryScreen>
    with WidgetsBindingObserver {
  static const _tracks = [
    _AudioTrack(1),
    _AudioTrack(2),
    _AudioTrack(3),
    _AudioTrack(4),
    _AudioTrack(5),
    _AudioTrack(6),
    _AudioTrack(7),
    _AudioTrack(8),
    _AudioTrack(9),
    _AudioTrack(10),
    _AudioTrack(11),
    _AudioTrack(12),
    _AudioTrack(13),
    _AudioTrack(14),
    _AudioTrack(15),
    _AudioTrack(16),
    _AudioTrack(17),
    _AudioTrack(18),
    _AudioTrack(19),
    _AudioTrack(20),
    _AudioTrack(21),
    _AudioTrack(22),
    _AudioTrack(23),
    _AudioTrack(24),
    _AudioTrack(25),
    _AudioTrack(26),
    _AudioTrack(27),
  ];

  final _player = AudioPlayer();
  StreamSubscription<int?>? _indexSubscription;
  StreamSubscription<PlayerState>? _playerStateSubscription;
  StreamSubscription<PlayerException>? _errorSubscription;
  int? _currentIndex;
  var _playerState = PlayerState(false, ProcessingState.idle);
  bool _isLoading = false;
  String? _playbackError;
  _LibraryBrowseLevel _browseLevel = _LibraryBrowseLevel.groups;
  final _recordingSearchController = TextEditingController();
  String _recordingSearchQuery = '';
  Timer? _progressTimer;
  Timer? _sleepTimer;
  bool _suppressHistoryForCurrentTrack = false;
  int? _lastRecordedTrackIndex;
  DateTime? _sleepDeadline;
  Duration? _sleepRemaining;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _currentIndex = _player.currentIndex;
    _playerState = _player.playerState;
    _indexSubscription = _player.currentIndexStream.listen((index) {
      if (mounted) {
        setState(() => _currentIndex = index);
      }
      if (index != null && index != _lastRecordedTrackIndex) {
        _lastRecordedTrackIndex = index;
        _suppressHistoryForCurrentTrack = false;
        unawaited(widget.onRecordingPlayed(_tracks[index].number));
      }
    });
    _playerStateSubscription = _player.playerStateStream.listen((state) {
      if (mounted) {
        setState(() => _playerState = state);
      }
      if (state.playing) _suppressHistoryForCurrentTrack = false;
      if (!state.playing && _currentIndex != null) {
        unawaited(_persistCurrentPosition(force: true));
      }
    });
    _errorSubscription = _player.errorStream.listen((error) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _playbackError =
              'Could not play audio: ${error.message ?? error.toString()}';
        });
      }
    });
    _progressTimer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => unawaited(_persistCurrentPosition()),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      unawaited(_persistCurrentPosition(force: true));
    }
  }

  @override
  void didUpdateWidget(covariant AudioLibraryScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final requestedTrackNumber = widget.requestedTrackNumber;
    if (requestedTrackNumber == null ||
        requestedTrackNumber == oldWidget.requestedTrackNumber) {
      return;
    }

    _browseLevel = _LibraryBrowseLevel.recordings;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.onPlaybackRequestHandled();
      unawaited(_playTrack(requestedTrackNumber - 1));
    });
  }

  Future<void> _playTrack(int index) async {
    if (_isLoading) return;

    final l10n = AppLocalizations.of(context)!;
    _suppressHistoryForCurrentTrack = false;
    setState(() {
      _isLoading = true;
      _playbackError = null;
    });

    try {
      final savedPosition =
          widget.savedPositions[_tracks[index].number] ?? Duration.zero;
      if (_player.sequence.isEmpty) {
        await _player.setAudioSources(
          _tracks
              .map(
                (track) => AudioSource.asset(
                  track.assetPath,
                  tag: MediaItem(
                    id: 'track-${track.number}',
                    title: l10n.recordingTitle(track.number),
                    artist: 'Sheikh Abdulkarim',
                    album: 'Daawaa She Abdulkariim',
                    artUri: widget.artworkUri,
                  ),
                ),
              )
              .toList(),
          initialIndex: index,
        );
        if (savedPosition > Duration.zero) {
          await _player.seek(savedPosition);
        }
      } else {
        await _player.seek(savedPosition, index: index);
        if (_currentIndex == index) {
          unawaited(widget.onRecordingPlayed(_tracks[index].number));
        }
      }
      unawaited(_player.play());
    } on PlayerException catch (error) {
      _showPlaybackError(error);
    } on PlayerInterruptedException {
      // A newer selection replaced this pending source load.
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _toggleTrack(int index) async {
    if (_isLoading) return;

    if (_currentIndex != index || _player.sequence.isEmpty) {
      await _playTrack(index);
      return;
    }

    await _toggleCurrentPlayback();
  }

  Future<void> _toggleCurrentPlayback() async {
    try {
      if (_player.playing) {
        await _player.pause();
      } else {
        _suppressHistoryForCurrentTrack = false;
        if (_player.playerState.processingState == ProcessingState.completed) {
          await _player.seek(Duration.zero);
        }
        unawaited(_player.play());
      }
    } on PlayerException catch (error) {
      _showPlaybackError(error);
    }
  }

  Future<void> pausePlaybackForHistoryClear() async {
    _suppressHistoryForCurrentTrack = true;
    if (_player.playing) await _player.pause();
  }

  Future<void> _persistCurrentPosition({bool force = false}) async {
    final index = _currentIndex;
    if (index == null ||
        _suppressHistoryForCurrentTrack ||
        (!force && !_player.playing)) {
      return;
    }

    await widget.onPlaybackProgress(
      _tracks[index].number,
      _player.position,
      _player.duration,
    );
  }

  Future<void> _seekToPosition(Duration position) async {
    try {
      await _player.seek(position);
    } on PlayerException catch (error) {
      _showPlaybackError(error);
    }
  }

  Future<void> _seekRelative(Duration offset) async {
    var target = _player.position + offset;
    if (target.isNegative) target = Duration.zero;
    final duration = _player.duration;
    if (duration != null && target > duration) target = duration;
    await _seekToPosition(target);
  }

  Future<void> _setPlaybackSpeed(double speed) async {
    try {
      await _player.setSpeed(speed);
    } on PlayerException catch (error) {
      _showPlaybackError(error);
    }
  }

  Future<void> _toggleShuffle() async {
    try {
      final enableShuffle = !_player.shuffleModeEnabled;
      if (enableShuffle) await _player.shuffle();
      await _player.setShuffleModeEnabled(enableShuffle);
    } on PlayerException catch (error) {
      _showPlaybackError(error);
    }
  }

  Future<void> _cycleRepeatMode() async {
    final nextMode = switch (_player.loopMode) {
      LoopMode.off => LoopMode.all,
      LoopMode.all => LoopMode.one,
      LoopMode.one => LoopMode.off,
    };
    try {
      await _player.setLoopMode(nextMode);
    } on PlayerException catch (error) {
      _showPlaybackError(error);
    }
  }

  Future<void> _choosePlaybackSpeed() async {
    final l10n = AppLocalizations.of(context)!;
    final speed = await showDialog<double>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(l10n.playbackSpeed),
        children: [
          for (final speed in [0.75, 1.0, 1.25, 1.5, 2.0])
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, speed),
              child: Text(l10n.speedLabel(_formatSpeed(speed))),
            ),
        ],
      ),
    );
    if (speed != null) await _setPlaybackSpeed(speed);
  }

  void _showSleepTimerPicker() {
    final l10n = AppLocalizations.of(context)!;
    showDialog<void>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(l10n.sleepTimer),
        children: [
          for (final minutes in [15, 30, 45, 60])
            SimpleDialogOption(
              onPressed: () {
                Navigator.pop(context);
                _setSleepTimer(Duration(minutes: minutes));
              },
              child: Text(l10n.minutes(minutes)),
            ),
          if (_sleepDeadline != null)
            SimpleDialogOption(
              onPressed: () {
                Navigator.pop(context);
                _setSleepTimer(null);
              },
              child: Text(l10n.turnOffTimer),
            ),
        ],
      ),
    );
  }

  void _setSleepTimer(Duration? duration) {
    _sleepTimer?.cancel();
    if (duration == null) {
      setState(() {
        _sleepDeadline = null;
        _sleepRemaining = null;
      });
      return;
    }

    final deadline = DateTime.now().add(duration);
    setState(() {
      _sleepDeadline = deadline;
      _sleepRemaining = duration;
    });
    _sleepTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final remaining = deadline.difference(DateTime.now());
      if (remaining <= Duration.zero) {
        timer.cancel();
        _sleepTimer = null;
        unawaited(_finishSleepTimer());
      } else if (mounted) {
        setState(() => _sleepRemaining = remaining);
      }
    });
  }

  Future<void> _finishSleepTimer() async {
    try {
      await _player.pause();
    } on PlayerException catch (error) {
      _showPlaybackError(error);
    } finally {
      if (mounted) {
        setState(() {
          _sleepDeadline = null;
          _sleepRemaining = null;
        });
      }
    }
  }

  String _formatSpeed(double speed) =>
      speed == speed.roundToDouble() ? speed.toInt().toString() : '$speed';

  void _showPlaybackError(PlayerException error) {
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _playbackError = AppLocalizations.of(
        context,
      )!
          .couldNotPlayAudio(error.message ?? error.toString());
    });
  }

  Future<void> _seekToTrack(int? index) async {
    if (index == null || _isLoading) return;
    try {
      await _player.seek(Duration.zero, index: index);
    } on PlayerException catch (error) {
      _showPlaybackError(error);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _recordingSearchController.dispose();
    _progressTimer?.cancel();
    _sleepTimer?.cancel();
    unawaited(_persistCurrentPosition(force: true));
    unawaited(_indexSubscription?.cancel());
    unawaited(_playerStateSubscription?.cancel());
    unawaited(_errorSubscription?.cancel());
    unawaited(_player.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return SafeArea(
      child: Column(
        children: [
          if (_isLoading) const LinearProgressIndicator(),
          Expanded(
            child: AppContentWidth(
              maxWidth: 880,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                children: [
                  _buildBrowseHeader(theme),
                  if (widget.favoritesError != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      widget.favoritesError!,
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                  ],
                  const SizedBox(height: 16),
                  ..._buildBrowseItems(theme),
                ],
              ),
            ),
          ),
          if (_playbackError != null)
            Material(
              color: theme.colorScheme.errorContainer,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Icon(
                      Icons.error_outline,
                      color: theme.colorScheme.onErrorContainer,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _playbackError!,
                        style: TextStyle(
                          color: theme.colorScheme.onErrorContainer,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.dismissError,
                      onPressed: () => setState(() => _playbackError = null),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
            ),
          if (_currentIndex != null)
            _NowPlayingPanel(
              player: _player,
              title: l10n.recordingTitle(_tracks[_currentIndex!].number),
              onPrevious: () => _seekToTrack(_player.previousIndex),
              onNext: () => _seekToTrack(_player.nextIndex),
              onTogglePlayback: _toggleCurrentPlayback,
              onSeek: _seekToPosition,
              onSkipBackward: () => _seekRelative(const Duration(seconds: -15)),
              onSkipForward: () => _seekRelative(const Duration(seconds: 15)),
              onToggleShuffle: _toggleShuffle,
              onCycleRepeat: _cycleRepeatMode,
              onChooseSpeed: _choosePlaybackSpeed,
              onChooseSleepTimer: _showSleepTimerPicker,
              sleepRemaining: _sleepRemaining,
            ),
        ],
      ),
    );
  }

  Widget _buildBrowseHeader(ThemeData theme) {
    final l10n = AppLocalizations.of(context)!;
    final title = switch (_browseLevel) {
      _LibraryBrowseLevel.groups => l10n.groups,
      _LibraryBrowseLevel.recordings => l10n.unclassifiedRecordings,
    };
    final subtitle = switch (_browseLevel) {
      _LibraryBrowseLevel.groups => l10n.noVerifiedGroupMetadata,
      _LibraryBrowseLevel.recordings =>
        l10n.recordingsOrderedByFilename(_tracks.length),
    };

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_browseLevel == _LibraryBrowseLevel.recordings)
          IconButton(
            tooltip: l10n.back,
            onPressed: () {
              setState(() {
                if (_browseLevel == _LibraryBrowseLevel.recordings) {
                  _recordingSearchController.clear();
                  _recordingSearchQuery = '';
                }
                _browseLevel = _LibraryBrowseLevel.groups;
              });
            },
            icon: const Icon(Icons.arrow_back_rounded),
          ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _buildBrowseItems(ThemeData theme) {
    final l10n = AppLocalizations.of(context)!;
    switch (_browseLevel) {
      case _LibraryBrowseLevel.groups:
        return [
          Card(
            child: ListTile(
              leading: const CircleAvatar(
                child: Icon(Icons.folder_outlined),
              ),
              title: Text(l10n.allRecordings),
              subtitle: Text(l10n.recordingsOrderedByFilename(_tracks.length)),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                setState(() => _browseLevel = _LibraryBrowseLevel.recordings);
              },
            ),
          ),
        ];
      case _LibraryBrowseLevel.recordings:
        final query = _recordingSearchQuery.trim().toLowerCase();
        final filteredTracks = _tracks.indexed.where((entry) {
          final track = entry.$2;
          final title = l10n.recordingTitle(track.number).toLowerCase();
          final paddedNumber = track.number.toString().padLeft(2, '0');
          return query.isEmpty ||
              title.contains(query) ||
              track.number.toString().contains(query) ||
              paddedNumber.contains(query);
        }).toList();

        return [
          TextField(
            key: const ValueKey('recording-search'),
            controller: _recordingSearchController,
            onChanged: (value) => setState(() => _recordingSearchQuery = value),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: l10n.searchRecordings,
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _recordingSearchQuery.isEmpty
                  ? null
                  : IconButton(
                      tooltip: l10n.clear,
                      onPressed: () {
                        _recordingSearchController.clear();
                        setState(() => _recordingSearchQuery = '');
                      },
                      icon: const Icon(Icons.close_rounded),
                    ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (filteredTracks.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
              child: Column(
                children: [
                  Icon(
                    Icons.search_off_rounded,
                    size: 44,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.noRecordingsFound,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium,
                  ),
                ],
              ),
            ),
          ...filteredTracks.map((entry) {
            final (index, track) = entry;
            final isCurrent = _currentIndex == index;
            final isFavorite = widget.favoriteRecordings.contains(track.number);
            final title = l10n.recordingTitle(track.number);

            return Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: isCurrent
                      ? theme.colorScheme.primaryContainer
                      : theme.colorScheme.surfaceContainerHighest,
                  child: Text(
                    '${track.number}',
                    style: TextStyle(
                      color: isCurrent
                          ? theme.colorScheme.onPrimaryContainer
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                title: Text(title),
                subtitle: Text(
                  isCurrent && _playerState.playing
                      ? l10n.nowPlaying
                      : l10n.offlineRecording,
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: isFavorite
                          ? l10n.removeRecordingFromFavorites(title)
                          : l10n.addRecordingToFavorites(title),
                      onPressed:
                          widget.favoritesLoading || widget.favoritesSaving
                              ? null
                              : () => widget.onToggleFavorite(track.number),
                      icon: Icon(
                        isFavorite
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                      ),
                    ),
                    IconButton(
                      tooltip: isCurrent && _playerState.playing
                          ? l10n.pauseRecording(title)
                          : l10n.playRecording(title),
                      onPressed: _isLoading ? null : () => _toggleTrack(index),
                      icon: Icon(
                        isCurrent && _playerState.playing
                            ? Icons.pause_circle_filled_rounded
                            : Icons.play_circle_fill_rounded,
                        size: 32,
                      ),
                    ),
                  ],
                ),
                onTap: _isLoading ? null : () => _playTrack(index),
              ),
            );
          }),
        ];
    }
  }
}

class _AudioTrack {
  const _AudioTrack(this.number);

  final int number;

  String get assetPath =>
      'assets/audio/track_${number.toString().padLeft(2, '0')}.opus';
}

class _NowPlayingPanel extends StatelessWidget {
  const _NowPlayingPanel({
    required this.player,
    required this.title,
    required this.onPrevious,
    required this.onNext,
    required this.onTogglePlayback,
    required this.onSeek,
    required this.onSkipBackward,
    required this.onSkipForward,
    required this.onToggleShuffle,
    required this.onCycleRepeat,
    required this.onChooseSpeed,
    required this.onChooseSleepTimer,
    required this.sleepRemaining,
  });

  final AudioPlayer player;
  final String title;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final Future<void> Function() onTogglePlayback;
  final Future<void> Function(Duration) onSeek;
  final Future<void> Function() onSkipBackward;
  final Future<void> Function() onSkipForward;
  final Future<void> Function() onToggleShuffle;
  final Future<void> Function() onCycleRepeat;
  final Future<void> Function() onChooseSpeed;
  final VoidCallback onChooseSleepTimer;
  final Duration? sleepRemaining;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Material(
      elevation: 3,
      color: theme.colorScheme.surface,
      child: SafeArea(
        top: false,
        child: AppContentWidth(
          maxWidth: 760,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.graphic_eq_rounded,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                StreamBuilder<Duration?>(
                  stream: player.durationStream,
                  initialData: player.duration,
                  builder: (context, durationSnapshot) {
                    final duration = durationSnapshot.data;
                    final maximum = duration?.inMilliseconds ?? 0;

                    return StreamBuilder<Duration>(
                      stream: player.positionStream,
                      initialData: player.position,
                      builder: (context, positionSnapshot) {
                        final position = positionSnapshot.data ?? Duration.zero;
                        final clampedPosition = maximum > 0
                            ? position.inMilliseconds.clamp(0, maximum)
                            : 0;

                        return Row(
                          children: [
                            Text(_formatDuration(position)),
                            Expanded(
                              child: Slider(
                                min: 0,
                                max: maximum > 0 ? maximum.toDouble() : 1,
                                value: clampedPosition.toDouble(),
                                onChanged: maximum <= 0
                                    ? null
                                    : (value) {
                                        unawaited(
                                          onSeek(
                                            Duration(
                                              milliseconds: value.round(),
                                            ),
                                          ),
                                        );
                                      },
                              ),
                            ),
                            Text(_formatDuration(duration)),
                          ],
                        );
                      },
                    );
                  },
                ),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    IconButton(
                      tooltip: l10n.backwardSeconds(15),
                      onPressed: () => unawaited(onSkipBackward()),
                      icon: const _SeekIcon(
                        icon: Icons.replay_rounded,
                        seconds: '15',
                      ),
                    ),
                    StreamBuilder<SequenceState>(
                      stream: player.sequenceStateStream,
                      initialData: player.sequenceState,
                      builder: (context, snapshot) => IconButton(
                        tooltip: l10n.previousTrack,
                        onPressed: player.hasPrevious ? onPrevious : null,
                        icon: const Icon(Icons.skip_previous_rounded, size: 30),
                      ),
                    ),
                    StreamBuilder<PlayerState>(
                      stream: player.playerStateStream,
                      initialData: player.playerState,
                      builder: (context, snapshot) {
                        final isPlaying = snapshot.data?.playing ?? false;
                        final isLoading = snapshot.data?.processingState ==
                            ProcessingState.loading;

                        return IconButton.filled(
                          tooltip: isPlaying
                              ? l10n.pauseRecording(title)
                              : l10n.playRecording(title),
                          onPressed: isLoading ? null : onTogglePlayback,
                          icon: Icon(
                            isLoading
                                ? Icons.hourglass_top_rounded
                                : isPlaying
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                          ),
                        );
                      },
                    ),
                    StreamBuilder<SequenceState>(
                      stream: player.sequenceStateStream,
                      initialData: player.sequenceState,
                      builder: (context, snapshot) => IconButton(
                        tooltip: l10n.nextTrack,
                        onPressed: player.hasNext ? onNext : null,
                        icon: const Icon(Icons.skip_next_rounded, size: 30),
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.forwardSeconds(15),
                      onPressed: () => unawaited(onSkipForward()),
                      icon: const _SeekIcon(
                        icon: Icons.forward_rounded,
                        seconds: '15',
                      ),
                    ),
                  ],
                ),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    StreamBuilder<LoopMode>(
                      stream: player.loopModeStream,
                      initialData: player.loopMode,
                      builder: (context, snapshot) {
                        final mode = snapshot.data ?? LoopMode.off;
                        return IconButton(
                          tooltip: switch (mode) {
                            LoopMode.off => l10n.repeatOff,
                            LoopMode.all => l10n.repeatAll,
                            LoopMode.one => l10n.repeatOne,
                          },
                          onPressed: () => unawaited(onCycleRepeat()),
                          color: mode == LoopMode.off
                              ? null
                              : theme.colorScheme.primary,
                          icon: Icon(
                            mode == LoopMode.one
                                ? Icons.repeat_one_rounded
                                : Icons.repeat_rounded,
                          ),
                        );
                      },
                    ),
                    StreamBuilder<bool>(
                      stream: player.shuffleModeEnabledStream,
                      initialData: player.shuffleModeEnabled,
                      builder: (context, snapshot) {
                        final enabled = snapshot.data ?? false;
                        return IconButton(
                          tooltip: enabled ? l10n.shuffleOn : l10n.shuffleOff,
                          onPressed: () => unawaited(onToggleShuffle()),
                          color: enabled ? theme.colorScheme.primary : null,
                          icon: const Icon(Icons.shuffle_rounded),
                        );
                      },
                    ),
                    StreamBuilder<double>(
                      stream: player.speedStream,
                      initialData: player.speed,
                      builder: (context, snapshot) {
                        final speed = snapshot.data ?? 1;
                        return TextButton(
                          onPressed: () => unawaited(onChooseSpeed()),
                          child: Text(
                            l10n.speedLabel(_formatSpeed(speed)),
                          ),
                        );
                      },
                    ),
                    TextButton.icon(
                      onPressed: onChooseSleepTimer,
                      icon: const Icon(Icons.bedtime_outlined),
                      label: Text(
                        sleepRemaining == null
                            ? l10n.sleepTimer
                            : l10n.sleepTimerRemaining(
                                _formatDuration(sleepRemaining),
                              ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatDuration(Duration? duration) {
    if (duration == null) return '--:--';

    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    if (duration.inHours > 0) {
      final minutes = duration.inMinutes.remainder(60).toString().padLeft(
            2,
            '0',
          );
      return '${duration.inHours}:$minutes:$seconds';
    }
    return '${duration.inMinutes}:$seconds';
  }

  String _formatSpeed(double speed) =>
      speed == speed.roundToDouble() ? speed.toInt().toString() : '$speed';
}

class _SeekIcon extends StatelessWidget {
  const _SeekIcon({required this.icon, required this.seconds});

  final IconData icon;
  final String seconds;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 32,
      height: 32,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(icon),
          Positioned(
            bottom: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                shape: BoxShape.circle,
              ),
              child: Padding(
                padding: const EdgeInsets.all(1),
                child: Text(
                  seconds,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
