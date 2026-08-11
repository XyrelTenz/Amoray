import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/gestures.dart';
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
  static const int _loopAnchor = 1000;
  static const List<_MusicTrack> _tracks = [
    _MusicTrack(title: 'Golden Hour', artist: 'JVKE'),
    _MusicTrack(title: 'Supermarket Flowers', artist: 'Ed Sheeran'),
    _MusicTrack(title: 'How to Save a Life', artist: 'The Fray'),
    _MusicTrack(title: 'I Love You So', artist: 'The Walters'),
    _MusicTrack(title: 'Until I Found You', artist: 'Stephen Sanchez'),
    _MusicTrack(title: 'Here With Me', artist: 'd4vd'),
    _MusicTrack(title: 'Line Without a Hook', artist: 'Ricky Montgomery'),
    _MusicTrack(title: 'Another Love', artist: 'Tom Odell'),
    _MusicTrack(title: 'The Night We Met', artist: 'Lord Huron'),
    _MusicTrack(title: 'Those Eyes', artist: 'New West'),
  ];

  late final PageController _pageController;
  late double _page;
  bool _isWheelAnimating = false;

  @override
  void initState() {
    super.initState();
    final selectedTrackIndex = context
        .read<MusicCubit>()
        .state
        .selectedTrackIndex;
    final initialPage = _loopAnchor * _tracks.length + selectedTrackIndex;
    _page = initialPage.toDouble();
    _pageController = PageController(
      initialPage: initialPage,
      viewportFraction: 0.27,
    )..addListener(_handlePageMovement);
  }

  @override
  void dispose() {
    _pageController
      ..removeListener(_handlePageMovement)
      ..dispose();
    super.dispose();
  }

  void _handlePageMovement() {
    if (!_pageController.hasClients || _pageController.page == null) return;
    setState(() => _page = _pageController.page!);
  }

  void _selectTrack(int index) {
    context.read<MusicCubit>().selectTrack(index);
  }

  void _handlePointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent || event.scrollDelta.dy == 0) return;

    GestureBinding.instance.pointerSignalResolver.register(event, (
      resolvedEvent,
    ) {
      if (_isWheelAnimating || !_pageController.hasClients) return;

      final scrollEvent = resolvedEvent as PointerScrollEvent;
      final currentPage = _pageController.page?.round() ?? _page.round();
      final nextPage = currentPage + scrollEvent.scrollDelta.dy.sign.toInt();
      _isWheelAnimating = true;

      _pageController
          .animateToPage(
            nextPage,
            duration: const Duration(milliseconds: 360),
            curve: Curves.easeOutCubic,
          )
          .whenComplete(() => _isWheelAnimating = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final systemBottomInset = MediaQueryData.fromView(
      View.of(context),
    ).padding.bottom;
    final tabBarClearance = systemBottomInset + 100;

    return ColoredBox(
      color: AppColors.background,
      child: SafeArea(
        bottom: false,
        child: BlocBuilder<MusicCubit, MusicState>(
          builder: (context, state) {
            final selectedTrack = _tracks[state.selectedTrackIndex];

            return Stack(
              children: [
                Positioned(
                  top: 18,
                  left: 24,
                  right: 24,
                  child: Text(
                    'Your music',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: AppColors.text,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Positioned(
                  top: 66,
                  left: 0,
                  right: 0,
                  bottom: tabBarClearance + 90,
                  child: _CircularMusicCarousel(
                    tracks: _tracks,
                    controller: _pageController,
                    page: _page,
                    isPlaying: state.isPlaying,
                    onTrackSelected: _selectTrack,
                    onPointerSignal: _handlePointerSignal,
                    onTogglePlayback: context.read<MusicCubit>().togglePlayback,
                  ),
                ),
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: tabBarClearance,
                  child: _ActiveMusicPlayer(
                    track: selectedTrack,
                    isPlaying: state.isPlaying,
                    onTogglePlayback: context.read<MusicCubit>().togglePlayback,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CircularMusicCarousel extends StatelessWidget {
  const _CircularMusicCarousel({
    required this.tracks,
    required this.controller,
    required this.page,
    required this.isPlaying,
    required this.onTrackSelected,
    required this.onPointerSignal,
    required this.onTogglePlayback,
  });

  final List<_MusicTrack> tracks;
  final PageController controller;
  final double page;
  final bool isPlaying;
  final ValueChanged<int> onTrackSelected;
  final ValueChanged<PointerSignalEvent> onPointerSignal;
  final VoidCallback onTogglePlayback;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final carouselWidth = math.min(constraints.maxWidth, 460.0);
        final size = Size(carouselWidth, constraints.maxHeight);
        final orbit = _MusicOrbitGeometry.fromSize(size);
        final cardWidth = math.min(carouselWidth * 0.68, 255.0);
        final centerPage = page.round();
        final visiblePages =
            List<int>.generate(7, (index) => centerPage + index - 3)
              ..sort((first, second) {
                final firstDistance = (first - page).abs();
                final secondDistance = (second - page).abs();
                return secondDistance.compareTo(firstDistance);
              });

        return Center(
          child: SizedBox(
            width: carouselWidth,
            height: constraints.maxHeight,
            child: ClipRect(
              child: Listener(
                behavior: HitTestBehavior.opaque,
                onPointerSignal: onPointerSignal,
                child: Stack(
                  clipBehavior: Clip.hardEdge,
                  children: [
                    Positioned.fill(
                      child: IgnorePointer(
                        child: CustomPaint(painter: const _MusicOrbitPainter()),
                      ),
                    ),
                    for (final pageIndex in visiblePages)
                      if ((pageIndex - page).abs() <= 2.25)
                        _OrbitTrackCard(
                          key: ValueKey(pageIndex),
                          pageIndex: pageIndex,
                          page: page,
                          cardWidth: cardWidth,
                          orbit: orbit,
                          track: tracks[pageIndex % tracks.length],
                        ),
                    Positioned.fill(
                      child: PageView.builder(
                        controller: controller,
                        scrollDirection: Axis.vertical,
                        clipBehavior: Clip.none,
                        physics: const BouncingScrollPhysics(
                          parent: PageScrollPhysics(),
                        ),
                        onPageChanged: (pageIndex) {
                          onTrackSelected(pageIndex % tracks.length);
                        },
                        itemBuilder: (context, pageIndex) => Listener(
                          behavior: HitTestBehavior.opaque,
                          onPointerSignal: onPointerSignal,
                          child: const SizedBox.expand(),
                        ),
                      ),
                    ),
                    if ((centerPage - page).abs() < 0.42)
                      _OrbitPlaybackControl(
                        position: orbit.positionFor(centerPage - page),
                        cardWidth: cardWidth,
                        cardScale: _cardScale(centerPage - page),
                        opacity: 1 - (centerPage - page).abs() / 0.42,
                        isPlaying: isPlaying,
                        onPressed: onTogglePlayback,
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _OrbitTrackCard extends StatelessWidget {
  const _OrbitTrackCard({
    super.key,
    required this.pageIndex,
    required this.page,
    required this.cardWidth,
    required this.orbit,
    required this.track,
  });

  final int pageIndex;
  final double page;
  final double cardWidth;
  final _MusicOrbitGeometry orbit;
  final _MusicTrack track;

  @override
  Widget build(BuildContext context) {
    final distance = pageIndex - page;
    final absoluteDistance = distance.abs().clamp(0.0, 2.25).toDouble();
    final scale = _cardScale(distance);
    final baseOpacity = (1 - absoluteDistance * 0.28).clamp(0.0, 1.0);
    final edgeFade = ((2.25 - absoluteDistance) / 0.25).clamp(0.0, 1.0);
    final opacity = baseOpacity * edgeFade;
    final position = orbit.positionFor(distance);

    return Positioned(
      left: position.dx - cardWidth / 2,
      top: position.dy - _MusicTrackCard.height / 2,
      child: IgnorePointer(
        child: Opacity(
          opacity: opacity,
          child: Transform.scale(
            scale: scale,
            child: _MusicTrackCard(
              width: cardWidth,
              track: track,
              isSelected: absoluteDistance < 0.5,
            ),
          ),
        ),
      ),
    );
  }
}

double _cardScale(double distance) {
  final prominence = (1 - distance.abs()).clamp(0.0, 1.0).toDouble();
  return lerpDouble(0.66, 1, prominence)!;
}

class _OrbitPlaybackControl extends StatelessWidget {
  const _OrbitPlaybackControl({
    required this.position,
    required this.cardWidth,
    required this.cardScale,
    required this.opacity,
    required this.isPlaying,
    required this.onPressed,
  });

  static const double _size = 38;

  final Offset position;
  final double cardWidth;
  final double cardScale;
  final double opacity;
  final bool isPlaying;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scaledCardRight = position.dx + cardWidth * cardScale / 2;

    return Positioned(
      left: scaledCardRight - _size - 16,
      top: position.dy - _size / 2,
      child: Opacity(
        opacity: opacity.clamp(0.0, 1.0),
        child: Tooltip(
          message: isPlaying ? 'Pause' : 'Play',
          child: Material(
            color: AppColors.text,
            shape: const CircleBorder(),
            child: InkWell(
              onTap: onPressed,
              customBorder: const CircleBorder(),
              child: SizedBox.square(
                dimension: _size,
                child: Icon(
                  isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  color: AppColors.surface,
                  size: 21,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MusicTrackCard extends StatelessWidget {
  const _MusicTrackCard({
    required this.width,
    required this.track,
    required this.isSelected,
  });

  static const double height = 78;

  final double width;
  final _MusicTrack track;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      width: width,
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primary : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected ? AppColors.primary : AppColors.border,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.text.withValues(alpha: isSelected ? 0.1 : 0.04),
            blurRadius: isSelected ? 24 : 12,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.34),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.music_note_rounded,
              color: AppColors.text,
              size: 21,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  track.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.text,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  track.artist,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          if (isSelected) const SizedBox(width: 44),
        ],
      ),
    );
  }
}

class _ActiveMusicPlayer extends StatelessWidget {
  const _ActiveMusicPlayer({
    required this.track,
    required this.isPlaying,
    required this.onTogglePlayback,
  });

  final _MusicTrack track;
  final bool isPlaying;
  final VoidCallback onTogglePlayback;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF181A17),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.text.withValues(alpha: 0.14),
            blurRadius: 22,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFF4A181B),
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.album_rounded,
              color: AppColors.accent,
              size: 21,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  track.artist,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF9A9D98),
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  track.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onTogglePlayback,
            tooltip: isPlaying ? 'Pause' : 'Play',
            style: IconButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: Color(0xFF5B5E59)),
            ),
            icon: Icon(
              isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
              size: 19,
            ),
          ),
        ],
      ),
    );
  }
}

class _MusicOrbitPainter extends CustomPainter {
  const _MusicOrbitPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.border
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..strokeCap = StrokeCap.round;
    final orbit = _MusicOrbitGeometry.fromSize(size);

    canvas.drawArc(orbit.bounds, -math.pi / 2, math.pi, false, paint);
  }

  @override
  bool shouldRepaint(covariant _MusicOrbitPainter oldDelegate) => false;
}

class _MusicOrbitGeometry {
  const _MusicOrbitGeometry({
    required this.center,
    required this.horizontalRadius,
    required this.verticalRadius,
  });

  factory _MusicOrbitGeometry.fromSize(Size size) {
    return _MusicOrbitGeometry(
      center: Offset(0, size.height * 0.5),
      horizontalRadius: size.width * 0.66,
      verticalRadius: size.height * 0.5,
    );
  }

  static const double _angleStep = math.pi / 6;

  final Offset center;
  final double horizontalRadius;
  final double verticalRadius;

  Rect get bounds => Rect.fromCenter(
    center: center,
    width: horizontalRadius * 2,
    height: verticalRadius * 2,
  );

  Offset positionFor(double distance) {
    final angle = distance.clamp(-3.0, 3.0).toDouble() * _angleStep;
    return Offset(
      center.dx + horizontalRadius * math.cos(angle),
      center.dy + verticalRadius * math.sin(angle),
    );
  }
}

class _MusicTrack {
  const _MusicTrack({required this.title, required this.artist});

  final String title;
  final String artist;
}
