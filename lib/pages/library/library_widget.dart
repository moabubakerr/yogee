import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/meditation/albumsongoptions/albumsongoptions_widget.dart';
import '/meditation/audioplayer/audioplayer_widget.dart';
import '/meditation/secondaudioplayer/secondaudioplayer_widget.dart';
import '/pages/nav/nav_widget.dart';
import 'dart:ui';
import '/index.dart';
import 'package:flutter/material.dart';
import '/custom_code/page_background.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'library_model.dart';
import '/custom_code/net_image.dart';
export 'library_model.dart';

class LibraryWidget extends StatefulWidget {
  const LibraryWidget({super.key});

  static String routeName = 'library';
  static String routePath = '/library';

  @override
  State<LibraryWidget> createState() => _LibraryWidgetState();
}

class _LibraryWidgetState extends State<LibraryWidget>
    with TickerProviderStateMixin {
  late LibraryModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  // Design tokens taken from Figma "Library/playlists" & "Library/favs".
  static const _lavender = Color(0xFFC39FC2);
  static const _iconLavender = Color(0xFFC5A2C7);
  static const _accentPink = Color(0xFFFDC2FE);
  // CR: outlines read too strong against the mockup. Soft white hairline.
  static const _pillBorder = Color(0x1FFFFFFF);
  static const _cardGlow = Color(0x3DCAA6CC);
  static const _softGlow = Color(0x1FCAA6CC);

  // CR: all three tab icons the same optical size.
  static const double _tabIconSize = 26.0;

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => LibraryModel());

    _model.tabBarController = TabController(
      vsync: this,
      length: 3,
      initialIndex: 0,
    )..addListener(() => safeSetState(() {}));

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.dispose();

    super.dispose();
  }

  TextStyle _manrope(
    BuildContext context, {
    required double size,
    required FontWeight weight,
    Color? color,
    double letterSpacing = 0.0,
  }) =>
      FlutterFlowTheme.of(context).bodyMedium.override(
            font: GoogleFonts.manrope(
              fontWeight: weight,
              fontStyle: FontStyle.normal,
            ),
            color: color,
            fontSize: size,
            letterSpacing: letterSpacing,
            fontWeight: weight,
            fontStyle: FontStyle.normal,
          );

  Widget _tabCard(
    BuildContext context, {
    required int index,
    required IconData icon,
    required double iconSize,
    required String label,
  }) {
    final selected = _model.tabBarCurrentIndex == index;
    return InkWell(
      splashColor: Colors.transparent,
      focusColor: Colors.transparent,
      hoverColor: Colors.transparent,
      highlightColor: Colors.transparent,
      onTap: () async {
        safeSetState(() {
          _model.tabBarController!.animateTo(
            index,
            duration: Duration(milliseconds: 300),
            curve: Curves.ease,
          );
        });
      },
      child: Container(
        // 75, matching the Journal page's tab tiles.
        width: 75.0,
        height: 75.0,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: selected
                ? [Color(0xFFD8B7DA), Color(0xFFBE96C0)]
                : [Color(0x69000000), Color(0x69181818)],
            stops: [0.0, 1.0],
            begin: AlignmentDirectional(0.0, -1.0),
            end: AlignmentDirectional(0, 1.0),
          ),
          borderRadius: BorderRadius.circular(9.0),
          border: Border.all(
            color: selected ? Color(0x66FFFFFF) : _pillBorder,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: _cardGlow,
                    blurRadius: 40.0,
                  )
                ]
              : null,
        ),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(4.0, 8.0, 4.0, 6.0),
          child: Column(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional(0.0, 0.0),
                  child: Icon(
                    icon,
                    color: selected ? Colors.black : _iconLavender,
                    size: iconSize,
                  ),
                ),
              ),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.visible,
                style: _manrope(
                  context,
                  // CR: smaller than before, closer to the mockup.
                  size: 11.0,
                  weight: FontWeight.w700,
                  color: selected ? Colors.black : Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Outline play triangle, the same asset the album page's "Play all" uses.
  Widget _playOutlineIcon() => Image.asset(
        'assets/images/Object.png',
        width: 20.0,
        fit: BoxFit.contain,
      );

  /// CR: the Favourites "All" download pill had an empty onTap. It now saves
  /// every liked song to Downloads, skipping ones already there (matched by
  /// songUrl, as the per-song "Download to phone" option writes it).
  Future<void> _downloadAllFavourites(BuildContext context) async {
    final user = currentUserReference;
    if (user == null) return;
    final messenger = ScaffoldMessenger.of(context);
    var added = 0;
    try {
      final favourites = await querySongsRecordOnce(
        queryBuilder: (q) => q.where('liked_by', arrayContains: user),
      );
      final existing = await queryDownloadsRecordOnce(
        queryBuilder: (q) => q.where('user', isEqualTo: user),
      );
      final have = existing.map((d) => d.songUrl).toSet();
      for (final song in favourites) {
        if (song.songUrl.isEmpty || have.contains(song.songUrl)) continue;
        await DownloadsRecord.collection.doc().set(createDownloadsRecordData(
              songUrl: song.songUrl,
              songImage: song.songCoverImage,
              songName: song.title,
              user: user,
              coverimage: song.poster,
              artist: song.artist,
              duration: song.duration,
            ));
        have.add(song.songUrl);
        added++;
      }
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not download favourites')),
      );
      return;
    }
    messenger.showSnackBar(SnackBar(
      content: Text(added == 0
          ? 'All favourites are already downloaded'
          : 'Added $added favourite${added == 1 ? '' : 's'} to Downloads'),
    ));
  }

  Widget _actionPill(
    BuildContext context, {
    required Widget icon,
    required String label,
    required Future<void> Function() onTap,
  }) {
    return Container(
      width: 148.0,
      height: 44.0,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF3A2F3B),
            Color(0xFF0B0B0C),
            Color(0xFF181818),
            Color(0xFF3A2F3B)
          ],
          stops: [0.0, 0.3, 0.7, 1.0],
          begin: AlignmentDirectional(0.0, -1.0),
          end: AlignmentDirectional(0, 1.0),
        ),
        borderRadius: BorderRadius.circular(9.0),
        border: Border.all(
          color: _pillBorder,
        ),
        boxShadow: [
          BoxShadow(
            color: _softGlow,
            blurRadius: 24.0,
          )
        ],
      ),
      child: InkWell(
        splashColor: Colors.transparent,
        focusColor: Colors.transparent,
        hoverColor: Colors.transparent,
        highlightColor: Colors.transparent,
        onTap: onTap,
        child: Row(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            icon,
            Text(
              label,
              style: _manrope(
                context,
                size: 14.0,
                weight: FontWeight.w600,
                color: Colors.white,
                letterSpacing: 0.44,
              ),
            ),
          ].divide(SizedBox(width: 8.0)),
        ),
      ),
    );
  }

  /// Fills in what a downloads document is missing from its song.
  ///
  /// CR: Downloads rows rendered with no title and no cover. Not a display
  /// bug: the rows were saved without them. The track-options sheet
  /// (albumsongoptions_widget.dart) saves FFAppState().title / PosterImage,
  /// which are empty unless that song is the one already playing, and none of
  /// the write sites saved artist or duration. Rather than leave every
  /// existing download blank, look the song up by its URL (or `num`, which the
  /// player's download button does save) and take the fields from there.
  Widget _resolvedDownload(
    DownloadsRecord download,
    Widget Function(String title, String artist, String cover, String duration)
        builder,
  ) {
    final complete = download.songName.isNotEmpty &&
        download.coverimage.isNotEmpty &&
        download.artist.isNotEmpty &&
        download.duration.isNotEmpty;
    final canLookUp = download.songUrl.isNotEmpty || download.hasNum();
    if (complete || !canLookUp) {
      return builder(
        download.songName.isNotEmpty ? download.songName : 'Untitled track',
        download.artist,
        download.coverimage,
        download.duration,
      );
    }
    return StreamBuilder<List<SongsRecord>>(
      stream: querySongsRecord(
        queryBuilder: (songs) => download.songUrl.isNotEmpty
            ? songs.where('songUrl', isEqualTo: download.songUrl)
            : songs.where('num', isEqualTo: download.num),
        singleRecord: true,
      ),
      builder: (context, snapshot) {
        final song = snapshot.data?.firstOrNull;
        String pick(String own, String? fromSong) =>
            own.isNotEmpty ? own : (fromSong ?? '');
        final title = pick(download.songName, song?.title);
        return builder(
          title.isNotEmpty ? title : 'Untitled track',
          pick(download.artist, song?.artist),
          pick(download.coverimage, song?.songCoverImage),
          pick(download.duration, song?.duration),
        );
      },
    );
  }

  /// CR: the three dots in Favourites and Downloads did nothing (empty
  /// onTap). They now open the same track-options sheet as the album page.
  /// A download row stores no song reference, only `songUrl` / `num`, so the
  /// song is looked up first.
  Widget _moreButton(
    BuildContext context, {
    DocumentReference? song,
    DownloadsRecord? download,
  }) =>
      InkWell(
        splashColor: Colors.transparent,
        focusColor: Colors.transparent,
        hoverColor: Colors.transparent,
        highlightColor: Colors.transparent,
        onTap: () async {
          var songRef = song;
          if (songRef == null && download != null) {
            if (download.songUrl.isEmpty && !download.hasNum()) return;
            final found = await querySongsRecordOnce(
              queryBuilder: (songs) => download.songUrl.isNotEmpty
                  ? songs.where('songUrl', isEqualTo: download.songUrl)
                  : songs.where('num', isEqualTo: download.num),
              singleRecord: true,
            );
            songRef = found.firstOrNull?.reference;
          }
          if (songRef == null || !context.mounted) return;
          await showModalBottomSheet(
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            context: context,
            builder: (context) => Padding(
              padding: MediaQuery.viewInsetsOf(context),
              child: AlbumsongoptionsWidget(song: songRef),
            ),
          );
        },
        child: Padding(
          // Wider hit area: a 14pt icon with 10pt padding was hard to hit.
          padding: EdgeInsetsDirectional.fromSTEB(14.0, 14.0, 4.0, 14.0),
          child: Icon(
            Icons.more_horiz,
            color: Color(0xFFD9D9D9),
            size: 14.0,
          ),
        ),
      );

  Widget _emptyState(BuildContext context, String message) => Column(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Padding(
            padding: EdgeInsetsDirectional.fromSTEB(0.0, 0.0, 0.0, 200.0),
            child: Text(
              message,
              style: _manrope(
                context,
                size: 14.0,
                weight: FontWeight.w600,
                color: Color(0xFF5E5E5E),
              ),
            ),
          ),
        ],
      );

  Widget _loader(BuildContext context) => Center(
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
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            color: FlutterFlowTheme.of(context).secondaryBackground,
            image: kPageBackgroundImage,
          ),
          child: Stack(
            children: [
              Align(
                alignment: AlignmentDirectional(0.0, 0.0),
                child: Padding(
                  padding:
                      // CR: 24pt page gutters (16 sat too close to the screen
                      // edge), and the logo starts below the status bar
                      // instead of under it.
                      EdgeInsetsDirectional.fromSTEB(
                          24.0,
                          MediaQuery.paddingOf(context).top + 16.0,
                          24.0,
                          0.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.max,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Align(
                        alignment: AlignmentDirectional(1.0, 0.0),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8.0),
                          child: Image.asset(
                            'assets/images/Objectl.png',
                            width: 173.0,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(
                            0.0, 16.0, 0.0, 12.0),
                        child: Align(
                          alignment: AlignmentDirectional(-1.0, 0.0),
                          // CR: the mockup title is smaller and light, not
                          // the 32 / w800 it was.
                          child: Text(
                            'Library',
                            style: FlutterFlowTheme.of(context)
                                .headlineLarge
                                .override(
                                  fontSize: 26.0,
                                  fontWeight: FontWeight.w400,
                                  letterSpacing: -0.3,
                                  fontStyle: FlutterFlowTheme.of(context)
                                      .headlineLarge
                                      .fontStyle,
                                ),
                          ),
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.max,
                        children: [
                          _tabCard(
                            context,
                            index: 0,
                            icon: FFIcons.kmmmmmmmmmmmmm,
                            iconSize: _tabIconSize,
                            label: 'Playlists',
                          ),
                          _tabCard(
                            context,
                            index: 1,
                            icon: Icons.favorite,
                            iconSize: _tabIconSize,
                            label: 'Favourites',
                          ),
                          _tabCard(
                            context,
                            index: 2,
                            // Mockup: arrow down into a tray.
                            icon: Icons.save_alt_rounded,
                            iconSize: _tabIconSize,
                            label: 'Downloads',
                          ),
                          // Fixed gap between fixed-width tiles, so every
                          // gap is identical.
                        ].divide(SizedBox(width: 14.0)),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            Align(
                              alignment: Alignment(-1.0, 0),
                              child: TabBar(
                                isScrollable: true,
                                labelColor: Colors.transparent,
                                unselectedLabelColor: Colors.transparent,
                                labelStyle: FlutterFlowTheme.of(context)
                                    .bodyLarge
                                    .override(
                                      font: GoogleFonts.manrope(
                                        fontWeight: FontWeight.w600,
                                        fontStyle: FlutterFlowTheme.of(context)
                                            .bodyLarge
                                            .fontStyle,
                                      ),
                                      letterSpacing: 0.0,
                                      fontWeight: FontWeight.w600,
                                      fontStyle: FlutterFlowTheme.of(context)
                                          .bodyLarge
                                          .fontStyle,
                                    ),
                                unselectedLabelStyle:
                                    FlutterFlowTheme.of(context)
                                        .bodyLarge
                                        .override(
                                          font: GoogleFonts.manrope(
                                            fontWeight: FontWeight.normal,
                                            fontStyle:
                                                FlutterFlowTheme.of(context)
                                                    .bodyLarge
                                                    .fontStyle,
                                          ),
                                          letterSpacing: 0.0,
                                          fontWeight: FontWeight.normal,
                                          fontStyle:
                                              FlutterFlowTheme.of(context)
                                                  .bodyLarge
                                                  .fontStyle,
                                        ),
                                indicatorColor: Colors.transparent,
                                tabs: [
                                  Tab(
                                    text: 'j',
                                  ),
                                  Tab(
                                    text: 'l',
                                  ),
                                  Tab(
                                    text: 'i',
                                    iconMargin: EdgeInsetsDirectional.fromSTEB(
                                        0.0, 4.0, 0.0, 8.0),
                                  ),
                                ],
                                controller: _model.tabBarController,
                                onTap: (i) async {
                                  [() async {}, () async {}, () async {}][i]();
                                },
                              ),
                            ),
                            Expanded(
                              child: TabBarView(
                                controller: _model.tabBarController,
                                children: [
                                  FutureBuilder<int>(
                                    future: queryPlaylistsRecordCount(
                                      queryBuilder: (playlistsRecord) =>
                                          playlistsRecord.where(
                                        'user',
                                        isEqualTo: currentUserReference,
                                      ),
                                    ),
                                    builder: (context, snapshot) {
                                      // Customize what your widget looks like when it's loading.
                                      if (!snapshot.hasData) {
                                        return _loader(context);
                                      }
                                      int conditionalBuilderCount =
                                          snapshot.data!;

                                      return Builder(
                                        builder: (context) {
                                          if (conditionalBuilderCount >= 1) {
                                            return Padding(
                                              padding: EdgeInsetsDirectional
                                                  .fromSTEB(
                                                      0.0, 0.0, 0.0, 90.0),
                                              child: StreamBuilder<
                                                  List<PlaylistsRecord>>(
                                                stream: queryPlaylistsRecord(
                                                  queryBuilder:
                                                      (playlistsRecord) =>
                                                          playlistsRecord.where(
                                                    'user',
                                                    isEqualTo:
                                                        currentUserReference,
                                                  ),
                                                ),
                                                builder: (context, snapshot) {
                                                  // Customize what your widget looks like when it's loading.
                                                  if (!snapshot.hasData) {
                                                    return _loader(context);
                                                  }
                                                  List<PlaylistsRecord>
                                                      listViewPlaylistsRecordList =
                                                      snapshot.data!;

                                                  return ListView.separated(
                                                    padding:
                                                        EdgeInsets.fromLTRB(
                                                      0,
                                                      0,
                                                      0,
                                                      16.0,
                                                    ),
                                                    scrollDirection:
                                                        Axis.vertical,
                                                    itemCount:
                                                        listViewPlaylistsRecordList
                                                            .length,
                                                    separatorBuilder: (_, __) =>
                                                        SizedBox(height: 16.0),
                                                    itemBuilder: (context,
                                                        listViewIndex) {
                                                      final listViewPlaylistsRecord =
                                                          listViewPlaylistsRecordList[
                                                              listViewIndex];
                                                      return InkWell(
                                                        splashColor:
                                                            Colors.transparent,
                                                        focusColor:
                                                            Colors.transparent,
                                                        hoverColor:
                                                            Colors.transparent,
                                                        highlightColor:
                                                            Colors.transparent,
                                                        onTap: () async {
                                                          context.pushNamed(
                                                            PlaylistsWidget
                                                                .routeName,
                                                            queryParameters: {
                                                              'playlist':
                                                                  serializeParam(
                                                                listViewPlaylistsRecord
                                                                    .reference,
                                                                ParamType
                                                                    .DocumentReference,
                                                              ),
                                                            }.withoutNulls,
                                                          );
                                                        },
                                                        child: Row(
                                                          mainAxisSize:
                                                              MainAxisSize.max,
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .start,
                                                          children: [
                                                            Container(
                                                              width: 48.0,
                                                              height: 48.0,
                                                              decoration:
                                                                  BoxDecoration(
                                                                color: Color(
                                                                    0xFF0B0B0B),
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            6.0),
                                                                border:
                                                                    Border.all(
                                                                  color: Color(
                                                                      0xFFAC8EB9),
                                                                ),
                                                              ),
                                                              alignment:
                                                                  AlignmentDirectional(
                                                                      0.0, 0.0),
                                                              child: Icon(
                                                                FFIcons
                                                                    .kmmmmmmmmmmmmm,
                                                                color: Color(
                                                                    0xFFC3A0C5),
                                                                size: 29.0,
                                                              ),
                                                            ),
                                                            Expanded(
                                                              child: Column(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .min,
                                                                crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .start,
                                                                children: [
                                                                  Text(
                                                                    listViewPlaylistsRecord
                                                                        .playlistName,
                                                                    textAlign:
                                                                        TextAlign
                                                                            .start,
                                                                    maxLines: 1,
                                                                    overflow:
                                                                        TextOverflow
                                                                            .ellipsis,
                                                                    style:
                                                                        _manrope(
                                                                      context,
                                                                      size:
                                                                          13.0,
                                                                      weight: FontWeight
                                                                          .w800,
                                                                      color: Colors
                                                                          .white,
                                                                    ),
                                                                  ),
                                                                  Text(
                                                                    '${listViewPlaylistsRecord.songs.length} songs',
                                                                    style:
                                                                        _manrope(
                                                                      context,
                                                                      size:
                                                                          11.0,
                                                                      weight: FontWeight
                                                                          .w300,
                                                                      color:
                                                                          _lavender,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          ].divide(SizedBox(
                                                              width: 14.0)),
                                                        ),
                                                      );
                                                    },
                                                  );
                                                },
                                              ),
                                            );
                                          } else {
                                            return _emptyState(
                                                context, 'No playlists yet');
                                          }
                                        },
                                      );
                                    },
                                  ),
                                  FutureBuilder<int>(
                                    future: querySongsRecordCount(
                                      queryBuilder: (songsRecord) =>
                                          songsRecord.where(
                                        'liked_by',
                                        arrayContains: currentUserReference,
                                      ),
                                    ),
                                    builder: (context, snapshot) {
                                      // Customize what your widget looks like when it's loading.
                                      if (!snapshot.hasData) {
                                        return _loader(context);
                                      }
                                      int conditionalBuilderCount =
                                          snapshot.data!;

                                      return Builder(
                                        builder: (context) {
                                          if (conditionalBuilderCount >= 1) {
                                            return Padding(
                                              padding: EdgeInsetsDirectional
                                                  .fromSTEB(
                                                      0.0, 0.0, 0.0, 90.0),
                                              child: Column(
                                                mainAxisSize: MainAxisSize.max,
                                                children: [
                                                  Padding(
                                                    padding:
                                                        EdgeInsetsDirectional
                                                            .fromSTEB(0.0, 0.0,
                                                                0.0, 24.0),
                                                    child: Row(
                                                      mainAxisSize:
                                                          MainAxisSize.max,
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .start,
                                                      children: [
                                                        _actionPill(
                                                          context,
                                                          icon:
                                                              _playOutlineIcon(),
                                                          label: 'Play all',
                                                          onTap: () async {
                                                            FFAppState()
                                                                    .isPlaying =
                                                                true;
                                                            FFAppState()
                                                                    .isSongPlaying =
                                                                true;
                                                            safeSetState(() {});
                                                            await showModalBottomSheet(
                                                              isScrollControlled:
                                                                  true,
                                                              backgroundColor:
                                                                  Colors
                                                                      .transparent,
                                                              context: context,
                                                              builder:
                                                                  (context) {
                                                                return GestureDetector(
                                                                  onTap: () {
                                                                    FocusScope.of(
                                                                            context)
                                                                        .unfocus();
                                                                    FocusManager
                                                                        .instance
                                                                        .primaryFocus
                                                                        ?.unfocus();
                                                                  },
                                                                  child:
                                                                      Padding(
                                                                    padding: MediaQuery
                                                                        .viewInsetsOf(
                                                                            context),
                                                                    child:
                                                                        AudioplayerWidget(),
                                                                  ),
                                                                );
                                                              },
                                                            ).then((value) =>
                                                                safeSetState(
                                                                    () {}));
                                                          },
                                                        ),
                                                        _actionPill(
                                                          context,
                                                          icon: Icon(
                                                            Icons
                                                                .file_download_outlined,
                                                            color: _accentPink,
                                                            size: 18.0,
                                                          ),
                                                          label: 'All',
                                                          onTap: () =>
                                                              _downloadAllFavourites(
                                                                  context),
                                                        ),
                                                      ].divide(SizedBox(
                                                          width: 10.0)),
                                                    ),
                                                  ),
                                                  Expanded(
                                                    child: StreamBuilder<
                                                        List<SongsRecord>>(
                                                      stream: querySongsRecord(
                                                        queryBuilder:
                                                            (songsRecord) =>
                                                                songsRecord
                                                                    .where(
                                                          'liked_by',
                                                          arrayContains:
                                                              currentUserReference,
                                                        ),
                                                        limit: 50,
                                                      ),
                                                      builder:
                                                          (context, snapshot) {
                                                        // Customize what your widget looks like when it's loading.
                                                        if (!snapshot.hasData) {
                                                          return _loader(
                                                              context);
                                                        }
                                                        List<SongsRecord>
                                                            listViewSongsRecordList =
                                                            snapshot.data!;

                                                        return ListView
                                                            .separated(
                                                          padding: EdgeInsets
                                                              .fromLTRB(
                                                            0,
                                                            0,
                                                            0,
                                                            16.0,
                                                          ),
                                                          scrollDirection:
                                                              Axis.vertical,
                                                          itemCount:
                                                              listViewSongsRecordList
                                                                  .length,
                                                          separatorBuilder: (_,
                                                                  __) =>
                                                              SizedBox(
                                                                  height: 16.0),
                                                          itemBuilder: (context,
                                                              listViewIndex) {
                                                            final listViewSongsRecord =
                                                                listViewSongsRecordList[
                                                                    listViewIndex];
                                                            return InkWell(
                                                              splashColor: Colors
                                                                  .transparent,
                                                              focusColor: Colors
                                                                  .transparent,
                                                              hoverColor: Colors
                                                                  .transparent,
                                                              highlightColor:
                                                                  Colors
                                                                      .transparent,
                                                              onTap: () async {
                                                                FFAppState()
                                                                        .isPlaying =
                                                                    true;
                                                                FFAppState()
                                                                        .isSongPlaying =
                                                                    true;
                                                                FFAppState()
                                                                        .songnum =
                                                                    listViewIndex;
                                                                safeSetState(
                                                                    () {});
                                                                await showModalBottomSheet(
                                                                  isScrollControlled:
                                                                      true,
                                                                  backgroundColor:
                                                                      Colors
                                                                          .transparent,
                                                                  context:
                                                                      context,
                                                                  builder:
                                                                      (context) {
                                                                    return GestureDetector(
                                                                      onTap:
                                                                          () {
                                                                        FocusScope.of(context)
                                                                            .unfocus();
                                                                        FocusManager
                                                                            .instance
                                                                            .primaryFocus
                                                                            ?.unfocus();
                                                                      },
                                                                      child:
                                                                          Padding(
                                                                        padding:
                                                                            MediaQuery.viewInsetsOf(context),
                                                                        child:
                                                                            SecondaudioplayerWidget(
                                                                          songs:
                                                                              (currentUserDocument?.favsongs.toList() ?? []),
                                                                        ),
                                                                      ),
                                                                    );
                                                                  },
                                                                ).then((value) =>
                                                                    safeSetState(
                                                                        () {}));
                                                              },
                                                              child: Row(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .max,
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .start,
                                                                children: [
                                                                  Container(
                                                                    width: 53.0,
                                                                    height:
                                                                        53.0,
                                                                    decoration:
                                                                        BoxDecoration(
                                                                      borderRadius:
                                                                          BorderRadius.circular(
                                                                              6.0),
                                                                      border:
                                                                          Border
                                                                              .all(
                                                                        color: Color(
                                                                            0xFF979797),
                                                                      ),
                                                                    ),
                                                                    child:
                                                                        ClipRRect(
                                                                      borderRadius:
                                                                          BorderRadius.circular(
                                                                              5.0),
                                                                      child:
                                                                          NetImage(
                                                                        listViewSongsRecord
                                                                            .songCoverImage,
                                                                        width:
                                                                            53.0,
                                                                        height:
                                                                            53.0,
                                                                        fit: BoxFit
                                                                            .cover,
                                                                      ),
                                                                    ),
                                                                  ),
                                                                  Expanded(
                                                                    child:
                                                                        Column(
                                                                      mainAxisSize:
                                                                          MainAxisSize
                                                                              .min,
                                                                      crossAxisAlignment:
                                                                          CrossAxisAlignment
                                                                              .start,
                                                                      children:
                                                                          [
                                                                        Text(
                                                                          listViewSongsRecord
                                                                              .title,
                                                                          textAlign:
                                                                              TextAlign.start,
                                                                          maxLines:
                                                                              1,
                                                                          overflow:
                                                                              TextOverflow.ellipsis,
                                                                          style:
                                                                              _manrope(
                                                                            context,
                                                                            size:
                                                                                15.0,
                                                                            weight:
                                                                                FontWeight.w800,
                                                                            color:
                                                                                Colors.white,
                                                                          ),
                                                                        ),
                                                                        Text(
                                                                          listViewSongsRecord
                                                                              .artist,
                                                                          maxLines:
                                                                              1,
                                                                          overflow:
                                                                              TextOverflow.ellipsis,
                                                                          style:
                                                                              _manrope(
                                                                            context,
                                                                            size:
                                                                                12.5,
                                                                            weight:
                                                                                FontWeight.w300,
                                                                            color:
                                                                                _lavender,
                                                                          ),
                                                                        ),
                                                                        Text(
                                                                          listViewSongsRecord
                                                                              .duration,
                                                                          style:
                                                                              _manrope(
                                                                            context,
                                                                            size:
                                                                                10.0,
                                                                            weight:
                                                                                FontWeight.w300,
                                                                            color:
                                                                                Color(0x99FFFFFF),
                                                                          ),
                                                                        ),
                                                                      ].divide(SizedBox(
                                                                              height: 2.0)),
                                                                    ),
                                                                  ),
                                                                  _moreButton(
                                                                    context,
                                                                    song: listViewSongsRecord
                                                                        .reference,
                                                                  ),
                                                                ].divide(SizedBox(
                                                                    width:
                                                                        14.0)),
                                                              ),
                                                            );
                                                          },
                                                        );
                                                      },
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            );
                                          } else {
                                            return _emptyState(
                                                context, 'No likes yet');
                                          }
                                        },
                                      );
                                    },
                                  ),
                                  FutureBuilder<int>(
                                    future: queryDownloadsRecordCount(
                                      queryBuilder: (downloadsRecord) =>
                                          downloadsRecord.where(
                                        'user',
                                        isEqualTo: currentUserReference,
                                      ),
                                    ),
                                    builder: (context, snapshot) {
                                      // Customize what your widget looks like when it's loading.
                                      if (!snapshot.hasData) {
                                        return _loader(context);
                                      }
                                      int conditionalBuilderCount =
                                          snapshot.data!;

                                      return Builder(
                                        builder: (context) {
                                          if (conditionalBuilderCount >= 1) {
                                            return Padding(
                                              padding: EdgeInsetsDirectional
                                                  .fromSTEB(
                                                      0.0, 0.0, 0.0, 90.0),
                                              child: Column(
                                                mainAxisSize: MainAxisSize.max,
                                                children: [
                                                  Padding(
                                                    padding:
                                                        EdgeInsetsDirectional
                                                            .fromSTEB(0.0, 0.0,
                                                                0.0, 24.0),
                                                    child: Row(
                                                      mainAxisSize:
                                                          MainAxisSize.max,
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .start,
                                                      children: [
                                                        // CR: Downloads shows one
                                                        // button only - there is
                                                        // nothing left to download
                                                        // here, so "All" is gone.
                                                        _actionPill(
                                                          context,
                                                          icon:
                                                              _playOutlineIcon(),
                                                          label: 'Play all',
                                                          onTap: () async {
                                                            FFAppState()
                                                                    .isPlaying =
                                                                true;
                                                            FFAppState()
                                                                    .isSongPlaying =
                                                                true;
                                                            safeSetState(() {});
                                                            await showModalBottomSheet(
                                                              isScrollControlled:
                                                                  true,
                                                              backgroundColor:
                                                                  Colors
                                                                      .transparent,
                                                              context: context,
                                                              builder:
                                                                  (context) {
                                                                return GestureDetector(
                                                                  onTap: () {
                                                                    FocusScope.of(
                                                                            context)
                                                                        .unfocus();
                                                                    FocusManager
                                                                        .instance
                                                                        .primaryFocus
                                                                        ?.unfocus();
                                                                  },
                                                                  child:
                                                                      Padding(
                                                                    padding: MediaQuery
                                                                        .viewInsetsOf(
                                                                            context),
                                                                    child:
                                                                        AudioplayerWidget(),
                                                                  ),
                                                                );
                                                              },
                                                            ).then((value) =>
                                                                safeSetState(
                                                                    () {}));
                                                          },
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  Expanded(
                                                    child: StreamBuilder<
                                                        List<DownloadsRecord>>(
                                                      stream:
                                                          queryDownloadsRecord(
                                                        queryBuilder:
                                                            (downloadsRecord) =>
                                                                downloadsRecord
                                                                    .where(
                                                          'user',
                                                          isEqualTo:
                                                              currentUserReference,
                                                        ),
                                                      ),
                                                      builder:
                                                          (context, snapshot) {
                                                        // Customize what your widget looks like when it's loading.
                                                        if (!snapshot.hasData) {
                                                          return _loader(
                                                              context);
                                                        }
                                                        List<DownloadsRecord>
                                                            listViewDownloadsRecordList =
                                                            snapshot.data!;

                                                        return ListView
                                                            .separated(
                                                          padding: EdgeInsets
                                                              .fromLTRB(
                                                            0,
                                                            0,
                                                            0,
                                                            16.0,
                                                          ),
                                                          scrollDirection:
                                                              Axis.vertical,
                                                          itemCount:
                                                              listViewDownloadsRecordList
                                                                  .length,
                                                          separatorBuilder: (_,
                                                                  __) =>
                                                              SizedBox(
                                                                  height: 16.0),
                                                          itemBuilder: (context,
                                                              listViewIndex) {
                                                            final listViewDownloadsRecord =
                                                                listViewDownloadsRecordList[
                                                                    listViewIndex];
                                                            return InkWell(
                                                              splashColor: Colors
                                                                  .transparent,
                                                              focusColor: Colors
                                                                  .transparent,
                                                              hoverColor: Colors
                                                                  .transparent,
                                                              highlightColor:
                                                                  Colors
                                                                      .transparent,
                                                              onTap: () async {
                                                                FFAppState()
                                                                        .title =
                                                                    listViewDownloadsRecord
                                                                        .songName;
                                                                FFAppState()
                                                                        .songurl =
                                                                    listViewDownloadsRecord
                                                                        .songUrl;
                                                                FFAppState()
                                                                        .coverImage =
                                                                    listViewDownloadsRecord
                                                                        .songImage;
                                                                FFAppState()
                                                                        .isPlaying =
                                                                    true;
                                                                FFAppState()
                                                                        .PosterImage =
                                                                    listViewDownloadsRecord
                                                                        .coverimage;
                                                                FFAppState()
                                                                        .isSongPlaying =
                                                                    true;
                                                                FFAppState()
                                                                        .songnum =
                                                                    listViewDownloadsRecord
                                                                        .num;
                                                                safeSetState(
                                                                    () {});
                                                                await showModalBottomSheet(
                                                                  isScrollControlled:
                                                                      true,
                                                                  backgroundColor:
                                                                      Colors
                                                                          .transparent,
                                                                  // Swipe-down to dismiss, like every
                                                                  // other tab (was enableDrag: false).
                                                                  context:
                                                                      context,
                                                                  builder:
                                                                      (context) {
                                                                    return GestureDetector(
                                                                      onTap:
                                                                          () {
                                                                        FocusScope.of(context)
                                                                            .unfocus();
                                                                        FocusManager
                                                                            .instance
                                                                            .primaryFocus
                                                                            ?.unfocus();
                                                                      },
                                                                      child:
                                                                          Padding(
                                                                        padding:
                                                                            MediaQuery.viewInsetsOf(context),
                                                                        child:
                                                                            AudioplayerWidget(),
                                                                      ),
                                                                    );
                                                                  },
                                                                ).then((value) =>
                                                                    safeSetState(
                                                                        () {}));
                                                              },
                                                              child:
                                                                  _resolvedDownload(
                                                                listViewDownloadsRecord,
                                                                (title, artist,
                                                                        cover,
                                                                        duration) =>
                                                                    Row(
                                                                  children: [
                                                                    Container(
                                                                      width:
                                                                          53.0,
                                                                      height:
                                                                          53.0,
                                                                      decoration:
                                                                          BoxDecoration(
                                                                        borderRadius:
                                                                            BorderRadius.circular(6.0),
                                                                        border: Border.all(
                                                                            color:
                                                                                _pillBorder),
                                                                      ),
                                                                      child:
                                                                          ClipRRect(
                                                                        borderRadius:
                                                                            BorderRadius.circular(5.0),
                                                                        child:
                                                                            NetImage(
                                                                          cover,
                                                                          width:
                                                                              53.0,
                                                                          height:
                                                                              53.0,
                                                                          fit: BoxFit
                                                                              .cover,
                                                                        ),
                                                                      ),
                                                                    ),
                                                                    Expanded(
                                                                      child:
                                                                          Column(
                                                                        mainAxisSize:
                                                                            MainAxisSize.min,
                                                                        crossAxisAlignment:
                                                                            CrossAxisAlignment.start,
                                                                        children: [
                                                                          Text(
                                                                            title,
                                                                            maxLines:
                                                                                1,
                                                                            overflow:
                                                                                TextOverflow.ellipsis,
                                                                            style:
                                                                                _manrope(
                                                                              context,
                                                                              size: 15.0,
                                                                              weight: FontWeight.w800,
                                                                              color: Colors.white,
                                                                            ),
                                                                          ),
                                                                          if (artist
                                                                              .isNotEmpty)
                                                                            Text(
                                                                              artist,
                                                                              maxLines: 1,
                                                                              overflow: TextOverflow.ellipsis,
                                                                              style: _manrope(
                                                                                context,
                                                                                size: 12.5,
                                                                                weight: FontWeight.w300,
                                                                                color: _lavender,
                                                                              ),
                                                                            ),
                                                                          Row(
                                                                            mainAxisSize:
                                                                                MainAxisSize.min,
                                                                            children:
                                                                                [
                                                                              Icon(
                                                                                Icons.arrow_circle_down,
                                                                                color: _lavender,
                                                                                size: 12.0,
                                                                              ),
                                                                              Text(
                                                                                duration,
                                                                                style: _manrope(
                                                                                  context,
                                                                                  size: 10.0,
                                                                                  weight: FontWeight.w300,
                                                                                  color: Color(0x99FFFFFF),
                                                                                ),
                                                                              ),
                                                                            ].divide(SizedBox(width: 5.0)),
                                                                          ),
                                                                        ].divide(SizedBox(
                                                                            height:
                                                                                2.0)),
                                                                      ),
                                                                    ),
                                                                    _moreButton(
                                                                      context,
                                                                      download:
                                                                          listViewDownloadsRecord,
                                                                    ),
                                                                  ].divide(SizedBox(
                                                                      width:
                                                                          14.0)),
                                                                ),
                                                              ),
                                                            );
                                                          },
                                                        );
                                                      },
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            );
                                          } else {
                                            return _emptyState(
                                                context, 'No Downloads yet');
                                          }
                                        },
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Align(
                alignment: AlignmentDirectional(0.0, 1.0),
                child: wrapWithModel(
                  model: _model.navModel,
                  updateCallback: () => safeSetState(() {}),
                  child: NavWidget(
                    pageindex: 5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
