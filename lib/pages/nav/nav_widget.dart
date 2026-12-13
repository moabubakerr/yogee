import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/meditation/audioplayer/audioplayer_widget.dart';
import 'dart:ui';
import '/custom_code/actions/index.dart' as actions;
import '/custom_code/mediate_crystal.dart';
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:provider/provider.dart';
import 'nav_model.dart';
import '/custom_code/net_image.dart';
export 'nav_model.dart';

/// Figma: accent applied to the active tab's icon and label.
const _kNavActive = Color(0xFFF2B5F0);

/// Figma: the active tab's glyph is drawn larger than the inactive ones.
/// Bumped +3 from 28/23 on request -- the glyphs read small on device.
double _navIconSize(bool active) => active ? 31.0 : 26.0;

/// Figma: nav labels are Manrope Light ~11pt (13pt for the centre "Mediate").
TextStyle _navLabelStyle(
  BuildContext context,
  bool active, {
  double fontSize = 11.0,
}) =>
    FlutterFlowTheme.of(context).bodySmall.override(
          font: GoogleFonts.manrope(
            fontWeight: FontWeight.w300,
            fontStyle: FlutterFlowTheme.of(context).bodySmall.fontStyle,
          ),
          color: active ? _kNavActive : Colors.white,
          fontSize: fontSize,
          letterSpacing: -0.1,
          fontWeight: FontWeight.w300,
          fontStyle: FlutterFlowTheme.of(context).bodySmall.fontStyle,
        );

class NavWidget extends StatefulWidget {
  const NavWidget({
    super.key,
    int? pageindex,
    this.embeddedInSheet = false,
  }) : this.pageindex = pageindex ?? 1;

  final int pageindex;

  /// CR: the full player and the queue show the app footer too. Both are
  /// modal sheets, so when embedded there the bar hides the mini player (the
  /// sheet already is the player) and closes the sheet before switching tab;
  /// otherwise the new page would open underneath it.
  final bool embeddedInSheet;

  @override
  State<NavWidget> createState() => _NavWidgetState();
}

