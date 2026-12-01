import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../app/theme/app_theme.dart';
import '../core/models/models.dart';
import '../core/storage/local_store.dart';
import '../core/widgets/app_widgets.dart';
import 'mixer/presentation/cubit/mixer_cubit.dart';
import 'sleep_timer/presentation/cubit/sleep_timer_cubit.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key, required this.store});
  final LocalStore store;
  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final controller = PageController();
  int page = 0;
  final data = const [
    (
      CupertinoIcons.moon_stars_fill,
      'Sleep better anywhere',
      'Create adaptive soundscapes that help you fall asleep and stay asleep.',
    ),
    (
      CupertinoIcons.waveform_path_ecg,
      'Create your perfect environment',
      'Mix calming sounds and control every layer independently.',
    ),
    (
      CupertinoIcons.leaf_arrow_circlepath,
      'Make noise work for you',
      'Turn distracting environments into familiar, relaxing soundscapes.',
    ),
  ];
  Future<void> next() async {
    if (page < 2) {
      controller.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
      );
    } else {
      await widget.store.completeOnboarding();
      if (mounted) context.go('/setup');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: CupertinoButton(
              onPressed: () async {
                await widget.store.completeOnboarding();
                if (context.mounted) context.go('/setup');
              },
              child: const Text('Skip'),
            ),
          ),
          Expanded(
            child: PageView.builder(
              controller: controller,
              onPageChanged: (value) => setState(() => page = value),
              itemCount: 3,
              itemBuilder: (_, i) {
                final item = data[i];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 220,
                        height: 220,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              AppColors.indigo.withValues(alpha: .55),
                              AppColors.blue.withValues(alpha: .12),
                              Colors.transparent,
                            ],
                          ),
                        ),
                        child: Icon(
                          item.$1,
                          size: 90,
                          color: AppColors.lightBlue,
                        ),
                      ),
                      const SizedBox(height: 44),
                      Text(
                        item.$2,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 32,
                          height: 1.1,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        item.$3,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 17,
                          height: 1.45,
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              3,
              (i) => AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.all(4),
                width: i == page ? 24 : 7,
                height: 7,
                decoration: BoxDecoration(
                  color: i == page ? AppColors.blue : AppColors.elevated,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: PrimaryGradientButton(
              label: page == 2 ? 'Get Started' : 'Next',
              onPressed: next,
            ),
          ),
        ],
      ),
    ),
  );
}

class ProfileSetupPage extends StatefulWidget {
  const ProfileSetupPage({super.key, required this.store});
  final LocalStore store;
  @override
  State<ProfileSetupPage> createState() => _ProfileSetupPageState();
}

