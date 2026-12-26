import 'package:bookly/constants.dart';
import 'package:bookly/features/library/presentation/manager/library_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/chapter.dart';

class TypeControls extends StatelessWidget {
  const TypeControls({super.key});
  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<LibraryCubit>();
    final size = cubit.state.size;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Reading settings', style: serif),
            const SizedBox(height: 20),
            Row(
              children: [
                IconButton(
                  tooltip: 'Smaller text',
                  onPressed: size > 15 ? () => cubit.font(size - 1) : null,
                  icon: const Icon(Icons.text_decrease),
                ),
                Expanded(
                  child: Text(
                    'Text size  ${size.round()}',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: size.clamp(15, 23)),
                  ),
                ),
                IconButton(
                  tooltip: 'Larger text',
                  onPressed: size < 29 ? () => cubit.font(size + 1) : null,
                  icon: const Icon(Icons.text_increase),
                ),
              ],
            ),
            SwitchListTile(
              title: const Text('Light paper'),
              secondary: const Icon(Icons.light_mode_outlined),
              value: cubit.state.paper,
              onChanged: (_) => cubit.paper(),
            ),
          ],
        ),
      ),
    );
  }
}

class ChapterPicker extends StatelessWidget {
  const ChapterPicker(this.list, this.current, {super.key});
  final List<Chapter> list;
  final int current;
  @override
  Widget build(BuildContext context) => SafeArea(
    child: Column(
      children: [
        const Text('Contents', style: serif),
        const SizedBox(height: 10),
        Expanded(
          child: ListView.builder(
            itemCount: list.length,
            itemBuilder: (context, i) => ListTile(
              leading: Text('${i + 1}'),
              title: Text(list[i].title),
              selected: i == current,
              onTap: () => Navigator.pop(context, i),
            ),
          ),
        ),
      ],
    ),
  );
}
