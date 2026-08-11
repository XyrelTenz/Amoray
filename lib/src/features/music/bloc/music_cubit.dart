import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:amoray/src/features/music/bloc/music_state.dart';

class MusicCubit extends Cubit<MusicState> {
  MusicCubit() : super(const MusicState.initial());

  void togglePlayback() {
    emit(state.copyWith(isPlaying: !state.isPlaying));
  }

  void selectTrack(int index) {
    emit(state.copyWith(selectedTrackIndex: index, isPlaying: false));
  }
}