class _ProfileSetupPageState extends State<ProfileSetupPage> {
  final _nameController = TextEditingController();
  String? _selectedGoal;
  final _goals = const [
    (CupertinoIcons.moon_zzz_fill, 'Fall asleep faster'),
    (CupertinoIcons.bed_double_fill, 'Stay asleep longer'),
    (CupertinoIcons.waveform_path, 'Block distracting noise'),
    (CupertinoIcons.lightbulb_fill, 'Calm a busy mind'),
    (CupertinoIcons.scope, 'Improve focus'),
  ];
  bool get _canContinue =>
      _nameController.text.trim().isNotEmpty && _selectedGoal != null;
  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    if (!_canContinue) return;
    await widget.store.saveProfile(_nameController.text.trim(), _selectedGoal!);
    HapticFeedback.lightImpact();
    if (mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Stack(
      children: [
        Positioned(
          top: -120,
          right: -100,
          child: Container(
            width: 320,
            height: 320,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.indigo.withValues(alpha: .25),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        SafeArea(
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
            children: [
              Container(
                width: 64,
                height: 64,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppGradients.cta,
                ),
                child: const Icon(
                  CupertinoIcons.person_crop_circle_badge_checkmark,
                  size: 34,
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                'Let’s personalize Aura',
                style: TextStyle(
                  fontSize: 32,
                  height: 1.1,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Tell us what to call you and what you want to improve.',
                style: TextStyle(
                  fontSize: 16,
                  height: 1.45,
                  color: AppColors.secondaryText,
                ),
              ),
              const SizedBox(height: 30),
              const Text(
                'Your name',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              CupertinoTextField(
                controller: _nameController,
                placeholder: 'Enter your name',
                textInputAction: TextInputAction.done,
                padding: const EdgeInsets.all(16),
                style: const TextStyle(color: AppColors.text, fontSize: 17),
                placeholderStyle: const TextStyle(
                  color: AppColors.secondaryText,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 26),
              const Text(
                'What would you like help with?',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              ..._goals.map((goal) {
                final selected = _selectedGoal == goal.$2;
                return GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _selectedGoal = goal.$2);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.blue.withValues(alpha: .16)
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: selected ? AppColors.blue : AppColors.border,
                        width: selected ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          goal.$1,
                          color: selected
                              ? AppColors.lightBlue
                              : AppColors.secondaryText,
                        ),
                        const SizedBox(width: 13),
                        Expanded(
                          child: Text(
                            goal.$2,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: selected
                                  ? AppColors.text
                                  : AppColors.secondaryText,
                            ),
                          ),
                        ),
                        Icon(
                          selected
                              ? CupertinoIcons.checkmark_circle_fill
                              : CupertinoIcons.circle,
                          color: selected
                              ? AppColors.lightBlue
                              : AppColors.secondaryText,
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 18),
              PrimaryGradientButton(
                label: 'Continue',
                onPressed: _canContinue ? _continue : null,
              ),
              const SizedBox(height: 12),
              const Text(
                'Stored only on this device. No account required.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: AppColors.secondaryText),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  String get greeting {
    final h = DateTime.now().hour;
    if (h < 5) return 'Good night';
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    if (h < 21) return 'Good evening';
    return 'Good night';
  }

  @override
  Widget build(BuildContext context) => BlocListener<MixerCubit, MixerState>(
    listenWhen: (a, b) => a.error != b.error && b.error != null,
    listener: (context, state) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(state.error!),
          behavior: SnackBarBehavior.floating,
        ),
      );
      context.read<MixerCubit>().clearError();
    },
    child: Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  Text(
                    greeting,
                    style: const TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Ready to unwind?',
                    style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 24),
                  const _NowPlaying(),
                  const SizedBox(height: 28),
                  SectionHeader(
                    title: 'Favorites',
                    action: 'See All',
                    onAction: () => context.go('/library'),
                  ),
                  const SizedBox(height: 12),
                  BlocBuilder<FavoritesCubit, Set<String>>(
                    builder: (context, favorites) {
                      final favoriteSounds = sounds
                          .where((sound) => favorites.contains(sound.id))
                          .toList();
                      if (favoriteSounds.isEmpty) {
                        return CupertinoButton(
                          padding: EdgeInsets.zero,
                          onPressed: () => context.go('/library'),
                          child: Container(
                            height: 88,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: const Row(
                              children: [
                                Icon(
                                  CupertinoIcons.heart,
                                  color: AppColors.lightBlue,
                                ),
                                SizedBox(width: 13),
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'No favorites yet',
                                        style: TextStyle(
                                          color: AppColors.text,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      SizedBox(height: 3),
                                      Text(
                                        'Browse sounds and tap the heart',
                                        style: TextStyle(
                                          color: AppColors.secondaryText,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  CupertinoIcons.chevron_right,
                                  size: 18,
                                  color: AppColors.secondaryText,
                                ),
                              ],
                            ),
                          ),
                        );
                      }
                      return SizedBox(
                        height: 170,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: favoriteSounds.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 12),
                          itemBuilder: (context, index) {
                            final sound = favoriteSounds[index];
                            return SoundCard(
                              sound: sound,
                              onTap: () =>
                                  context.read<MixerCubit>().toggle(sound),
                              onLongPress: () => context
                                  .read<FavoritesCubit>()
                                  .toggle(sound.id),
                            );
                          },
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 28),
                  const _QuickActions(),
                ]),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _NowPlaying extends StatelessWidget {
  const _NowPlaying();
  @override
  Widget build(BuildContext context) => BlocBuilder<MixerCubit, MixerState>(
    builder: (context, state) => GestureDetector(
      onTap: () => context.push('/mixer'),
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          gradient: AppGradients.hero,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.border),
          boxShadow: const [
            BoxShadow(
              color: Color(0x332C3A80),
              blurRadius: 30,
              offset: Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'NOW PLAYING',
                  style: TextStyle(
                    fontSize: 12,
                    letterSpacing: 1.5,
                    color: AppColors.lightBlue,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Icon(CupertinoIcons.ellipsis, color: AppColors.secondaryText),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              state.sounds.isEmpty ? 'Quiet Space' : 'Deep Sleep Mix',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              state.sounds.isEmpty
                  ? 'Add a sound to begin'
                  : state.sounds.map((e) => e.sound.name).join(' · '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.secondaryText),
            ),
            const SizedBox(height: 22),
            SizedBox(
              height: 48,
              child: WaveformVisual(active: state.isPlaying),
            ),
            const SizedBox(height: 18),
            GestureDetector(
              onTap: state.sounds.isEmpty
                  ? null
                  : () => context.read<MixerCubit>().togglePlay(),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppGradients.cta,
                  boxShadow: state.isPlaying
                      ? const [
                          BoxShadow(color: Color(0x883B82F6), blurRadius: 28),
                        ]
                      : null,
                ),
                child: Icon(
                  state.isPlaying
                      ? CupertinoIcons.pause_fill
                      : CupertinoIcons.play_fill,
                  size: 29,
                ),
              ),
            ),
            const SizedBox(height: 20),
            AppSlider(
              value: state.masterVolume,
              onChanged: (v) => context.read<MixerCubit>().setMaster(v),
            ),
          ],
        ),
      ),
    ),
  );
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: _action(
          context,
          CupertinoIcons.slider_horizontal_3,
          'Mixer',
          () => context.push('/mixer'),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: _action(
          context,
          CupertinoIcons.timer,
          'Sleep timer',
          () => context.go('/timer'),
        ),
      ),
    ],
  );
  Widget _action(
    BuildContext c,
    IconData icon,
    String label,
    VoidCallback tap,
  ) => CupertinoButton(
    padding: EdgeInsets.zero,
    onPressed: tap,
    child: Container(
      height: 74,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: AppColors.lightBlue),
          const SizedBox(width: 10),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.text,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );
}

class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key});
  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  SoundCategory? filter;
  @override
  Widget build(BuildContext context) {
    final list = filter == null
        ? sounds
        : sounds.where((s) => s.category == filter).toList();
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            const SliverPadding(
              padding: EdgeInsets.fromLTRB(20, 22, 20, 8),
              sliver: SliverToBoxAdapter(
                child: Text(
                  'Library',
                  style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    _chip('All', null),
                    ...SoundCategory.values.map(
                      (e) => _chip(
                        e.name[0].toUpperCase() + e.name.substring(1),
                        e,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate((context, i) {
                  final sound = list[i];
                  return SoundCard(
                    sound: sound,
                    width: double.infinity,
                    onTap: () => context.read<MixerCubit>().toggle(sound),
                    onLongPress: () =>
                        context.read<FavoritesCubit>().toggle(sound.id),
                  );
                }, childCount: list.length),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: .93,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label, SoundCategory? value) {
    final selected = filter == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => setState(() => filter = value),
        showCheckmark: false,
        selectedColor: AppColors.blue,
        backgroundColor: AppColors.surface,
        side: BorderSide.none,
        labelStyle: TextStyle(
          color: selected ? Colors.white : AppColors.secondaryText,
        ),
      ),
    );
  }
}

class MixerPage extends StatelessWidget {
  const MixerPage({super.key});
  Future<void> _save(BuildContext context) async {
    final controller = TextEditingController();
    final name = await showCupertinoDialog<String>(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: const Text('Save Mix'),
        content: Padding(
          padding: const EdgeInsets.only(top: 12),
          child: CupertinoTextField(
            controller: controller,
            placeholder: 'Rainy Night',
            autofocus: true,
          ),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () =>
                Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name != null && name.isNotEmpty && context.mounted) {
      await context.read<SavedMixesCubit>().save(
        name,
        context.read<MixerCubit>().state.sounds,
      );
      if (context.mounted) context.pop();
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      backgroundColor: Colors.transparent,
      leading: CupertinoButton(
        padding: EdgeInsets.zero,
        onPressed: () => context.pop(),
        child: const Icon(CupertinoIcons.back),
      ),
      title: const Text('Custom Mix'),
      actions: [
        CupertinoButton(
          onPressed: () => _save(context),
          child: const Text('Save'),
        ),
      ],
    ),
    body: BlocBuilder<MixerCubit, MixerState>(
      builder: (context, state) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Master Volume',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
              ),
              Text(
                '${(state.masterVolume * 100).round()}%',
                style: const TextStyle(
                  color: AppColors.lightBlue,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          AppSlider(
            value: state.masterVolume,
            onChanged: (value) => context.read<MixerCubit>().setMaster(value),
          ),
          const SizedBox(height: 18),
          if (state.sounds.isEmpty)
            const EmptyState(
              title: 'Your mix is empty',
              subtitle:
                  'Add up to five ambient sounds and shape your perfect environment.',
            ),
          ...state.sounds.map((active) => _MixerRow(active: active)),
          const SizedBox(height: 12),
          PrimaryGradientButton(
            label: state.sounds.length >= 5 ? 'Mix is full' : '+ Add Sound',
            onPressed: state.sounds.length >= 5
                ? null
                : () => context.go('/library'),
          ),
        ],
      ),
    ),
  );
}

class _MixerRow extends StatelessWidget {
  const _MixerRow({required this.active});
  final ActiveSound active;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      children: [
        Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: active.sound.colors),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(active.sound.icon),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                active.sound.name,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              '${(active.volume * 100).round()}%',
              style: const TextStyle(color: AppColors.secondaryText),
            ),
            CupertinoButton(
              padding: const EdgeInsets.only(left: 8),
              minimumSize: const Size(32, 32),
              onPressed: () =>
                  context.read<MixerCubit>().remove(active.sound.id),
              child: const Icon(
                CupertinoIcons.xmark_circle_fill,
                color: AppColors.secondaryText,
              ),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: Slider(
                value: active.volume,
                onChanged: active.enabled
                    ? (v) => context.read<MixerCubit>().updateSound(
                        active.sound.id,
                        volume: v,
                      )
                    : null,
              ),
            ),
            CupertinoSwitch(
              value: active.enabled,
              onChanged: (v) => context.read<MixerCubit>().updateSound(
                active.sound.id,
                enabled: v,
              ),
              activeTrackColor: AppColors.blue,
            ),
          ],
        ),
      ],
    ),
  );
}

