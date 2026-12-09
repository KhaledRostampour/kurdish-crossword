import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/share/screen_share.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/ui_kit.dart';
import '../../data/models.dart';
import '../../state/providers.dart';

/// A place's picture on its own, full screen and uncovered: the name sits in the sky at
/// the top, nothing over the landmark. Pinch to zoom; share sends the picture with the name.
Future<void> showPlaceViewer(BuildContext context, Phase phase) => Navigator.of(context).push(FadeScaleRoute(child: PlaceViewer(phase: phase)));

class PlaceViewer extends ConsumerStatefulWidget {
  const PlaceViewer({super.key, required this.phase});
  final Phase phase;
  @override
  ConsumerState<PlaceViewer> createState() => _PlaceViewerState();
}

class _PlaceViewerState extends ConsumerState<PlaceViewer> {
  final _capture = GlobalKey<ShareCaptureState>();
  bool _chrome = true;

  Future<void> _share() async {
    final s = ref.read(stringsProvider);
    final ok = await _capture.currentState?.share(s.sharePlace(widget.phase.title)) ?? false;
    if (ok && mounted) showToast(context, s.captionCopied);
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final d = ref.watch(dialectProvider);
    final p = widget.phase;
    final pad = MediaQuery.paddingOf(context);
    return Directionality(
      textDirection: d.textDirection,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          fit: StackFit.expand,
          children: [
            ShareCapture(
              key: _capture,
              brand: s.shareBrand,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  GestureDetector(
                    onTap: () => setState(() => _chrome = !_chrome),
                    child: InteractiveViewer(
                      maxScale: 4,
                      child: Image.asset(
                        p.imageAsset,
                        fit: BoxFit.cover,
                        alignment: Alignment.bottomCenter,
                        errorBuilder: (_, __, ___) => ColoredBox(color: p.accent),
                      ),
                    ),
                  ),
                  // name in the open sky, never over the landmark
                  Positioned(
                    top: pad.top + 64,
                    left: 24,
                    right: 24,
                    child: IgnorePointer(
                      child: Column(
                        children: [
                          Text(p.title, textAlign: TextAlign.center, style: AppTheme.title(d, 34)),
                          const SizedBox(height: 4),
                          Text(
                            p.regionTag,
                            textAlign: TextAlign.center,
                            style: AppTheme.title(d, 17).copyWith(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            AnimatedOpacity(
              opacity: _chrome ? 1 : 0,
              duration: const Duration(milliseconds: 200),
              child: IgnorePointer(
                ignoring: !_chrome,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RoundButton(icon: Icons.close_rounded, size: 44, onTap: () => Navigator.of(context).pop()),
                        const Spacer(),
                        RoundButton(icon: Icons.ios_share_rounded, size: 44, onTap: _share),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A place picture that shows the whole landmark in the space it is given: the empty sky at
/// the top is what gets cropped, never the place itself. Tap to open it full screen.
class PlacePicture extends StatelessWidget {
  const PlacePicture({super.key, required this.phase, this.radius = 0, this.onTap});
  final Phase phase;
  final double radius;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap ?? () => showPlaceViewer(context, phase),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Image.asset(
          phase.imageAsset,
          fit: BoxFit.cover,
          alignment: Alignment.bottomCenter,
          errorBuilder: (_, __, ___) => ColoredBox(color: phase.accent),
        ),
      ),
    );
  }
}
