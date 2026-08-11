import 'package:equatable/equatable.dart';

class MusicState extends Equatable {
  const MusicState({required this.isPlaying, required this.selectedTrackIndex});

  const MusicState.initial() : isPlaying = false, selectedTrackIndex = 2;

  final bool isPlaying;
  final int selectedTrackIndex;

  MusicState copyWith({bool? isPlaying, int? selectedTrackIndex}) {
    return MusicState(
      isPlaying: isPlaying ?? this.isPlaying,
      selectedTrackIndex: selectedTrackIndex ?? this.selectedTrackIndex,
    );
  }

  @override
  List<Object> get props => [isPlaying, selectedTrackIndex];
}
