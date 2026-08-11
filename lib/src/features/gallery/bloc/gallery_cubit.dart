import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:amoray/src/features/gallery/bloc/gallery_state.dart';

class GalleryCubit extends Cubit<GalleryState> {
  GalleryCubit() : super(const GalleryState.initial());
}
