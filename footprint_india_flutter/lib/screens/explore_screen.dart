import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:footprint_india_client/footprint_india_client.dart';
import 'package:record/record.dart';

import '../app_theme.dart';
import '../client.dart';
import '../widgets/editorial_shimmer.dart';
import '../widgets/photo_lightbox.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({
    super.key,
    required this.report,
    required this.loading,
    required this.error,
    required this.language,
    required this.readingScale,
    required this.isBookmarked,
    required this.onRetry,
    required this.onSearch,
    required this.onBookmark,
    required this.onOpenLog,
  });

  final PlaceReport? report;
  final bool loading;
  final String? error;
  final String language;
  final double readingScale;
  final bool isBookmarked;
  final VoidCallback onRetry;
  final ValueChanged<String?> onSearch;
  final VoidCallback onBookmark;
  final VoidCallback onOpenLog;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  static const _voiceSampleRate = 16000;
  static const _maxVoicePcmBytes = _voiceSampleRate * 2 * 8;

  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  final _audioPlayer = AudioPlayer();
  final _voiceRecorder = AudioRecorder();
  final _voicePcm = BytesBuilder(copy: false);
  bool _isPlaying = false;
  bool _audioLoading = false;
  bool _suggestionsLoading = false;
  bool _voiceStarting = false;
  bool _voiceRecording = false;
  bool _voiceTranscribing = false;
  int _currentPhotoIndex = 0;
  int _suggestionRequest = 0;
  Timer? _suggestionDebounce;
  Timer? _voiceLimitTimer;
  StreamSubscription<Uint8List>? _voiceRecordingSubscription;
  List<String> _suggestions = const [];

  @override
  void dispose() {
    _suggestionDebounce?.cancel();
    _voiceLimitTimer?.cancel();
    unawaited(_voiceRecordingSubscription?.cancel());
    unawaited(_voiceRecorder.dispose());
    _searchController.dispose();
    _scrollController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Footprint India'),
        actions: [
          IconButton(
            tooltip: 'Exploration log',
            onPressed: widget.onOpenLog,
            icon: const Icon(Icons.history),
          ),
        ],
      ),
      body: widget.loading
          ? const EditorialShimmer(caption: 'Gathering stories from the place…')
          : widget.error != null
          ? _errorState(theme)
          : widget.report == null
          ? _errorState(theme)
          : _buildReport(theme, widget.report!),
    );
  }

  Widget _errorState(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.travel_explore,
                size: 52,
                color: theme.colorScheme.secondary,
              ),
              const SizedBox(height: 14),
              Text(
                'Your next story is waiting',
                style: theme.textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                widget.error == null
                    ? 'Location is unavailable. Try again or search for a place manually.'
                    : 'We could not load a place from your current location. Try again or search manually.',
                textAlign: TextAlign.center,
              ),
              if (widget.error != null) ...[
                const SizedBox(height: 8),
                Text(
                  widget.error!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 20),
              _searchBar(theme),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: widget.onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Try again'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReport(ThemeData theme, PlaceReport report) {
    final photos = _decodeList(report.photosJson);
    final facts = _decodeList(report.quickFactsJson);
    final chapters = _decodeList(report.storyChaptersJson);
    final timeline = _decodeList(report.timelineJson);
    final hidden = _decodeMap(report.hiddenGemsJson);
    final nearby = _decodeList(report.nearbyPlacesJson);
    final width = MediaQuery.sizeOf(context).width;
    final maxWidth = width > 1100 ? 980.0 : 820.0;

    return CustomScrollView(
      controller: _scrollController,
      slivers: [
        SliverToBoxAdapter(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 26),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _searchBar(theme),
                    const SizedBox(height: 22),
                    _photoGallery(photos, report),
                    const SizedBox(height: 22),
                    _placeHeading(theme, report),
                    const SizedBox(height: 18),
                    _quickFacts(theme, facts),
                    const SizedBox(height: 28),
                    _sectionHeading(theme, 'A story in chapters', 'THE STORY'),
                    const SizedBox(height: 10),
                    ...chapters.asMap().entries.map(
                      (entry) => _chapterCard(
                        theme,
                        entry.value,
                        entry.key,
                      ),
                    ),
                    const SizedBox(height: 22),
                    _audioCard(theme, report),
                    const SizedBox(height: 28),
                    _timeline(theme, timeline),
                    const SizedBox(height: 28),
                    _hiddenGems(theme, hidden),
                    const SizedBox(height: 28),
                    if (nearby.isNotEmpty) _nearby(theme, nearby),
                    const SizedBox(height: 24),
                    _historianButton(theme, report),
                    const SizedBox(height: 22),
                    _sourcesAndShare(theme),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _searchBar(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onChanged: _loadSuggestions,
                onSubmitted: _submitSearch,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: 'Search a place, monument or city',
                  suffixIcon: IconButton(
                    tooltip: 'Search',
                    onPressed: () => _submitSearch(_searchController.text),
                    icon: const Icon(Icons.arrow_forward),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filledTonal(
              tooltip: 'Use my detected location',
              onPressed: () {
                _clearSuggestions();
                widget.onSearch(null);
              },
              icon: const Icon(Icons.my_location),
            ),
            const SizedBox(width: 8),
            IconButton.filledTonal(
              tooltip: _voiceRecording
                  ? 'Stop recording'
                  : _voiceStarting
                  ? 'Starting microphone'
                  : _voiceTranscribing
                  ? 'Transcribing'
                  : 'Search by voice',
              onPressed: _voiceStarting || _voiceTranscribing
                  ? null
                  : _voiceRecording
                  ? _stopVoiceSearch
                  : _startVoiceSearch,
              icon: _voiceStarting || _voiceTranscribing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(
                      _voiceRecording
                          ? Icons.stop_circle_outlined
                          : Icons.mic_none,
                      color: _voiceRecording ? theme.colorScheme.error : null,
                    ),
            ),
          ],
        ),
        if (_voiceRecording) ...[
          const SizedBox(height: 8),
          Text(
            'Listening… tap the microphone to finish (8 seconds max)',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
        ],
        if (_suggestionsLoading || _suggestions.isNotEmpty) ...[
          const SizedBox(height: 4),
          Material(
            elevation: 3,
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(14),
            clipBehavior: Clip.antiAlias,
            child: _suggestionsLoading && _suggestions.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(14),
                    child: LinearProgressIndicator(),
                  )
                : ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 260),
                    child: ListView.separated(
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      itemCount: _suggestions.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final place = _suggestions[index];
                        return ListTile(
                          dense: true,
                          leading: const Icon(Icons.location_on_outlined),
                          title: Text(place),
                          onTap: () => _selectSuggestion(place),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ],
    );
  }

  Future<void> _startVoiceSearch() async {
    _clearSuggestions();
    setState(() => _voiceStarting = true);
    try {
      final hasPermission = await _voiceRecorder.hasPermission();
      if (!mounted) return;
      if (!hasPermission) {
        setState(() => _voiceStarting = false);
        _showVoiceMessage(
          'Microphone permission is required for voice search.',
        );
        return;
      }

      _voicePcm.clear();
      final stream = await _voiceRecorder.startStream(
        const RecordConfig(
          encoder: AudioEncoder.pcm16bits,
          sampleRate: _voiceSampleRate,
          numChannels: 1,
        ),
      );
      if (!mounted) {
        await _voiceRecorder.cancel();
        return;
      }

      _voiceRecordingSubscription = stream.listen(
        (chunk) {
          final remainingBytes = _maxVoicePcmBytes - _voicePcm.length;
          if (remainingBytes > 0) {
            _voicePcm.add(
              chunk.length <= remainingBytes
                  ? chunk
                  : chunk.sublist(0, remainingBytes),
            );
          }
        },
        onError: (Object error, StackTrace stackTrace) {
          _handleVoiceRecordingError(error);
        },
      );
      setState(() {
        _voiceStarting = false;
        _voiceRecording = true;
      });
      _voiceLimitTimer = Timer(
        const Duration(seconds: 8),
        _stopVoiceSearch,
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _voiceStarting = false);
      _showVoiceMessage('Could not start microphone recording: $error');
    }
  }

  Future<void> _stopVoiceSearch() async {
    if (!_voiceRecording) return;
    _voiceLimitTimer?.cancel();
    setState(() {
      _voiceRecording = false;
      _voiceTranscribing = true;
    });

    try {
      await _voiceRecorder.stop();
      await _voiceRecordingSubscription?.cancel();
      _voiceRecordingSubscription = null;
      if (!mounted) return;
      final pcm = _voicePcm.takeBytes();
      if (pcm.isEmpty) {
        _showVoiceMessage('No audio was captured. Please try again.');
        return;
      }

      final wav = _pcm16Wav(pcm);
      final transcript = await client.place.transcribeSearchVoice(
        base64Encode(wav),
        'audio/wav',
        widget.language,
      );
      if (!mounted) return;
      final query = transcript?.trim() ?? '';
      if (query.isEmpty) {
        _showVoiceMessage('No speech was recognized. Please try again.');
        return;
      }

      _searchController.value = TextEditingValue(
        text: query,
        selection: TextSelection.collapsed(offset: query.length),
      );
      _loadSuggestions(query);
      _showVoiceMessage('Voice search filled in the search box.');
    } catch (error) {
      if (mounted) {
        _showVoiceMessage('Voice search transcription failed: $error');
      }
    } finally {
      _voiceRecordingSubscription = null;
      if (mounted) setState(() => _voiceTranscribing = false);
    }
  }

  void _handleVoiceRecordingError(Object error) {
    _voiceLimitTimer?.cancel();
    unawaited(_voiceRecordingSubscription?.cancel());
    _voiceRecordingSubscription = null;
    unawaited(_voiceRecorder.cancel());
    if (!mounted) return;
    setState(() {
      _voiceStarting = false;
      _voiceRecording = false;
      _voiceTranscribing = false;
    });
    _showVoiceMessage('Microphone recording failed: $error');
  }

  void _showVoiceMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Uint8List _pcm16Wav(Uint8List pcm) {
    const channels = 1;
    const bitsPerSample = 16;
    final header = ByteData(44)
      ..setUint32(0, 0x46464952, Endian.little)
      ..setUint32(4, 36 + pcm.length, Endian.little)
      ..setUint32(8, 0x45564157, Endian.little)
      ..setUint32(12, 0x20746d66, Endian.little)
      ..setUint32(16, 16, Endian.little)
      ..setUint16(20, 1, Endian.little)
      ..setUint16(22, channels, Endian.little)
      ..setUint32(24, _voiceSampleRate, Endian.little)
      ..setUint32(
        28,
        _voiceSampleRate * channels * bitsPerSample ~/ 8,
        Endian.little,
      )
      ..setUint16(32, channels * bitsPerSample ~/ 8, Endian.little)
      ..setUint16(34, bitsPerSample, Endian.little)
      ..setUint32(36, 0x61746164, Endian.little)
      ..setUint32(40, pcm.length, Endian.little);
    final wav = Uint8List(44 + pcm.length)
      ..setRange(0, 44, header.buffer.asUint8List())
      ..setRange(44, 44 + pcm.length, pcm);
    return wav;
  }

  void _loadSuggestions(String value) {
    _suggestionDebounce?.cancel();
    final query = value.trim();
    final request = ++_suggestionRequest;
    if (query.length < 2) {
      setState(() {
        _suggestions = const [];
        _suggestionsLoading = false;
      });
      return;
    }

    setState(() => _suggestionsLoading = true);
    _suggestionDebounce = Timer(const Duration(milliseconds: 350), () async {
      try {
        final suggestions = await client.place.searchPlaces(query);
        if (!mounted || request != _suggestionRequest) return;
        setState(() {
          _suggestions = suggestions;
          _suggestionsLoading = false;
        });
      } catch (error) {
        if (!mounted || request != _suggestionRequest) return;
        setState(() {
          _suggestions = const [];
          _suggestionsLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Place suggestions could not be loaded: $error. You can still submit your search.',
            ),
          ),
        );
      }
    });
  }

  void _clearSuggestions() {
    _suggestionDebounce?.cancel();
    _suggestionRequest++;
    setState(() {
      _suggestions = const [];
      _suggestionsLoading = false;
    });
  }

  void _submitSearch(String value) {
    final query = value.trim();
    _clearSuggestions();
    if (query.isNotEmpty) widget.onSearch(query);
  }

  void _selectSuggestion(String place) {
    _searchController.text = place;
    _clearSuggestions();
    FocusScope.of(context).unfocus();
    widget.onSearch(place);
  }

  Widget _photoGallery(List<dynamic> photos, PlaceReport report) {
    final gallery = photos.whereType<Map>().map((photo) {
      return Map<String, dynamic>.from(photo);
    }).toList();
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        height: 310,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            PageView.builder(
              itemCount: gallery.isEmpty ? 1 : gallery.length,
              onPageChanged: (index) =>
                  setState(() => _currentPhotoIndex = index),
              itemBuilder: (context, index) {
                final photo = gallery.isEmpty
                    ? <String, dynamic>{}
                    : gallery[index];
                final url = photo['url'] is String
                    ? photo['url'] as String
                    : '';
                final caption = photo['caption'] is String
                    ? photo['caption'] as String
                    : report.normalizedName;
                final source = photo['source'] is String
                    ? photo['source'] as String
                    : 'Footprint India';
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    if (url.isNotEmpty)
                      GestureDetector(
                        onTap: () => showDialog<void>(
                          context: context,
                          builder: (_) => PhotoLightbox(
                            url: url,
                            caption: caption,
                            source: source,
                          ),
                        ),
                        child: Image.network(
                          url,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => _photoPlaceholder(),
                        ),
                      )
                    else
                      _photoPlaceholder(),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Color(0xCC000000)],
                          stops: [.35, 1],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 18,
                      right: 18,
                      bottom: 14,
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              caption,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Text(
                            'Image: $source',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
            if (gallery.length > 1)
              Positioned(
                top: 12,
                right: 12,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    child: Text(
                      '${_currentPhotoIndex + 1} / ${gallery.length}',
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _photoPlaceholder() => Container(
    color: const Color(0xFF29333A),
    child: const Center(
      child: Icon(Icons.temple_hindu_outlined, size: 76, color: Colors.white54),
    ),
  );

  Widget _placeHeading(ThemeData theme, PlaceReport report) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                report.stateOrRegion.toUpperCase(),
                style: TextStyle(
                  color: theme.colorScheme.secondary,
                  letterSpacing: 1.6,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(report.normalizedName, style: theme.textTheme.displaySmall),
              const SizedBox(height: 7),
              Text(
                '${report.readingTimeMinutes} min read  ·  ${widget.language}',
                style: TextStyle(
                  color: theme.colorScheme.onSurface.withValues(alpha: .64),
                ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: widget.isBookmarked ? 'Remove bookmark' : 'Save bookmark',
          onPressed: widget.onBookmark,
          icon: Icon(
            widget.isBookmarked ? Icons.bookmark : Icons.bookmark_border,
            color: widget.isBookmarked ? AppTheme.brass : null,
          ),
        ),
      ],
    );
  }

  Widget _quickFacts(ThemeData theme, List<dynamic> facts) {
    final visible = facts.take(5).toList();
    if (visible.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: visible.map((item) {
        final fact = item is Map
            ? Map<String, dynamic>.from(item)
            : <String, dynamic>{};
        return SizedBox(
          width: 250,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${fact['label'] ?? 'Place detail'}',
                    style: TextStyle(
                      color: theme.colorScheme.secondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text('${fact['value'] ?? ''}'),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _sectionHeading(ThemeData theme, String title, String eyebrow) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          eyebrow,
          style: TextStyle(
            color: theme.colorScheme.primary,
            letterSpacing: 1.8,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 5),
        Text(title, style: theme.textTheme.headlineSmall),
      ],
    );
  }

  Widget _chapterCard(ThemeData theme, dynamic value, int index) {
    final chapter = value is Map
        ? Map<String, dynamic>.from(value)
        : <String, dynamic>{};
    final title = '${chapter['title'] ?? 'Chapter ${index + 1}'}';
    final body = '${chapter['body'] ?? ''}';
    final quote = '${chapter['pullQuote'] ?? ''}';
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.titleLarge),
              const SizedBox(height: 10),
              SelectableText(
                body,
                style: theme.textTheme.bodyLarge?.copyWith(
                  height: 1.75,
                  fontSize: 15 * widget.readingScale,
                ),
              ),
              if (quote.isNotEmpty) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.only(left: 14),
                  decoration: BoxDecoration(
                    border: Border(
                      left: BorderSide(
                        color: theme.colorScheme.primary,
                        width: 3,
                      ),
                    ),
                  ),
                  child: Text(
                    '“$quote”',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _audioCard(ThemeData theme, PlaceReport report) {
    final available =
        report.audioBase64 != null && report.audioBase64!.isNotEmpty;
    return Card(
      color: theme.colorScheme.secondary.withValues(alpha: .10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Icon(Icons.headphones, color: theme.colorScheme.secondary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Listen to the story',
                    style: theme.textTheme.titleMedium,
                  ),
                  Text(
                    available ? 'Narrated audio' : 'Tap to generate narration',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            IconButton.filledTonal(
              tooltip: _isPlaying ? 'Pause narration' : 'Play narration',
              onPressed: _audioLoading ? null : () => _toggleAudio(report),
              icon: _audioLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(_isPlaying ? Icons.pause : Icons.play_arrow),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _toggleAudio(PlaceReport report) async {
    if (_isPlaying) {
      await _audioPlayer.pause();
      if (mounted) setState(() => _isPlaying = false);
      return;
    }
    if (report.id == null) return;
    setState(() => _audioLoading = true);
    try {
      final audioReport = await client.place.generateOrGetAudio(
        report.id!,
        'Warm Storyteller',
      );
      final encoded = audioReport.audioBase64;
      if (encoded == null || encoded.isEmpty) {
        throw StateError('Audio provider is not configured for this project.');
      }
      final bytes = base64Decode(encoded);
      final mime = audioReport.audioMimeType ?? 'audio/mpeg';
      await _audioPlayer.play(BytesSource(bytes, mimeType: mime));
      if (mounted) setState(() => _isPlaying = true);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Narration unavailable: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _audioLoading = false);
    }
  }

  Widget _timeline(ThemeData theme, List<dynamic> entries) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeading(theme, 'A brief timeline', 'THROUGH THE YEARS'),
        const SizedBox(height: 14),
        for (final item in entries)
          if (item is Map)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    margin: const EdgeInsets.only(top: 5, right: 12),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  SizedBox(
                    width: 104,
                    child: Text(
                      '${item['era'] ?? ''}',
                      style: TextStyle(
                        color: theme.colorScheme.secondary,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${item['title'] ?? ''}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        if ('${item['detail'] ?? ''}'.isNotEmpty)
                          Text('${item['detail']}'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
      ],
    );
  }

  Widget _hiddenGems(ThemeData theme, Map<String, dynamic> hidden) {
    final secrets = hidden['secrets'] is List
        ? hidden['secrets'] as List
        : const [];
    final tips = hidden['visitorTips'] is List
        ? hidden['visitorTips'] as List
        : const [];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionHeading(
              theme,
              'Local eyes, local advice',
              'THE SLOW TRAVELER',
            ),
            const SizedBox(height: 14),
            for (final tip in secrets)
              _bullet('$tip', Icons.lightbulb_outline, theme),
            if ('${hidden['localFlavor'] ?? ''}'.isNotEmpty)
              _bullet(
                '${hidden['localFlavor']}',
                Icons.restaurant_outlined,
                theme,
              ),
            for (final tip in tips)
              _bullet('$tip', Icons.volunteer_activism_outlined, theme),
          ],
        ),
      ),
    );
  }

  Widget _bullet(String text, IconData icon, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.secondary),
          const SizedBox(width: 9),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }

  Widget _nearby(ThemeData theme, List<dynamic> nearby) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeading(theme, 'Continue the journey', 'NEARBY'),
        const SizedBox(height: 12),
        for (final item in nearby)
          if (item is Map)
            Card(
              child: ListTile(
                leading: const CircleAvatar(child: Icon(Icons.place_outlined)),
                title: Text('${item['name'] ?? ''}'),
                subtitle: Text(
                  [
                    '${item['category'] ?? ''}',
                    '${item['distance'] ?? ''}',
                    '${item['travelTime'] ?? ''}',
                  ].where((part) => part.trim().isNotEmpty).join(' · '),
                ),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  final name = '${item['name'] ?? ''}'.trim();
                  if (name.isNotEmpty) {
                    _searchController.text = name;
                    widget.onSearch(name);
                    _scrollController.animateTo(
                      0,
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeOut,
                    );
                  }
                },
              ),
            ),
      ],
    );
  }

  Widget _historianButton(ThemeData theme, PlaceReport report) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.tonalIcon(
        onPressed: report.id == null ? null : () => _showHistorian(report),
        icon: const Icon(Icons.forum_outlined),
        label: const Text('Ask the Historian'),
      ),
    );
  }

  Future<void> _showHistorian(PlaceReport report) async {
    final controller = TextEditingController();
    var asking = false;
    HistorianReply? reply;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) {
          Future<void> submit(String question) async {
            if (question.trim().isEmpty || report.id == null) return;
            setSheetState(() {
              asking = true;
              reply = null;
            });
            try {
              reply = await client.place.askHistorian(
                report.id!,
                question.trim(),
                widget.language,
                false,
              );
              controller.clear();
            } catch (error) {
              reply = HistorianReply(
                answer: 'The Historian could not answer right now: $error',
                suggestedFollowUps: const [],
              );
            } finally {
              setSheetState(() => asking = false);
            }
          }

          final inset = MediaQuery.viewInsetsOf(context).bottom;
          return Padding(
            padding: EdgeInsets.fromLTRB(20, 4, 20, inset + 20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ask the Historian',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Questions grounded in ${report.normalizedName}’s place report.',
                  ),
                  if (reply != null) ...[
                    const SizedBox(height: 18),
                    SelectableText(reply!.answer),
                    if (reply!.suggestedFollowUps.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        children: reply!.suggestedFollowUps
                            .take(3)
                            .map(
                              (question) => ActionChip(
                                label: Text(question),
                                onPressed: () => submit(question),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ],
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: controller,
                          enabled: !asking,
                          onSubmitted: submit,
                          decoration: const InputDecoration(
                            hintText: 'Ask about the place…',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        onPressed: asking
                            ? null
                            : () => submit(controller.text),
                        icon: asking
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.send),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
    controller.dispose();
  }

  Widget _sourcesAndShare(ThemeData theme) {
    return Row(
      children: [
        Expanded(
          child: Text(
            'Treat the stories here as a starting point. Verify local details with museums, heritage guides and community sources.',
            style: theme.textTheme.bodySmall,
          ),
        ),
        IconButton(
          tooltip: 'Copy place name',
          onPressed: () async {
            final name = widget.report?.normalizedName;
            if (name == null) return;
            await Clipboard.setData(
              ClipboardData(text: '$name — Footprint India'),
            );
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Place link copied as a shareable note.'),
                ),
              );
            }
          },
          icon: const Icon(Icons.ios_share),
        ),
      ],
    );
  }

  List<dynamic> _decodeList(String json) {
    try {
      final value = jsonDecode(json);
      return value is List ? value : const [];
    } on FormatException {
      return const [];
    }
  }

  Map<String, dynamic> _decodeMap(String json) {
    try {
      final value = jsonDecode(json);
      return value is Map ? Map<String, dynamic>.from(value) : const {};
    } on FormatException {
      return const {};
    }
  }
}