class TimerPage extends StatelessWidget {
  const TimerPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Stack(
      children: [
        const Positioned.fill(child: _AnimatedNightSky()),
        SafeArea(
          child: BlocBuilder<SleepTimerCubit, SleepTimerState>(
            builder: (context, state) => ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              children: [
                const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Sleep Timer',
                            style: TextStyle(
                              fontSize: 34,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Set a timer to stop playback\nwhen you fall asleep',
                            style: TextStyle(
                              fontSize: 16,
                              height: 1.45,
                              color: AppColors.secondaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _TimerHistoryButton(),
                  ],
                ),
                const SizedBox(height: 24),
                if (state.running)
                  _RunningTimer(state: state)
                else ...[
                  _TimerDial(duration: state.selected, progress: 1),
                  const SizedBox(height: 20),
                  _FadeCard(value: state.fadeOut),
                  const SizedBox(height: 22),
                  const Text(
                    'Quick presets',
                    style: TextStyle(
                      fontSize: 16,
                      color: AppColors.secondaryText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children:
                        [
                              (
                                15,
                                '15 min',
                                CupertinoIcons.leaf_arrow_circlepath,
                              ),
                              (30, '30 min', CupertinoIcons.cloud_fill),
                              (60, '1 hour', CupertinoIcons.moon_stars_fill),
                              (120, '2 hours', CupertinoIcons.sparkles),
                            ]
                            .map(
                              (item) => Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    right: item.$1 == 120 ? 0 : 8,
                                  ),
                                  child: _PresetCard(
                                    minutes: item.$1,
                                    label: item.$2,
                                    icon: item.$3,
                                    selected:
                                        state.selected.inMinutes == item.$1,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Custom time',
                    style: TextStyle(
                      fontSize: 16,
                      color: AppColors.secondaryText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _DurationPicker(
                    key: ValueKey(state.selected.inMinutes),
                    duration: state.selected,
                  ),
                  const SizedBox(height: 22),
                  PrimaryGradientButton(
                    label: 'Start Timer',
                    icon: CupertinoIcons.play_fill,
                    onPressed: state.selected == Duration.zero
                        ? null
                        : context.read<SleepTimerCubit>().start,
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class _TimerHistoryButton extends StatelessWidget {
  const _TimerHistoryButton();
  @override
  Widget build(BuildContext context) => CupertinoButton(
    padding: EdgeInsets.zero,
    minimumSize: const Size(48, 48),
    onPressed: () {
      HapticFeedback.lightImpact();
      context.read<SleepTimerCubit>().reset();
    },
    child: Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.surface.withValues(alpha: .72),
        border: Border.all(color: AppColors.border),
      ),
      child: const Icon(
        CupertinoIcons.arrow_counterclockwise,
        color: AppColors.secondaryText,
      ),
    ),
  );
}

class _FadeCard extends StatelessWidget {
  const _FadeCard({required this.value});
  final bool value;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AppColors.surface.withValues(alpha: .78),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppColors.border),
    ),
    child: Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: AppColors.indigo.withValues(alpha: .18),
            borderRadius: BorderRadius.circular(13),
          ),
          child: const Icon(
            CupertinoIcons.sparkles,
            color: AppColors.lightBlue,
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Fades out 20s before the end',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 3),
              Text(
                'to help you drift off',
                style: TextStyle(color: AppColors.secondaryText, fontSize: 13),
              ),
            ],
          ),
        ),
        CupertinoSwitch(
          value: value,
          onChanged: context.read<SleepTimerCubit>().setFade,
          activeTrackColor: AppColors.blue,
        ),
      ],
    ),
  );
}

class _PresetCard extends StatelessWidget {
  const _PresetCard({
    required this.minutes,
    required this.label,
    required this.icon,
    required this.selected,
  });
  final int minutes;
  final String label;
  final IconData icon;
  final bool selected;
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () {
      HapticFeedback.selectionClick();
      context.read<SleepTimerCubit>().select(Duration(minutes: minutes));
    },
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      height: 86,
      decoration: BoxDecoration(
        color: selected
            ? AppColors.blue.withValues(alpha: .18)
            : AppColors.surface.withValues(alpha: .65),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: selected ? AppColors.blue : AppColors.border,
          width: selected ? 1.5 : 1,
        ),
        boxShadow: selected
            ? const [BoxShadow(color: Color(0x443B82F6), blurRadius: 18)]
            : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: selected ? AppColors.lightBlue : AppColors.secondaryText,
            size: 24,
          ),
          const SizedBox(height: 9),
          Text(
            label,
            maxLines: 1,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: selected ? AppColors.text : AppColors.secondaryText,
            ),
          ),
        ],
      ),
    ),
  );
}

