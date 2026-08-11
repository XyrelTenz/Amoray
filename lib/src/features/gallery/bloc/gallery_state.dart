import 'package:equatable/equatable.dart';

class GalleryState extends Equatable {
  const GalleryState({required this.itemCount});

  const GalleryState.initial() : itemCount = 0;

  final int itemCount;

  @override
  List<Object> get props => [itemCount];
}
