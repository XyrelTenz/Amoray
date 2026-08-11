import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:amoray/src/core/theme/app_theme.dart';
import 'package:amoray/src/features/music/bloc/music_cubit.dart';
import 'package:amoray/src/features/music/bloc/music_state.dart';

class MusicPage extends StatefulWidget {
  const MusicPage({super.key});

  @override
  State<MusicPage> createState() => _MusicPageState();
}

class _MusicPageState extends State<MusicPage> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: AnimatedBuilder(
        animation: _scrollController,
        builder: (context, child) {
          final offset = _scrollController.hasClients
              ? _scrollController.offset
              : 0.0;
          final parallax = math.min(offset * 0.08, 18.0);

          return Transform.translate(
            offset: Offset(0, -parallax),
            child: child,
          );
        },
        child: CustomScrollView(
          controller: _scrollController,
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
              sliver: SliverToBoxAdapter(
                child: BlocBuilder<MusicCubit, MusicState>(
                  builder: (context, state) => _CategorySection(
                    selectedCategory: state.selectedCategory,
                    onCategorySelected: context
                        .read<MusicCubit>()
                        .selectCategory,
                  ),
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 132)),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 190),
              sliver: SliverToBoxAdapter(
                child: BlocBuilder<MusicCubit, MusicState>(
                  builder: (context, state) => _ActivePlaylistCard(
                    isPlaying: state.isPlaying,
                    onTogglePlayback: context.read<MusicCubit>().togglePlayback,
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

class _CategorySection extends StatelessWidget {
  const _CategorySection({
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  final String selectedCategory;
  final ValueChanged<String> onCategorySelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Categories',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: AppColors.text,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 292,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(painter: _CategoryConnectorPainter()),
                ),
              ),
              Positioned(
                top: 18,
                left: 32,
                child: _CategoryCard(
                  icon: Icons.nightlight_round,
                  label: 'Chill',
                  isSelected: selectedCategory == 'Chill',
                  onTap: () => onCategorySelected('Chill'),
                ),
              ),
              Positioned(
                top: 121,
                left: 56,
                child: _CategoryCard(
                  width: 208,
                  height: 64,
                  icon: Icons.queue_music_rounded,
                  label: 'Your playlists',
                  isSelected: selectedCategory == 'Your playlists',
                  onTap: () => onCategorySelected('Your playlists'),
                ),
              ),
              Positioned(
                top: 242,
                left: 32,
                child: _CategoryCard(
                  icon: Icons.spa_outlined,
                  label: 'Focus',
                  isSelected: selectedCategory == 'Focus',
                  onTap: () => onCategorySelected('Focus'),
                ),
              ),
              Positioned(
                top: 212,
                right: 0,
                child: _AddCategoryButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Add a new playlist')),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.width = 136,
    this.height = 48,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          width: width,
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.border,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.text.withValues(alpha: 0.05),
                blurRadius: 16,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 17,
                color: isSelected ? AppColors.text : AppColors.mutedText,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.text,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddCategoryButton extends StatelessWidget {
  const _AddCategoryButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: Ink(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.text, width: 1.5),
          ),
          child: const Icon(Icons.add, color: AppColors.text, size: 26),
        ),
      ),
    );
  }
}

class _ActivePlaylistCard extends StatelessWidget {
  const _ActivePlaylistCard({
    required this.isPlaying,
    required this.onTogglePlayback,
  });

  final bool isPlaying;
  final VoidCallback onTogglePlayback;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 12, 11),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.text.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.album_rounded, color: AppColors.text),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Active playlist',
                      style: TextStyle(
                        color: AppColors.mutedText,
                        fontSize: 12,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Soft morning',
                      style: TextStyle(
                        color: AppColors.text,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onTogglePlayback,
                tooltip: isPlaying ? 'Pause' : 'Play',
                icon: Icon(
                  isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  color: AppColors.text,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: const LinearProgressIndicator(
              value: 0.42,
              minHeight: 4,
              backgroundColor: AppColors.border,
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryConnectorPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.border
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(size.width * 0.36, 66)
      ..cubicTo(
        size.width * 0.66,
        74,
        size.width * 0.67,
        105,
        size.width * 0.59,
        121,
      )
      ..moveTo(size.width * 0.59, 185)
      ..cubicTo(
        size.width * 0.67,
        204,
        size.width * 0.66,
        232,
        size.width * 0.36,
        242,
      );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _CategoryConnectorPainter oldDelegate) => false;
}
