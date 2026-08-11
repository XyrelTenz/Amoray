import 'package:go_router_modular/go_router_modular.dart';
import 'package:amoray/src/core/routing/app_routes.dart';
import 'package:amoray/src/features/add/add_module.dart';
import 'package:amoray/src/features/gallery/gallery_module.dart';
import 'package:amoray/src/features/music/music_module.dart';
import 'package:amoray/src/shared/widgets/app_shell.dart';

/// The application composition root.
///
/// Feature modules own their routes and BLoC bindings. The app module only
/// composes those features into the persistent tab shell.
class AppModule extends Module {
  @override
  List<ModularRoute> get routes => [
    ShellModularRoute(
      builder: (context, state, child) => AppShell(child: child),
      routes: [
        ModuleRoute(AppRoutes.galleryModulePath, module: GalleryModule()),
        ModuleRoute(AppRoutes.addModulePath, module: AddModule()),
        ModuleRoute(AppRoutes.musicModulePath, module: MusicModule()),
      ],
    ),
  ];
}
