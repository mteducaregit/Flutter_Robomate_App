import 'package:bloc/bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:robomate/klt/welcome/model/welcome_test.dart';

part 'welcome_event.dart';
part 'welcome_state.dart';

class KWelcomeBloc extends Bloc<KWelcomeEvent, KWelcomeState> {
  KWelcomeBloc() : super(KWelcomeState.initial()) {
    on<KWelcomeEvent>((event, emit) async {
      switch (event) {
        case KWelcomePassDataEvent():
          await _setupData(emitter: emit, data: event.data);
          break;
      }
    });
  }

  Future<void> _setupData(
      {required Emitter<KWelcomeState> emitter,
      required WelcomeTestModel data}) async {
    final info = await PackageInfo.fromPlatform();
    emitter(state.setData(data: data, appName: info.appName));
  }
}
