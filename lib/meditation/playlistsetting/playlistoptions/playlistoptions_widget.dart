// "Playlist options" and "Playlist reorder" sheets (Figma: Playlist options,
// Playlist reorder). Hand-written; there is no FlutterFlow model behind these.
//
// CR round 2: neither sheet existed in the build. The playlist page had no
// options entry point at all.

import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const _kLavender = Color(0xFFC39FC2);
const _kHairline = Color(0xFF2A2A2A);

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
        );

/// The cube artwork every playlist uses, with the lavender outline.
Widget _playlistArt(double size) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Color(0xFF0A0A0A),
        border: Border.all(color: _kLavender, width: 1.0),
      ),
      child: Image.asset('assets/images/playlists.png', fit: BoxFit.cover),
    );

/// Rounded-top black sheet with the grab handle, as both mockups draw it.
Widget _sheetFrame({required Widget child}) => Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.vertical(top: Radius.circular(40.0)),
        border: Border(top: BorderSide(color: Color(0xFF3A3A3A))),
        boxShadow: [
          BoxShadow(
            blurRadius: 40.0,
            color: Color(0x33C39FC2),
            offset: Offset(0.0, -8.0),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: EdgeInsets.only(top: 10.0),
              width: 53.0,
              height: 8.0,
              decoration: BoxDecoration(
                color: Color(0xFF2E2E2E),
                borderRadius: BorderRadius.circular(4.0),
              ),
            ),
            child,
          ],
        ),
      ),
    );

/// Opens "Playlist options" for [playlist]. [onDeleted] runs after the
/// playlist is deleted, so the page showing it can close.
Future<void> showPlaylistOptions(
  BuildContext context,
  PlaylistsRecord playlist, {
  VoidCallback? onDeleted,
}) =>
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Color(0xB3000000),
      builder: (_) =>
          PlaylistOptionsSheet(playlist: playlist, onDeleted: onDeleted),
    );

class PlaylistOptionsSheet extends StatelessWidget {
  const PlaylistOptionsSheet({
    super.key,
    required this.playlist,
    this.onDeleted,
  });

  final PlaylistsRecord playlist;
  final VoidCallback? onDeleted;

