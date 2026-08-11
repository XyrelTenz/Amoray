import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router_modular/go_router_modular.dart';
import 'package:amoray/src/features/add/add_routes.dart';
import 'package:amoray/src/features/add/bloc/add_cubit.dart';
import 'package:amoray/src/features/add/view/add_page.dart';

class AddModule extends Module {
  @override
  void binds(Injector i) {
    i.addFactory<AddCubit>((_) => AddCubit());
  }

  @override
  List<ModularRoute> get routes => [
    ChildRoute(
      AddRoutes.addPath,
      name: AddRoutes.add,
      child: (context, state) => BlocProvider(
        create: (_) => Modular.get<AddCubit>(),
        child: const AddPage(),
      ),
    ),
  ];
}
