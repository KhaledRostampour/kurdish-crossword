import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:peyvistan/core/l10n/dialect.dart';
import 'package:peyvistan/features/sponsor/ad_arbitrator.dart';
import 'package:peyvistan/features/sponsor/sponsor_screen.dart';
import 'package:peyvistan/state/providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  for (final size in const [Size(320, 640), Size(411, 891)]) {
    for (final d in Dialect.values) {
      testWidgets('sample ad lays out at $size in ${d.name}', (tester) async {
        SharedPreferences.setMockInitialValues({'peyvistan_user_v1': '{"dialect":"${d.name}"}'});
        final prefs = await SharedPreferences.getInstance();
        tester.view.physicalSize = size * 3;
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [prefsProvider.overrideWithValue(prefs)],
            child: MaterialApp(home: SponsorScreen(config: SponsorConfig({'closeButtonDelaySeconds': 0, 'whatsappNumber': '+1', 'contactEmail': 'a@b.c'}))),
          ),
        );
        await tester.pump(const Duration(seconds: 2));
        expect(tester.takeException(), isNull);
        expect(find.byType(SponsorScreen), findsOneWidget);
      });
    }
  }
}
