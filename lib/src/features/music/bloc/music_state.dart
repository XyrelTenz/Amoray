import 'package:equatable/equatable.dart';

class MusicState extends Equatable {
  const MusicState({required this.isPlaying, required this.selectedCategory});

  const MusicState.initial()
    : isPlaying = false,
      selectedCategory = 'Your playlists';

  final bool isPlaying;
  final String selectedCategory;

  MusicState copyWith({bool? isPlaying, String? selectedCategory}) {
    return MusicState(
      isPlaying: isPlaying ?? this.isPlaying,
      selectedCategory: selectedCategory ?? this.selectedCategory,
    );
  }

  @override
  List<Object> get props => [isPlaying, selectedCategory];
}
