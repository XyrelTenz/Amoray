import 'package:equatable/equatable.dart';

enum AddType { photo, video, audio }

class AddState extends Equatable {
  const AddState({required this.selectedType});

  const AddState.initial() : selectedType = AddType.photo;

  final AddType selectedType;

  AddState copyWith({AddType? selectedType}) {
    return AddState(selectedType: selectedType ?? this.selectedType);
  }

  @override
  List<Object> get props => [selectedType];
}
