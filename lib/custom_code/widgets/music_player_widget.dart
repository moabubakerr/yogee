// Automatic FlutterFlow imports
import '/backend/backend.dart';
import '/backend/schema/structs/index.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'index.dart'; // Imports other custom widgets
import '/custom_code/actions/index.dart'; // Imports custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart';
// Begin custom widget code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import 'index.dart'; // Imports other custom widgets

import '/app_state.dart';
import '/custom_code/tag_pill.dart';
import 'dart:async';
import '/custom_code/actions/init_audio_player.dart';

/// Figma: elapsed / remaining timestamps, Manrope Light in plain white.
const _kTimeStyle = TextStyle(
  color: Colors.white,
  fontSize: 12,
  fontWeight: FontWeight.w300,
  letterSpacing: 0.17,
);

class MusicPlayerWidget extends StatefulWidget {
  final List<SongsRecord> playlist;
  final int initialIndex;
  final double width;
  final double height;
  final String sliderThumbAssetPath;

  const MusicPlayerWidget({
    Key? key,
    required this.playlist,
    required this.initialIndex,
    this.width = double.infinity,
    this.height = 500,
    required this.sliderThumbAssetPath,
  }) : super(key: key);

  @override
  State<MusicPlayerWidget> createState() => _MusicPlayerWidgetState();
}

class _MusicPlayerWidgetState extends State<MusicPlayerWidget> {
  // FIX 1: Do NOT access AudioManager.instance as a field initializer.
  // It is `static late` and throws LateInitializationError if initAudioPlayer()
  // hasn't finished yet, causing a white screen. Use nullable + async setup instead.
  AudioPlayerHandler? _audio;
  SongsRecord? _currentSong;
  StreamSubscription? _indexSubscription;
  final Color _primaryColor = const Color(0xFFE0A4F0);

  final String pyramidImageUrl =
      'https://firebasestorage.googleapis.com/v0/b/yoogeeapp.firebasestorage.app/o/thumb.png?alt=media&token=e6577b33-e529-48be-8df3-6a94f5b68e16';

  @override
  void initState() {
    super.initState();
    _setup();
  }

  Future<void> _setup() async {
    // Initialize the audio service if the FlutterFlow action hasn't run yet
    if (!AudioManager.isInitialized) {
      await initAudioPlayer();
    }
    if (!mounted) return;
    setState(() {
      _audio = AudioManager.instance;
    });
    _initPlayer();
  }

  void _initPlayer() {
    if (widget.playlist.isEmpty || _audio == null) return;

    // FFAppState().songnum can point past the end of a filtered playlist.
    final startIndex =
        widget.initialIndex.clamp(0, widget.playlist.length - 1);

    setState(() {
      _currentSong = widget.playlist[startIndex];
    });

    // Load the full playlist so prev/next work. If this exact queue is already
    // loaded the handler reuses it, so re-opening the player does not restart
    // a paused track.
    final urls = widget.playlist.map((s) => s.songUrl).toList();
    _audio!.loadPlaylist(urls, initialIndex: startIndex);

    // Update the displayed song when the track changes
    _indexSubscription?.cancel();
    _indexSubscription = _audio!.player.currentIndexStream.listen((index) {
      if (index != null && index < widget.playlist.length && mounted) {
        setState(() {
          _currentSong = widget.playlist[index];
        });
        // Show the mini player for whatever is now playing. Done here, the
        // one place every player route passes through, rather than at each
        // entry point: only the meditation detail page and player_widget
        // used to set `miniplayer`, so a first song started from Library
        // (Favourites, Playlists, Downloads) or a playlist page played
        // with no mini player. update() notifies, so the nav redraws now
        // rather than on the next unrelated rebuild.
        FFAppState().update(() {
          FFAppState().activeSongRef = _currentSong!.reference;
          FFAppState().miniplayer = true;
        });
      }
    });
  }

  String _formatDuration(Duration? duration) {
    if (duration == null) return "0:00";
    String minutes = duration.inMinutes.toString();
    String seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return "$minutes:$seconds";
  }

