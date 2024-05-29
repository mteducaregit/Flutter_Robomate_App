import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/klt/features/structure/bloc/structure_bloc.dart';
import 'package:robomate/klt/features/structure/widgets/structure_body.dart';
import 'package:robomate/klt/features/structure/widgets/structure_empty.dart';

class KTStructureScreen extends StatefulWidget {
  const KTStructureScreen({super.key});

  @override
  State<StatefulWidget> createState() => KTStructureScreenState();
}

class KTStructureScreenState extends State<KTStructureScreen> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<KTStructureBloc, KTStructureState>(
        builder: (BuildContext context, KTStructureState state) {
      return switch (state.state) {
        StructureLoading() => const Center(child: CircularProgressIndicator()),
        StructureHasData() => StructureBody(
            data: (state.state as StructureHasData).products,
            title: (state.state as StructureHasData).moduleName,
            size: (state.state as StructureHasData).size,
            duration: (state.state as StructureHasData).duration,
            view: (state.state as StructureHasData).viewCount.toString()),
        StructureEmpty() => const StructureEmptyScreen(
            isLocked: false,
          ),
        StructureLock() => StructureEmptyScreen(
            isLocked: true,
            title: (state.state as StructureLock).title,
            description: (state.state as StructureLock).description),
      };
    });
  }
}
