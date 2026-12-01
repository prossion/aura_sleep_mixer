import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../core/audio/audio_mixer_service.dart';
import '../core/storage/local_store.dart';
import '../features/mixer/presentation/cubit/mixer_cubit.dart';
import '../features/sleep_timer/presentation/cubit/sleep_timer_cubit.dart';
import '../features/pages.dart';
import 'theme/app_theme.dart';

class AuraApp extends StatefulWidget {
  const AuraApp({super.key, required this.store, required this.audio});
  final LocalStore store;
  final AudioMixerService audio;
  @override
  State<AuraApp> createState() => _AuraAppState();
}

class _AuraAppState extends State<AuraApp> {
  late final MixerCubit mixer = MixerCubit(widget.audio, widget.store);
  late final FavoritesCubit favorites = FavoritesCubit(widget.store);
  late final SavedMixesCubit mixes = SavedMixesCubit(widget.store);
  late final SleepTimerCubit timer = SleepTimerCubit(mixer);
  late final GoRouter router = GoRouter(
    initialLocation: !widget.store.onboardingCompleted
        ? '/onboarding'
        : widget.store.profileSetupCompleted
        ? '/home'
        : '/setup',
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (_, _) => OnboardingPage(store: widget.store),
      ),
      GoRoute(
        path: '/setup',
        builder: (_, _) => ProfileSetupPage(store: widget.store),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/home', builder: (_, _) => const HomePage()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/library', builder: (_, _) => const LibraryPage()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/timer', builder: (_, _) => const TimerPage()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (_, _) => ProfilePage(store: widget.store),
              ),
            ],
          ),
        ],
      ),
      GoRoute(path: '/mixer', builder: (_, _) => const MixerPage()),
      GoRoute(path: '/favorites', builder: (_, _) => const FavoritesPage()),
      GoRoute(path: '/my-mixes', builder: (_, _) => const MyMixesPage()),
      GoRoute(path: '/premium', builder: (_, _) => const PremiumPage()),
    ],
  );
  @override
  void dispose() {
    router.dispose();
    timer.close();
    mixes.close();
    favorites.close();
    mixer.close();
    widget.audio.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider.value(value: mixer),
      BlocProvider.value(value: favorites),
      BlocProvider.value(value: mixes),
      BlocProvider.value(value: timer),
    ],
    child: MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Aura',
      theme: AppTheme.dark,
      routerConfig: router,
    ),
  );
}

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});
  final StatefulNavigationShell shell;
  @override
  Widget build(BuildContext context) => Scaffold(
    extendBody: true,
    body: shell,
    bottomNavigationBar: ColoredBox(
      color: Colors.transparent,
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 2),
        child: Container(
          height: 70,
          margin: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: .94),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              _tab(0, CupertinoIcons.house_fill, 'Home'),
              _tab(1, CupertinoIcons.music_note_list, 'Library'),
              _tab(2, CupertinoIcons.timer, 'Timer'),
              _tab(3, CupertinoIcons.person_fill, 'Profile'),
            ],
          ),
        ),
      ),
    ),
  );
  Widget _tab(int index, IconData icon, String label) {
    final selected = shell.currentIndex == index;
    return Expanded(
      child: CupertinoButton(
        padding: EdgeInsets.zero,
        onPressed: () =>
            shell.goBranch(index, initialLocation: index == shell.currentIndex),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: selected ? AppColors.lightBlue : AppColors.secondaryText,
              size: 22,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: selected ? AppColors.lightBlue : AppColors.secondaryText,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
