import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'courses_model.dart';
export 'courses_model.dart';

class CoursesWidget extends StatefulWidget {
  const CoursesWidget({super.key});

  @override
  State<CoursesWidget> createState() => _CoursesWidgetState();
}

class _CoursesWidgetState extends State<CoursesWidget> {
  late CoursesModel _model;

  // CR: copy from the mockup.
  static const _features = [
    'Thought provoking content',
    'Daily learning',
    '121 coaching',
    'Interactive sessions',
  ];

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => CoursesModel());

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.maybeDispose();

    super.dispose();
  }

  Widget _featureRow(BuildContext context, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // CR: lilac tick with a soft glow, as in the mockup.
        Icon(
          Icons.check_rounded,
          color: FlutterFlowTheme.of(context).primary,
          size: 26.0,
          shadows: const [
            Shadow(color: Color(0x99D4B8E8), blurRadius: 8.0),
          ],
        ),
        const SizedBox(width: 10.0),
        Flexible(
          child: Text(
            text,
            style: GoogleFonts.manrope(
              color: Colors.white,
              fontSize: 17.0,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // CR: darker, blurred backdrop. The sheet is full-screen so the dim covers
    // the whole page; tapping outside the card still dismisses it.
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Navigator.pop(context),
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8.0, sigmaY: 8.0),
          child: Container(
            width: double.infinity,
            height: MediaQuery.sizeOf(context).height,
            color: const Color(0x99000000),
            alignment: Alignment.center,
            child: GestureDetector(
              // Swallow taps on the card so they don't dismiss.
              onTap: () {},
              child: _buildCard(context),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCard(BuildContext context) {
    // CR: soft gradient outline (1px frame) and a near-opaque card.
    return Container(
      width: 310.0,
      padding: const EdgeInsets.all(1.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(17.0),
        gradient: const LinearGradient(
          colors: [Color(0x66FFFFFF), Color(0x14FFFFFF), Color(0x40D4B8E8)],
          stops: [0.0, 0.5, 1.0],
          begin: AlignmentDirectional(-1.0, -1.0),
          end: AlignmentDirectional(1.0, 1.0),
        ),
        boxShadow: const [
          BoxShadow(
            blurRadius: 30.0,
            color: Color(0x33D4B8E8),
            offset: Offset(0.0, 0.0),
          )
        ],
      ),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xF20A0A0A),
          borderRadius: BorderRadius.circular(16.0),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(24.0, 40.0, 24.0, 44.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Courses',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white,
                      fontSize: 44.0,
                      fontWeight: FontWeight.w800,
                      height: 1.05,
                    ),
                  ),
                  Text(
                    'Coming soon!',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white,
                      fontSize: 22.0,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: _features
                    .map((f) => _featureRow(context, f))
                    .toList()
                    .divide(const SizedBox(height: 4.0)),
              ),
              Container(
                // CR: gradient pill, mauve fading to dark, soft outline.
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6E5A6C), Color(0xFF3A3039)],
                    stops: [0.0, 1.0],
                    begin: AlignmentDirectional(-1.0, 0.0),
                    end: AlignmentDirectional(1.0, 0.0),
                  ),
                  borderRadius: BorderRadius.circular(24.0),
                ),
                child: FFButtonWidget(
                  onPressed: () async {
                    Navigator.pop(context);
                  },
                  text: 'Go back',
                  options: FFButtonOptions(
                    width: 220.0,
                    height: 42.0,
                    padding:
                        const EdgeInsetsDirectional.fromSTEB(0.0, 0.0, 0.0, 0.0),
                    iconPadding:
                        const EdgeInsetsDirectional.fromSTEB(0.0, 0.0, 0.0, 0.0),
                    color: Colors.transparent,
                    textStyle: GoogleFonts.manrope(
                      color: Colors.white,
                      fontSize: 14.0,
                      fontWeight: FontWeight.w700,
                    ),
                    elevation: 0.0,
                    borderSide: const BorderSide(
                      color: Color(0x40FFFFFF),
                    ),
                    borderRadius: BorderRadius.circular(24.0),
                  ),
                ),
              ),
            ].divide(const SizedBox(height: 32.0)),
          ),
        ),
      ),
    );
  }
}
