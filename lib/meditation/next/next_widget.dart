import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/actions/init_audio_player.dart';
import '/pages/nav/nav_widget.dart';
import '/custom_code/safe_insets.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'next_model.dart';
import '/custom_code/net_image.dart';
export 'next_model.dart';

// Figma "Que" frame. Values read off the mockup at 393pt width.
const _kLavender = Color(0xFFC49FC3);
const _kSpeakerPink = Color(0xFFDDB3DE);
const _kGutter = 30.0;

TextStyle _manrope(
  BuildContext context, {
  required double size,
  FontWeight weight = FontWeight.w400,
  Color color = Colors.white,
}) =>
    FlutterFlowTheme.of(context).bodyMedium.override(
          font: GoogleFonts.manrope(fontWeight: weight),
          color: color,
          fontSize: size,
          letterSpacing: 0.0,
          fontWeight: weight,
          lineHeight: 1.15,
        );

class NextWidget extends StatefulWidget {
  const NextWidget({super.key});

  @override
  State<NextWidget> createState() => _NextWidgetState();
}

class _NextWidgetState extends State<NextWidget> {
  late NextModel _model;

  /// Queue rows ticked with the select circle. Visual only, as in the mockup;
  /// keyed by absolute queue index.
  final Set<int> _selected = {};

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => NextModel());

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.maybeDispose();

    super.dispose();
  }

  /// Name of the album the playing song belongs to, or '' when it has none.
  /// CR: the header was hard-coded to "'Melodic Whatever' playlist\"" (with a
  /// stray quote). No playlist name is tracked in app state, so the queue is
  /// named after the playing song's album.
  Widget _withQueueName(
    SongsRecord? song,
    Widget Function(String name) builder,
  ) {
    final albumRef = song?.album;
    if (albumRef == null) return builder('');
    return StreamBuilder<AlbumsRecord>(
      stream: AlbumsRecord.getDocument(albumRef),
      builder: (context, snapshot) =>
          builder(snapshot.data?.albumName ?? ''),
    );
  }

  Widget _header(BuildContext context, String name) => Padding(
        // CR: header moved further down, clear of the status bar.
        padding: EdgeInsetsDirectional.fromSTEB(20.0, 24.0, 20.0, 18.0),
        child: Row(
          children: [
            InkWell(
              splashColor: Colors.transparent,
              focusColor: Colors.transparent,
              hoverColor: Colors.transparent,
              highlightColor: Colors.transparent,
              onTap: () => Navigator.of(context).pop(),
              // 48x48 tap target around the chevron.
              child: SizedBox(
                width: 48.0,
                height: 48.0,
                child: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: Colors.white,
                  size: 40.0,
                ),
              ),
            ),
            Expanded(
              child: Text(
                name.isEmpty ? 'Now playing' : '‘$name’',
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _manrope(context, size: 16.0, weight: FontWeight.w800),
              ),
            ),
            // Balances the chevron so the title is truly centred.
            SizedBox(width: 48.0),
          ],
        ),
      );

  Widget _nowPlaying(BuildContext context, SongsRecord song) => Padding(
        padding: EdgeInsetsDirectional.fromSTEB(38.0, 0.0, _kGutter, 0.0),
        child: Row(
          children: [
            Container(
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    blurRadius: 24.0,
                    color: Color(0x40C39FC2),
                  ),
                ],
              ),
              child: NetImage(
                valueOrDefault<String>(
                  song.songCoverImage,
                  'https://firebasestorage.googleapis.com/v0/b/yoogeeapp.firebasestorage.app/o/thumb.png?alt=media&token=e6577b33-e529-48be-8df3-6a94f5b68e16',
                ),
                width: 71.0,
                height: 71.0,
                fit: BoxFit.cover,
              ),
            ),
            SizedBox(width: 12.0),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // "Now playing" badge: speaker glyph on a pink disc.
                  Container(
                    width: 28.0,
                    height: 28.0,
                    decoration: BoxDecoration(
                      color: _kSpeakerPink,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.volume_up_rounded,
                      color: Colors.black,
                      size: 17.0,
                    ),
                  ),
                  SizedBox(height: 6.0),
                  Text(
                    song.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    // Measured against the Que mockup (cover = 71pt).
                    style: _manrope(context, size: 19.0),
                  ),
                  Text(
                    song.artist,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _manrope(
                      context,
                      size: 14.0,
                      weight: FontWeight.w300,
                      color: _kLavender,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _queueRow(
    BuildContext context, {
    required int absIndex,
    required int listIndex,
    required SongData song,
  }) {
    final selected = _selected.contains(absIndex);
    return Padding(
      key: ValueKey('queue_$absIndex'),
      padding: EdgeInsetsDirectional.fromSTEB(_kGutter, 10.0, 24.0, 10.0),
      child: Row(
        children: [
          // CR: the mockup has a select circle here, not the cover image.
          InkWell(
            splashColor: Colors.transparent,
            focusColor: Colors.transparent,
            hoverColor: Colors.transparent,
            highlightColor: Colors.transparent,
            onTap: () => safeSetState(() {
              selected ? _selected.remove(absIndex) : _selected.add(absIndex);
            }),
            child: Container(
              width: 23.0,
              height: 23.0,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? _kLavender : Colors.transparent,
                border: Border.all(
                  color: selected ? _kLavender : Color(0xFF9A9A9A),
                  width: 1.5,
                ),
              ),
              child: selected
                  ? Icon(Icons.check_rounded, color: Colors.black, size: 15.0)
                  : null,
            ),
          ),
          SizedBox(width: 16.0),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  song.songTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _manrope(context, size: 19.0),
                ),
                Text(
                  song.authorName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _manrope(
                    context,
                    size: 14.0,
                    weight: FontWeight.w300,
                    color: _kLavender,
                  ),
                ),
              ],
            ),
          ),
          ReorderableDragStartListener(
            index: listIndex,
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(12.0, 8.0, 0.0, 8.0),
              child: Icon(
                Icons.menu_rounded,
                color: Colors.white,
                size: 28.0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyNote(BuildContext context, String text) => Padding(
        padding: EdgeInsetsDirectional.fromSTEB(_kGutter, 16.0, _kGutter, 0.0),
        child: Text(
          text,
          style: _manrope(context, size: 14.0, color: _kLavender),
        ),
      );

  Widget _queueList(BuildContext context) {
    if (!AudioManager.isInitialized) {
      return _emptyNote(context, 'Nothing queued yet');
    }
    return StreamBuilder<int?>(
      stream: AudioManager.instance.player.currentIndexStream,
      builder: (context, snapshot) {
        final handler = AudioManager.instance;
        final fullQueue = handler.songQueue;
        final current = handler.currentQueueIndex;
        // Absolute indices of the tracks after the one playing.
        final upcoming = <int>[
          for (int i = current + 1; i < fullQueue.length; i++) i,
        ];
        if (upcoming.isEmpty) {
          return _emptyNote(context, 'No upcoming songs in the queue');
        }
        final base = current + 1;
        return ReorderableListView.builder(
          padding: EdgeInsets.zero,
          buildDefaultDragHandles: false,
          itemCount: upcoming.length,
          onReorder: (oldIndex, newIndex) async {
            // ReorderableListView reports newIndex assuming the item is still
            // in the list; adjust it.
            if (newIndex > oldIndex) {
              newIndex -= 1;
            }
            await handler.moveQueueItem(base + oldIndex, base + newIndex);
            if (mounted) {
              safeSetState(() {});
            }
          },
          itemBuilder: (context, listViewIndex) {
            final absIndex = upcoming[listViewIndex];
            return _queueRow(
              context,
              absIndex: absIndex,
              listIndex: listViewIndex,
              song: fullQueue[absIndex],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    context.watch<FFAppState>();

    final activeSongRef = FFAppState().activeSongRef;

    return Container(
      height: double.infinity,
      decoration: BoxDecoration(
        // Faint lavender haze behind the list, as in the mockup.
        gradient: RadialGradient(
          center: Alignment(0.2, -0.55),
          radius: 1.1,
          colors: [Color(0xFF1C141D), Colors.black],
        ),
      ),
      child: Column(
        children: [
          Expanded(
            // CR round 2: header too high. It used SafeArea, which does
            // nothing inside a bottom sheet (top padding reads 0 there); pad
            // by the real status-bar inset instead. See safe_insets.dart.
            child: Padding(
              padding: EdgeInsets.only(top: screenTopInset(context)),
              child: StreamBuilder<SongsRecord>(
                stream: activeSongRef == null
                    ? null
                    : SongsRecord.getDocument(activeSongRef),
                builder: (context, snapshot) {
                  final song = snapshot.data;
                  return _withQueueName(
                    song,
                    (name) => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _header(context, name),
                        Container(height: 1.0, color: Color(0x33FFFFFF)),
                        Padding(
                          padding: EdgeInsetsDirectional.fromSTEB(
                              38.0, 20.0, _kGutter, 16.0),
                          child: Text(
                            'Now playing',
                            style: _manrope(context,
                                size: 16.0, weight: FontWeight.w800),
                          ),
                        ),
                        if (song != null) _nowPlaying(context, song),
                        Padding(
                          padding: EdgeInsetsDirectional.fromSTEB(
                              _kGutter, 34.0, _kGutter, 6.0),
                          child: Text(
                            name.isEmpty
                                ? 'Next in queue'
                                : 'Next in queue from ‘$name’',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: _manrope(context,
                                size: 12.0, weight: FontWeight.w800),
                          ),
                        ),
                        Expanded(child: _queueList(context)),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
          // CR: the app footer was missing on the queue.
          NavWidget(pageindex: 3, embeddedInSheet: true),
        ],
      ),
    );
  }
}
