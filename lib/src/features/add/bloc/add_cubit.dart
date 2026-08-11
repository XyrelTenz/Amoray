import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:amoray/src/features/add/bloc/add_state.dart';

class AddCubit extends Cubit<AddState> {
  AddCubit() : super(const AddState.initial());

  void selectType(AddType type) {
    emit(state.copyWith(selectedType: type));
  }
}