  Widget _item(
    BuildContext context, {
    required Widget icon,
    required String label,
    required VoidCallback onTap,
  }) =>
      InkWell(
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        onTap: onTap,
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(43.0, 8.0, 24.0, 8.0),
          child: Row(
            children: [
              SizedBox(width: 22.0, child: Center(child: icon)),
              SizedBox(width: 12.0),
              Text(label, style: _manrope(context, size: 18.0)),
            ],
          ),
        ),
      );

  void _toast(BuildContext context, String message) =>
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: TextStyle(color: FlutterFlowTheme.of(context).primaryText),
          ),
          backgroundColor: FlutterFlowTheme.of(context).secondary,
        ),
      );

  Future<void> _changeOrder(BuildContext context) async {
    // This sheet's context dies with the pop; open the next sheet from the
    // navigator's overlay, which outlives it.
    final host = Navigator.of(context).overlay!.context;
    Navigator.pop(context);
    await showModalBottomSheet(
      context: host,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Color(0xB3000000),
      builder: (_) => PlaylistReorderSheet(playlist: playlist),
    );
  }

  /// Deletes this user's downloads of the playlist's songs. A download stores
  /// the song's `num` and `songUrl`, not its reference, so match on those.
  Future<void> _removeDownloads(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final theme = FlutterFlowTheme.of(context);
    Navigator.pop(context);
    try {
      final songs = await Future.wait(
          playlist.songs.map((ref) => SongsRecord.getDocumentOnce(ref)));
      final nums = {...playlist.songsnum, ...songs.map((s) => s.num)};
      final urls = songs.map((s) => s.songUrl).where((u) => u.isNotEmpty);
      final urlSet = urls.toSet();
      final downloads = await queryDownloadsRecordOnce(
        queryBuilder: (q) => q.where('user', isEqualTo: currentUserReference),
      );
      final matches = downloads.where((d) =>
          (d.hasNum() && nums.contains(d.num)) || urlSet.contains(d.songUrl));
      for (final d in matches) {
        await d.reference.delete();
      }
      messenger.showSnackBar(SnackBar(
        content: Text(
          matches.isEmpty
              ? 'Nothing from this playlist is downloaded'
              : 'Downloads removed',
          style: TextStyle(color: theme.primaryText),
        ),
        backgroundColor: theme.secondary,
      ));
    } catch (_) {
      messenger.showSnackBar(SnackBar(
        content: Text(
          'Could not remove downloads. Please try again.',
          style: TextStyle(color: theme.primaryText),
        ),
        backgroundColor: theme.secondary,
      ));
    }
  }

  Future<void> _deletePlaylist(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Color(0xFF0F0F0F),
        title: Text('Delete playlist?',
            style: _manrope(dialogContext, size: 18.0, weight: FontWeight.w700)),
        content: Text(
          '“${playlist.playlistName}” will be removed.',
          style: _manrope(dialogContext, size: 14.0, color: _kLavender),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text('Cancel', style: _manrope(dialogContext, size: 14.0)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text('Delete',
                style: _manrope(dialogContext,
                    size: 14.0,
                    weight: FontWeight.w700,
                    color: FlutterFlowTheme.of(dialogContext).primary)),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await playlist.reference.delete();
      if (!context.mounted) return;
      Navigator.pop(context);
      onDeleted?.call();
    } catch (_) {
      if (context.mounted) {
        _toast(context, 'Could not delete the playlist. Please try again.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final pink = FlutterFlowTheme.of(context).primary;
    return _sheetFrame(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsetsDirectional.fromSTEB(48.0, 20.0, 24.0, 20.0),
            child: Row(
              children: [
                _playlistArt(53.0),
                SizedBox(width: 9.0),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        playlist.playlistName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _manrope(context,
                            size: 17.0, weight: FontWeight.w800),
                      ),
                      Text(
                        'Chew Lay',
                        style: _manrope(context,
                            size: 15.0,
                            weight: FontWeight.w300,
                            color: _kLavender),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(height: 1.0, color: _kHairline),
          SizedBox(height: 28.0),
          _item(
            context,
            icon: Icon(Icons.edit_rounded, color: pink, size: 22.0),
            label: 'Change order',
            onTap: () => _changeOrder(context),
          ),
          SizedBox(height: 12.0),
          _item(
            context,
            icon: Icon(Icons.download_rounded, color: pink, size: 24.0),
            label: 'Remove download',
            onTap: () => _removeDownloads(context),
          ),
          SizedBox(height: 12.0),
          _item(
            context,
            icon: Icon(Icons.remove_circle_outline_rounded,
                color: pink, size: 23.0),
            label: 'Delete playlist',
            onTap: () => _deletePlaylist(context),
          ),
          SizedBox(height: 32.0),
        ],
      ),
    );
  }
}

/// "Playlist reorder": rename the playlist, drag tracks into a new order, or
/// take tracks out. Changes are saved when the sheet closes.
class PlaylistReorderSheet extends StatefulWidget {
  const PlaylistReorderSheet({super.key, required this.playlist});

  final PlaylistsRecord playlist;

  @override
  State<PlaylistReorderSheet> createState() => _PlaylistReorderSheetState();
}

class _PlaylistReorderSheetState extends State<PlaylistReorderSheet> {
  late final TextEditingController _name =
      TextEditingController(text: widget.playlist.playlistName);
  List<SongsRecord>? _songs;
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// Loads the tracks in the playlist's stored order (`songs`), not in the
  /// arbitrary order a `whereIn` query returns.
  Future<void> _load() async {
    final loaded = <SongsRecord>[];
    for (final ref in widget.playlist.songs) {
      try {
        loaded.add(await SongsRecord.getDocumentOnce(ref));
      } catch (_) {
        // A deleted song: leave it out; saving drops the dangling ref.
      }
    }
    if (mounted) setState(() => _songs = loaded);
  }

  @override
  void dispose() {
    _save();
    _name.dispose();
    super.dispose();
  }

  /// Writes the name, order and removals back. `songs` and `songsnum` are
  /// rewritten together so the two lists stay in step.
  void _save() {
    final songs = _songs;
    final name = _name.text.trim();
    final renamed = name.isNotEmpty && name != widget.playlist.playlistName;
    if (!renamed && (!_dirty || songs == null)) return;
    widget.playlist.reference.update({
      if (renamed) 'playlist_name': name,
      if (_dirty && songs != null) ...{
        'songs': songs.map((s) => s.reference).toList(),
        'songsnum': songs.map((s) => s.num).toList(),
      },
    }).catchError((_) {});
  }

  Widget _row(BuildContext context, int index, SongsRecord song) => Padding(
        key: ValueKey(song.reference.path),
        padding: EdgeInsetsDirectional.fromSTEB(34.0, 10.0, 28.0, 10.0),
        child: Row(
          children: [
            InkWell(
              splashColor: Colors.transparent,
              highlightColor: Colors.transparent,
              onTap: () => setState(() {
                _songs!.removeAt(index);
                _dirty = true;
              }),
              child: Icon(Icons.remove_circle_outline_rounded,
                  color: _kLavender, size: 26.0),
            ),
            SizedBox(width: 12.0),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(song.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _manrope(context,
                          size: 17.0, weight: FontWeight.w800)),
                  if (song.artist.isNotEmpty)
                    Text(song.artist,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _manrope(context,
                            size: 15.0,
                            weight: FontWeight.w300,
                            color: _kLavender)),
                ],
              ),
            ),
            ReorderableDragStartListener(
              index: index,
              child: Padding(
                padding: EdgeInsetsDirectional.fromSTEB(12.0, 8.0, 0.0, 8.0),
                child: Icon(Icons.menu_rounded, color: Colors.white, size: 28.0),
              ),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final songs = _songs;
    return Padding(
      padding: MediaQuery.viewInsetsOf(context),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.92,
        ),
        child: _sheetFrame(
          child: Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 22.0),
                Center(child: _playlistArt(104.0)),
                SizedBox(height: 32.0),
                Center(
                  child: Text('Change name:',
                      style: _manrope(context,
                          size: 15.0,
                          weight: FontWeight.w300,
                          color: _kLavender)),
                ),
                Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(53.0, 0.0, 53.0, 0.0),
                  child: TextField(
                    controller: _name,
                    textAlign: TextAlign.center,
                    textCapitalization: TextCapitalization.sentences,
                    cursorColor: _kLavender,
                    style: _manrope(context,
                        size: 24.0, weight: FontWeight.w800),
                    decoration: InputDecoration(
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(vertical: 10.0),
                      enabledBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: Color(0xFF333333)),
                      ),
                      focusedBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: _kLavender),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding:
                      EdgeInsetsDirectional.fromSTEB(33.0, 40.0, 24.0, 10.0),
                  child: Text('Re-order playlist:',
                      style: _manrope(context,
                          size: 20.0, color: _kLavender)),
                ),
                Flexible(
                  child: songs == null
                      ? Padding(
                          padding: EdgeInsets.all(24.0),
                          child: Center(
                            child: CircularProgressIndicator(
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(_kLavender),
                            ),
                          ),
                        )
                      : ReorderableListView.builder(
                          shrinkWrap: true,
                          padding: EdgeInsets.only(bottom: 24.0),
                          buildDefaultDragHandles: false,
                          itemCount: songs.length,
                          onReorder: (oldIndex, newIndex) => setState(() {
                            if (newIndex > oldIndex) newIndex -= 1;
                            songs.insert(newIndex, songs.removeAt(oldIndex));
                            _dirty = true;
                          }),
                          itemBuilder: (context, i) =>
                              _row(context, i, songs[i]),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
