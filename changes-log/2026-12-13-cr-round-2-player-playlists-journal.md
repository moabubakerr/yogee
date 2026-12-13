# CR round 2: player, queue, playlists, journal

Second pass on the Yogee app CR after build 1.0.0+58. Measurements were read
off the mockup PNGs in `screenshots/` at 393pt width; the Figma file was not
reachable from this session (no file link in the repo).

## Root cause shared by three notes

Player logo "clashing with phone navigation", voice-note Meister logo "not
showing", and the queue header "should be moved down" were one bug. All three
screens are `showModalBottomSheet` children, and a bottom sheet wraps its child
in `MediaQuery.removePadding(removeTop: true)`. Inside it
`MediaQuery.paddingOf(context).top` is 0 and `SafeArea` does nothing, so every
"safe area + N" header was really "N" and sat under the status bar.

`lib/custom_code/safe_insets.dart` adds `screenTopInset(context)`, which reads
the view's own padding. Use it in any sheet; full pages can keep MediaQuery.

## Add to playlist from the player

The "Added to … playlist" dialog was opened with the add sheet's own context
right after `Navigator.pop`. Both add/create flows now take
`Navigator.of(context).overlay!.context` before popping. `createplaylist` also
read `_model.textController.text` inside the next sheet's builder, i.e. after
the controller was disposed; the name is captured first.

Playlists that already contain the song show a tick instead of +. Tapping the
tick removes the song (`arrayRemove` on `songs` and `songsnum`). That toggle
behaviour is a choice, not in the mockup; revert to a no-op tick if unwanted.

## Footer on player and queue

`NavWidget(embeddedInSheet: true)` hides the mini player (the sheet is the
player) and pops popup routes before `goNamed`, otherwise the tab opened under
the sheet. Popped routes stay mounted through their exit animation, so the
same context still resolves the router.

## Playlist options / reorder

New hand-written sheets in
`lib/meditation/playlistsetting/playlistoptions/playlistoptions_widget.dart`.
Reorder rewrites `songs` and `songsnum` together on close. Playback and the
playlist page used `whereIn`, which returns id order, so both now sort by
`songsnum`. `SecondaudioplayerWidget` passed the first song's `num` as
`initialIndex` (a list position); now 0.

Delete relies on `allow write: if true` on `playlists`; rules are OR'd, so the
`allow delete: if false` beside it does not block it. Failures show a snackbar.

## Smaller items

- Library Favourites/Downloads "⋯" had `onTap: () {}`; now open track options.
  Downloads store no song ref, so the song is looked up by `songUrl`/`num`.
- Player action buttons: flat 1px `0x40FFFFFF` outline instead of the dashboard
  gradient stroke; 44pt above them (was 28).
- Queue rebuilt to the "Que" mockup: select circles, not covers; title from the
  playing song's album (no playlist name exists in app state).
- Journal heading 25pt (was 30); + is a 16pt hairline circle (was 36pt, 2pt
  stroke, glow).
- REC card resized to the REC / Record mode mockups; contour texture drawn
  from `voicerecordingbackground.png`, cropped past its baked-in white halo.
- Track info: square cover, Manrope 26 title, lavender artist, 187x45 Play All.
  Track thumbnails left at 88pt (mockup ~71) because round 1 asked for larger.

## Font sizes re-measured

The Figma file holds only the Community screens, so these screens were sized
from the PNGs. Sizes come from cap height, with a known element as the ruler
(Que: 71pt cover; Track info / Player: 393pt width). Treat as ±1pt.

- Queue: now-playing title 22→19, artist 15→14; rows 20→19 / 15→14;
  "Now playing" 17→16; "Next in queue from…" 13→12.
- Track info: "Play All" label 17→20.
- Player: artist 14→15 (`music_player_widget.dart`).
- Journal heading, REC card, Create journal boxes already matched.

## Round-1 leftovers

- **Mediate button** ("icon is different – this is on all the pages"): both
  nav bars drew `SpinningAssetImage` (`assets/images/12.png`, a glowing ring).
  Every mockup shows a faceted pink crystal. Figma's "mediate buttonm" frame
  holds it only as a raster, and downloading it needs a shell, so
  `lib/custom_code/mediate_crystal.dart` paints it instead. To use the real
  asset later, export node `0:69`'s raw image from the Community file and swap
  `MediateCrystal` for an `Image.asset`. Login/signup still use `12.png` as
  decoration, untouched.
- **Dashboard spacing**: badge → tiles 52→76 (mockup ~78). The end spacer was
  a fixed 120 on top of the 90 bottom padding; it is now 120 only while the
  mini player shows, else 44.
- **Favourites "All"** pill had `onTap: () async {}`. It now writes every liked
  song to `downloads`, skipping songUrls the user already has, then snackbars
  the count.