class _NavWidgetState extends State<NavWidget> {
  late NavModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => NavModel());

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.maybeDispose();

    super.dispose();
  }

  /// Closes the sheet(s) this bar sits in, if any. Popped routes stay mounted
  /// through their exit animation, so the `context.goNamed` that follows
  /// still resolves the router.
  void _leaveSheet() {
    if (!widget.embeddedInSheet) return;
    Navigator.of(context).popUntil((route) => route is! PopupRoute);
  }

  @override
  Widget build(BuildContext context) {
    context.watch<FFAppState>();
    final showMiniPlayer = FFAppState().miniplayer && !widget.embeddedInSheet;

    // Figma: the nav bar is a plain rectangle — no rounded top corners.
    return ClipRRect(
      borderRadius: BorderRadius.zero,
      child: Container(
        width: double.infinity,
        // 190 = 8 top pad + 92 player + 90 visible bar.
        //
        // Keep this in step with the player's height below. When the two
        // drifted apart (198 here vs a 110 player) the player overran the bar
        // and the Mediate orb, which rises 30 above the bar, sat on top of the
        // artist line. CommunityWidget's FAB offset depends on this too.
        //
        // The nav's outer Container is 120 tall, but the black bar drawn inside
        // it is only 90 (see the Container(height: 90) below) and is
        // bottom-aligned -- the upper 30 is transparent headroom for the pink
        // glow. Sizing against 120 leaves that 30 as a visible gap under the
        // player, which is what made it look detached. Measure to the bar the
        // user can actually see, not to its container.
        height: valueOrDefault<double>(
          showMiniPlayer ? 190.0 : 120.0,
          190.0,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.zero,
          shape: BoxShape.rectangle,
        ),
        child: Stack(
          children: [
            if (showMiniPlayer)
              Align(
                alignment: AlignmentDirectional(0.0, -1.0),
                child: Padding(
                  // The design runs the player close to the screen edges
                  // rather than floating it.
                  padding: EdgeInsetsDirectional.fromSTEB(8.0, 8.0, 8.0, 0.0),
                  child: StreamBuilder<SongsRecord>(
                    stream:
                        SongsRecord.getDocument(FFAppState().activeSongRef!),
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

                      final containerSongsRecord = snapshot.data!;

                      return Container(
                        width: double.infinity,
                        // 92: the bottom 30 is under the Mediate orb, which
                        // leaves ~62 for content -- enough for a 56 cover.
                        // At 110 the card dwarfed the nav bar below it.
                        height: 92.0,
                        decoration: BoxDecoration(
                          color: Color(0xFF0A0A0A),
                          // No boxShadow: the lavender glow (blur 32, spread 2)
                          // spilled light around the card while playing.
                          // Was circular(42) -- a full pill, because 42 is half
                          // of the old 84 height. The design is a rounded
                          // rectangle whose bottom edge sits flush against the
                          // nav bar, so only the top corners are rounded.
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(28.0),
                          ),
                          // CR: 0x33 was barely visible on device.
                          border: Border.all(
                            color: Color(0x80D4B8E8),
                            width: 1.0,
                          ),
                        ),
                        child: InkWell(
                          splashColor: Colors.transparent,
                          focusColor: Colors.transparent,
                          hoverColor: Colors.transparent,
                          highlightColor: Colors.transparent,
                          onTap: () async {
                            FFAppState().songnum = containerSongsRecord.num;
                            safeSetState(() {});
                            await showModalBottomSheet(
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              context: context,
                              builder: (context) {
                                return Padding(
                                  padding: MediaQuery.viewInsetsOf(context),
                                  child: Container(
                                    height: double.infinity,
                                    child: AudioplayerWidget(),
                                  ),
                                );
                              },
                            ).then((value) => safeSetState(() {}));
                          },
                          // The Mediate orb rises 30 above the nav bar, i.e.
                          // into the bottom 30 of this card, directly under
                          // the title/artist text. Centre the row in the area
                          // above the orb instead of the full card height.
                          child: Padding(
                            padding: EdgeInsetsDirectional.fromSTEB(
                                0.0, 0.0, 0.0, 26.0),
                            child: Row(
                              mainAxisSize: MainAxisSize.max,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Padding(
                                    padding: EdgeInsetsDirectional.fromSTEB(
                                        20.0, 0.0, 0.0, 0.0),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.max,
                                      children: [
                                        if (functions.isValidUrl(
                                                containerSongsRecord
                                                    .songCoverImage) ??
                                            true)
                                          ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(10.0),
                                            child: NetImage(
                                              valueOrDefault<String>(
                                                containerSongsRecord
                                                    .songCoverImage,
                                                'https://firebasestorage.googleapis.com/v0/b/yoogeeapp.firebasestorage.app/o/Square.jpeg?alt=media&token=6bb95a92-ae29-4638-9326-8ad36bcfaff0',
                                              ),
                                              width: 56.0,
                                              height: 56.0,
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                        // Expanded so a long title ellipsizes
                                        // instead of pushing into the buttons.
                                        Expanded(
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Padding(
                                                padding: EdgeInsetsDirectional
                                                    .fromSTEB(
                                                        0.0, 0.0, 0.0, 2.0),
                                                child: Text(
                                                  containerSongsRecord.title,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: FlutterFlowTheme.of(
                                                          context)
                                                      .titleMedium
                                                      .override(
                                                        fontSize: 16.0,
                                                        font:
                                                            GoogleFonts.manrope(
                                                          fontWeight:
                                                              FontWeight.w800,
                                                          fontStyle:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .titleMedium
                                                                  .fontStyle,
                                                        ),
                                                        letterSpacing: 0.0,
                                                        fontWeight:
                                                            FontWeight.w800,
                                                        fontStyle:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .titleMedium
                                                                .fontStyle,
                                                      ),
                                                ),
                                              ),
                                              Text(
                                                containerSongsRecord.artist,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: FlutterFlowTheme.of(
                                                        context)
                                                    .bodySmall
                                                    .override(
                                                      font: GoogleFonts.manrope(
                                                        fontWeight:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .bodySmall
                                                                .fontWeight,
                                                        fontStyle:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .bodySmall
                                                                .fontStyle,
                                                      ),
                                                      color: Color(0xFFD6A8D8),
                                                      fontSize: 12.0,
                                                      letterSpacing: 0.0,
                                                      fontWeight:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .bodySmall
                                                              .fontWeight,
                                                      fontStyle:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .bodySmall
                                                              .fontStyle,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ].divide(SizedBox(width: 12.0)),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsetsDirectional.fromSTEB(
                                      0.0, 0.0, 16.0, 0.0),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.max,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: [
                                      if (FFAppState().isSongPlaying == true)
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
                                          // Same artwork the audio player page
                                          // uses (audioplayer_widget.dart:229),
                                          // scaled down for the mini-player.
                                          child: ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(8.0),
                                            child: Image.asset(
                                              'assets/images/pause.png',
                                              width: 38.0,
                                              height: 38.0,
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                        ),
                                      if (FFAppState().isSongPlaying == false)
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
                                          // Same artwork as
                                          // audioplayer_widget.dart:250.
                                          child: ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(8.0),
                                            child: Image.asset(
                                              'assets/images/play.png',
                                              width: 38.0,
                                              height: 38.0,
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                        ),
                                      Padding(
                                        padding: EdgeInsetsDirectional.fromSTEB(
                                            8.0, 0.0, 0.0, 0.0),
                                        child: InkWell(
                                          splashColor: Colors.transparent,
                                          focusColor: Colors.transparent,
                                          hoverColor: Colors.transparent,
                                          highlightColor: Colors.transparent,
                                          onTap: () async {
                                            await actions.pauseSongBtn();
                                            FFAppState().miniplayer = false;
                                            safeSetState(() {});
                                          },
                                          // Artwork, not Icons.close_rounded: the
                                          // white Material glyph was the only
                                          // control in this row not drawn from an
                                          // asset, next to play.png and
                                          // pause.png above.
                                          //
                                          // Container stays at 32 so the tap
                                          // target does not shrink with the
                                          // smaller glyph.
                                          // CR: X now matches the 38px
                                          // play/pause button beside it.
                                          child: Container(
                                            width: 38.0,
                                            height: 38.0,
                                            alignment: Alignment.center,
                                            child: Image.asset(
                                              'assets/images/crossplayer.png',
                                              width: 28.0,
                                              height: 28.0,
                                              fit: BoxFit.contain,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            Align(
              alignment: AlignmentDirectional(0.0, 1.0),
              child: Container(
                width: double.infinity,
                height: 120.0,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(0.0),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      height: 120.0,
                      child: Stack(
                        alignment: AlignmentDirectional(0.0, 1.0),
                        children: [
                          Container(
                            height: 90.0,
                            decoration: BoxDecoration(
                              color: Colors.black,
                            ),
                            child: ClipRRect(
                              child: Container(
                                width: double.infinity,
                                height: 120.0,
                                decoration: BoxDecoration(
                                  boxShadow: [
                                    BoxShadow(
                                      // Figma: pink haze bleeding above the bar.
                                      blurRadius: 30.0,
                                      color: Color(0x9EF1B2EF),
                                      offset: Offset(
                                        0.0,
                                        -85.0,
                                      ),
                                    )
                                  ],
                                ),
                                child: Padding(
                                  padding: EdgeInsetsDirectional.fromSTEB(
                                      0.0, 0.0, 0.0, 8.0),
                                  child: Stack(
                                    children: [
                                      Padding(
                                        padding: EdgeInsetsDirectional.fromSTEB(
                                            16.0, 0.0, 16.0, 0.0),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.max,
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            Align(
                                              alignment: AlignmentDirectional(
                                                  0.0, 0.0),
                                              child: InkWell(
                                                splashColor: Colors.transparent,
                                                focusColor: Colors.transparent,
                                                hoverColor: Colors.transparent,
                                                highlightColor:
                                                    Colors.transparent,
                                                onTap: () async {
                                                  FirebaseCrashlytics.instance.log(
                                                      'nav: tapping Dashboard tab');
                                                  _leaveSheet();
                                                  try {
                                                    context.goNamed(
                                                        DashboardWidget
                                                            .routeName);
                                                  } catch (e, stack) {
                                                    await FirebaseCrashlytics
                                                        .instance
                                                        .recordError(e, stack,
                                                            reason:
                                                                'nav: Dashboard tab navigation failed',
                                                            fatal: false);
                                                  }
                                                },
                                                child: Column(
                                                  mainAxisSize:
                                                      MainAxisSize.max,
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    Icon(
                                                      FFIcons.kdashboard,
                                                      color:
                                                          widget!.pageindex == 1
                                                              ? _kNavActive
                                                              : Colors.white,
                                                      size: _navIconSize(
                                                          widget!.pageindex ==
                                                              1),
                                                    ),
                                                    Text(
                                                      'Dashboard',
                                                      style: _navLabelStyle(
                                                          context,
                                                          widget!.pageindex ==
                                                              1),
                                                    ),
                                                  ].divide(
                                                      SizedBox(height: 6.0)),
                                                ),
                                              ),
                                            ),
                                            Align(
                                              alignment: AlignmentDirectional(
                                                  0.0, 0.0),
                                              child: Padding(
                                                padding: EdgeInsetsDirectional
                                                    .fromSTEB(
                                                        0.0, 0.0, 40.0, 0.0),
                                                child: InkWell(
                                                  splashColor:
                                                      Colors.transparent,
                                                  focusColor:
                                                      Colors.transparent,
                                                  hoverColor:
                                                      Colors.transparent,
                                                  highlightColor:
                                                      Colors.transparent,
                                                  onTap: () async {
                                                    FirebaseCrashlytics.instance
                                                        .log(
                                                            'nav: tapping Journal tab');
                                                    _leaveSheet();
                                                    try {
                                                      context.goNamed(
                                                        JournalWidget.routeName,
                                                        extra: <String,
                                                            dynamic>{
                                                          '__transition_info__':
                                                              TransitionInfo(
                                                            hasTransition: true,
                                                            transitionType:
                                                                PageTransitionType
                                                                    .fade,
                                                            duration: Duration(
                                                                milliseconds:
                                                                    0),
                                                          ),
                                                        },
                                                      );
                                                    } catch (e, stack) {
                                                      await FirebaseCrashlytics
                                                          .instance
                                                          .recordError(e, stack,
                                                              reason:
                                                                  'nav: Journal tab navigation failed',
                                                              fatal: false);
                                                    }
                                                  },
                                                  child: Column(
                                                    mainAxisSize:
                                                        MainAxisSize.max,
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: [
                                                      Icon(
                                                        FFIcons.kjornalIcon,
                                                        color:
                                                            widget!.pageindex ==
                                                                    2
                                                                ? _kNavActive
                                                                : Colors.white,
                                                        size: _navIconSize(
                                                            widget!.pageindex ==
                                                                2),
                                                      ),
                                                      Padding(
                                                        padding:
                                                            EdgeInsetsDirectional
                                                                .fromSTEB(
                                                                    10.0,
                                                                    0.0,
                                                                    10.0,
                                                                    0.0),
                                                        child: Text(
                                                          'Journal',
                                                          style: _navLabelStyle(
                                                              context,
                                                              widget!.pageindex ==
                                                                  2),
                                                        ),
                                                      ),
                                                    ].divide(
                                                        SizedBox(height: 6.0)),
                                                  ),
                                                ),
                                              ),
                                            ),
                                            Align(
                                              alignment: AlignmentDirectional(
                                                  0.0, 0.0),
                                              child: Padding(
                                                padding: EdgeInsetsDirectional
                                                    .fromSTEB(
                                                        40.0, 0.0, 0.0, 0.0),
                                                child: InkWell(
                                                  splashColor:
                                                      Colors.transparent,
                                                  focusColor:
                                                      Colors.transparent,
                                                  hoverColor:
                                                      Colors.transparent,
                                                  highlightColor:
                                                      Colors.transparent,
                                                  onTap: () async {
                                                    FirebaseCrashlytics.instance
                                                        .log(
                                                            'nav: tapping Community tab');
                                                    _leaveSheet();
                                                    try {
                                                      context.goNamed(
                                                        CommunityWidget
                                                            .routeName,
                                                        extra: <String,
                                                            dynamic>{
                                                          '__transition_info__':
                                                              TransitionInfo(
                                                            hasTransition: true,
                                                            transitionType:
                                                                PageTransitionType
                                                                    .fade,
                                                            duration: Duration(
                                                                milliseconds:
                                                                    0),
                                                          ),
                                                        },
                                                      );
                                                    } catch (e, stack) {
                                                      await FirebaseCrashlytics
                                                          .instance
                                                          .recordError(e, stack,
                                                              reason:
                                                                  'nav: Community tab navigation failed',
                                                              fatal: false);
                                                    }
                                                  },
                                                  child: Column(
                                                    mainAxisSize:
                                                        MainAxisSize.max,
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: [
                                                      Icon(
                                                        FFIcons.kcommunityIcon,
                                                        color:
                                                            widget!.pageindex ==
                                                                    4
                                                                ? _kNavActive
                                                                : Colors.white,
                                                        size: _navIconSize(
                                                            widget!.pageindex ==
                                                                4),
                                                      ),
                                                      Text(
                                                        'Community',
                                                        style: _navLabelStyle(
                                                            context,
                                                            widget!.pageindex ==
                                                                4),
                                                      ),
                                                    ].divide(
                                                        SizedBox(height: 6.0)),
                                                  ),
                                                ),
                                              ),
                                            ),
                                            Align(
                                              alignment: AlignmentDirectional(
                                                  0.0, 0.0),
                                              child: InkWell(
                                                splashColor: Colors.transparent,
                                                focusColor: Colors.transparent,
                                                hoverColor: Colors.transparent,
                                                highlightColor:
                                                    Colors.transparent,
                                                onTap: () async {
                                                  FirebaseCrashlytics.instance.log(
                                                      'nav: tapping Library tab');
                                                  _leaveSheet();
                                                  try {
                                                    context.goNamed(
                                                      LibraryWidget.routeName,
                                                      extra: <String, dynamic>{
                                                        '__transition_info__':
                                                            TransitionInfo(
                                                          hasTransition: true,
                                                          transitionType:
                                                              PageTransitionType
                                                                  .fade,
                                                          duration: Duration(
                                                              milliseconds: 0),
                                                        ),
                                                      },
                                                    );
                                                  } catch (e, stack) {
                                                    await FirebaseCrashlytics
                                                        .instance
                                                        .recordError(e, stack,
                                                            reason:
                                                                'nav: Library tab navigation failed',
                                                            fatal: false);
                                                  }
                                                },
                                                child: Column(
                                                  mainAxisSize:
                                                      MainAxisSize.max,
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    Icon(
                                                      FFIcons.klibraryIcon,
                                                      color:
                                                          widget!.pageindex == 5
                                                              ? _kNavActive
                                                              : Colors.white,
                                                      size: _navIconSize(
                                                          widget!.pageindex ==
                                                              5),
                                                    ),
                                                    Padding(
                                                      padding:
                                                          EdgeInsetsDirectional
                                                              .fromSTEB(
                                                                  10.0,
                                                                  0.0,
                                                                  10.0,
                                                                  0.0),
                                                      child: Text(
                                                        'Library',
                                                        style: _navLabelStyle(
                                                            context,
                                                            widget!.pageindex ==
                                                                5),
                                                      ),
                                                    ),
                                                  ].divide(
                                                      SizedBox(height: 6.0)),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Align(
                            alignment: AlignmentDirectional(0.0, -1.0),
                            child: SizedBox(
                              width: 70.0,
                              child: InkWell(
                                splashColor: Colors.transparent,
                                focusColor: Colors.transparent,
                                hoverColor: Colors.transparent,
                                highlightColor: Colors.transparent,
                                onTap: () async {
                                  FirebaseCrashlytics.instance
                                      .log('nav: tapping Meditate tab');
                                  _leaveSheet();
                                  try {
                                    context.goNamed(
                                      MeditationWidget.routeName,
                                      extra: <String, dynamic>{
                                        '__transition_info__': TransitionInfo(
                                          hasTransition: true,
                                          transitionType:
                                              PageTransitionType.fade,
                                          duration: Duration(milliseconds: 0),
                                        ),
                                      },
                                    );
                                  } catch (e, stack) {
                                    await FirebaseCrashlytics.instance.recordError(
                                        e, stack,
                                        reason:
                                            'nav: Meditate tab navigation failed',
                                        fatal: false);
                                  }
                                },
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    Align(
                                      alignment:
                                          AlignmentDirectional(0.0, -1.0),
                                      child: Container(
                                        width: 70.0,
                                        decoration: BoxDecoration(
                                          boxShadow: [
                                            BoxShadow(
                                              blurRadius: 30.0,
                                              color: Color(0x53D4B8E8),
                                              offset: Offset(
                                                0.0,
                                                15.0,
                                              ),
                                            )
                                          ],
                                          shape: BoxShape.rectangle,
                                        ),
                                        alignment:
                                            AlignmentDirectional(0.0, -1.0),
                                        child: Padding(
                                          padding:
                                              EdgeInsetsDirectional.fromSTEB(
                                                  0.0, 0.0, 0.0, 1.0),
                                          child: Column(
                                            mainAxisSize: MainAxisSize.max,
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            children: [
                                              Align(
                                                alignment: AlignmentDirectional(
                                                    0.0, 0.0),
                                                child: Padding(
                                                  padding: EdgeInsetsDirectional
                                                      .fromSTEB(
                                                          0.0, 0.0, 0.0, 8.0),
                                                  child: ClipOval(
                                                    child: Container(
                                                      width: 70.0,
                                                      height: 70.0,
                                                      decoration: BoxDecoration(
                                                        color: Colors.black,
                                                        boxShadow: [
                                                          BoxShadow(
                                                            blurRadius: 30.0,
                                                            color: Color(
                                                                0x63FFFFFF),
                                                            offset: Offset(
                                                              0.0,
                                                              -50.0,
                                                            ),
                                                          )
                                                        ],
                                                        shape: BoxShape.circle,
                                                      ),
                                                      child: Align(
                                                        alignment:
                                                            AlignmentDirectional(
                                                                0.0, 0.0),
                                                        // CR: mockup crystal, not the spinning ring.
                                                        child: MediateCrystal(
                                                            size: 40.0),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              Text(
                                                'Mediate',
                                                style: _navLabelStyle(
                                                  context,
                                                  widget!.pageindex == 3,
                                                  fontSize: 13.0,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ].divide(SizedBox(height: 12.0)),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
