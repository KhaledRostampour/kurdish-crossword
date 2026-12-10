import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
import 'features/onboarding/splash_screen.dart';
import 'state/providers.dart';

class PeyvistanApp extends ConsumerStatefulWidget {
  const PeyvistanApp({super.key});
  @override
  ConsumerState<PeyvistanApp> createState() => _PeyvistanAppState();
}

class _PeyvistanAppState extends ConsumerState<PeyvistanApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _rearmReminders());
  }

  /// Opening the app counts as playing today: the next reminder is tomorrow evening.
  void _rearmReminders() {
    final u = ref.read(userProvider);
    ref.read(reminderProvider).reschedule(enabled: u.reminder, dialect: ref.read(dialectProvider), playedToday: true);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final audio = ref.read(audioProvider);
    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      audio.pauseAll();
      _rearmReminders();
    } else if (state == AppLifecycleState.resumed) {
      audio.resumeAll();
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = ref.watch(dialectProvider);
    return MaterialApp(
      title: 'Peyvistan',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.of(d),
      builder: (context, child) => Directionality(textDirection: d.textDirection, child: child!),
      home: const SplashScreen(),
    );
  }
}