class _DurationPicker extends StatefulWidget {
  const _DurationPicker({super.key, required this.duration});
  final Duration duration;
  @override
  State<_DurationPicker> createState() => _DurationPickerState();
}

class _DurationPickerState extends State<_DurationPicker> {
  late int hours = widget.duration.inHours;
  late int minutes = widget.duration.inMinutes % 60;
  void update() => context.read<SleepTimerCubit>().select(
    Duration(hours: hours, minutes: minutes),
  );
  @override
  Widget build(BuildContext context) => Container(
    height: 164,
    decoration: BoxDecoration(
      color: AppColors.surface.withValues(alpha: .72),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(28, 14, 28, 0),
          child: Row(
            children: [
              Expanded(
                child: Center(
                  child: Text(
                    'Hours',
                    style: TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 22),
              Expanded(
                child: Center(
                  child: Text(
                    'Minutes',
                    style: TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: CupertinoPicker(
                  itemExtent: 38,
                  scrollController: FixedExtentScrollController(
                    initialItem: hours,
                  ),
                  selectionOverlay: CupertinoPickerDefaultSelectionOverlay(
                    background: AppColors.elevated.withValues(alpha: .6),
                  ),
                  onSelectedItemChanged: (value) {
                    hours = value;
                    update();
                  },
                  children: List.generate(
                    9,
                    (index) => Center(child: Text('$index')),
                  ),
                ),
              ),
              const Text(
                ':',
                style: TextStyle(fontSize: 24, color: AppColors.secondaryText),
              ),
              Expanded(
                child: CupertinoPicker(
                  itemExtent: 38,
                  scrollController: FixedExtentScrollController(
                    initialItem: minutes ~/ 5,
                  ),
                  selectionOverlay: CupertinoPickerDefaultSelectionOverlay(
                    background: AppColors.elevated.withValues(alpha: .6),
                  ),
                  onSelectedItemChanged: (value) {
                    minutes = value * 5;
                    update();
                  },
                  children: List.generate(
                    12,
                    (index) =>
                        Center(child: Text('${index * 5}'.padLeft(2, '0'))),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _TimerDial extends StatelessWidget {
  const _TimerDial({required this.duration, required this.progress});
  final Duration duration;
  final double progress;
  @override
  Widget build(BuildContext context) {
    final seconds = duration.inSeconds;
    final text =
        '${(seconds ~/ 3600).toString().padLeft(2, '0')}:${((seconds % 3600) ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';
    return Center(
      child: SizedBox(
        width: 270,
        height: 270,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Color(0x553B82F6),
                blurRadius: 38,
                spreadRadius: -8,
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: progress.clamp(0, 1)),
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.linear,
                  builder: (context, value, _) => CircularProgressIndicator(
                    value: value,
                    strokeWidth: 9,
                    strokeCap: StrokeCap.round,
                    backgroundColor: const Color(0xFF1A2C55),
                    valueColor: const AlwaysStoppedAnimation(
                      AppColors.lightBlue,
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xCC081426),
                      border: Border.all(color: AppColors.border),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      CupertinoIcons.moon_zzz_fill,
                      color: AppColors.lightBlue,
                      size: 36,
                    ),
                    const SizedBox(height: 18),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        text,
                        maxLines: 1,
                        style: const TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -1,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'remaining',
                      style: TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnimatedNightSky extends StatefulWidget {
  const _AnimatedNightSky();
  @override
  State<_AnimatedNightSky> createState() => _AnimatedNightSkyState();
}

class _AnimatedNightSkyState extends State<_AnimatedNightSky>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  );
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
      _controller.value = 0;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: AnimatedBuilder(
      animation: _controller,
      builder: (context, _) =>
          CustomPaint(painter: _NightSkyPainter(_controller.value)),
    ),
  );
}

class _NightSkyPainter extends CustomPainter {
  const _NightSkyPainter(this.progress);
  final double progress;
  @override
  void paint(Canvas canvas, Size size) {
    final phase = progress * math.pi * 2;
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF07162D), AppColors.background, Color(0xFF071326)],
        ).createShader(rect),
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader =
            RadialGradient(
              colors: [
                AppColors.blue.withValues(alpha: .15 + math.sin(phase) * .035),
                Colors.transparent,
              ],
            ).createShader(
              Rect.fromCircle(
                center: Offset(size.width * .76, size.height * .2),
                radius: size.width * .6,
              ),
            ),
    );
    for (var i = 0; i < 34; i++) {
      final twinkle =
          .35 + .65 * ((math.sin(phase * (1 + i % 3 * .18) + i * 1.7) + 1) / 2);
      canvas.drawCircle(
        Offset(
          ((i * 83) % 100) / 100 * size.width,
          70 + ((i * 47) % 320).toDouble(),
        ),
        i % 7 == 0 ? 1.4 : .65,
        Paint()..color = const Color(0xFF9DC6FF).withValues(alpha: twinkle),
      );
    }
    final center = Offset(
      size.width * .78 + math.cos(phase) * 2,
      190 + math.sin(phase) * 4,
    );
    canvas.drawCircle(center, 34, Paint()..color = const Color(0xFFB9DCFF));
    canvas.drawCircle(
      center.translate(-13, -9),
      35,
      Paint()..color = const Color(0xFF0A1B38),
    );
    final backShift = math.sin(phase) * 2;
    final back = Path()
      ..moveTo(0, 390 + backShift)
      ..lineTo(size.width * .18, 330 + backShift)
      ..lineTo(size.width * .38, 402 + backShift)
      ..lineTo(size.width * .62, 335 + backShift)
      ..lineTo(size.width * .84, 395 + backShift)
      ..lineTo(size.width, 350 + backShift)
      ..lineTo(size.width, 520)
      ..lineTo(0, 520)
      ..close();
    canvas.drawPath(
      back,
      Paint()..color = const Color(0xFF102958).withValues(alpha: .75),
    );
    final frontShift = math.sin(phase + math.pi) * 3;
    final front = Path()
      ..moveTo(0, 430 + frontShift)
      ..lineTo(size.width * .22, 380 + frontShift)
      ..lineTo(size.width * .45, 460 + frontShift)
      ..lineTo(size.width * .72, 370 + frontShift)
      ..lineTo(size.width, 440 + frontShift)
      ..lineTo(size.width, 560)
      ..lineTo(0, 560)
      ..close();
    canvas.drawPath(
      front,
      Paint()..color = const Color(0xFF091B3C).withValues(alpha: .9),
    );
  }

  @override
  bool shouldRepaint(covariant _NightSkyPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _RunningTimer extends StatelessWidget {
  const _RunningTimer({required this.state});
  final SleepTimerState state;
  @override
  Widget build(BuildContext context) {
    final total = state.selected.inSeconds;
    final remain = state.remaining.inSeconds;
    return Column(
      children: [
        _TimerDial(
          duration: state.remaining,
          progress: total == 0 ? 0 : remain / total,
        ),
        const SizedBox(height: 22),
        _FadeCard(value: state.fadeOut),
        const SizedBox(height: 18),
        CupertinoButton(
          onPressed: context.read<SleepTimerCubit>().cancel,
          child: const Text(
            'Cancel Timer',
            style: TextStyle(color: Color(0xFFFF7A7A)),
          ),
        ),
      ],
    );
  }
}

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      backgroundColor: Colors.transparent,
      leading: CupertinoButton(
        padding: EdgeInsets.zero,
        onPressed: context.pop,
        child: const Icon(CupertinoIcons.back),
      ),
      title: const Text('Favorites'),
    ),
    body: SafeArea(
      top: false,
      child: BlocBuilder<FavoritesCubit, Set<String>>(
        builder: (context, favorites) {
          final liked = sounds
              .where((sound) => favorites.contains(sound.id))
              .toList();
          if (liked.isEmpty) {
            return const EmptyState(
              title: 'No favorites yet',
              subtitle:
                  'Open the Library and tap a heart to keep your favorite sounds here.',
            );
          }
          return GridView.builder(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
            itemCount: liked.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: .93,
            ),
            itemBuilder: (context, index) {
              final sound = liked[index];
              return SoundCard(
                sound: sound,
                width: double.infinity,
                onTap: () => context.read<MixerCubit>().toggle(sound),
              );
            },
          );
        },
      ),
    ),
  );
}

class MyMixesPage extends StatelessWidget {
  const MyMixesPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      backgroundColor: Colors.transparent,
      leading: CupertinoButton(
        padding: EdgeInsets.zero,
        onPressed: () => context.pop(),
        child: const Icon(CupertinoIcons.back),
      ),
      title: const Text('My Mixes'),
    ),
    body: SafeArea(
      top: false,
      child: BlocBuilder<SavedMixesCubit, List<SavedMix>>(
        builder: (context, mixes) {
          if (mixes.isEmpty) {
            return const EmptyState(
              title: 'No saved mixes',
              subtitle:
                  'Build a soundscape in the Mixer and tap Save to find it here.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
            itemCount: mixes.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final mix = mixes[index];
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 54,
                      height: 48,
                      child: Stack(
                        children: List.generate(mix.sounds.take(3).length, (
                          soundIndex,
                        ) {
                          final active = mix.sounds[soundIndex];
                          return Positioned(
                            left: soundIndex * 10,
                            child: Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: active.sound.colors,
                                ),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.surface,
                                  width: 2,
                                ),
                              ),
                              child: Icon(active.sound.icon, size: 17),
                            ),
                          );
                        }),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            mix.name,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            mix.sounds
                                .map((sound) => sound.sound.name)
                                .join(' · '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.secondaryText,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    CupertinoButton(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      onPressed: () async {
                        await context.read<MixerCubit>().loadMix(mix);
                        if (context.mounted) context.pop();
                      },
                      child: const Text('Load'),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    ),
  );
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, required this.store});
  final LocalStore store;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 110),
        children: [
          const Text(
            'Profile',
            style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              const CircleAvatar(
                radius: 34,
                backgroundColor: AppColors.elevated,
                child: Icon(
                  CupertinoIcons.person_fill,
                  size: 32,
                  color: AppColors.lightBlue,
                ),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    store.userName,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    store.sleepGoal,
                    style: const TextStyle(color: AppColors.secondaryText),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 26),
          GestureDetector(
            onTap: () => context.push('/premium'),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: AppGradients.hero,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.indigo.withValues(alpha: .5),
                ),
              ),
              child: const Row(
                children: [
                  Icon(
                    CupertinoIcons.star_circle_fill,
                    size: 42,
                    color: AppColors.lightBlue,
                  ),
                  SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Unlock your best sleep',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'Unlimited mixes and premium soundscapes',
                          style: TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    CupertinoIcons.chevron_right,
                    color: AppColors.lightBlue,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 26),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children:
                  [
                        'My Mixes',
                        'Favorites',
                        'Downloads',
                        'Settings',
                        'Help & Support',
                        'About',
                      ]
                      .map(
                        (label) => CupertinoButton(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          onPressed: () {
                            if (label == 'My Mixes') {
                              context.push('/my-mixes');
                              return;
                            }
                            if (label == 'Favorites') {
                              context.push('/favorites');
                              return;
                            }
                            showCupertinoModalPopup(
                              context: context,
                              builder: (c) => CupertinoActionSheet(
                                title: Text(label),
                                message: Text(
                                  '$label is ready for the next MVP iteration.',
                                ),
                                cancelButton: CupertinoActionSheetAction(
                                  onPressed: () => Navigator.pop(c),
                                  child: const Text('Done'),
                                ),
                              ),
                            );
                          },
                          child: SizedBox(
                            height: 52,
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    label,
                                    style: const TextStyle(
                                      color: AppColors.text,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                                const Icon(
                                  CupertinoIcons.chevron_right,
                                  size: 18,
                                  color: AppColors.secondaryText,
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                      .toList(),
            ),
          ),
        ],
      ),
    ),
  );
}

class PremiumPage extends StatefulWidget {
  const PremiumPage({super.key});
  @override
  State<PremiumPage> createState() => _PremiumPageState();
}

class _PremiumPageState extends State<PremiumPage> {
  int selected = 2;
  final plans = const [
    ('Weekly', 'Configurable'),
    ('Monthly', 'Configurable'),
    ('Yearly', 'Best value'),
  ];
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () => context.pop(),
              child: const Icon(
                CupertinoIcons.xmark_circle_fill,
                size: 32,
                color: AppColors.secondaryText,
              ),
            ),
          ),
          const Icon(
            CupertinoIcons.star_fill,
            size: 64,
            color: Color(0xFFFFC75F),
          ),
          const SizedBox(height: 18),
          const Text(
            'Sleep better with Premium',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          const Text(
            'Unlock every soundscape and create the perfect environment anywhere.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              height: 1.4,
              color: AppColors.secondaryText,
            ),
          ),
          const SizedBox(height: 26),
          ...[
            (
              CupertinoIcons.infinite,
              'Unlimited sounds',
              'Access all sound categories.',
            ),
            (
              CupertinoIcons.square_stack_3d_up_fill,
              'Unlimited saved mixes',
              'Save environments for every moment.',
            ),
            (
              CupertinoIcons.lock_fill,
              'Background playback',
              'Keep playing while your phone is locked.',
            ),
            (
              CupertinoIcons.music_note_2,
              'Premium audio',
              'Longer, higher-quality recordings.',
            ),
            (
              CupertinoIcons.sparkles,
              'No distractions',
              'A clean, uninterrupted experience.',
            ),
          ].map(
            (b) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.elevated,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(b.$1, color: AppColors.lightBlue),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          b.$2,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          b.$3,
                          style: const TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          ...List.generate(
            3,
            (i) => GestureDetector(
              onTap: () {
                setState(() => selected = i);
                HapticFeedback.selectionClick();
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: selected == i
                        ? AppColors.lightBlue
                        : AppColors.border,
                    width: selected == i ? 2 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      selected == i
                          ? CupertinoIcons.checkmark_circle_fill
                          : CupertinoIcons.circle,
                      color: selected == i
                          ? AppColors.lightBlue
                          : AppColors.secondaryText,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        plans[i].$1,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      plans[i].$2,
                      style: TextStyle(
                        color: i == 2
                            ? AppColors.lightBlue
                            : AppColors.secondaryText,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          PrimaryGradientButton(
            label: 'Start Free Trial',
            onPressed: () => showCupertinoDialog(
              context: context,
              builder: (c) => CupertinoAlertDialog(
                title: const Text('Development subscription'),
                content: const Text(
                  'StoreKit pricing and verification are abstracted for this MVP.',
                ),
                actions: [
                  CupertinoDialogAction(
                    onPressed: () => Navigator.pop(c),
                    child: const Text('OK'),
                  ),
                ],
              ),
            ),
          ),
          CupertinoButton(
            onPressed: () {},
            child: const Text('Restore Purchases'),
          ),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Terms',
                style: TextStyle(color: AppColors.secondaryText, fontSize: 12),
              ),
              SizedBox(width: 24),
              Text(
                'Privacy',
                style: TextStyle(color: AppColors.secondaryText, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
