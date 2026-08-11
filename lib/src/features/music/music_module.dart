import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router_modular/go_router_modular.dart';
import 'package:amoray/src/features/music/bloc/music_cubit.dart';
import 'package:amoray/src/features/music/music_routes.dart';
import 'package:amoray/src/features/music/view/music_page.dart';

class MusicModule extends Module {
  @override
  void binds(Injector i) {
    i.addFactory<MusicCubit>((_) => MusicCubit());
  }

  @override
  List<ModularRoute> get routes => [
    ChildRoute(
      MusicRoutes.musicPath,
      name: MusicRoutes.music,
      child: (context, state) => BlocProvider(
        create: (_) => Modular.get<MusicCubit>(),
        child: const MusicPage(),
      ),
    ),
  ];
}
