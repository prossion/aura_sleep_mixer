import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../app/theme/app_theme.dart';
import '../models/models.dart';
import '../../features/mixer/presentation/cubit/mixer_cubit.dart';

class PrimaryGradientButton extends StatelessWidget {
  const PrimaryGradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: AnimatedOpacity(
      opacity: onPressed == null ? .45 : 1,
      duration: const Duration(milliseconds: 180),
      child: GestureDetector(
        onTap: onPressed,
        child: Container(
          height: 56,
          decoration: BoxDecoration(
            gradient: AppGradients.cta,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(color: Color(0x443B82F6), blurRadius: 20),
            ],
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[Icon(icon), const SizedBox(width: 8)],
              Text(
                label,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.action,
    this.onAction,
  });
  final String title;
  final String? action;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(
        title,
        style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700),
      ),
      if (action != null)
        CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: onAction,
          child: Text(action!),
        ),
    ],
  );
}

class AppSlider extends StatelessWidget {
  const AppSlider({super.key, required this.value, required this.onChanged});
  final double value;
  final ValueChanged<double> onChanged;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      const Icon(
        CupertinoIcons.speaker_1_fill,
        size: 18,
        color: AppColors.secondaryText,
      ),
      Expanded(
        child: Slider(value: value, onChanged: onChanged),
      ),
      const Icon(
        CupertinoIcons.speaker_3_fill,
        size: 18,
        color: AppColors.secondaryText,
      ),
    ],
  );
}

class SoundCard extends StatelessWidget {
  const SoundCard({
    super.key,
    required this.sound,
    this.width = 156,
    this.onTap,
    this.onLongPress,
  });
  final SoundModel sound;
  final double width;
  final VoidCallback? onTap, onLongPress;
  @override
  Widget build(BuildContext context) {
    final active = context.select<MixerCubit, bool>(
      (c) => c.state.sounds.any((e) => e.sound.id == sound.id),
    );
    final favorite = context.select<FavoritesCubit, bool>(
      (c) => c.state.contains(sound.id),
    );
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: width,
        height: 170,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: sound.colors,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: active ? AppColors.lightBlue : AppColors.border,
            width: active ? 1.5 : 1,
          ),
          boxShadow: active
              ? const [BoxShadow(color: Color(0x333B82F6), blurRadius: 18)]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(sound.icon, size: 29),
                CupertinoButton(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(44, 44),
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    context.read<FavoritesCubit>().toggle(sound.id);
                  },
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    transitionBuilder: (child, animation) =>
                        ScaleTransition(scale: animation, child: child),
                    child: Icon(
                      favorite
                          ? CupertinoIcons.heart_fill
                          : CupertinoIcons.heart,
                      key: ValueKey(favorite),
                      size: 20,
                      color: favorite ? AppColors.lightBlue : Colors.white70,
                    ),
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(
              sound.name,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: active ? AppColors.lightBlue : Colors.white38,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  active ? 'Playing' : 'Tap to add',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class WaveformVisual extends StatefulWidget {
  const WaveformVisual({super.key, required this.active});
  final bool active;
  @override
  State<WaveformVisual> createState() => _WaveformVisualState();
}

class _WaveformVisualState extends State<WaveformVisual>
    with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat();
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: c,
    builder: (context, _) => Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(28, (i) {
        final h = widget.active
            ? 10 + 25 * (.5 + .5 * math.sin(i * .8 + c.value * math.pi * 2))
            : 10.0;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          margin: const EdgeInsets.symmetric(horizontal: 2),
          width: 3,
          height: h,
          decoration: BoxDecoration(
            color: AppColors.lightBlue.withValues(alpha: .35 + i % 4 * .12),
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    ),
  );
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.title, required this.subtitle});
  final String title, subtitle;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(32),
    child: Column(
      children: [
        const Icon(
          CupertinoIcons.moon_stars_fill,
          size: 42,
          color: AppColors.indigo,
        ),
        const SizedBox(height: 16),
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.secondaryText),
        ),
      ],
    ),
  );
}
