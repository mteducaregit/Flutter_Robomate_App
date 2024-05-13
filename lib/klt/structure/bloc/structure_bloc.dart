import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meta/meta.dart';

part 'structure_event.dart';
part 'structure_state.dart';

class KTStructureBloc extends Bloc<KTStructureEvent, KTStructureState> {
  KTStructureBloc() : super(KStructureInitial()) {
    on<KTStructureEvent>((event, emit) {
      // TODO: implement event handler
    });
  }
}
