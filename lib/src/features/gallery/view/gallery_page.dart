import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:amoray/src/features/gallery/bloc/gallery_cubit.dart';
import 'package:amoray/src/features/gallery/bloc/gallery_state.dart';

class GalleryPage extends StatelessWidget {
  const GalleryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: BlocBuilder<GalleryCubit, GalleryState>(
        builder: (context, state) => Center(
          child: Text(
            state.itemCount == 0
                ? 'Your gallery is empty'
                : '${state.itemCount} items',
          ),
        ),
      ),
    );
  }
}
