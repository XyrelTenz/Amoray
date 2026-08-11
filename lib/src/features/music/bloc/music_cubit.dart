import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:amoray/src/features/music/bloc/music_state.dart';

class MusicCubit extends Cubit<MusicState> {
  MusicCubit() : super(const MusicState.initial());

  void togglePlayback() {
    emit(state.copyWith(isPlaying: !state.isPlaying));
  }

  void selectCategory(String category) {
    emit(state.copyWith(selectedCategory: category));
  }
}
