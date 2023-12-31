import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/bloc/signIn_bloc.dart';
import '../helpers/app_common.dart';
import '../storage/app_shared_pref.dart';

AppBlocObserver initBlocObserver() {
  final observer = AppBlocObserver();
  Bloc.observer = observer;
  return observer;
}

class AppBlocObserver extends BlocObserver {
  BuildContext? _context;

  set context(context) => _context = context;

  void register(BuildContext context) {
    _context = context;
  }

  @override
  void onCreate(BlocBase bloc) {
    super.onCreate(bloc);
  }

  @override
  void onEvent(Bloc bloc, Object? event) {
    super.onEvent(bloc, event);
  }

  @override
  void onChange(BlocBase bloc, Change change) async {
    super.onChange(bloc, change);
    await bloc.stream.first;
  }

  @override
  void onTransition(Bloc bloc, Transition transition) {
    super.onTransition(bloc, transition);
  }

  @override
  void onError(BlocBase bloc, Object error, StackTrace stackTrace) {
    super.onError(bloc, error, stackTrace);
  }

  @override
  void onClose(BlocBase bloc) {
    super.onClose(bloc);
  }
}

/* Don't remove this

abstract class BlocState<Widget extends StatefulWidget, Bloc extends BaseCubit>
    extends State<Widget> {
  late Bloc _bloc;

  Bloc get bloc {
    _bloc = context.read();
    return _bloc;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  AppSharedPref pref = AppSharedPref.instance;

  hideKeyboard() {
    FocusScope.of(context).unfocus();
  }

  SizedBox vSpace(double height) {
    return SizedBox(
      height: height,
    );
  }

  SizedBox hSpace(double width) {
    return SizedBox(
      width: width,
    );
  }
} */
