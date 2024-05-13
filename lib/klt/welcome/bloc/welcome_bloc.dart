import 'package:bloc/bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:robomate/klt/welcome/model/welcome_model.dart';

part 'welcome_event.dart';
part 'welcome_state.dart';

class KTWelcomeBloc extends Bloc<KTWelcomeEvent, KTWelcomeState> {
  KTWelcomeBloc() : super(KTWelcomeState.initial()) {
    on<KTWelcomeEvent>((event, emit) async {
      switch (event) {
        case KTWelcomePassDataEvent():
          await _setupData(emitter: emit, data: event.data);
          break;
      }
    });
  }

  Future<void> _setupData(
      {required Emitter<KTWelcomeState> emitter,
      required KTWelcomeModel data}) async {
    final info = await PackageInfo.fromPlatform();
    emitter(state.setData(data: data, appName: info.appName));
  }
}
