import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../widgets/game_icons.dart';

/// Wraps a whole screen so it can be shared as a picture. While the picture is
/// taken, a branded strip with the app's name is drawn along the bottom.
class ShareCapture extends StatefulWidget {
  const ShareCapture({super.key, required this.child, required this.brand});
  final Widget child;

  /// Text on the branded strip, e.g. "Peyvistan • Kurdish word game".
  final String brand;

  @override
  State<ShareCapture> createState() => ShareCaptureState();
}

class ShareCaptureState extends State<ShareCapture> {
  final _boundary = GlobalKey();
  bool _capturing = false;
  bool _busy = false;

  /// Shares a picture of the screen with [caption]. The caption is also copied,
  /// because apps like Instagram drop text that comes with a picture.
  /// Returns true when the caption was copied.
  Future<bool> share(String caption) async {
    if (_busy) return false;
    _busy = true;
    try {
      final dpr = MediaQuery.of(context).devicePixelRatio;
      setState(() => _capturing = true);
      await WidgetsBinding.instance.endOfFrame;
      await WidgetsBinding.instance.endOfFrame;
      final ro = _boundary.currentContext?.findRenderObject();
      if (ro is! RenderRepaintBoundary) return false;
      final image = await ro.toImage(pixelRatio: math.min(dpr, 2.5));
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (mounted) setState(() => _capturing = false);
      if (data == null) return false;
      await Clipboard.setData(ClipboardData(text: caption));
      await SharePlus.instance.share(
        ShareParams(
          text: caption,
          files: [XFile.fromData(data.buffer.asUint8List(), mimeType: 'image/png', name: 'peyvistan.png')],
          fileNameOverrides: const ['peyvistan.png'],
        ),
      );
      return true;
    } catch (e) {
      debugPrint('share failed: $e');
      return false;
    } finally {
      _busy = false;
      if (mounted && _capturing) setState(() => _capturing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      key: _boundary,
      child: Stack(
        children: [
          Positioned.fill(child: widget.child),
          if (_capturing)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: EdgeInsets.fromLTRB(16, 10, 16, 10 + MediaQuery.of(context).padding.bottom),
                decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF7B2D12), Color(0xFFD9891A), Color(0xFF7B2D12)])),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SunMark(size: 26),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        widget.brand,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 17, decoration: TextDecoration.none),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
