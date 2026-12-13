import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/meditation/next/next_widget.dart';
import '/pages/nav/nav_widget.dart';
import '/custom_code/safe_insets.dart';
import '/meditation/playlistsetting/addtoplaylist/addtoplaylist_widget.dart';
import 'dart:ui';
import '/custom_code/actions/index.dart' as actions;
import '/custom_code/widgets/index.dart' as custom_widgets;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '/custom_code/page_background.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'secondaudioplayer_model.dart';
export 'secondaudioplayer_model.dart';

class SecondaudioplayerWidget extends StatefulWidget {
  const SecondaudioplayerWidget({
    super.key,
    required this.songs,
  });

  final List<int>? songs;

  @override
  State<SecondaudioplayerWidget> createState() =>
      _SecondaudioplayerWidgetState();
}

class _SecondaudioplayerWidgetState extends State<SecondaudioplayerWidget> {
  late SecondaudioplayerModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => SecondaudioplayerModel());

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.maybeDispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    context.watch<FFAppState>();

    return StreamBuilder<List<SongsRecord>>(
      stream: querySongsRecord(
        queryBuilder: (songsRecord) =>
            songsRecord.whereIn('num', widget!.songs),
      ),
      builder: (context, snapshot) {
        // Customize what your widget looks like when it's loading.
        if (!snapshot.hasData) {
          return Center(
            child: SizedBox(
              width: 50.0,
              height: 50.0,
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                  FlutterFlowTheme.of(context).primary,
                ),
              ),
            ),
          );
        }
        // whereIn returns documents in id order; play them in the order the
        // caller passed (the playlist's saved order), so "Change order" in
        // Playlist options affects playback.
        final order = widget.songs ?? const <int>[];
        int rank(SongsRecord s) {
          final i = order.indexOf(s.num);
          return i < 0 ? order.length : i;
        }

        List<SongsRecord> containerSongsRecordList = snapshot.data!.toList()
          ..sort((a, b) => rank(a).compareTo(rank(b)));

        return Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            color: Colors.black,
            image: DecorationImage(
              fit: BoxFit.cover,
              colorFilter: kBackgroundLineBoost,
              image: Image.asset(
                'assets/images/journal_background.png',
              ).image,
            ),
          ),
          child: Align(
            alignment: AlignmentDirectional(0.0, 0.0),
            child: Stack(
              children: [
                Column(
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Align(
                      alignment: AlignmentDirectional(1.0, -1.0),
                      // CR round 2: the logo sat under the status bar (a
                      // fixed 20pt inside a bottom sheet). Same treatment
                      // and size as the main player (audioplayer_widget).
                      child: Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(
                            0.0, screenTopInset(context) + 12.0, 24.0, 0.0),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8.0),
                          child: Image.asset(
                            'assets/images/Logo.png',
                            width: 91.0,
                            height: 91.0,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                    // Takes the leftover height (was a fixed 520) so the
                    // footer added below cannot push the controls off a
                    // short screen. Matches the main player.
                    Expanded(
                      child: custom_widgets.MusicPlayerWidget(
                        width: double.infinity,
                        height: double.infinity,
                        playlist: containerSongsRecordList,
                        // A list position, not a song `num`: passing the
                        // first song's num started playback on whichever
                        // track sat at that position (or the last, clamped).
                        initialIndex: 0,
                        sliderThumbAssetPath:
                            'https://firebasestorage.googleapis.com/v0/b/yoogeeapp.firebasestorage.app/o/thumb.png?alt=media&token=e6577b33-e529-48be-8df3-6a94f5b68e16',
                      ),
                    ),
                    Align(
                      alignment: AlignmentDirectional(0.0, 1.0),
                      child: Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(
                            0.0, 20.0, 0.0, 20.0),
                        child: Row(
                          mainAxisSize: MainAxisSize.max,
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Opacity(
                              opacity: 0.7,
                              child: InkWell(
                                splashColor: Colors.transparent,
                                focusColor: Colors.transparent,
                                hoverColor: Colors.transparent,
                                highlightColor: Colors.transparent,
                                onTap: () async {
                                  await actions.toggleShuffle();
                                },
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(0.0),
                                  child: Image.asset(
                                    'assets/images/shuffle.png',
                                    height: 20.0,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                            InkWell(
                              splashColor: Colors.transparent,
                              focusColor: Colors.transparent,
                              hoverColor: Colors.transparent,
                              highlightColor: Colors.transparent,
                              onTap: () async {
                                await actions.skipToPrevious();
                                safeSetState(() {});
                              },
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8.0),
                                child: Image.asset(
                                  'assets/images/Back.png',
                                  height: 50.0,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            if (_model.isPlayingNewSong == true)
                              InkWell(
                                splashColor: Colors.transparent,
                                focusColor: Colors.transparent,
                                hoverColor: Colors.transparent,
                                highlightColor: Colors.transparent,
                                onTap: () async {
                                  _model.isPlayingNewSong = false;
                                  safeSetState(() {});
                                  await actions.pauseSongBtn();
                                },
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8.0),
                                  child: Image.asset(
                                    'assets/images/pause.png',
                                    width: 60.0,
                                    height: 60.0,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            if (_model.isPlayingNewSong == false)
                              InkWell(
                                splashColor: Colors.transparent,
                                focusColor: Colors.transparent,
                                hoverColor: Colors.transparent,
                                highlightColor: Colors.transparent,
                                onTap: () async {
                                  _model.isPlayingNewSong = true;
                                  safeSetState(() {});
                                  await actions.playSongBtn();
                                },
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8.0),
                                  child: Image.asset(
                                    'assets/images/play.png',
                                    width: 60.0,
                                    height: 60.0,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            InkWell(
                              splashColor: Colors.transparent,
                              focusColor: Colors.transparent,
                              hoverColor: Colors.transparent,
                              highlightColor: Colors.transparent,
                              onTap: () async {
                                await actions.skipToNext();
                                safeSetState(() {});
                              },
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8.0),
                                child: Image.asset(
                                  'assets/images/next2.png',
                                  height: 50.0,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            Opacity(
                              opacity: 0.7,
                              child: InkWell(
                                splashColor: Colors.transparent,
                                focusColor: Colors.transparent,
                                hoverColor: Colors.transparent,
                                highlightColor: Colors.transparent,
                                onTap: () async {
                                  await actions.toggleRepeat();
                                },
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(0.0),
                                  child: Image.asset(
                                    'assets/images/shuffle2.png',
                                    height: 20.0,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                          ].divide(SizedBox(width: 35.0)),
                        ),
                      ),
                    ),
                    Align(
                      alignment: AlignmentDirectional(0.0, 1.0),
                      child: Container(
                        decoration: BoxDecoration(
                          boxShadow: [
                            BoxShadow(
                              blurRadius: 50.0,
                              color: Color(0x38F1B2F0),
                              offset: Offset(
                                0.0,
                                0.0,
                              ),
                              spreadRadius: 3.0,
                            )
                          ],
                        ),
                        child: StreamBuilder<SongsRecord>(
                          stream: SongsRecord.getDocument(
                              FFAppState().activeSongRef!),
                          builder: (context, snapshot) {
                            // Customize what your widget looks like when it's loading.
                            if (!snapshot.hasData) {
                              return Center(
                                child: SizedBox(
                                  width: 50.0,
                                  height: 50.0,
                                  child: CircularProgressIndicator(
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      FlutterFlowTheme.of(context).primary,
                                    ),
                                  ),
                                ),
                              );
                            }

                            final rowSongsRecord = snapshot.data!;

                            return Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                FlutterFlowIconButton(
                                  borderColor: Color(0xFF5A5A5A),
                                  borderRadius: 8.0,
                                  buttonSize: 36.0,
                                  fillColor: Colors.black,
                                  icon: Icon(
                                    Icons.download,
                                    color: FlutterFlowTheme.of(context).primary,
                                    size: 18.0,
                                  ),
                                  onPressed: () async {
                                    await DownloadsRecord.collection
                                        .doc()
                                        .set(createDownloadsRecordData(
                                          songUrl: rowSongsRecord.songUrl,
                                          songName: rowSongsRecord.title,
                                          user: currentUserReference,
                                          coverimage:
                                              rowSongsRecord.songCoverImage,
                                          num: rowSongsRecord.num,
                                        ));
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Song saved successfully!',
                                          style: TextStyle(
                                            color: FlutterFlowTheme.of(context)
                                                .primaryText,
                                          ),
                                        ),
                                        duration: Duration(milliseconds: 4000),
                                        backgroundColor:
                                            FlutterFlowTheme.of(context)
                                                .secondary,
                                      ),
                                    );
                                  },
                                ),
                                if (rowSongsRecord.likedBy
                                        .contains(currentUserReference) ==
                                    false)
                                  FlutterFlowIconButton(
                                    borderColor: Color(0xFF5A5A5A),
                                    borderRadius: 8.0,
                                    buttonSize: 36.0,
                                    fillColor: Colors.black,
                                    icon: Icon(
                                      Icons.favorite_border,
                                      color:
                                          FlutterFlowTheme.of(context).primary,
                                      size: 18.0,
                                    ),
                                    onPressed: () async {
                                      await FFAppState().activeSongRef!.update({
                                        ...mapToFirestore(
                                          {
                                            'liked_by': FieldValue.arrayUnion(
                                                [currentUserReference]),
                                          },
                                        ),
                                      });

                                      await currentUserReference!.update({
                                        ...mapToFirestore(
                                          {
                                            'favsongs': FieldValue.arrayUnion(
                                                [rowSongsRecord.num]),
                                          },
                                        ),
                                      });
                                    },
                                  ),
                                if (rowSongsRecord.likedBy
                                        .contains(currentUserReference) ==
                                    true)
                                  FlutterFlowIconButton(
                                    borderColor: Color(0xFF5A5A5A),
                                    borderRadius: 8.0,
                                    buttonSize: 36.0,
                                    fillColor: Colors.black,
                                    icon: Icon(
                                      Icons.favorite_sharp,
                                      color:
                                          FlutterFlowTheme.of(context).primary,
                                      size: 18.0,
                                    ),
                                    onPressed: () async {
                                      await FFAppState().activeSongRef!.update({
                                        ...mapToFirestore(
                                          {
                                            'liked_by': FieldValue.arrayRemove(
                                                [currentUserReference]),
                                          },
                                        ),
                                      });

                                      await currentUserReference!.update({
                                        ...mapToFirestore(
                                          {
                                            'favsongs': FieldValue.arrayRemove(
                                                [rowSongsRecord.num]),
                                          },
                                        ),
                                      });
                                    },
                                  ),
                                FlutterFlowIconButton(
                                  borderColor: Color(0xFF5A5A5A),
                                  borderRadius: 8.0,
                                  buttonSize: 36.0,
                                  fillColor: Colors.black,
                                  icon: Icon(
                                    Icons.queue_music,
                                    color: FlutterFlowTheme.of(context).primary,
                                    size: 18.0,
                                  ),
                                  onPressed: () async {
                                    await showModalBottomSheet(
                                      isScrollControlled: true,
                                      backgroundColor: Color(0xC1000000),
                                      enableDrag: false,
                                      context: context,
                                      builder: (context) {
                                        return Padding(
                                          padding:
                                              MediaQuery.viewInsetsOf(context),
                                          child: AddtoplaylistWidget(
                                            song: rowSongsRecord.reference,
                                          ),
                                        );
                                      },
                                    ).then((value) => safeSetState(() {}));
                                  },
                                ),
                              ].divide(SizedBox(width: 16.0)),
                            );
                          },
                        ),
                      ),
                    ),
                    Align(
                      alignment: AlignmentDirectional(0.0, 0.0),
                      child: Padding(
                        // CR round 2: more room above the queue icon.
                        padding: EdgeInsetsDirectional.fromSTEB(
                            24.0, 32.0, 28.0, 0.0),
                        child: Row(
                          mainAxisSize: MainAxisSize.max,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Padding(
                              padding: EdgeInsets.all(1.0),
                              child: InkWell(
                                splashColor: Colors.transparent,
                                focusColor: Colors.transparent,
                                hoverColor: Colors.transparent,
                                highlightColor: Colors.transparent,
                                onTap: () async {
                                  await showModalBottomSheet(
                                    isScrollControlled: true,
                                    backgroundColor: Colors.transparent,
                                    context: context,
                                    builder: (context) {
                                      return Padding(
                                        padding:
                                            MediaQuery.viewInsetsOf(context),
                                        child: NextWidget(),
                                      );
                                    },
                                  ).then((value) => safeSetState(() {}));
                                },
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(0.0),
                                  child: Image.asset(
                                    'assets/images/picinpic.png',
                                    height: 20.0,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                          ].divide(SizedBox(width: 16.0)),
                        ),
                      ),
                    ),
                    // CR: the app footer was missing on the player.
                    NavWidget(pageindex: 3, embeddedInSheet: true),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
