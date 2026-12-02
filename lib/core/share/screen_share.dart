import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';


/// Wraps a whole screen so it can be shared as a picture. The shared picture gets a
/// slim branded strip with the app's name appended below the screen (nothing is covered).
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
  bool _busy = false;

  /// Shares a picture of the screen with [caption]. The caption is also copied,
  /// because apps like Instagram drop text that comes with a picture.
  /// Returns true when the caption was copied.
  Future<bool> share(String caption) async {
    if (_busy) return false;
    _busy = true;
    try {
      final ratio = math.min(MediaQuery.of(context).devicePixelRatio, 2.5);
      final textDirection = Directionality.maybeOf(context) ?? TextDirection.ltr;
      final ro = _boundary.currentContext?.findRenderObject();
      if (ro is! RenderRepaintBoundary) return false;
      final shot = await ro.toImage(pixelRatio: ratio);
      // The brand strip goes below the screenshot, so nothing on screen is covered.
      final image = await _withBrandStrip(shot, ratio, textDirection);
      shot.dispose();
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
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
    }
  }

  /// Screenshot + a slim branded strip (34 logical px) appended underneath.
  Future<ui.Image> _withBrandStrip(ui.Image shot, double ratio, TextDirection dir) async {
    final w = shot.width.toDouble();
    final h = shot.height.toDouble();
    final strip = 34 * ratio;
    final rec = ui.PictureRecorder();
    final canvas = Canvas(rec);
    canvas.drawImage(shot, Offset.zero, Paint());
    final rect = Rect.fromLTWH(0, h, w, strip);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(colors: [Color(0xFF7B2D12), Color(0xFFD9891A), Color(0xFF7B2D12)]).createShader(rect),
    );
    final tp = TextPainter(
      text: TextSpan(
        text: widget.brand,
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14 * ratio, fontFamily: dir == TextDirection.rtl ? 'Vazirmatn' : 'Nunito'),
      ),
      textDirection: dir,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: w - 60 * ratio);
    final sun = 9 * ratio; // gold sun disc before the text
    final gap = 8 * ratio;
    final total = sun * 2 + gap + tp.width;
    final x0 = (w - total) / 2;
    final cy = h + strip / 2;
    final sunX = dir == TextDirection.rtl ? x0 + tp.width + gap + sun : x0 + sun;
    final textX = dir == TextDirection.rtl ? x0 : x0 + sun * 2 + gap;
    canvas.drawCircle(Offset(sunX, cy), sun, Paint()..color = const Color(0xFFFFC93C));
    canvas.drawCircle(
      Offset(sunX, cy),
      sun,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5 * ratio
        ..color = const Color(0xFFFFF1B8),
    );
    tp.paint(canvas, Offset(textX, cy - tp.height / 2));
    tp.dispose();
    return rec.endRecording().toImage(shot.width, (h + strip).round());
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(key: _boundary, child: widget.child);
}
