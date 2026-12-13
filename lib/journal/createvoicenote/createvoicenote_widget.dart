import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_timer.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/journal/deletenote/deletenote_widget.dart';
import 'dart:ui';
import '/custom_code/actions/index.dart' as actions;
import '/flutter_flow/permissions_util.dart';
import '/index.dart';
import 'package:stop_watch_timer/stop_watch_timer.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '/custom_code/page_background.dart';
import 'package:flutter/scheduler.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:record/record.dart';
import 'createvoicenote_model.dart';
export 'createvoicenote_model.dart';

class CreatevoicenoteWidget extends StatefulWidget {
  const CreatevoicenoteWidget({
    super.key,
    required this.note,
  });

  final DocumentReference? note;

  static String routeName = 'createvoicenote';
  static String routePath = '/createvoicenote';

  @override
  State<CreatevoicenoteWidget> createState() => _CreatevoicenoteWidgetState();
}

class _CreatevoicenoteWidgetState extends State<CreatevoicenoteWidget> {
  late CreatevoicenoteModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => CreatevoicenoteModel());

    // On page load action.
    SchedulerBinding.instance.addPostFrameCallback((_) async {
      await requestPermission(microphonePermission);
    });

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.dispose();

    super.dispose();
  }

  Widget _buildVoiceMessage(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(24.0, 0.0, 24.0, 0.0),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: FlutterFlowTheme.of(context).bodyLarge.override(
                font: GoogleFonts.manrope(fontWeight: FontWeight.w500),
                color: Colors.white,
                letterSpacing: 0.0,
              ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        body: widget.note == null
            ? _buildVoiceMessage(context, 'This voice note could not be found.')
            : StreamBuilder<WrittenNoteRecord>(
          stream: WrittenNoteRecord.getDocument(widget.note!),
          builder: (context, snapshot) {
            // Surface stream errors instead of spinning forever.
            if (snapshot.hasError) {
              return _buildVoiceMessage(
                  context, 'Couldn\'t load this voice note. Please try again.');
            }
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

            final containerWrittenNoteRecord = snapshot.data!;

            return Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                color: FlutterFlowTheme.of(context).secondaryBackground,
                image: DecorationImage(
                  fit: BoxFit.cover,
                  colorFilter: kBackgroundLineBoost,
                  image: Image.asset(
                    'assets/images/journal_background.png',
                  ).image,
                ),
              ),
              child: Stack(
                children: [
                  // CR: anchor the recorder near the top (logo, Back, card)
                  // rather than centring it on the screen.
                  Align(
                    alignment: AlignmentDirectional(0.0, -1.0),
                    child: Padding(
                      padding: EdgeInsetsDirectional.fromSTEB(24.0,
                          MediaQuery.paddingOf(context).top + 16.0, 24.0, 0.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // CR: Meister logo, same placement as the Journal page.
                          Align(
                            alignment: AlignmentDirectional(1.0, 0.0),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8.0),
                              child: Image.asset(
                                'assets/images/journal.png',
                                width: 250.0,
                                height: 50.0,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.max,
                            children: [
                              InkWell(
                                splashColor: Colors.transparent,
                                focusColor: Colors.transparent,
                                hoverColor: Colors.transparent,
                                highlightColor: Colors.transparent,
                                onTap: () async {
                                  context.pushNamed(JournalWidget.routeName);
                                },
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.chevron_left_rounded,
                                      color: Colors.white,
                                      size: 28.0,
                                    ),
                                    Text(
                                      'Back',
                                      style: FlutterFlowTheme.of(context)
                                          .bodyLarge
                                          .override(
                                            font: GoogleFonts.manrope(
                                              fontWeight: FontWeight.w600,
                                              fontStyle:
                                                  FlutterFlowTheme.of(context)
                                                      .bodyLarge
                                                      .fontStyle,
                                            ),
                                            color: Colors.white,
                                            fontSize: 18.0,
                                            letterSpacing: 0.0,
                                            fontWeight: FontWeight.w600,
                                            fontStyle:
                                                FlutterFlowTheme.of(context)
                                                    .bodyLarge
                                                    .fontStyle,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          Align(
                            alignment: AlignmentDirectional(0.0, -1.0),
                            // CR round 2 (REC / Record mode mockups, 393pt):
                            // card sits ~39pt from the screen edges, is ~248pt
                            // tall, and has a thin light outline with a soft
                            // white halo.
                            child: Container(
                              margin: EdgeInsets.symmetric(horizontal: 15.0),
                              width: double.infinity,
                              height: 248.0,
                              clipBehavior: Clip.antiAlias,
                              decoration: BoxDecoration(
                                color: Colors.black,
                                borderRadius: BorderRadius.circular(42.0),
                                border: Border.all(
                                  color: Color(0x4DFFFFFF),
                                  width: 1.0,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    blurRadius: 40.0,
                                    color: Color(0x1FFFFFFF),
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.max,
                                children: [
                                  Align(
                                    alignment: AlignmentDirectional(0.0, -1.0),
                                    child: Container(
                                      // CR: narrower top bar (61 in mockup).
                                      height: 61.0,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            Color(0xFF3A2F3A),
                                            Color(0xFF4D404D)
                                          ],
                                          stops: [0.0, 1.0],
                                          begin:
                                              AlignmentDirectional(0.03, -1.0),
                                          end: AlignmentDirectional(-0.03, 1.0),
                                        ),
                                        borderRadius: BorderRadius.only(
                                          topLeft: Radius.circular(40.0),
                                          topRight: Radius.circular(40.0),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.max,
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        children: [
                                          ClipRRect(
                                            borderRadius: BorderRadius.only(
                                              topLeft: Radius.circular(40.0),
                                            ),
                                            child: Image.asset(
                                              'assets/images/Abstract_Shape_55_(white_on_transparent).png',
                                              width: 53.0,
                                              height: 61.0,
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                          Expanded(
                                            child: Text(
                                              containerWrittenNoteRecord.name,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              // CR: smaller, bold title.
                                              style:
                                                  FlutterFlowTheme.of(context)
                                                      .titleLarge
                                                      .override(
                                                        font:
                                                            GoogleFonts.manrope(
                                                          fontWeight:
                                                              FontWeight.w800,
                                                          fontStyle:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .titleLarge
                                                                  .fontStyle,
                                                        ),
                                                        fontSize: 18.0,
                                                        letterSpacing: 0.0,
                                                        fontWeight:
                                                            FontWeight.w800,
                                                        fontStyle:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .titleLarge
                                                                .fontStyle,
                                                      ),
                                            ),
                                          ),
                                          Align(
                                            alignment:
                                                AlignmentDirectional(1.0, 0.0),
                                            child: FlutterFlowIconButton(
                                              borderRadius: 8.0,
                                              buttonSize: 40.0,
                                              icon: FaIcon(
                                                FontAwesomeIcons.solidTrashAlt,
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .info,
                                                size: 15.0,
                                              ),
                                              onPressed: () async {
                                                await showModalBottomSheet(
                                                  isScrollControlled: true,
                                                  backgroundColor:
                                                      Colors.transparent,
                                                  enableDrag: false,
                                                  context: context,
                                                  builder: (context) {
                                                    return GestureDetector(
                                                      onTap: () {
                                                        FocusScope.of(context)
                                                            .unfocus();
                                                        FocusManager.instance
                                                            .primaryFocus
                                                            ?.unfocus();
                                                      },
                                                      child: Padding(
                                                        padding: MediaQuery
                                                            .viewInsetsOf(
                                                                context),
                                                        child: DeletenoteWidget(
                                                          note:
                                                              containerWrittenNoteRecord
                                                                  .reference,
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                ).then((value) =>
                                                    safeSetState(() {}));
                                              },
                                            ),
                                          ),
                                        ]
                                            .divide(SizedBox(width: 16.0))
                                            .addToEnd(SizedBox(width: 16.0)),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Container(
                                      width: double.infinity,
                                      // CR round 2: the mockup's body is a
                                      // brighter lilac at the top, through
                                      // deep purple, to black for the bottom
                                      // ~quarter.
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            Color(0xFF9466A6),
                                            Color(0xFF3B2A50),
                                            Colors.black,
                                          ],
                                          stops: [0.0, 0.5, 0.78],
                                          begin: AlignmentDirectional(0.0, -1.0),
                                          end: AlignmentDirectional(0.0, 1.0),
                                        ),
                                      ),
                                      child: Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          // The mockup's topographic contour
                                          // texture. The asset has a white halo
                                          // baked in around the card shape, so
                                          // it is drawn oversized and clipped
                                          // to its inner ~75% x 62%.
                                          const _ContourTexture(),
                                          Align(
                                            alignment:
                                                AlignmentDirectional(0.0, -1.0),
                                            // CR: content starts a fixed gap
                                            // below the top bar and leaves the
                                            // record button clear of the
                                            // bottom edge.
                                            child: Padding(
                                              padding: EdgeInsetsDirectional
                                                  .fromSTEB(0.0, 20.0, 0.0, 0.0),
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                              children: [
                                                if (_model.isrecording == true)
                                                  Align(
                                                    alignment:
                                                        AlignmentDirectional(
                                                            0.0, 0.0),
                                                    // CR round 2: 34pt badge.
                                                    child: Container(
                                                      width: 34.0,
                                                      height: 34.0,
                                                      decoration: BoxDecoration(
                                                        gradient:
                                                            LinearGradient(
                                                          colors: [
                                                            Color(0xFFE781E9),
                                                            Color(0xFFB7ABB7)
                                                          ],
                                                          stops: [0.2, 1.0],
                                                          begin:
                                                              AlignmentDirectional(
                                                                  1.0, 0.0),
                                                          end:
                                                              AlignmentDirectional(
                                                                  -1.0, 0),
                                                        ),
                                                        shape: BoxShape.circle,
                                                      ),
                                                      child: Align(
                                                        alignment:
                                                            AlignmentDirectional(
                                                                0.0, 0.0),
                                                        child: Text(
                                                          'REC',
                                                          style: FlutterFlowTheme
                                                                  .of(context)
                                                              .bodyMedium
                                                              .override(
                                                                font: GoogleFonts
                                                                    .manrope(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w800,
                                                                  fontStyle: FlutterFlowTheme.of(
                                                                          context)
                                                                      .bodyMedium
                                                                      .fontStyle,
                                                                ),
                                                                color: Colors
                                                                    .white,
                                                                fontSize: 11.0,
                                                                letterSpacing:
                                                                    0.0,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w800,
                                                                fontStyle: FlutterFlowTheme.of(
                                                                        context)
                                                                    .bodyMedium
                                                                    .fontStyle,
                                                              ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                if (_model.isrecording == false)
                                                  Text(
                                                    'Press Record',
                                                    // CR: bold, like the mockup.
                                                    style: FlutterFlowTheme.of(
                                                            context)
                                                        .titleLarge
                                                        .override(
                                                          font: GoogleFonts
                                                              .manrope(
                                                            fontWeight:
                                                                FontWeight.w800,
                                                            fontStyle:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .titleLarge
                                                                    .fontStyle,
                                                          ),
                                                          // CR round 2: ~18pt
                                                          // (12.5pt cap height
                                                          // in the mockup).
                                                          fontSize: 18.0,
                                                          letterSpacing: 0.0,
                                                          fontWeight:
                                                              FontWeight.w800,
                                                          fontStyle:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .titleLarge
                                                                  .fontStyle,
                                                        ),
                                                  ),
                                                if (_model.isrecording == true)
                                                  Align(
                                                    alignment:
                                                        AlignmentDirectional(
                                                            0.0, 0.0),
                                                    child: FlutterFlowTimer(
                                                      initialTime: _model
                                                          .timerInitialTimeMs,
                                                      getDisplayTime: (value) =>
                                                          StopWatchTimer
                                                              .getDisplayTime(
                                                                  value,
                                                                  milliSecond:
                                                                      false),
                                                      controller: _model
                                                          .timerController,
                                                      updateStateInterval:
                                                          Duration(
                                                              milliseconds:
                                                                  1000),
                                                      onChanged: (value,
                                                          displayTime,
                                                          shouldUpdate) {
                                                        _model.timerMilliseconds =
                                                            value;
                                                        _model.timerValue =
                                                            displayTime;
                                                        if (shouldUpdate)
                                                          safeSetState(() {});
                                                      },
                                                      textAlign:
                                                          TextAlign.start,
                                                      style:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .headlineSmall
                                                              .override(
                                                                font: GoogleFonts
                                                                    .manrope(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w800,
                                                                  fontStyle: FlutterFlowTheme.of(
                                                                          context)
                                                                      .headlineSmall
                                                                      .fontStyle,
                                                                ),
                                                                // Mockup: heavy
                                                                // white ~24pt.
                                                                color: Colors
                                                                    .white,
                                                                fontSize: 24.0,
                                                                letterSpacing:
                                                                    0.0,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w800,
                                                                fontStyle: FlutterFlowTheme.of(
                                                                        context)
                                                                    .headlineSmall
                                                                    .fontStyle,
                                                              ),
                                                    ),
                                                  ),
                                                Row(
                                                  mainAxisSize:
                                                      MainAxisSize.max,
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    if (_model.isrecording ==
                                                        false)
                                                      InkWell(
                                                        splashColor:
                                                            Colors.transparent,
                                                        focusColor:
                                                            Colors.transparent,
                                                        hoverColor:
                                                            Colors.transparent,
                                                        highlightColor:
                                                            Colors.transparent,
                                                        onTap: () async {
                                                          final hasExisting =
                                                              containerWrittenNoteRecord
                                                                      .voicenote !=
                                                                  '';
                                                          if (hasExisting) {
                                                            final confirm =
                                                                await showDialog<
                                                                    bool>(
                                                              context: context,
                                                              barrierColor: Color(
                                                                  0xCC000000),
                                                              builder: (ctx) {
                                                                return AlertDialog(
                                                                  backgroundColor:
                                                                      Color(0xFF0A0A0A),
                                                                  shape:
                                                                      RoundedRectangleBorder(
                                                                    borderRadius:
                                                                        BorderRadius.circular(28.0),
                                                                    side: BorderSide(
                                                                        color: Color(
                                                                            0x33D4B8E8),
                                                                        width:
                                                                            1.0),
                                                                  ),
                                                                  title: Text(
                                                                    'Replace existing recording?',
                                                                    style: GoogleFonts
                                                                        .plusJakartaSans(
                                                                      color: Colors
                                                                          .white,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w800,
                                                                      fontSize:
                                                                          20.0,
                                                                    ),
                                                                  ),
                                                                  content: Text(
                                                                    'Recording again will overwrite the saved audio for this note.',
                                                                    style: GoogleFonts
                                                                        .manrope(
                                                                      color: Color(
                                                                          0xFFD6A8D8),
                                                                      fontSize:
                                                                          14.0,
                                                                    ),
                                                                  ),
                                                                  actions: [
                                                                    TextButton(
                                                                      onPressed: () =>
                                                                          Navigator.pop(
                                                                              ctx,
                                                                              false),
                                                                      child:
                                                                          Text(
                                                                        'Cancel',
                                                                        style: GoogleFonts.manrope(
                                                                            color:
                                                                                Colors.white70,
                                                                            fontWeight: FontWeight.w600),
                                                                      ),
                                                                    ),
                                                                    TextButton(
                                                                      onPressed: () =>
                                                                          Navigator.pop(
                                                                              ctx,
                                                                              true),
                                                                      child:
                                                                          Text(
                                                                        'Replace',
                                                                        style: GoogleFonts.manrope(
                                                                            color:
                                                                                FlutterFlowTheme.of(context).primary,
                                                                            fontWeight: FontWeight.w700),
                                                                      ),
                                                                    ),
                                                                  ],
                                                                );
                                                              },
                                                            );
                                                            if (confirm != true)
                                                              return;
                                                          }
                                                          await actions
                                                              .stopSong();
                                                          FFAppState()
                                                                  .isSongPlaying =
                                                              false;
                                                          safeSetState(() {});
                                                          await startAudioRecording(
                                                            context,
                                                            audioRecorder: _model
                                                                .audioRecorder ??= AudioRecorder(),
                                                          );

                                                          _model.isrecording =
                                                              true;
                                                          safeSetState(() {});
                                                          _model.timerController
                                                              .onResetTimer();
                                                          _model.timerController
                                                              .onStartTimer();
                                                        },
                                                        // CR: smaller record
                                                        // button with a soft
                                                        // fading outline.
                                                        child: _RecordButton(
                                                          // CR round 2: 24pt
                                                          // dot, grey -> pink
                                                          // left to right.
                                                          inner: Container(
                                                              width: 24.0,
                                                              height: 24.0,
                                                              decoration:
                                                                  BoxDecoration(
                                                                shape: BoxShape
                                                                    .circle,
                                                                gradient:
                                                                    _kRecordGradient,
                                                              ),
                                                            ),
                                                          ),
                                                      ),
                                                    if (_model.isrecording ==
                                                        true)
                                                      InkWell(
                                                        splashColor:
                                                            Colors.transparent,
                                                        focusColor:
                                                            Colors.transparent,
                                                        hoverColor:
                                                            Colors.transparent,
                                                        highlightColor:
                                                            Colors.transparent,
                                                        onTap: () async {
                                                          await stopAudioRecording(
                                                            audioRecorder: _model
                                                                .audioRecorder,
                                                            audioName:
                                                                'recordedFileBytes',
                                                            onRecordingComplete:
                                                                (audioFilePath,
                                                                    audioBytes) {
                                                              _model.voicenote =
                                                                  audioFilePath;
                                                              _model.recordedFileBytes =
                                                                  audioBytes;
                                                            },
                                                          );

                                                          _model.timerController
                                                              .onStopTimer();
                                                          _model.isrecording =
                                                              false;
                                                          safeSetState(() {});

                                                          await containerWrittenNoteRecord
                                                              .reference
                                                              .update(
                                                                  createWrittenNoteRecordData(
                                                            voicenote: _model
                                                                .voicenote,
                                                          ));
                                                          ScaffoldMessenger.of(
                                                                  context)
                                                              .showSnackBar(
                                                            SnackBar(
                                                              content: Text(
                                                                'Voice note saved',
                                                                style:
                                                                    GoogleFonts
                                                                        .manrope(
                                                                  color: Colors
                                                                      .black,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w700,
                                                                ),
                                                              ),
                                                              duration: Duration(
                                                                  milliseconds:
                                                                      3000),
                                                              backgroundColor:
                                                                  FlutterFlowTheme.of(
                                                                          context)
                                                                      .primary,
                                                              behavior:
                                                                  SnackBarBehavior
                                                                      .floating,
                                                              margin: EdgeInsets
                                                                  .fromLTRB(
                                                                      16,
                                                                      0,
                                                                      16,
                                                                      130),
                                                              shape:
                                                                  RoundedRectangleBorder(
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            40),
                                                              ),
                                                            ),
                                                          );

                                                          safeSetState(() {});
                                                        },
                                                        child: _RecordButton(
                                                          // CR round 2: 18pt
                                                          // square-cornered
                                                          // stop, as mocked.
                                                          inner: Container(
                                                              width: 18.0,
                                                              height: 18.0,
                                                              decoration:
                                                                  BoxDecoration(
                                                                gradient:
                                                                    _kRecordGradient,
                                                              ),
                                                            ),
                                                          ),
                                                      ),
                                                  ],
                                                ),
                                              ].divide(SizedBox(height: 8.0)),
                                            ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ].divide(SizedBox(height: 20.0)),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Record dot / stop square fill in the mockup: lilac-grey on the left to
/// pale pink on the right.
const _kRecordGradient = LinearGradient(
  begin: Alignment.centerLeft,
  end: Alignment.centerRight,
  colors: [Color(0xFFBDAEC0), Color(0xFFFFC6FF)],
);

/// Topographic contour lines over the card body, from
/// voicerecordingbackground.png. That asset is the whole card body *plus* a
/// white glow margin (~11% left/right, ~15% top, ~19% bottom). Drawing it
/// oversized and centred inside a ClipRect keeps only the textured interior.
/// Low opacity: the gradient underneath carries the colour; this adds lines.
class _ContourTexture extends StatelessWidget {
  const _ContourTexture();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => ClipRect(
        child: OverflowBox(
          maxWidth: constraints.maxWidth / 0.74,
          maxHeight: constraints.maxHeight / 0.6,
          child: Opacity(
            opacity: 0.55,
            child: Image.asset(
              'assets/images/voicerecordingbackground.png',
              fit: BoxFit.fill,
              width: constraints.maxWidth / 0.74,
              height: constraints.maxHeight / 0.6,
            ),
          ),
        ),
      ),
    );
  }
}

/// Record / stop button: a ring whose outline fades from white at the top to
/// transparent at the bottom (CR: soft outline, not a solid one), with
/// [inner] (dot or square) centred inside. CR round 2: 49pt, as in the
/// mockup (was 64).
class _RecordButton extends StatelessWidget {
  const _RecordButton({required this.inner});

  final Widget inner;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: const _FadingRingPainter(),
      child: SizedBox(
        width: 49.0,
        height: 49.0,
        child: Center(child: inner),
      ),
    );
  }
}

class _FadingRingPainter extends CustomPainter {
  const _FadingRingPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0x99FFFFFF), Color(0x00FFFFFF)],
      ).createShader(rect);
    canvas.drawCircle(rect.center, size.shortestSide / 2 - 0.6, paint);
  }

  @override
  bool shouldRepaint(covariant _FadingRingPainter oldDelegate) => false;
}