  @override
  void dispose() {
    _indexSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // FIX 2: Show a loading state while the audio service initialises.
    // This prevents any access to uninitialised variables.
    if (_audio == null || _currentSong == null) {
      return SizedBox(
        width: widget.width,
        height: widget.height,
        child: const Center(
          child: CircularProgressIndicator(color: Color(0xFFE0A4F0)),
        ),
      );
    }

    final audio = _audio!;
    final currentSong = _currentSong!;

    return Container(
      width: widget.width,
      height: widget.height,
      // Figma: the player sits directly on the page background.
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // SONG INFO
          Text(
            currentSong.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 27,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.4,
              height: 1.1,
            ),
          ),
          Text(
            currentSong.artist,
            style: const TextStyle(
              color: Color(0xFFC39FC2),
              fontSize: 15,
              fontWeight: FontWeight.w300,
              letterSpacing: 0.2,
            ),
          ),

          // CR: category tags under the title, as on the mockup. Hidden when
          // the song has none, so untagged tracks keep their spacing.
          if (currentSong.tags.isNotEmpty) ...[
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final tag in currentSong.tags) TagPill(tag),
                ].divide(const SizedBox(width: 6)),
              ),
            ),
          ],

          const SizedBox(height: 16),

          // ALBUM ART. CR: visibly rounded corners and a soft light outline.
          // The stroke is a foreground decoration so the image cannot paint
          // over it at the corners.
          Expanded(
            child: Align(
              alignment: Alignment.center,
              child: AspectRatio(
                aspectRatio: 1.0,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  foregroundDecoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: const Color(0x66FFFFFF),
                      width: 1.0,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Image.network(
                    // FIX: songCoverImage can be "" (empty string), not just null.
                    // "" bypasses ?? so we must also check isNotEmpty.
                    (currentSong.songCoverImage?.isNotEmpty == true)
                        ? currentSong.songCoverImage!
                        : pyramidImageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Image.network(
                      pyramidImageUrl,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          // SEEK SLIDER WITH PYRAMID THUMB
          StreamBuilder<Duration>(
            stream: audio.positionStream,
            builder: (context, snapshot) {
              final pos = snapshot.data ?? Duration.zero;
              final dur = audio.duration;
              final double maxVal = (dur.inMilliseconds.toDouble() > 0)
                  ? dur.inMilliseconds.toDouble()
                  : 1.0;
              final double currentVal =
                  pos.inMilliseconds.toDouble().clamp(0.0, maxVal);
              final double alignX =
                  (maxVal > 0) ? (currentVal / maxVal * 2) - 1 : -1.0;
              final double progressFraction =
                  (currentVal / maxVal).clamp(0.0, 1.0);

              return Column(
                children: [
                  SizedBox(
                    height: 40,
                    child: Stack(
                      alignment: Alignment.centerLeft,
                      children: [
                        // Figma: #292929 pill with a hairline #979797 stroke.
                        Container(
                          height: 3,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: const Color(0xFF292929),
                            borderRadius: BorderRadius.circular(62),
                            border: Border.all(
                                color: const Color(0xFF979797), width: 0.5),
                          ),
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: progressFraction,
                            child: Container(color: Colors.transparent),
                          ),
                        ),
                        // Invisible slider for touch interaction
                        SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            trackHeight: 12,
                            activeTrackColor: Colors.transparent,
                            inactiveTrackColor: Colors.transparent,
                            thumbColor: Colors.transparent,
                            overlayColor: Colors.transparent,
                            thumbShape: const RoundSliderThumbShape(
                                enabledThumbRadius: 20),
                          ),
                          child: Slider(
                            min: 0,
                            max: maxVal,
                            value: currentVal,
                            onChanged: (v) =>
                                audio.seekTo(Duration(milliseconds: v.toInt())),
                          ),
                        ),
                        // Pyramid thumb image
                        IgnorePointer(
                          child: Align(
                            alignment: Alignment(alignX.clamp(-1.0, 1.0), 0.0),
                            child: Image.network(
                              pyramidImageUrl,
                              width: 47,
                              height: 47,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) =>
                                  Container(
                                      width: 20,
                                      height: 20,
                                      color: _primaryColor),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Time labels — Figma: white Manrope Light, flush with the track.
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(_formatDuration(pos), style: _kTimeStyle),
                      Text("-${_formatDuration(dur - pos)}",
                          style: _kTimeStyle),
                    ],
                  ),
                ],
              );
            },
          ),

          // Transport controls (prev / play-pause / next) plus shuffle & repeat
          // are rendered by the FlutterFlow page that embeds this widget, so they
          // are intentionally omitted here to avoid a duplicate set of controls.

          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
