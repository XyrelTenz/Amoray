import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router_modular/go_router_modular.dart';
import 'package:amoray/src/features/gallery/bloc/gallery_cubit.dart';
import 'package:amoray/src/features/gallery/gallery_routes.dart';
import 'package:amoray/src/features/gallery/view/gallery_page.dart';

class GalleryModule extends Module {
  @override
  void binds(Injector i) {
    i.addFactory<GalleryCubit>((_) => GalleryCubit());
  }

  @override
  List<ModularRoute> get routes => [
    ChildRoute(
      GalleryRoutes.galleryPath,
      name: GalleryRoutes.gallery,
      child: (context, state) => BlocProvider(
        create: (_) => Modular.get<GalleryCubit>(),
        child: const GalleryPage(),
      ),
    ),
  ];
}
