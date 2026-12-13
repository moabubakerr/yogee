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
import 'audioplayer_model.dart';
export 'audioplayer_model.dart';

/// CR round 2: the download / like / playlist buttons used the dashboard's
/// fading gradient stroke, which did not match the mockup. The mockup draws
/// an even, thin grey outline all the way round a near-black tile.
const _kActionButtonOutline = BoxDecoration(
  borderRadius: BorderRadius.all(Radius.circular(6.0)),
  border: Border.fromBorderSide(
    BorderSide(color: Color(0x40FFFFFF), width: 1.0),
  ),
);

class AudioplayerWidget extends StatefulWidget {
  const AudioplayerWidget({super.key});

  @override
  State<AudioplayerWidget> createState() => _AudioplayerWidgetState();
}

class _AudioplayerWidgetState extends State<AudioplayerWidget> {
  late AudioplayerModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => AudioplayerModel());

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
        queryBuilder: (songsRecord) => songsRecord.orderBy('num'),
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
        List<SongsRecord> containerSongsRecordList = snapshot.data!;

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
                      // CR: the sheet is full-height, so a fixed 20pt put the
                      // logo under the status bar. Start below the safe area.
                      // CR round 2: it still clashed with the status bar.
                      // Inside a bottom sheet MediaQuery's top padding is 0,
                      // so "safe area + 8" was just 8; see safe_insets.dart.
                      child: Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(
                            0.0,
                            screenTopInset(context) + 12.0,
                            24.0,
                            0.0),
                        child: Container(
                          decoration: BoxDecoration(
                            // Figma: 0 2px 104px #C39FC2 halo behind the badge.
                            boxShadow: [
                              BoxShadow(
                                blurRadius: 37.0,
                                color: Color(0x8CC39FC2),
                                offset: Offset(0.0, 1.0),
                              ),
                            ],
                            shape: BoxShape.circle,
                          ),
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
                    ),
                    // Takes the space left over rather than a fixed 520, so
                    // the safe-area inset above and the extra spacing below
                    // cannot push the controls off a short screen. The art
                    // inside is already Expanded and shrinks to fit.
                    Expanded(
                      child: custom_widgets.MusicPlayerWidget(
                        width: double.infinity,
                        height: double.infinity,
                        playlist: containerSongsRecordList,
                        initialIndex: FFAppState().songnum,
                        sliderThumbAssetPath:
                            'https://firebasestorage.googleapis.com/v0/b/yoogeeapp.firebasestorage.app/o/thumb.png?alt=media&token=e6577b33-e529-48be-8df3-6a94f5b68e16',
                      ),
                    ),
                    Align(
                      alignment: AlignmentDirectional(0.0, 1.0),
                      child: Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(
                            42.0, 20.0, 42.0, 0.0),
                        child: Row(
                          mainAxisSize: MainAxisSize.max,
                          // Figma: transport spreads across the full width.
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Column(
                              mainAxisSize: MainAxisSize.max,
                              children: [
                                if (!FFAppState().shuffle)
                                  Opacity(
                                    opacity: 0.5,
                                    child: InkWell(
                                      splashColor: Colors.transparent,
                                      focusColor: Colors.transparent,
                                      hoverColor: Colors.transparent,
                                      highlightColor: Colors.transparent,
                                      onTap: () async {
                                        await actions.toggleShuffle();
                                        FFAppState().shuffle = true;
                                        safeSetState(() {});
                                      },
                                      child: ClipRRect(
                                        borderRadius:
                                            BorderRadius.circular(0.0),
                                        child: Image.asset(
                                          'assets/images/shuffle.png',
                                          height: 21.0,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                  ),
                                if (FFAppState().shuffle)
                                  InkWell(
                                    splashColor: Colors.transparent,
                                    focusColor: Colors.transparent,
                                    hoverColor: Colors.transparent,
                                    highlightColor: Colors.transparent,
                                    onTap: () async {
                                      await actions.toggleShuffle();
                                      FFAppState().shuffle = false;
                                      safeSetState(() {});
                                    },
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(0.0),
                                      child: Image.asset(
                                        'assets/images/shuffle.png',
                                        height: 21.0,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                              ],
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
                                  height: 47.0,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            if (FFAppState().isSongPlaying)
                              InkWell(
                                splashColor: Colors.transparent,
                                focusColor: Colors.transparent,
                                hoverColor: Colors.transparent,
                                highlightColor: Colors.transparent,
                                onTap: () async {
                                  FFAppState().isSongPlaying = false;
                                  safeSetState(() {});
                                  await actions.pauseSongBtn();
                                },
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8.0),
                                  child: Image.asset(
                                    'assets/images/pause.png',
                                    width: 68.0,
                                    height: 68.0,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            if (!FFAppState().isSongPlaying)
                              InkWell(
                                splashColor: Colors.transparent,
                                focusColor: Colors.transparent,
                                hoverColor: Colors.transparent,
                                highlightColor: Colors.transparent,
                                onTap: () async {
                                  FFAppState().isSongPlaying = true;
                                  safeSetState(() {});
                                  await actions.playSongBtn();
                                },
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8.0),
                                  child: Image.asset(
                                    'assets/images/play.png',
                                    width: 68.0,
                                    height: 68.0,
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
                                  height: 47.0,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.max,
                              children: [
                                if (!FFAppState().repeate)
                                  Opacity(
                                    opacity: 0.5,
                                    child: InkWell(
                                      splashColor: Colors.transparent,
                                      focusColor: Colors.transparent,
                                      hoverColor: Colors.transparent,
                                      highlightColor: Colors.transparent,
                                      onTap: () async {
                                        await actions.toggleRepeat();
                                        FFAppState().repeate = true;
                                        safeSetState(() {});
                                      },
                                      child: ClipRRect(
                                        borderRadius:
                                            BorderRadius.circular(0.0),
                                        child: Image.asset(
                                          'assets/images/shuffle2.png',
                                          height: 19.0,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                  ),
                                if (FFAppState().repeate)
                                  InkWell(
                                    splashColor: Colors.transparent,
                                    focusColor: Colors.transparent,
                                    hoverColor: Colors.transparent,
                                    highlightColor: Colors.transparent,
                                    onTap: () async {
                                      await actions.toggleRepeat();
                                      FFAppState().repeate = false;
                                      safeSetState(() {});
                                    },
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(0.0),
                                      child: Image.asset(
                                        'assets/images/shuffle2.png',
                                        height: 19.0,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    // CR: more room between the transport and these buttons,
                    // and a lighter glow (was blur 50 / spread 3).
                    // CR round 2: 28 still too tight against the transport.
                    Padding(
                      padding: EdgeInsetsDirectional.only(top: 44.0),
                      child: Container(
                        decoration: BoxDecoration(
                          boxShadow: [
                            BoxShadow(
                              blurRadius: 24.0,
                              color: Color(0x1FF1B2F0),
                              offset: Offset(
                                0.0,
                                0.0,
                              ),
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
                                Container(
                                  foregroundDecoration: _kActionButtonOutline,
                                  child: FlutterFlowIconButton(
                                    borderRadius: 5.0,
                                    buttonSize: 35.0,
                                    fillColor: Color(0xFF0F0F0F),
                                    icon: Icon(
                                      Icons.download,
                                      color: Color(0xFFFDC2FE),
                                      size: 15.0,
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
                                            songImage:
                                                rowSongsRecord.songCoverImage,
                                            // The Downloads list shows both;
                                            // they were never saved.
                                            artist: rowSongsRecord.artist,
                                            duration: rowSongsRecord.duration,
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
                                ),
                                if (rowSongsRecord.likedBy
                                        .contains(currentUserReference) ==
                                    false)
                                  Container(
                                    foregroundDecoration: _kActionButtonOutline,
                                    child: FlutterFlowIconButton(
                                      borderRadius: 5.0,
                                      buttonSize: 35.0,
                                      fillColor: Color(0xFF0F0F0F),
                                      icon: Icon(
                                        Icons.favorite_border,
                                        color: Color(0xFFFDC2FE),
                                        size: 15.0,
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
                                  ),
                                if (rowSongsRecord.likedBy
                                        .contains(currentUserReference) ==
                                    true)
                                  Container(
                                    foregroundDecoration: _kActionButtonOutline,
                                    child: FlutterFlowIconButton(
                                      borderRadius: 5.0,
                                      buttonSize: 35.0,
                                      fillColor: Color(0xFF0F0F0F),
                                      icon: Icon(
                                        Icons.favorite_sharp,
                                        color: Color(0xFFFDC2FE),
                                        size: 15.0,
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
                                  ),
                                Container(
                                  foregroundDecoration: _kActionButtonOutline,
                                  child: FlutterFlowIconButton(
                                    borderRadius: 5.0,
                                    buttonSize: 35.0,
                                    fillColor: Color(0xFF0F0F0F),
                                    icon: Icon(
                                      Icons.queue_music,
                                      color: Color(0xFFFDC2FE),
                                      size: 15.0,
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
                                ),
                              ].divide(SizedBox(width: 11.0)),
                            );
                          },
                        ),
                      ),
                    ),
                    Align(
                      alignment: AlignmentDirectional(0.0, 0.0),
                      child: Padding(
                        // CR: queue icon moved down, clear of the buttons
                        // above. CR round 2: still too close to them; more
                        // top room, and it now sits just above the footer.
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
