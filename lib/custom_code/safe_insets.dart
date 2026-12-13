// Screen insets that survive being inside a modal bottom sheet.
//
// Lives directly in lib/custom_code/ (not widgets/ or actions/) so a
// FlutterFlow export cannot regenerate it away.

import 'package:flutter/widgets.dart';

/// Height of the status bar / notch / Dynamic Island at the top of the screen.
///
/// Use this instead of `MediaQuery.paddingOf(context).top` (or `SafeArea`) in
/// anything shown with `showModalBottomSheet`: the sheet wraps its child in
/// `MediaQuery.removePadding(removeTop: true)`, so inside it the top padding
/// reads 0 and a "safe-area + N" header lands under the status bar. That is
/// why the full player's logo clashed with the status bar, the voice-note
/// player's Meister logo was hidden behind it, and the queue header sat too
/// high. The view's own padding is not touched by the sheet.
double screenTopInset(BuildContext context) =>
    MediaQueryData.fromView(View.of(context)).viewPadding.top;
