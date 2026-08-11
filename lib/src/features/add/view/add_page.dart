import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:amoray/src/features/add/bloc/add_cubit.dart';
import 'package:amoray/src/features/add/bloc/add_state.dart';

class AddPage extends StatelessWidget {
  const AddPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: BlocBuilder<AddCubit, AddState>(
        builder: (context, state) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Add to Amoray'),
              const SizedBox(height: 16),
              SegmentedButton<AddType>(
                segments: const [
                  ButtonSegment(value: AddType.photo, label: Text('Photo')),
                  ButtonSegment(value: AddType.video, label: Text('Video')),
                  ButtonSegment(value: AddType.audio, label: Text('Audio')),
                ],
                selected: {state.selectedType},
                onSelectionChanged: (selection) {
                  context.read<AddCubit>().selectType(selection.first);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
